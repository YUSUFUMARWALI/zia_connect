import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/announcement_model.dart';

/// Announcements are written by staff only. The app reads them and stores a
/// private read mark per passenger.
abstract class AnnouncementRepository {
  Stream<List<AnnouncementModel>> watchAnnouncements({int limit = 50});

  Future<List<AnnouncementModel>> getAnnouncements({int limit = 5});

  Stream<Set<String>> watchReadIds(String uid);

  Future<void> markAsRead(String uid, String announcementId);

  Future<void> markAllAsRead(String uid, List<String> announcementIds);
}

class FirestoreAnnouncementRepository implements AnnouncementRepository {
  FirestoreAnnouncementRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _announcements =>
      _firestore.collection(FirebaseCollections.announcements);

  List<AnnouncementModel> _map(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map((doc) => AnnouncementModel.fromMap(doc.id, doc.data()))
        .where((item) => item.title.isNotEmpty)
        .toList();
  }

  @override
  Stream<List<AnnouncementModel>> watchAnnouncements({int limit = 50}) {
    return _announcements
        .orderBy('publishedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(_map)
        .handleError((Object error) {
          throw mapError(error);
        });
  }

  @override
  Future<List<AnnouncementModel>> getAnnouncements({int limit = 5}) async {
    try {
      final snapshot = await _announcements
          .orderBy('publishedAt', descending: true)
          .limit(limit)
          .get();
      return _map(snapshot);
    } catch (error) {
      throw mapError(error);
    }
  }

  CollectionReference<Map<String, dynamic>> _reads(String uid) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .collection(FirebaseCollections.announcementReads);
  }

  @override
  Stream<Set<String>> watchReadIds(String uid) {
    return _reads(uid).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.id).toSet(),
    ).handleError((Object error) {
      throw mapError(error);
    });
  }

  @override
  Future<void> markAsRead(String uid, String announcementId) async {
    try {
      await _reads(uid).doc(announcementId).set({
        'readAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> markAllAsRead(
    String uid,
    List<String> announcementIds,
  ) async {
    if (announcementIds.isEmpty) return;
    try {
      final batch = _firestore.batch();
      for (final id in announcementIds) {
        batch.set(_reads(uid).doc(id), {
          'readAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      await batch.commit();
    } catch (error) {
      throw mapError(error);
    }
  }
}
