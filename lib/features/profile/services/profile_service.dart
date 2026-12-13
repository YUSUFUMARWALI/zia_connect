import '../models/profile_model.dart';
import '../repository/profile_repository.dart';

/// Loads and edits the private profile of the signed-in passenger.
class ProfileService {
  ProfileService({ProfileRepository? repository})
    : _repository = repository ?? FirestoreProfileRepository();

  final ProfileRepository _repository;

  Future<ProfileModel?> loadProfile(String uid) {
    return _repository.getProfile(uid);
  }

  Stream<ProfileModel?> watchProfile(String uid) {
    return _repository.watchProfile(uid);
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
  }) {
    return _repository.updateProfile(
      uid: uid,
      fullName: fullName,
      phone: phone,
    );
  }
}
