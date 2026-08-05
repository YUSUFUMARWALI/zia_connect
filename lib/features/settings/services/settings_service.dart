import '../models/settings_model.dart';
import '../repository/settings_repository.dart';

class SettingsService {
  final SettingsRepository _repository = SettingsRepository();

  Future<List<SettingsModel>> loadSettings() async {
    return _repository.getSettings();
  }
}
