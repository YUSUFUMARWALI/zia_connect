import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/taxi_model.dart';

/// Reads verified ground transport providers. Staff publish them in Part 2.
abstract class TransportRepository {
  Future<List<TransportProviderModel>> getProviders();
}

class FirestoreTransportRepository implements TransportRepository {
  FirestoreTransportRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<TransportProviderModel>> getProviders() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.transportProviders)
          .where('verified', isEqualTo: true)
          .limit(50)
          .get();

      final providers = snapshot.docs
          .map(
            (doc) => TransportProviderModel.fromMap(doc.id, doc.data()),
          )
          .where((provider) => provider.name.isNotEmpty)
          .toList();

      providers.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      return providers;
    } catch (error) {
      throw mapError(error);
    }
  }
}
