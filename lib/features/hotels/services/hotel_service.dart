import '../models/hotel_model.dart';
import '../repository/hotel_repository.dart';

/// Hotel list queries.
class HotelService {
  HotelService({HotelRepository? repository})
    : _repository = repository ?? FirestoreHotelRepository();

  final HotelRepository _repository;

  Future<List<HotelModel>> loadHotels() => _repository.getHotels();

  List<HotelModel> filter(List<HotelModel> hotels, String query) {
    final search = query.trim().toLowerCase();
    if (search.isEmpty) return hotels;

    return hotels.where((hotel) {
      return hotel.name.toLowerCase().contains(search) ||
          hotel.address.toLowerCase().contains(search) ||
          hotel.facilities.any(
            (facility) => facility.toLowerCase().contains(search),
          );
    }).toList();
  }
}
