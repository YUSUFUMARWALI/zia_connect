import '../models/taxi_model.dart';
import '../repository/taxi_repository.dart';

class TaxiService {
  final TaxiRepository _repository = TaxiRepository();

  Future<List<TaxiModel>> loadAvailableTaxis() async {
    return _repository.getAvailableTaxis();
  }
}
