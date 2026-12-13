import '../models/airport_guide_model.dart';
import '../repository/airport_guide_repository.dart';

/// Airport guide queries and filtering.
class AirportGuideService {
  AirportGuideService({AirportGuideRepository? repository})
    : _repository = repository ?? FirestoreAirportGuideRepository();

  final AirportGuideRepository _repository;

  Future<List<AirportGuideModel>> loadItems() => _repository.getItems();

  List<AirportGuideModel> filter(
    List<AirportGuideModel> items, {
    String query = '',
    GuideCategory? category,
  }) {
    final search = query.trim().toLowerCase();

    return items.where((item) {
      if (category != null && item.category != category) return false;
      if (search.isEmpty) return true;
      return item.title.toLowerCase().contains(search) ||
          item.description.toLowerCase().contains(search) ||
          (item.location ?? '').toLowerCase().contains(search);
    }).toList();
  }
}
