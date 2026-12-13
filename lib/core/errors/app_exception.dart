import 'package:firebase_auth/firebase_auth.dart';

import '../localization/app_localizations.dart';

/// A safe, user-facing error kind.
///
/// Raw exception text never reaches the interface. Each kind maps to one
/// friendly, translated message.
enum AppErrorKind {
  network,
  permissionDenied,
  notFound,
  unauthenticated,
  invalidInput,
  unsupportedPlatform,
  unknown,
}

class AppException implements Exception {
  const AppException(this.kind, {this.code});

  final AppErrorKind kind;
  final String? code;

  String message(AppLocalizations l10n) {
    return switch (kind) {
      AppErrorKind.network => l10n.errorNetwork,
      AppErrorKind.permissionDenied => l10n.errorPermission,
      AppErrorKind.notFound => l10n.errorNotFound,
      AppErrorKind.unauthenticated => l10n.errorUnauthenticated,
      AppErrorKind.invalidInput => l10n.errorInvalidInput,
      AppErrorKind.unsupportedPlatform => l10n.errorUnsupportedPlatform,
      AppErrorKind.unknown => l10n.errorGeneric,
    };
  }

  @override
  String toString() => 'AppException(${kind.name}, code: $code)';
}

/// Converts any thrown object into an [AppException].
///
/// Authentication codes are deliberately coarse: the message must not reveal
/// whether a given email address has an account.
AppException mapError(Object error) {
  if (error is AppException) return error;

  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'network-request-failed' => const AppException(
        AppErrorKind.network,
        code: 'network-request-failed',
      ),
      'invalid-email' => const AppException(
        AppErrorKind.invalidInput,
        code: 'invalid-email',
      ),
      'weak-password' => const AppException(
        AppErrorKind.invalidInput,
        code: 'weak-password',
      ),
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' ||
      'invalid-login-credentials' ||
      'user-disabled' => const AppException(
        AppErrorKind.unauthenticated,
        code: 'invalid-credential',
      ),
      'email-already-in-use' => const AppException(
        AppErrorKind.invalidInput,
        code: 'email-already-in-use',
      ),
      'too-many-requests' => const AppException(
        AppErrorKind.permissionDenied,
        code: 'too-many-requests',
      ),
      'requires-recent-login' => const AppException(
        AppErrorKind.unauthenticated,
        code: 'requires-recent-login',
      ),
      _ => const AppException(AppErrorKind.unknown),
    };
  }

  if (error is FirebaseException) {
    return switch (error.code) {
      'unavailable' ||
      'deadline-exceeded' ||
      'network-request-failed' => const AppException(AppErrorKind.network),
      'permission-denied' => const AppException(AppErrorKind.permissionDenied),
      'not-found' || 'document-not-found' => const AppException(
        AppErrorKind.notFound,
      ),
      'unauthenticated' => const AppException(AppErrorKind.unauthenticated),
      'invalid-argument' => const AppException(AppErrorKind.invalidInput),
      _ => const AppException(AppErrorKind.unknown),
    };
  }

  if (error is UnsupportedError) {
    return const AppException(AppErrorKind.unsupportedPlatform);
  }

  return const AppException(AppErrorKind.unknown);
}
