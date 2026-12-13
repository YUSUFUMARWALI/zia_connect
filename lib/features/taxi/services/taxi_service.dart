import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/taxi_model.dart';
import '../repository/taxi_repository.dart';

/// Ground transport providers and passenger requests.
class TransportService {
  TransportService({TransportRepository? repository, FirebaseFirestore? firestore})
    : _repository = repository ?? FirestoreTransportRepository(),
      _firestore = firestore ?? FirebaseFirestore.instance;

  final TransportRepository _repository;
  final FirebaseFirestore _firestore;

  Future<List<TransportProviderModel>> loadProviders() {
    return _repository.getProviders();
  }

  List<TransportProviderModel> filter(
    List<TransportProviderModel> providers,
    String query,
  ) {
    final search = query.trim().toLowerCase();
    if (search.isEmpty) return providers;

    return providers.where((provider) {
      return provider.name.toLowerCase().contains(search) ||
          provider.vehicleCategory.toLowerCase().contains(search) ||
          (provider.serviceArea ?? '').toLowerCase().contains(search);
    }).toList();
  }

  /// Writes the request before the app shows any confirmation.
  Future<String> submitRequest({
    required String uid,
    required TransportProviderModel? provider,
    required String pickup,
    required String destination,
    required int passengers,
    required String contactName,
    required String contactPhone,
    DateTime? pickupTime,
    String notes = '',
  }) async {
    try {
      final reference = _firestore
          .collection(FirebaseCollections.transportRequests)
          .doc();
      final code = 'TRP-${reference.id.substring(0, 6).toUpperCase()}';

      await reference.set({
        'ownerUid': uid,
        'reference': code,
        'status': 'submitted',
        'providerId': provider?.id,
        'providerName': provider?.name,
        'pickup': pickup.trim(),
        'destination': destination.trim(),
        'passengers': passengers,
        'pickupTime': pickupTime == null
            ? null
            : Timestamp.fromDate(pickupTime),
        'contactName': contactName.trim(),
        'contactPhone': contactPhone.trim(),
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
