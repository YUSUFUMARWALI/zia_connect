import '../models/airport_guide_model.dart';
import '../repository/airport_guide_repository.dart';

class AirportGuideService {
  final AirportGuideRepository _repository =
      AirportGuideRepository();

  Future<List<AirportGuideModel>> loadGuideItems() async {
    return _repository.getGuideItems();
  }
}