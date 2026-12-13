import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/airport_guide_model.dart';

/// Passengers read the guide. Staff publish it in Part 2.
abstract class AirportGuideRepository {
  Future<List<AirportGuideModel>> getItems();
}

class FirestoreAirportGuideRepository implements AirportGuideRepository {
  FirestoreAirportGuideRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<AirportGuideModel>> getItems() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.airportServices)
          .limit(200)
          .get();

      final items = snapshot.docs
          .map((doc) => AirportGuideModel.fromMap(doc.id, doc.data()))
          .where((item) => item.title.isNotEmpty)
          .toList();

      items.sort((a, b) {
        final byOrder = a.order.compareTo(b.order);
        if (byOrder != 0) return byOrder;
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });

      return items;
    } catch (error) {
      throw mapError(error);
    }
  }
}
