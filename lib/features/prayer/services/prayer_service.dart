import '../models/prayer_model.dart';
import '../repository/prayer_repository.dart';

class PrayerService {
  final PrayerRepository _repository = PrayerRepository();

  Future<List<PrayerModel>> loadPrayerTimes() async {
    return _repository.getPrayerTimes();
  }
}
