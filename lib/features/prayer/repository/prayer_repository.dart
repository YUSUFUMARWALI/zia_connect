import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/prayer_model.dart';

/// Reads the calculation method that airport staff publish.
///
/// When the document is missing the app uses the Muslim World League method
/// and says that the time is calculated, not announced.
abstract class PrayerRepository {
  Future<PrayerMethod?> loadDefaultMethod();
}

class FirestorePrayerRepository implements PrayerRepository {
  FirestorePrayerRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<PrayerMethod?> loadDefaultMethod() async {
    try {
      final doc = await _firestore.doc(FirebaseCollections.prayerConfig).get();
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      final method = data['method'] as String?;
      if (method == null) return null;
      return PrayerMethod.fromValue(method);
    } catch (error) {
      throw mapError(error);
    }
  }
}
