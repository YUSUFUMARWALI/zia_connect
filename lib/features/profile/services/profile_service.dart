import '../models/profile_model.dart';
import '../repository/profile_repository.dart';

class ProfileService {
  final ProfileRepository _repository = ProfileRepository();

  Future<ProfileModel> loadProfile() async {
    return _repository.getProfile();
  }
}