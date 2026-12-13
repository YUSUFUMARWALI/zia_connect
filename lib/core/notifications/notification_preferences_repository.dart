import 'package:cloud_firestore/cloud_firestore.dart';

import '../errors/app_exception.dart';
import '../firebase/firebase_collections.dart';
import 'notification_preferences.dart';

/// Storage for the passenger's notification choices.
///
/// The document sits under the passenger's own user document, so the rules
/// allow only the owner to read or change it.
abstract class NotificationPreferencesRepository {
  Future<NotificationPreferences> load(String uid);

  Future<void> save(String uid, NotificationPreferences preferences);
}

class FirestoreNotificationPreferencesRepository
    implements NotificationPreferencesRepository {
  FirestoreNotificationPreferencesRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .collection(FirebaseCollections.notificationPreferences)
        .doc('prefs');
  }

  @override
  Future<NotificationPreferences> load(String uid) async {
    try {
      final snapshot = await _doc(uid).get();
      if (!snapshot.exists) return const NotificationPreferences();
      return NotificationPreferences.fromMap(snapshot.data());
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> save(String uid, NotificationPreferences preferences) async {
    try {
      await _doc(uid).set({
        ...preferences.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      throw mapError(error);
    }
  }
}
