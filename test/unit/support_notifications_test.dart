import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/core/firebase/notification_service.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/core/notifications/notification_preferences.dart';
import 'package:zia_connect/core/notifications/notification_preferences_service.dart';
import 'package:zia_connect/core/payments/qr_payload.dart';
import 'package:zia_connect/core/payments/qr_redemption.dart';
import 'package:zia_connect/features/support/models/support_request_model.dart';
import 'package:zia_connect/features/support/services/support_request_service.dart';

import '../helpers/support_fakes.dart';

void main() {
  const l10n = AppLocalizations(AppLanguage.english);

  group('support reference', () {
    test('follows the stored pattern', () {
      final reference = generateSupportReference(
        now: DateTime.utc(2026, 12, 12, 10),
      );
      expect(isValidSupportReference(reference), isTrue);
      expect(reference.startsWith('ZIA-'), isTrue);
      expect(reference.length, lessThanOrEqualTo(24));
    });

    test('changes with the random part', () {
      final first = generateSupportReference(
        now: DateTime.utc(2026, 12, 12, 10),
        random: Random(1),
      );
      final second = generateSupportReference(
        now: DateTime.utc(2026, 12, 12, 10),
        random: Random(2),
      );
      expect(first, isNot(second));
    });

    test('rejects an empty or short reference', () {
      expect(isValidSupportReference(''), isFalse);
      expect(isValidSupportReference('ZIA'), isFalse);
      expect(isValidSupportReference('ACC-123'), isFalse);
    });
  });

  group('support request model', () {
    test('reads a stored request', () {
      final request = SupportRequest.fromMap('ref-1', {
        'reference': 'ZIA-M9K2QX4T-7QX4',
        'category': 'baggage',
        'subject': 'Bag did not arrive',
        'description': 'My bag was not on the belt.',
        'status': 'in_review',
        'contactPhone': '08011111111',
        'createdAt': DateTime.utc(2026, 12, 12),
      });

      expect(request.category, SupportCategory.baggage);
      expect(request.status, SupportRequestStatus.inReview);
      expect(request.status.isOpen, isTrue);
      expect(request.createdAt, DateTime.utc(2026, 12, 12));
    });

    test('falls back to safe values for unknown categories and statuses', () {
      final request = SupportRequest.fromMap('ref-2', {
        'category': 'refund',
        'status': 'lost',
      });
      expect(request.category, SupportCategory.feedback);
      expect(request.status, SupportRequestStatus.submitted);
    });

    test('every category and status has a label', () {
      for (final category in SupportCategory.values) {
        expect(category.label(l10n), isNotEmpty);
      }
      for (final status in SupportRequestStatus.values) {
        expect(status.label(l10n), isNotEmpty);
      }
    });

    test('subjects and descriptions follow the stored limits', () {
      expect(SupportRequestRules.subjectError('', l10n), isNotNull);
      expect(SupportRequestRules.subjectError('Hi', l10n), isNotNull);
      expect(SupportRequestRules.subjectError('Bag did not arrive', l10n), isNull);
      expect(SupportRequestRules.subjectError('x' * 121, l10n), isNotNull);

      expect(SupportRequestRules.descriptionError('Too short', l10n), isNotNull);
      expect(
        SupportRequestRules.descriptionError(
          'My black bag was not on the belt at 14:00.',
          l10n,
        ),
        isNull,
      );
      expect(SupportRequestRules.descriptionError('x' * 1001, l10n), isNotNull);
    });
  });

  group('support request service', () {
    test('writes one request and returns its reference', () async {
      final repository = FakeSupportRequestRepository();
      final service = SupportRequestService(repository: repository);

      final reference = await service.submit(
        uid: 'uid-a',
        category: SupportCategory.accessibility,
        subject: 'Wheelchair help at gate 2',
        description: 'I need a wheelchair from the gate to the exit.',
        contactPhone: '08011111111',
      );

      expect(isValidSupportReference(reference), isTrue);
      expect(repository.submitted, hasLength(1));
      expect(repository.submitted.single['uid'], 'uid-a');
      expect(repository.submitted.single['category'], 'accessibility');
      expect(repository.submitted.single['contactPhone'], '08011111111');
    });

    test('refuses a short subject before the write', () async {
      final repository = FakeSupportRequestRepository();
      final service = SupportRequestService(repository: repository);

      await expectLater(
        service.submit(
          uid: 'uid-a',
          category: SupportCategory.flight,
          subject: 'Hi',
          description: 'A long enough description for the check.',
        ),
        throwsA(isA<AppException>()),
      );
      expect(repository.submitted, isEmpty);
    });

    test('refuses an anonymous write', () async {
      final repository = FakeSupportRequestRepository();
      final service = SupportRequestService(repository: repository);

      await expectLater(
        service.submit(
          uid: ' ',
          category: SupportCategory.flight,
          subject: 'Gate change question',
          description: 'Which gate does flight P4712 leave from today?',
        ),
        throwsA(isA<AppException>()),
      );
      expect(repository.submitted, isEmpty);
    });

    test('passes a failed write back to the caller', () async {
      final repository = FakeSupportRequestRepository()
        ..submitError = const AppException(AppErrorKind.permissionDenied);
      final service = SupportRequestService(repository: repository);

      await expectLater(
        service.submit(
          uid: 'uid-a',
          category: SupportCategory.flight,
          subject: 'Gate change question',
          description: 'Which gate does flight P4712 leave from today?',
        ),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('notification preferences', () {
    test('all topics start on', () {
      const preferences = NotificationPreferences();
      for (final topic in NotificationTopic.values) {
        expect(preferences.isEnabled(topic), isTrue);
      }
    });

    test('one topic changes without the others', () {
      const initial = NotificationPreferences();
      final next = initial.withTopic(NotificationTopic.announcements, false);

      expect(next.announcements, isFalse);
      expect(next.flightUpdates, isTrue);
      expect(next.requestUpdates, isTrue);
      expect(initial.announcements, isTrue);
    });

    test('reads and writes the stored map', () {
      const preferences = NotificationPreferences(
        flightUpdates: false,
        announcements: true,
        requestUpdates: false,
      );
      final restored = NotificationPreferences.fromMap(preferences.toMap());
      expect(restored, preferences);
    });

    test('a missing or partial document means on', () {
      expect(
        NotificationPreferences.fromMap(null),
        const NotificationPreferences(),
      );
      final partial = NotificationPreferences.fromMap({'announcements': false});
      expect(partial.announcements, isFalse);
      expect(partial.flightUpdates, isTrue);
    });

    test('topic destinations are known to the notification service', () {
      for (final topic in NotificationTopic.values) {
        expect(
          NotificationService.destinations.contains(topic.destination),
          isTrue,
        );
      }
    });

    test('the service refuses an empty uid', () async {
      final service = NotificationPreferencesService(
        repository: FakeNotificationPreferencesRepository(),
      );
      await expectLater(
        service.load(''),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        service.save('', const NotificationPreferences()),
        throwsA(isA<AppException>()),
      );
    });

    test('the service saves the choice through the repository', () async {
      final repository = FakeNotificationPreferencesRepository();
      final service = NotificationPreferencesService(repository: repository);

      await service.save(
        'uid-a',
        const NotificationPreferences(announcements: false),
      );

      expect(repository.saveCount, 1);
      expect(repository.stored.announcements, isFalse);
    });
  });

  group('QR redemption', () {
    final payload = QrPayload.tryParse(
      '{"v":1,"id":"pass-1","ownerUid":"uid-a",'
      '"iat":1800000000000,"exp":1800000300000,'
      '"nonce":"nonce-123456","sig":"signature"}',
    )!;

    test('the unconfigured client never redeems', () async {
      const client = UnconfiguredQrRedemptionClient();
      final result = await client.redeem(payload);
      expect(result.redeemed, isFalse);
      expect(result.errorCode, isNotNull);
    });

    test('a refusal carries no pass id', () {
      const result = QrRedemptionResult.refused('replay-refused');
      expect(result.redeemed, isFalse);
      expect(result.passId, isNull);
      expect(result.errorCode, 'replay-refused');
    });

    test('a confirmed result needs a server pass id', () {
      const result = QrRedemptionResult.confirmed(passId: 'pass-1');
      expect(result.redeemed, isTrue);
      expect(result.passId, 'pass-1');
    });

    test('an expired payload is caught before the server call', () {
      expect(
        payload.check(
          now: DateTime.fromMillisecondsSinceEpoch(1800000400000),
        ),
        QrCheck.expired,
      );
    });
  });
}
