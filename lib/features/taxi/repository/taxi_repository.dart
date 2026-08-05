import '../models/taxi_model.dart';

class TaxiRepository {
  Future<List<TaxiModel>> getAvailableTaxis() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      TaxiModel(
        id: 'TX001',
        driverName: 'Muhammad Bello',
        vehicleNumber: 'ZMF-102-AA',
        vehicleType: 'Toyota Corolla',
        phoneNumber: '+2348012345678',
        rating: 4.8,
        available: true,
        farePerKm: 250,
      ),
      TaxiModel(
        id: 'TX002',
        driverName: 'Ibrahim Musa',
        vehicleNumber: 'ABJ-215-KD',
        vehicleType: 'Honda Accord',
        phoneNumber: '+2348098765432',
        rating: 4.6,
        available: true,
        farePerKm: 280,
      ),
      TaxiModel(
        id: 'TX003',
        driverName: 'Aisha Sani',
        vehicleNumber: 'KAN-887-LA',
        vehicleType: 'Hyundai Elantra',
        phoneNumber: '+2348076543210',
        rating: 4.9,
        available: true,
        farePerKm: 270,
      ),
    ];
  }
}
