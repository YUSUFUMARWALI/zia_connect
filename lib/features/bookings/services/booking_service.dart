import '../models/booking_model.dart';
import '../repository/booking_repository.dart';

class BookingService {
  final BookingRepository _repository = BookingRepository();

  Future<List<BookingModel>> loadBookings() async {
    return _repository.getBookings();
  }
}
