import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/app_exception.dart';
import '../models/staff_role.dart';

/// A signed-in staff account.
///
/// [roles] is read from the account token. It is never read from the UI, a URL
/// parameter or a Firestore field.
class StaffAccount {
  const StaffAccount({
    required this.uid,
    required this.email,
    required this.roles,
  });

  final String uid;
  final String email;
  final Set<StaffRole> roles;

  bool get isStaff => roles.isNotEmpty;

  bool can(StaffPermission permission) =>
      StaffRole.can(roles, permission);

  String get roleSummary {
    if (roles.isEmpty) return 'No staff role';
    final labels = roles.map((role) => role.label).toList()..sort();
    return labels.join(', ');
  }
}

/// Staff authentication contract. Tests use a fake.
abstract class StaffAuthService {
  /// Emits `null` when signed out.
  Stream<StaffAccount?> authChanges();

  Future<StaffAccount?> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Firebase implementation.
///
/// Two gates are applied before the dashboard opens:
/// 1. The account passed email/password sign-in.
/// 2. The account token carries at least one known staff role.
class FirebaseStaffAuthService implements StaffAuthService {
  FirebaseStaffAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<StaffAccount?> authChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return _refresh(user);
    });
  }

  Future<StaffAccount?> _refresh(User user) async {
    try {
      final token = await user.getIdTokenResult(true);
      return StaffAccount(
        uid: user.uid,
        email: user.email ?? '',
        roles: StaffRole.rolesFromClaims(token.claims ?? const {}),
      );
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<StaffAccount?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) return null;
      final account = await _refresh(user);
      if (account == null || !account.isStaff) {
        // The password was correct, but this account is not staff. Do not leave
        // the dashboard session open.
        await _auth.signOut();
        throw const AppException(AppErrorKind.permissionDenied);
      }
      return account;
    } on AppException {
      rethrow;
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
}
