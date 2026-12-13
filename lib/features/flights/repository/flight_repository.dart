import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/flight_model.dart';

/// Reads flight records. Writes are staff-only and happen in Part 2.
abstract class FlightRepository {
  Future<List<FlightModel>> getFlights({
    required FlightDirection direction,
  });
}

class FirestoreFlightRepository implements FlightRepository {
  FirestoreFlightRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<FlightModel>> getFlights({
    required FlightDirection direction,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.flights)
          .where('direction', isEqualTo: direction.name)
          .limit(100)
          .get();

      final flights = snapshot.docs
          .map((doc) => FlightModel.fromMap(doc.id, doc.data()))
          .where((flight) => flight.flightNumber.isNotEmpty)
          .toList();

      // Sorting on the client avoids a composite index on staff data.
      flights.sort(
        (a, b) => a.scheduledTime.compareTo(b.scheduledTime),
      );

      return flights;
    } catch (error) {
      throw mapError(error);
    }
  }
}
