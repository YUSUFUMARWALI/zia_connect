import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/core/notifications/notification_preferences.dart';
import 'package:zia_connect/core/notifications/notification_preferences_service.dart';
import 'package:zia_connect/features/notifications/repository/notification_history_repository.dart';
import 'package:zia_connect/features/notifications/screens/notification_history_screen.dart';
import 'package:zia_connect/features/notifications/widgets/notification_preferences_card.dart';
import 'package:zia_connect/features/profile/services/profile_service.dart';
import 'package:zia_connect/features/support/models/support_request_model.dart';
import 'package:zia_connect/features/support/screens/support_request_form_screen.dart';
import 'package:zia_connect/features/support/screens/support_request_history_screen.dart';
import 'package:zia_connect/features/support/services/support_request_service.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_screen.dart';
import '../helpers/support_fakes.dart';

class FakeNotificationHistoryRepository
    implements NotificationHistoryRepository {
  FakeNotificationHistoryRepository({this.entries = const [], this.error});

  final List<NotificationHistoryEntry> entries;
  final AppException? error;

  @override
  Future<List<NotificationHistoryEntry>> recent({int limit = 30}) async {
    final failure = error;
    if (failure != null) throw failure;
    return entries;
  }
}

void main() {
  group('support request form', () {
    testWidgets('blocks a subject that is too short', (tester) async {
      final repository = FakeSupportRequestRepository();
      await pumpScreen(
        tester,
        SupportRequestFormScreen(
          service: SupportRequestService(repository: repository),
          profileService: ProfileService(
            repository: FakeProfileRepository(profile: testProfile),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'),
        'Hi',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'What happened?'),
        'My black bag was not on the belt at 14:00.',
      );
      await tester.ensureVisible(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(find.text('Add a little more detail to the subject.'), findsOneWidget);
      expect(repository.submitted, isEmpty);
    });

    testWidgets('writes a valid request and shows the reference', (
      tester,
    ) async {
      final repository = FakeSupportRequestRepository();
      await pumpScreen(
        tester,
        SupportRequestFormScreen(
          service: SupportRequestService(repository: repository),
          profileService: ProfileService(
            repository: FakeProfileRepository(profile: testProfile),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(TextFormField, 'Contact phone (Optional)'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'),
        'Bag did not arrive',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'What happened?'),
        'My black bag was not on the belt at 14:00.',
      );
      await tester.ensureVisible(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(repository.submitted, hasLength(1));
      expect(find.text('Request submitted'), findsOneWidget);
      expect(find.textContaining('Reference: ZIA-'), findsOneWidget);
    });

    testWidgets('shows a safe message when the write fails', (tester) async {
      final repository = FakeSupportRequestRepository()
        ..submitError = const AppException(AppErrorKind.network);
      await pumpScreen(
        tester,
        SupportRequestFormScreen(
          service: SupportRequestService(repository: repository),
          profileService: ProfileService(
            repository: FakeProfileRepository(profile: testProfile),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'),
        'Bag did not arrive',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'What happened?'),
        'My black bag was not on the belt at 14:00.',
      );
      await tester.ensureVisible(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(find.text('Request submitted'), findsNothing);
      expect(find.textContaining('No connection to airport services'), findsOneWidget);
    });
  });

  group('support request history', () {
    testWidgets('shows an empty state before any request', (tester) async {
      final repository = FakeSupportRequestRepository();
      await pumpScreen(
        tester,
        SupportRequestHistoryScreen(
          service: SupportRequestService(repository: repository),
        ),
      );
      repository.controller.add(const <SupportRequest>[]);
      await tester.pumpAndSettle();

      expect(find.text('No support request yet'), findsOneWidget);
    });

    testWidgets('lists a request with its status and opens it', (tester) async {
      final repository = FakeSupportRequestRepository();
      await pumpScreen(
        tester,
        SupportRequestHistoryScreen(
          service: SupportRequestService(repository: repository),
        ),
      );
      repository.controller.add([
        SupportRequest(
          id: 'ZIA-M9K2QX4T-7QX4',
          reference: 'ZIA-M9K2QX4T-7QX4',
          category: SupportCategory.baggage,
          subject: 'Bag did not arrive',
          description: 'My black bag was not on the belt at 14:00.',
          status: SupportRequestStatus.inReview,
          createdAt: DateTime.utc(2026, 12, 12, 9),
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Bag did not arrive'), findsOneWidget);
      expect(find.text('In review'), findsOneWidget);

      await tester.tap(find.text('Bag did not arrive'));
      await tester.pumpAndSettle();

      expect(
        find.text('My black bag was not on the belt at 14:00.'),
        findsOneWidget,
      );
      expect(find.textContaining('ZIA-M9K2QX4T-7QX4'), findsWidgets);
    });

    testWidgets('shows a safe error with a retry when the list fails', (
      tester,
    ) async {
      final repository = FakeSupportRequestRepository();
      await pumpScreen(
        tester,
        SupportRequestHistoryScreen(
          service: SupportRequestService(repository: repository),
        ),
      );
      repository.controller.addError(const AppException(AppErrorKind.network));
      await tester.pumpAndSettle();

      expect(find.textContaining('No connection to airport services'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      repository.controller.add(const <SupportRequest>[]);
      await tester.pumpAndSettle();
      expect(find.text('No support request yet'), findsOneWidget);
    });

    testWidgets('loads more requests on demand', (tester) async {
      final repository = FakeSupportRequestRepository();
      await pumpScreen(
        tester,
        SupportRequestHistoryScreen(
          service: SupportRequestService(repository: repository),
        ),
      );
      repository.controller.add([
        for (var index = 0; index < 25; index++)
          SupportRequest(
            id: 'ZIA-REF-$index',
            reference: 'ZIA-REF-$index',
            category: SupportCategory.feedback,
            subject: 'Request number $index',
            description: 'A description that is long enough for the record.',
            status: SupportRequestStatus.submitted,
            createdAt: DateTime.utc(2026, 12, 1).add(Duration(minutes: index)),
          ),
      ]);
      await tester.pumpAndSettle();

      expect(repository.lastLimit, 20);
      expect(find.text('Request number 0'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Load more'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Load more'));
      await tester.pumpAndSettle();

      expect(repository.lastLimit, 40);
    });
  });

  group('notification history', () {
    testWidgets('shows an empty state before any message', (tester) async {
      await pumpScreen(
        tester,
        NotificationHistoryScreen(
          repository: FakeNotificationHistoryRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No message yet'), findsOneWidget);
    });

    testWidgets('lists a sent message with its time', (tester) async {
      await pumpScreen(
        tester,
        NotificationHistoryScreen(
          repository: FakeNotificationHistoryRepository(
            entries: [
              NotificationHistoryEntry(
                id: 'n1',
                title: 'Gate change',
                body: 'Flight P4712 now leaves from gate 3.',
                sentAt: DateTime(2026, 12, 12, 9, 30),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gate change'), findsOneWidget);
      expect(
        find.text('Flight P4712 now leaves from gate 3.'),
        findsOneWidget,
      );
      expect(find.textContaining('12/12/2026'), findsOneWidget);
    });

    testWidgets('shows a safe error when the list fails', (tester) async {
      await pumpScreen(
        tester,
        NotificationHistoryScreen(
          repository: FakeNotificationHistoryRepository(
            error: const AppException(AppErrorKind.network),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('notification preferences card', () {
    testWidgets('loads the stored choice and saves a change', (tester) async {
      final repository = FakeNotificationPreferencesRepository()
        ..stored = const NotificationPreferences();
      await pumpScreen(
        tester,
        Scaffold(
          body: NotificationPreferencesCard(
            uid: 'uid-1',
            service: NotificationPreferencesService(repository: repository),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Flight updates'), findsOneWidget);
      expect(find.text('Airport announcements'), findsOneWidget);
      expect(find.text('Request status'), findsOneWidget);

      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();

      expect(repository.saveCount, 1);
      expect(repository.stored.requestUpdates, isFalse);
      expect(find.text('Your choice is saved.'), findsOneWidget);
    });

    testWidgets('shows a retry when the choices do not load', (tester) async {
      final repository = FakeNotificationPreferencesRepository()
        ..loadError = const AppException(AppErrorKind.network);
      await pumpScreen(
        tester,
        Scaffold(
          body: NotificationPreferencesCard(
            uid: 'uid-1',
            service: NotificationPreferencesService(repository: repository),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your notification choices did not load.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('keeps the stored value when the save fails', (tester) async {
      final repository = FakeNotificationPreferencesRepository()
        ..saveError = const AppException(AppErrorKind.permissionDenied);
      await pumpScreen(
        tester,
        Scaffold(
          body: NotificationPreferencesCard(
            uid: 'uid-1',
            service: NotificationPreferencesService(repository: repository),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      expect(repository.saveCount, 0);
      expect(find.text('Your choice is saved.'), findsNothing);
      expect(find.textContaining('You do not have permission'), findsOneWidget);
    });
  });
}
