/// User interface preferences for one account.
///
/// Stored in `users/{uid}` so they follow the passenger to another device.
class SettingsModel {
  const SettingsModel({
    this.languageCode = 'en',
    this.themeMode = 'system',
  });

  final String languageCode;
  final String themeMode;

  factory SettingsModel.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SettingsModel();
    final prefs = map['preferences'];
    if (prefs is! Map) return const SettingsModel();
    return SettingsModel(
      languageCode: (prefs['languageCode'] as String?) ?? 'en',
      themeMode: (prefs['themeMode'] as String?) ?? 'system',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'preferences': {
        'languageCode': languageCode,
        'themeMode': themeMode,
      },
    };
  }

  SettingsModel copyWith({String? languageCode, String? themeMode}) {
    return SettingsModel(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
