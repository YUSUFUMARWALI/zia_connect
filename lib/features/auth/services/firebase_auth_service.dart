import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/app_exception.dart';
import '../models/app_user.dart';
import 'auth_service.dart';

/// Firebase Authentication implementation of [AuthService].
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AppUser? _map(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      emailVerified: user.emailVerified,
    );
  }

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(_map);

  @override
  Future<AppUser?> waitForFirstAuthEvent() async {
    try {
      final user = await _auth.authStateChanges().first;
      return _map(user);
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _map(credential.user);
      if (user == null) {
        throw const AppException(AppErrorKind.unknown);
      }
      return user;
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AppException(AppErrorKind.unknown);
      }

      final name = fullName?.trim();
      if (name != null && name.isNotEmpty) {
        try {
          await firebaseUser.updateDisplayName(name);
        } catch (_) {
          // The profile document is the source of truth for the full name.
        }
      }

      return _map(firebaseUser)!;
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorKind.unauthenticated);
    }
    try {
      await user.sendEmailVerification();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (error) {
      // Do not reveal whether the address is registered.
      final mapped = mapError(error);
      if (mapped.kind == AppErrorKind.unauthenticated ||
          mapped.kind == AppErrorKind.notFound) {
        return;
      }
      throw mapped;
    }
  }

  @override
  Future<void> reload() async {
    try {
      await _auth.currentUser?.reload();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorKind.unauthenticated);
    }
    try {
      await user.delete();
    } catch (error) {
      throw mapError(error);
    }
  }
}
