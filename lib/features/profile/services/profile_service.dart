import 'package:firebase_auth/firebase_auth.dart';

import '../models/profile_model.dart';
import '../repository/profile_repository.dart';

class ProfileService {
  final ProfileRepository _repository = ProfileRepository();

  Future<ProfileModel?> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return null;
    }

    return _repository.getProfile(user.uid);
  }
}
