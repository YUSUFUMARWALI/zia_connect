import '../models/booking_model.dart';
import '../repository/booking_repository.dart';

/// Passenger request history.
class BookingService {
  BookingService({BookingRepository? repository})
    : _repository = repository ?? FirestoreBookingRepository();

  final BookingRepository _repository;

  Future<List<PassengerRequestModel>> loadRequests(
    String uid, {
    int limit = 50,
  }) {
    return _repository.getRequests(uid, limit: limit);
  }

  List<PassengerRequestModel> filter(
    List<PassengerRequestModel> requests,
    PassengerRequestType? type,
  ) {
    if (type == null) return requests;
    return requests.where((request) => request.type == type).toList();
  }
}
