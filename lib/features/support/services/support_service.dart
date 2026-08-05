import '../models/support_model.dart';
import '../repository/support_repository.dart';

class SupportService {
  final SupportRepository _repository = SupportRepository();

  Future<List<SupportModel>> loadSupportOptions() async {
    return _repository.getSupportOptions();
  }
}
