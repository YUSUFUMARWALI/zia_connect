import '../models/lost_found_model.dart';
import '../repository/lost_found_repository.dart';

class LostFoundService {
  final LostFoundRepository _repository =
      LostFoundRepository();

  Future<List<LostFoundModel>> loadItems() async {
    return _repository.getItems();
  }
}