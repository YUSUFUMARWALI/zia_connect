import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../models/prayer_model.dart';
import '../repository/prayer_repository.dart';
import 'prayer_calculator.dart';

/// Prayer times for the airport location.
class PrayerService {
  PrayerService({
    PrayerRepository? repository,
    PrayerCalculator calculator = const PrayerCalculator(),
  }) : _repository = repository ?? FirestorePrayerRepository(),
       _calculator = calculator;

  final PrayerRepository _repository;
  final PrayerCalculator _calculator;

  /// Defaults to the Muslim World League method when nothing is published.
  Future<PrayerMethod> loadDefaultMethod() async {
    try {
      return await _repository.loadDefaultMethod() ?? PrayerMethod.mwl;
    } on AppException {
      return PrayerMethod.mwl;
    }
  }

  PrayerTimes timesFor({
    required DateTime date,
    required PrayerMethod method,
    double latitude = AppStrings.airportLatitude,
    double longitude = AppStrings.airportLongitude,
  }) {
    return _calculator.calculate(
      date: date,
      latitude: latitude,
      longitude: longitude,
      method: method,
    );
  }

  double get qiblahBearing => PrayerCalculator.qiblahBearing(
    latitude: AppStrings.airportLatitude,
    longitude: AppStrings.airportLongitude,
  );
}
