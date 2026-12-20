import 'dart:async';

import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/core/notifications/notification_preferences.dart';
import 'package:zia_connect/core/notifications/notification_preferences_repository.dart';
import 'package:zia_connect/features/support/models/support_request_model.dart';
import 'package:zia_connect/features/support/repository/support_request_repository.dart';

/// In-memory support request store. It never touches Firebase.
class FakeSupportRequestRepository implements SupportRequestRepository {
  final List<Map<String, Object?>> submitted = [];
  final StreamController<List<SupportRequest>> controller =
      StreamController<List<SupportRequest>>.broadcast();
  AppException? submitError;

  @override
  Future<void> submit({
    required String uid,
    required String reference,
    required SupportCategory category,
    required String subject,
    required String description,
    required String contactPhone,
  }) async {
    final failure = submitError;
    if (failure != null) throw failure;
    submitted.add({
      'uid': uid,
      'reference': reference,
      'category': category.id,
      'subject': subject,
      'description': description,
      'contactPhone': contactPhone,
    });
  }

  int lastLimit = 50;

  @override
  Stream<List<SupportRequest>> watchMine(String uid, {int limit = 50}) {
    lastLimit = limit;
    return controller.stream.map((items) => items.take(limit).toList());
  }

  void dispose() => controller.close();
}

/// In-memory notification choices.
class FakeNotificationPreferencesRepository
    implements NotificationPreferencesRepository {
  NotificationPreferences stored = const NotificationPreferences();
  AppException? loadError;
  AppException? saveError;
  int saveCount = 0;

  @override
  Future<NotificationPreferences> load(String uid) async {
    final failure = loadError;
    if (failure != null) throw failure;
    return stored;
  }

  @override
  Future<void> save(String uid, NotificationPreferences preferences) async {
    final failure = saveError;
    if (failure != null) throw failure;
    saveCount++;
    stored = preferences;
  }
}
