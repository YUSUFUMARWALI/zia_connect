import '../models/booking_model.dart';

class BookingRepository {
  Future<List<BookingModel>> getBookings() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      BookingModel(
        id: 'BK001',
        bookingType: 'Flight',
        title: 'Abuja → Gusau',
        reference: 'ZIA-2026001',
        bookingDate: DateTime.now(),
        status: 'Confirmed',
      ),
      BookingModel(
        id: 'BK002',
        bookingType: 'Hotel',
        title: 'Grand Zamfara Hotel',
        reference: 'HOT-2026002',
        bookingDate: DateTime.now(),
        status: 'Pending',
      ),
    ];
  }
}
