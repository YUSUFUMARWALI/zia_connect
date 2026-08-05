import 'package:firebase_auth/firebase_auth.dart';

import '../../profile/repository/profile_repository.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static final ProfileRepository _profileRepository = ProfileRepository();

  static bool get isLoggedIn => _auth.currentUser != null;

  static User? get currentUser => _auth.currentUser;

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  static Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    await _profileRepository.createProfile(
      user: credential.user!,
      fullName: fullName,
    );
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }
}
