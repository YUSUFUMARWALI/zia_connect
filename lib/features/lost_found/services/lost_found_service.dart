import '../models/lost_found_model.dart';
import '../repository/lost_found_repository.dart';

/// Lost-and-found reporting for the signed-in passenger.
class LostFoundService {
  LostFoundService({LostFoundRepository? repository})
    : _repository = repository ?? FirestoreLostFoundRepository();

  final LostFoundRepository _repository;

  Stream<List<LostFoundModel>> watchOwnReports(String uid) {
    return _repository.watchOwnReports(uid);
  }

  Future<String> submitReport({
    required String uid,
    required LostFoundType type,
    required LostFoundCategory category,
    required String description,
    required String location,
    required DateTime incidentDate,
    required String contactName,
    required String contactPhone,
    String contactEmail = '',
  }) {
    return _repository.submitReport(
      uid: uid,
      type: type,
      category: category,
      description: description,
      location: location,
      incidentDate: incidentDate,
      contactName: contactName,
      contactPhone: contactPhone,
      contactEmail: contactEmail,
    );
  }
}
