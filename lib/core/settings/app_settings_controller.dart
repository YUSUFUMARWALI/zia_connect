import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';

/// Holds the language and theme choice for the whole app.
///
/// The app root listens to this controller, so a change rebuilds every screen
/// immediately. Saving the choice to the passenger account is done by the
/// settings screen, which owns the Firestore service.
class AppSettingsController extends ChangeNotifier {
  AppSettingsController({
    AppLanguage language = AppLanguage.english,
    ThemeMode themeMode = ThemeMode.system,
  }) : _language = language,
       _themeMode = themeMode;

  AppLanguage _language;
  ThemeMode _themeMode;

  AppLanguage get language => _language;
  ThemeMode get themeMode => _themeMode;

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  /// Applies preferences stored for a returning passenger.
  void applyStored({String? languageCode, String? themeMode}) {
    _language = AppLanguage.fromCode(languageCode);
    _themeMode = switch (themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  String get themeModeName => _themeMode.name;
}
