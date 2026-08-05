import '../models/hotel_model.dart';
import '../repository/hotel_repository.dart';

class HotelService {
  final HotelRepository _repository = HotelRepository();

  Future<List<HotelModel>> loadHotels() async {
    return await _repository.getHotels();
  }

  Future<List<HotelModel>> searchHotels(String query) async {
    final hotels = await _repository.getHotels();

    if (query.trim().isEmpty) {
      return hotels;
    }

    final search = query.toLowerCase();

    return hotels.where((hotel) {
      return hotel.name.toLowerCase().contains(search) ||
          hotel.location.toLowerCase().contains(search);
    }).toList();
  }
}
