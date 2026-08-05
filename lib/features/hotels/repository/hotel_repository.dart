import '../models/hotel_model.dart';

class HotelRepository {
  Future<List<HotelModel>> getHotels() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      HotelModel(
        id: '1',
        name: 'Grand Zamfara Hotel',
        location: 'Airport Road, Gusau',
        phoneNumber: '+2348011111111',
        rating: 4.6,
        pricePerNight: 35000,
        available: true,
        imageUrl: '',
      ),
      HotelModel(
        id: '2',
        name: 'Royal Suites',
        location: 'GRA, Gusau',
        phoneNumber: '+2348022222222',
        rating: 4.3,
        pricePerNight: 28000,
        available: true,
        imageUrl: '',
      ),
      HotelModel(
        id: '3',
        name: 'Northern Comfort Inn',
        location: 'Central Gusau',
        phoneNumber: '+2348033333333',
        rating: 4.0,
        pricePerNight: 22000,
        available: false,
        imageUrl: '',
      ),
    ];
  }
}
