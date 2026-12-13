import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/support_request_model.dart';

/// Storage for passenger support requests.
///
/// The document id is the request reference, so the security rules can refuse
/// a second request with a reference that already exists.
abstract class SupportRequestRepository {
  Future<void> submit({
    required String uid,
    required String reference,
    required SupportCategory category,
    required String subject,
    required String description,
    required String contactPhone,
  });

  /// Live list of the passenger's own requests, newest first.
  Stream<List<SupportRequest>> watchMine(String uid, {int limit = 50});
}

class FirestoreSupportRequestRepository implements SupportRequestRepository {
  FirestoreSupportRequestRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<void> submit({
    required String uid,
    required String reference,
    required SupportCategory category,
    required String subject,
    required String description,
    required String contactPhone,
  }) async {
    try {
      await _firestore
          .collection(FirebaseCollections.supportRequests)
          .doc(reference)
          .set({
            'ownerUid': uid,
            'reference': reference,
            'category': category.id,
            'subject': subject.trim(),
            'description': description.trim(),
            'contactPhone': contactPhone.trim(),
            'status': SupportRequestStatus.submitted.id,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Stream<List<SupportRequest>> watchMine(String uid, {int limit = 50}) {
    return _firestore
        .collection(FirebaseCollections.supportRequests)
        .where('ownerUid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SupportRequest.fromMap(doc.id, doc.data()))
              .toList(),
        )
        .handleError((Object error) => throw mapError(error));
  }
}
