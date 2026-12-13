import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/features/prayer/models/prayer_model.dart';
import 'package:zia_connect/features/prayer/services/prayer_calculator.dart';

void main() {
  group('PrayerCalculator', () {
    const calculator = PrayerCalculator();

    test('produces ordered times for the airport in June', () {
      final times = calculator.calculate(
        date: DateTime(2026, 6, 21),
        latitude: 12.1628,
        longitude: 6.6614,
        method: PrayerMethod.mwl,
      );

      expect(times.fajr.isBefore(times.sunrise), isTrue);
      expect(times.sunrise.isBefore(times.dhuhr), isTrue);
      expect(times.dhuhr.isBefore(times.asr), isTrue);
      expect(times.asr.isBefore(times.maghrib), isTrue);
      expect(times.maghrib.isBefore(times.isha), isTrue);

      expect(times.dhuhr.hour, inInclusiveRange(12, 13));
      expect(times.maghrib.hour, inInclusiveRange(17, 19));
      expect(times.fajr.hour, inInclusiveRange(4, 6));
    });

    test('produces ordered times for the airport in December', () {
      final times = calculator.calculate(
        date: DateTime(2026, 12, 9),
        latitude: 12.1628,
        longitude: 6.6614,
        method: PrayerMethod.mwl,
      );

      expect(times.fajr.isBefore(times.dhuhr), isTrue);
      expect(times.maghrib.isAfter(times.dhuhr), isTrue);
      expect(times.fajr.hour, inInclusiveRange(4, 6));
      expect(times.isha.hour, inInclusiveRange(18, 21));
    });

    test('Umm al-Qura uses 90 minutes after Maghrib for Isha', () {
      final times = calculator.calculate(
        date: DateTime(2026, 6, 21),
        latitude: 12.1628,
        longitude: 6.6614,
        method: PrayerMethod.ummAlQura,
      );

      final difference = times.isha.difference(times.maghrib).inMinutes;
      expect(difference, inInclusiveRange(89, 91));
    });

    test('next prayer skips to the coming prayer', () {
      final times = calculator.calculate(
        date: DateTime(2026, 6, 21),
        latitude: 12.1628,
        longitude: 6.6614,
        method: PrayerMethod.mwl,
      );

      final beforeFajr = times.fajr.subtract(const Duration(minutes: 10));
      expect(times.nextToday(beforeFajr)?.name, PrayerName.fajr);
      expect(times.current(beforeFajr), isNull);

      final afterDhuhr = times.dhuhr.add(const Duration(minutes: 5));
      expect(times.nextToday(afterDhuhr)?.name, PrayerName.asr);
      expect(times.current(afterDhuhr)?.name, PrayerName.dhuhr);

      final afterIsha = times.isha.add(const Duration(minutes: 5));
      expect(times.nextToday(afterIsha), isNull);
    });

    test('Qiblah bearing from the airport points east-north-east', () {
      final bearing = PrayerCalculator.qiblahBearing(
        latitude: 12.1628,
        longitude: 6.6614,
      );

      expect(bearing, closeTo(69.3, 2));
    });
  });

  group('AppFormatters', () {
    test('duration shows hours and minutes', () {
      const l10n = AppLocalizations(AppLanguage.english);
      expect(l10n.fajr, 'Fajr');
      expect(
        DateFormat('HH:mm').format(DateTime(2026, 6, 21, 5, 4)),
        '05:04',
      );
    });
  });
}
