import '../models/app_user.dart';

/// Authentication contract used by the app.
///
/// The Firebase implementation is [FirebaseAuthService]. Tests replace this
/// interface with a fake, so no test needs a live Firebase project.
abstract class AuthService {
  AppUser? get currentUser;

  Stream<AppUser?> authStateChanges();

  /// Resolves after the first authentication event, so the splash screen can
  /// route correctly instead of guessing from a null snapshot.
  Future<AppUser?> waitForFirstAuthEvent();

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> register({
    required String email,
    required String password,
    String? fullName,
  });

  Future<void> sendEmailVerification();

  Future<void> sendPasswordReset(String email);

  Future<void> reload();

  Future<void> signOut();

  Future<void> deleteAccount();
}
