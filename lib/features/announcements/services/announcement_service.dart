import '../models/announcement_model.dart';
import '../repository/announcement_repository.dart';

class AnnouncementService {
  final AnnouncementRepository _repository =
      AnnouncementRepository();

  Future<List<AnnouncementModel>> loadAnnouncements() async {
    return _repository.getAnnouncements();
  }
}