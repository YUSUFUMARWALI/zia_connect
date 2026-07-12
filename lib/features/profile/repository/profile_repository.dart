import '../models/profile_model.dart';

class ProfileRepository {
  Future<ProfileModel> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const ProfileModel(
      uid: 'guest',
      fullName: 'Guest User',
      email: 'guest@ziaconnect.com',
      phoneNumber: '+234000000000',
      nationality: 'Nigeria',
      profileImage: '',
      isVerified: false,
    );
  }
}