import '../models/settings_model.dart';

class SettingsRepository {
  Future<List<SettingsModel>> getSettings() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      SettingsModel(
        id: 'notifications',
        title: 'Notifications',
        subtitle: 'Flight and airport alerts',
        enabled: true,
      ),
      SettingsModel(
        id: 'dark_mode',
        title: 'Dark Mode',
        subtitle: 'Coming soon',
        enabled: false,
      ),
    ];
  }
}
