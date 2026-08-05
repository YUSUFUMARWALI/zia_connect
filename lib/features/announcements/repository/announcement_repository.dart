import '../models/announcement_model.dart';

class AnnouncementRepository {
  Future<List<AnnouncementModel>> getAnnouncements() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      AnnouncementModel(
        id: '1',
        title: 'Airport Opens Early',
        message:
            'Passengers are advised to arrive at least 2 hours before departure.',
        date: 'Today',
      ),
      AnnouncementModel(
        id: '2',
        title: 'Security Screening Notice',
        message:
            'Please keep valid ID cards and travel documents ready for inspection.',
        date: 'Today',
      ),
      AnnouncementModel(
        id: '3',
        title: 'Taxi Pickup Area',
        message:
            'Verified airport taxis are available at the main arrival gate.',
        date: 'Yesterday',
      ),
    ];
  }
}
