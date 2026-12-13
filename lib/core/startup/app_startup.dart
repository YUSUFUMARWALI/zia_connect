import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../../features/auth/services/auth_service.dart';
import '../../features/auth/services/firebase_auth_service.dart';
import '../../features/profile/repository/profile_repository.dart';
import '../../firebase_options.dart';
import '../errors/app_exception.dart';
import '../firebase/notification_service.dart';

/// Result of the Firebase startup sequence.
///
/// [authService] and [profileRepository] are null when startup failed, so the
/// app can show a safe error screen instead of crashing.
class StartupResult {
  StartupResult.ready({
    required AuthService this.authService,
    this.profileRepository,
  }) : error = null;

  StartupResult.failed(this.error)
    : authService = null,
      profileRepository = null;

  final AuthService? authService;
  final ProfileRepository? profileRepository;
  final AppException? error;

  bool get isReady => authService != null;
}

/// Starts Firebase and waits for the first authentication state event.
///
/// Waiting before the first frame means the splash screen routes on the real
/// session instead of a null snapshot, which closes the sign-in race on
/// Android.
Future<StartupResult> runAppStartup() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    final authService = FirebaseAuthService();
    await authService.waitForFirstAuthEvent();

    unawaited(NotificationService.instance.initialize());

    return StartupResult.ready(
      authService: authService,
      profileRepository: FirestoreProfileRepository(),
    );
  } catch (error) {
    return StartupResult.failed(mapError(error));
  }
}
