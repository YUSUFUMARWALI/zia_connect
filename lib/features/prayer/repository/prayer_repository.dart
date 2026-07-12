import '../models/prayer_model.dart';

class PrayerRepository {
  Future<List<PrayerModel>> getPrayerTimes() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      PrayerModel(
        id: '1',
        name: 'Fajr',
        time: '5:05 AM',
      ),
      PrayerModel(
        id: '2',
        name: 'Dhuhr',
        time: '12:35 PM',
      ),
      PrayerModel(
        id: '3',
        name: 'Asr',
        time: '3:55 PM',
      ),
      PrayerModel(
        id: '4',
        name: 'Maghrib',
        time: '6:52 PM',
      ),
      PrayerModel(
        id: '5',
        name: 'Isha',
        time: '8:10 PM',
      ),
    ];
  }
}