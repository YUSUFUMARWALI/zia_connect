import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/support_model.dart';

/// Reads the airport support document.
abstract class SupportRepository {
  Future<SupportContact?> getContact();
}

class FirestoreSupportRepository implements SupportRepository {
  FirestoreSupportRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<SupportContact?> getContact() async {
    try {
      final doc = await _firestore.doc(FirebaseCollections.supportConfig).get();
      if (!doc.exists) return null;
      return SupportContact.fromMap(doc.data());
    } catch (error) {
      throw mapError(error);
    }
  }
}
