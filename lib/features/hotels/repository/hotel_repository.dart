import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/hotel_model.dart';

/// Reads verified hotels. Staff publish them in Part 2.
abstract class HotelRepository {
  Future<List<HotelModel>> getHotels();
}

class FirestoreHotelRepository implements HotelRepository {
  FirestoreHotelRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<HotelModel>> getHotels() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.hotels)
          .where('verified', isEqualTo: true)
          .limit(50)
          .get();

      final hotels = snapshot.docs
          .map((doc) => HotelModel.fromMap(doc.id, doc.data()))
          .where((hotel) => hotel.name.isNotEmpty)
          .toList();

      hotels.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      return hotels;
    } catch (error) {
      throw mapError(error);
    }
  }
}
