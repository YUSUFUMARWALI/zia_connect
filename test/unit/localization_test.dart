import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';

void main() {
  group('AppLocalizations', () {
    test('English and Hausa define the same keys', () {
      const english = AppLocalizations(AppLanguage.english);
      const hausa = AppLocalizations(AppLanguage.hausa);

      final englishKeys = english.table.keys.toSet();
      final hausaKeys = hausa.table.keys.toSet();

      expect(hausaKeys.difference(englishKeys), isEmpty);
      expect(englishKeys.difference(hausaKeys), isEmpty);
      expect(englishKeys.length, greaterThan(150));
    });

    test('no translation is empty or left as the raw key', () {
      for (final language in AppLanguage.values) {
        final table = AppLocalizations(language).table;
        for (final entry in table.entries) {
          expect(entry.value.trim(), isNotEmpty, reason: entry.key);
          expect(entry.value, isNot(entry.key), reason: entry.key);
        }
      }
    });

    test('brand names stay unchanged in both languages', () {
      expect(
        const AppLocalizations(AppLanguage.english).appName,
        'ZIA Connect',
      );
      expect(
        const AppLocalizations(AppLanguage.hausa).appName,
        'ZIA Connect',
      );
    });

    test('unknown language codes fall back to English', () {
      expect(AppLanguage.fromCode('fr'), AppLanguage.english);
      expect(AppLanguage.fromCode(null), AppLanguage.english);
      expect(AppLanguage.fromCode('ha'), AppLanguage.hausa);
    });
  });
}
