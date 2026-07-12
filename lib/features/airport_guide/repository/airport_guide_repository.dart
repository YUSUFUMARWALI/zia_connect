import '../models/airport_guide_model.dart';

class AirportGuideRepository {
  Future<List<AirportGuideModel>> getGuideItems() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      AirportGuideModel(
        id: '1',
        title: 'Check-in Counters',
        description:
            'Visit your airline counter for baggage drop and boarding pass confirmation.',
        icon: 'check',
      ),
      AirportGuideModel(
        id: '2',
        title: 'Security Screening',
        description:
            'Keep your ID, ticket and luggage ready for inspection.',
        icon: 'security',
      ),
      AirportGuideModel(
        id: '3',
        title: 'Prayer Room',
        description:
            'A dedicated prayer area is available inside the terminal.',
        icon: 'mosque',
      ),
      AirportGuideModel(
        id: '4',
        title: 'Baggage Claim',
        description:
            'Collect your luggage at the baggage claim section after arrival.',
        icon: 'luggage',
      ),
      AirportGuideModel(
        id: '5',
        title: 'ATM & Payments',
        description:
            'ATM and payment support points are available near the main hall.',
        icon: 'atm',
      ),
      AirportGuideModel(
        id: '6',
        title: 'Food & Refreshments',
        description:
            'Restaurants and refreshment points are available throughout the airport.',
        icon: 'food',
      ),
    ];
  }
}