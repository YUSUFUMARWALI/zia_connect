import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../profile/repository/profile_repository.dart';
import '../models/app_user.dart';
import 'auth_service.dart';

/// Result of a registration attempt.
enum RegisterResult {
  /// Account and profile are ready.
  success,

  /// The Firebase account exists, but the profile could not be written.
  /// The passenger is signed out and can sign in again to finish setup.
  profileIncomplete,
}

/// Firebase authentication state as the single source of truth.
///
/// Screens read [user] to decide what to show. They never keep their own copy
/// of the signed-in state.
class AuthController extends ChangeNotifier {
  AuthController({
    required AuthService authService,
    ProfileRepository? profileRepository,
    AppUser? initialUser,
    this.onBeforeSignOut,
  }) : _authService = authService,
       _profileRepository = profileRepository,
       _user = initialUser {
    _subscription = _authService.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _authService;
  final ProfileRepository? _profileRepository;

  /// Cleanup that must run while the passenger is still signed in, such as
  /// removing the push token. A failure here never blocks the sign-out.
  final Future<void> Function()? onBeforeSignOut;

  AppUser? _user;
  bool _isBusy = false;

  late final StreamSubscription<AppUser?> _subscription;

  AppUser? get user => _user;
  bool get isSignedIn => _user != null;
  bool get isBusy => _isBusy;

  AuthService get authService => _authService;

  void _onAuthChanged(AppUser? user) {
    final changed = user?.uid != _user?.uid ||
        user?.emailVerified != _user?.emailVerified;
    _user = user;
    if (changed) notifyListeners();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      final user = await _authService.signIn(email: email, password: password);
      await _ensureProfile(user);
    } finally {
      _setBusy(false);
    }
  }

  Future<RegisterResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      final user = await _authService.register(
        email: email,
        password: password,
        fullName: fullName,
      );

      final created = await _ensureProfile(user, attempts: 2);
      if (!created) {
        // Do not leave the passenger signed in without a profile.
        try {
          await _authService.signOut();
        } on AppException {
          // Signing out can fail as well. The message still tells the
          // passenger to sign in again, which repairs the profile.
        }
        return RegisterResult.profileIncomplete;
      }

      return RegisterResult.success;
    } finally {
      _setBusy(false);
    }
  }

  /// Creates the Firestore profile when it is missing.
  ///
  /// This runs on sign-in as well, so a registration that failed after account
  /// creation is repaired the next time the passenger signs in.
  Future<bool> _ensureProfile(AppUser user, {int attempts = 1}) async {
    final repository = _profileRepository;
    if (repository == null) return true;

    for (var attempt = 0; attempt < attempts; attempt++) {
      try {
        await repository.createProfileIfMissing(
          uid: user.uid,
          email: user.email ?? '',
          fullName: user.displayName ?? '',
          emailVerified: user.emailVerified,
        );
        return true;
      } on AppException {
        if (attempt + 1 < attempts) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
        }
      }
    }
    return false;
  }

  Future<void> sendEmailVerification() => _authService.sendEmailVerification();

  Future<void> sendPasswordReset(String email) {
    return _authService.sendPasswordReset(email);
  }

  /// Re-reads the account so a verified email shows as verified.
  Future<void> refreshUser() async {
    try {
      await _authService.reload();
      final user = _authService.currentUser;
      if (user != null) {
        _user = user;
        notifyListeners();
      }
    } on AppException {
      // A failed refresh keeps the last known state.
    }
  }

  Future<void> signOut() async {
    try {
      await onBeforeSignOut?.call();
    } catch (_) {
      // The token cleanup is best effort. The sign-out still happens.
    }
    await _authService.signOut();
  }

  Future<void> deleteAccount() async {
    final uid = _user?.uid;
    if (uid == null) {
      throw const AppException(AppErrorKind.unauthenticated);
    }

    // Remove the private profile first. A failed account deletion can then be
    // retried by signing in again.
    await _profileRepository?.deleteProfile(uid);
    await _authService.deleteAccount();
  }

  void _setBusy(bool value) {
    if (_isBusy == value) return;
    _isBusy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
