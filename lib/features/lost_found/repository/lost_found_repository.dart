import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/lost_found_model.dart';

/// Private lost-and-found reports for one passenger.
abstract class LostFoundRepository {
  Stream<List<LostFoundModel>> watchOwnReports(String uid);

  Future<String> submitReport({
    required String uid,
    required LostFoundType type,
    required LostFoundCategory category,
    required String description,
    required String location,
    required DateTime incidentDate,
    required String contactName,
    required String contactPhone,
    String contactEmail = '',
  });
}

class FirestoreLostFoundRepository implements LostFoundRepository {
  FirestoreLostFoundRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection(FirebaseCollections.lostFoundReports);

  @override
  Stream<List<LostFoundModel>> watchOwnReports(String uid) {
    return _reports
        .where('ownerUid', isEqualTo: uid)
        .limit(100)
        .snapshots()
        .map((
      snapshot,
    ) {
      final reports = snapshot.docs
          .map((doc) => LostFoundModel.fromMap(doc.id, doc.data()))
          .toList();

      // Client-side sort keeps staff data free of extra index requirements.
      reports.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

      return reports;
    }).handleError((Object error) {
      throw mapError(error);
    });
  }

  @override
  Future<String> submitReport({
    required String uid,
    required LostFoundType type,
    required LostFoundCategory category,
    required String description,
    required String location,
    required DateTime incidentDate,
    required String contactName,
    required String contactPhone,
    String contactEmail = '',
  }) async {
    try {
      final reference = _reports.doc();
      final code = 'LF-${reference.id.substring(0, 6).toUpperCase()}';

      await reference.set({
        'ownerUid': uid,
        'reference': code,
        'type': type.name,
        'category': category.name,
        'description': description.trim(),
        'location': location.trim(),
        'incidentDate': Timestamp.fromDate(incidentDate),
        'contactName': contactName.trim(),
        'contactPhone': contactPhone.trim(),
        'contactEmail': contactEmail.trim(),
        'status': 'submitted',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return code;
    } catch (error) {
      throw mapError(error);
    }
  }
}
