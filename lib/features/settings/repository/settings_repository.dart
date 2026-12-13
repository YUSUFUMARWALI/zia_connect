import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/settings_model.dart';

/// Reads and writes the preferences of one signed-in passenger.
abstract class SettingsRepository {
  Future<SettingsModel?> load(String uid);

  Future<void> save(String uid, SettingsModel settings);
}

class FirestoreSettingsRepository implements SettingsRepository {
  FirestoreSettingsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<SettingsModel?> load(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(uid)
          .get();
      if (!doc.exists) return null;
      return SettingsModel.fromMap(doc.data());
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> save(String uid, SettingsModel settings) async {
    try {
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(uid)
          .set(settings.toMap(), SetOptions(merge: true));
    } catch (error) {
      throw mapError(error);
    }
  }
}
