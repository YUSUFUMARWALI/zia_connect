import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/hotel_model.dart';

/// Writes accommodation requests for the signed-in passenger.
///
/// The request exists only after Firestore confirms the write. The reference is
/// derived from the new document id, so no fabricated confirmation is shown.
class AccommodationService {
  AccommodationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<String> submitRequest({
    required String uid,
    required HotelModel hotel,
    required DateTime checkIn,
    required DateTime checkOut,
    required int rooms,
    required int guests,
    required String contactName,
    required String contactPhone,
    String contactEmail = '',
    String notes = '',
  }) async {
    try {
      final reference = _firestore
          .collection(FirebaseCollections.accommodationRequests)
          .doc();

      final code = 'ACC-${reference.id.substring(0, 6).toUpperCase()}';

      await reference.set({
        'ownerUid': uid,
        'reference': code,
        'status': 'submitted',
        'hotelId': hotel.id,
        'hotelName': hotel.name,
        'checkIn': Timestamp.fromDate(checkIn),
        'checkOut': Timestamp.fromDate(checkOut),
        'rooms': rooms,
        'guests': guests,
        'contactName': contactName.trim(),
        'contactPhone': contactPhone.trim(),
        'contactEmail': contactEmail.trim(),
        'notes': notes.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return code;
    } catch (error) {
      throw mapError(error);
    }
  }
}
