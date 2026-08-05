import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> collection(String collectionName) {
    return firestore.collection(collectionName);
  }

  Future<List<Map<String, dynamic>>> getDocuments(String collectionName) async {
    final snapshot = await collection(collectionName).get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<void> addDocument(
    String collectionName,
    Map<String, dynamic> data,
  ) async {
    await collection(collectionName).add(data);
  }

  Future<void> updateDocument(
    String collectionName,
    String documentId,
    Map<String, dynamic> data,
  ) async {
    await collection(collectionName).doc(documentId).update(data);
  }

  Future<void> deleteDocument(String collectionName, String documentId) async {
    await collection(collectionName).doc(documentId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamCollection(
    String collectionName,
  ) {
    return collection(collectionName).snapshots();
  }
}
