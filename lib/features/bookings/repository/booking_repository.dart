import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../../../core/utils/formatters.dart';
import '../../lost_found/models/lost_found_model.dart';
import '../models/booking_model.dart';

/// Reads only the requests that belong to one passenger.
abstract class BookingRepository {
  Future<List<PassengerRequestModel>> getRequests(String uid, {int limit = 50});
}

class FirestoreBookingRepository implements BookingRepository {
  FirestoreBookingRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<PassengerRequestModel>> getRequests(
    String uid, {
    int limit = 50,
  }) async {
    try {
      final results = await Future.wait([
        _firestore
            .collection(FirebaseCollections.accommodationRequests)
            .where('ownerUid', isEqualTo: uid)
            .limit(limit)
            .get(),
        _firestore
            .collection(FirebaseCollections.transportRequests)
            .where('ownerUid', isEqualTo: uid)
            .limit(limit)
            .get(),
        _firestore
            .collection(FirebaseCollections.lostFoundReports)
            .where('ownerUid', isEqualTo: uid)
            .limit(limit)
            .get(),
      ]);

      final requests = <PassengerRequestModel>[
        for (final doc in results[0].docs) _accommodation(doc),
        for (final doc in results[1].docs) _transport(doc),
        for (final doc in results[2].docs) _lostFound(doc),
      ];

      requests.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

      return requests;
    } catch (error) {
      throw mapError(error);
    }
  }

  PassengerRequestModel _accommodation(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data();
    final checkIn = PassengerRequestModel.toDate(map['checkIn']);
    final checkOut = PassengerRequestModel.toDate(map['checkOut']);

    return PassengerRequestModel.fromMap(
      id: doc.id,
      type: PassengerRequestType.accommodation,
      map: map,
      title: (map['hotelName'] as String?) ?? '',
      details: {
        'hotelName': (map['hotelName'] as String?) ?? '',
        if (checkIn != null) 'checkIn': AppFormatters.date(checkIn),
        if (checkOut != null) 'checkOut': AppFormatters.date(checkOut),
        'rooms': '${map['rooms'] ?? ''}',
        'guests': '${map['guests'] ?? ''}',
        'contactName': (map['contactName'] as String?) ?? '',
        'contactPhone': (map['contactPhone'] as String?) ?? '',
        if (((map['notes'] as String?) ?? '').isNotEmpty)
          'notes': map['notes'] as String,
      },
    );
  }

  PassengerRequestModel _transport(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data();
    final pickupTime = PassengerRequestModel.toDate(map['pickupTime']);

    return PassengerRequestModel.fromMap(
      id: doc.id,
      type: PassengerRequestType.transport,
      map: map,
      title: (map['providerName'] as String?) ?? '',
      details: {
        'pickup': (map['pickup'] as String?) ?? '',
        'destination': (map['destination'] as String?) ?? '',
        'passengers': '${map['passengers'] ?? ''}',
        if (pickupTime != null) 'pickupTime': AppFormatters.time(pickupTime),
        'contactName': (map['contactName'] as String?) ?? '',
        'contactPhone': (map['contactPhone'] as String?) ?? '',
        if (((map['notes'] as String?) ?? '').isNotEmpty)
          'notes': map['notes'] as String,
      },
    );
  }

  PassengerRequestModel _lostFound(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data();
    final report = LostFoundModel.fromMap(doc.id, map);

    return PassengerRequestModel.fromMap(
      id: doc.id,
      type: PassengerRequestType.lostFound,
      map: map,
      title: report.description,
      details: {
        'description': report.description,
        'itemCategory': report.category.name,
        if (report.incidentDate != null)
          'incidentDate': AppFormatters.date(report.incidentDate!),
        'location': report.location,
        'contactPhone': report.contactPhone,
      },
    );
  }
}
