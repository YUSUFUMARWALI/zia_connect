import 'package:flutter_test/flutter_test.dart';

import 'emulator_setup.dart';
import '../lib/core/notifications/notification_preferences.dart';
import '../lib/core/notifications/notification_preferences_repository.dart';
import '../lib/features/notifications/repository/notification_history_repository.dart';

void main() {
  setUpAll(() async {
    await initEmulator();
  });

  test('preferences default, save and reload', () async {
    final uid = await EmulatorAuth.signInOrCreate('notif1@test.com', 'pass1234');
    final repo = FirestoreNotificationPreferencesRepository();
    final initial = await repo.load(uid);
    expect(initial, isNotNull);

    const prefs = NotificationPreferences(
      announcements: false,
      flightUpdates: true,
      requestUpdates: false,
    );
    await repo.save(uid, prefs);

    final reloaded = await repo.load(uid);
    expect(reloaded.announcements, isFalse);
    expect(reloaded.flightUpdates, isTrue);
    expect(reloaded.requestUpdates, isFalse);
  });

  test('preferences are per-user', () async {
    final uid1 = await EmulatorAuth.signInOrCreate('notif2a@test.com', 'pass1234');
    final uid2 = await EmulatorAuth.signInOrCreate('notif2b@test.com', 'pass1234');
    final repo = FirestoreNotificationPreferencesRepository();
    await repo.save(uid1, const NotificationPreferences(announcements: false));

    // uid2 should still see defaults, not uid1's value.
    final uid2Prefs = await repo.load(uid2);
    expect(uid2Prefs.announcements, isTrue);

    expect(uid1, isNot(uid2));
  });

  test('notification history returns a list', () async {
    final uid = await EmulatorAuth.signInOrCreate('notif3@test.com', 'pass1234');
    final repo = FirestoreNotificationHistoryRepository();
    final entries = await repo.recent(limit: 10);
    // History may be empty; the call must succeed without throwing.
    expect(entries, isA<List>());
    expect(uid, isNotNull);
  });
}