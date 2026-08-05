import '../models/lost_found_model.dart';

class LostFoundRepository {
  Future<List<LostFoundModel>> getItems() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      LostFoundModel(
        id: '1',
        item: 'Black Travel Bag',
        location: 'Arrival Hall',
        status: 'Found',
      ),
      LostFoundModel(
        id: '2',
        item: 'Nigerian Passport',
        location: 'Security Screening Area',
        status: 'Reported',
      ),
      LostFoundModel(
        id: '3',
        item: 'Phone Charger',
        location: 'Waiting Lounge',
        status: 'Found',
      ),
    ];
  }
}
