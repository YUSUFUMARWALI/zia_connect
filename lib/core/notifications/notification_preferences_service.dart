import '../errors/app_exception.dart';
import 'notification_preferences.dart';
import 'notification_preferences_repository.dart';

/// Loads and saves the passenger's notification choices.
class NotificationPreferencesService {
  NotificationPreferencesService({
    NotificationPreferencesRepository? repository,
  }) : _repository = repository ?? FirestoreNotificationPreferencesRepository();

  final NotificationPreferencesRepository _repository;

  Future<NotificationPreferences> load(String uid) async {
    if (uid.trim().isEmpty) {
      throw const AppException(AppErrorKind.unauthenticated);
    }
    return _repository.load(uid);
  }

  Future<void> save(String uid, NotificationPreferences preferences) async {
    if (uid.trim().isEmpty) {
      throw const AppException(AppErrorKind.unauthenticated);
    }
    return _repository.save(uid, preferences);
  }
}
