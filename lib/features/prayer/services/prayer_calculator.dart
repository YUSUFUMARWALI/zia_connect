import 'dart:math' as math;

import '../models/prayer_model.dart';

/// Solar prayer-time calculation.
///
/// The maths follows the standard PrayTimes approach used by many prayer
/// applications: solar declination and the equation of time give the true noon
/// for the day, and published angles give Fajr, Asr, Maghrib and Isha.
///
/// The result is a calculation, not an airport announcement. The screen says so.
class PrayerCalculator {
  const PrayerCalculator();

  /// Kaaba position, used for the Qiblah bearing.
  static const double kaabaLatitude = 21.4225;
  static const double kaabaLongitude = 39.8262;

  /// Bearing to the Kaaba, in degrees clockwise from true north.
  static double qiblahBearing({
    required double latitude,
    required double longitude,
  }) {
    final latitudeRad = _rad(latitude);
    final kaabaLatRad = _rad(kaabaLatitude);
    final deltaLongitude = _rad(kaabaLongitude - longitude);

    final y = math.sin(deltaLongitude);
    final x =
        math.cos(latitudeRad) * math.tan(kaabaLatRad) -
        math.sin(latitudeRad) * math.cos(deltaLongitude);

    var bearing = _deg(math.atan2(y, x));
    if (bearing < 0) bearing += 360;
    return bearing;
  }

  /// [utcOffsetHours] is the airport time zone, not the device time zone.
  /// Zamfara International Airport uses West Africa Time (UTC+1), so a
  /// passenger travelling abroad still sees the airport schedule.
  PrayerTimes calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required PrayerMethod method,
    double utcOffsetHours = 1,
  }) {
    final julian =
        _julianDate(date.year, date.month, date.day) -
        longitude / (15 * 24);

    final sun = _sunPosition(julian);

    final dhuhr = _fixHour(
      12 + utcOffsetHours - longitude / 15 - sun.eqt,
    );
    final sunrise = dhuhr - _hourAngle(0.833, sun.declination, latitude);
    final sunset = dhuhr + _hourAngle(0.833, sun.declination, latitude);
    final fajr = dhuhr - _hourAngle(method.fajrAngle, sun.declination, latitude);
    final asr = dhuhr + _asrHourAngle(sun.declination, latitude);

    final ishaMinutes = method.ishaMinutes;
    final isha = ishaMinutes != null
        ? sunset + ishaMinutes / 60.0
        : dhuhr + _hourAngle(method.ishaAngle, sun.declination, latitude);

    final values = [fajr, sunrise, dhuhr, asr, sunset, isha];
    if (values.any((value) => value.isNaN || value.isInfinite)) {
      throw StateError('Prayer times are not defined for this location.');
    }

    return PrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      fajr: _toDateTime(date, fajr),
      sunrise: _toDateTime(date, sunrise),
      dhuhr: _toDateTime(date, dhuhr),
      asr: _toDateTime(date, asr),
      maghrib: _toDateTime(date, sunset),
      isha: _toDateTime(date, isha),
    );
  }

  // ---------------------------------------------------------------- helpers

  static double _rad(double degrees) => degrees * math.pi / 180;

  static double _deg(double radians) => radians * 180 / math.pi;

  static double _sin(double degrees) => math.sin(_rad(degrees));

  static double _cos(double degrees) => math.cos(_rad(degrees));

  static double _tan(double degrees) => math.tan(_rad(degrees));

  static double _asin(double value) => _deg(math.asin(value.clamp(-1, 1)));

  static double _acos(double value) => _deg(math.acos(value.clamp(-1, 1)));

  static double _fixAngle(double angle) {
    return angle - 360 * (angle / 360).floorToDouble();
  }

  static double _fixHour(double hour) {
    return hour - 24 * (hour / 24).floorToDouble();
  }

  static double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  /// Solar declination (degrees) and equation of time (hours).
  ({double declination, double eqt}) _sunPosition(double julian) {
    final days = julian - 2451545.0;
    final meanAnomaly = _fixAngle(357.529 + 0.98560028 * days);
    final meanLongitude = _fixAngle(280.459 + 0.98564736 * days);
    final eclipticLongitude = _fixAngle(
      meanLongitude +
          1.915 * _sin(meanAnomaly) +
          0.020 * _sin(2 * meanAnomaly),
    );
    final obliquity = 23.439 - 0.00000036 * days;

    final declination = _asin(_sin(eclipticLongitude) * _sin(obliquity));

    final rightAscension = _fixHour(
      _deg(
            math.atan2(
              _cos(obliquity) * _sin(eclipticLongitude),
              _cos(eclipticLongitude),
            ),
          ) /
          15,
    );

    var eqt = meanLongitude / 15 - rightAscension;
    if (eqt > 12) eqt -= 24;
    if (eqt < -12) eqt += 24;

    return (declination: declination, eqt: eqt);
  }

  /// Hour angle, in hours, for a sun depression angle.
  double _hourAngle(double angle, double declination, double latitude) {
    final numerator = -_sin(angle) - _sin(declination) * _sin(latitude);
    final denominator = _cos(declination) * _cos(latitude);
    final ratio = numerator / denominator;
    if (ratio > 1 || ratio < -1) return double.nan;
    return _acos(ratio) / 15;
  }

  /// Hour angle for Asr when the shadow equals the object plus its own length.
  ///
  /// The angle is negative because the sun is above the horizon at Asr.
  double _asrHourAngle(double declination, double latitude) {
    final shadowFactor = 1 + _tan((latitude - declination).abs());
    final angle = -_deg(math.atan(1 / shadowFactor));
    return _hourAngle(angle, declination, latitude);
  }

  static DateTime _toDateTime(DateTime date, double hours) {
    if (hours.isNaN || hours.isInfinite) {
      throw StateError('Prayer time is not defined.');
    }
    final totalMinutes = (hours * 60).round();
    return DateTime(date.year, date.month, date.day).add(
      Duration(minutes: totalMinutes),
    );
  }
}
