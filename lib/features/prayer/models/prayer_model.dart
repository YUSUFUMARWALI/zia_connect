import '../../../core/localization/app_localizations.dart';

/// Standard prayer-time calculation methods.
///
/// Each method uses published sunrise/sunset angles. The calculation runs on
/// the device, so no times are invented or downloaded.
enum PrayerMethod {
  mwl(fajrAngle: 18, ishaAngle: 17),
  isna(fajrAngle: 15, ishaAngle: 15),
  egyptian(fajrAngle: 19.5, ishaAngle: 17.5),
  karachi(fajrAngle: 18, ishaAngle: 18),
  ummAlQura(fajrAngle: 18.5, ishaAngle: 0, ishaMinutes: 90);

  const PrayerMethod({
    required this.fajrAngle,
    required this.ishaAngle,
    this.ishaMinutes,
  });

  final double fajrAngle;
  final double ishaAngle;

  /// When set, Isha is a fixed number of minutes after Maghrib.
  final int? ishaMinutes;

  static PrayerMethod fromValue(String? value) {
    return PrayerMethod.values.firstWhere(
      (method) => method.name == value,
      orElse: () => PrayerMethod.mwl,
    );
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      PrayerMethod.mwl => l10n.methodMwl,
      PrayerMethod.isna => l10n.methodIsna,
      PrayerMethod.egyptian => l10n.methodEgyptian,
      PrayerMethod.karachi => l10n.methodKarachi,
      PrayerMethod.ummAlQura => l10n.methodUmmAlQura,
    };
  }
}

/// The five daily prayers.
enum PrayerName {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha;

  String label(AppLocalizations l10n) {
    return switch (this) {
      PrayerName.fajr => l10n.fajr,
      PrayerName.dhuhr => l10n.dhuhr,
      PrayerName.asr => l10n.asr,
      PrayerName.maghrib => l10n.maghrib,
      PrayerName.isha => l10n.isha,
    };
  }
}

class PrayerTime {
  const PrayerTime(this.name, this.time);

  final PrayerName name;
  final DateTime time;
}

/// Calculated prayer times for one day and one location.
class PrayerTimes {
  const PrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  List<PrayerTime> get entries => [
    PrayerTime(PrayerName.fajr, fajr),
    PrayerTime(PrayerName.dhuhr, dhuhr),
    PrayerTime(PrayerName.asr, asr),
    PrayerTime(PrayerName.maghrib, maghrib),
    PrayerTime(PrayerName.isha, isha),
  ];

  /// The prayer that is currently due, or null before Fajr.
  PrayerTime? current(DateTime now) {
    PrayerTime? current;
    for (final entry in entries) {
      if (!entry.time.isAfter(now)) current = entry;
    }
    return current;
  }

  /// The next prayer today, or null when all five have passed.
  PrayerTime? nextToday(DateTime now) {
    for (final entry in entries) {
      if (entry.time.isAfter(now)) return entry;
    }
    return null;
  }
}
