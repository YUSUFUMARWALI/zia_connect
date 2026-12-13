import '../models/settings_model.dart';
import '../repository/settings_repository.dart';

/// Loads and stores the preferences of the signed-in passenger.
class SettingsService {
  SettingsService({SettingsRepository? repository})
    : _repository = repository ?? FirestoreSettingsRepository();

  final SettingsRepository _repository;

  Future<SettingsModel?> load(String uid) => _repository.load(uid);

  Future<void> save(String uid, SettingsModel settings) {
    return _repository.save(uid, settings);
  }
}
