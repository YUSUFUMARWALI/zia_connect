import '../models/announcement_model.dart';
import '../repository/announcement_repository.dart';

/// Announcement queries used by the dashboard and the updates screen.
class AnnouncementService {
  AnnouncementService({AnnouncementRepository? repository})
    : _repository = repository ?? FirestoreAnnouncementRepository();

  final AnnouncementRepository _repository;

  Stream<List<AnnouncementModel>> watchAnnouncements() {
    return _repository.watchAnnouncements();
  }

  Future<List<AnnouncementModel>> latest({int limit = 3}) {
    return _repository.getAnnouncements(limit: limit);
  }

  Stream<Set<String>> watchReadIds(String uid) {
    return _repository.watchReadIds(uid);
  }

  Future<void> markAsRead(String uid, String announcementId) {
    return _repository.markAsRead(uid, announcementId);
  }

  Future<void> markAllAsRead(String uid, Iterable<String> ids) {
    return _repository.markAllAsRead(uid, ids.toList());
  }

  List<AnnouncementModel> filter(
    List<AnnouncementModel> items,
    String query,
    AnnouncementCategory? category,
  ) {
    final search = query.trim().toLowerCase();
    return items.where((item) {
      final matchesCategory = category == null || item.category == category;
      if (!matchesCategory) return false;
      if (search.isEmpty) return true;
      return item.title.toLowerCase().contains(search) ||
          item.body.toLowerCase().contains(search);
    }).toList();
  }
}
