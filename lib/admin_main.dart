import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'admin/repositories/admin_repository.dart';
import 'admin/screens/admin_gate.dart';
import 'admin/services/staff_auth_service.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_spacing.dart';
import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

/// Entrypoint of the ZIA Connect staff dashboard (Flutter Web).
///
/// Run with:
///   flutter run -d chrome -t lib/admin_main.dart
/// Build with:
///   flutter build web -t lib/admin_main.dart
///
/// This entrypoint is separate from the passenger app so the dashboard can be
/// deployed and tested on its own. Both use the same Firebase project, theme
/// and language layer.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(
      AdminApp(
        authService: FirebaseStaffAuthService(),
        repository: FirestoreAdminRepository(),
      ),
    );
  } catch (error) {
    runApp(AdminApp(startupError: '$error'));
  }
}

class AdminApp extends StatelessWidget {
  const AdminApp({
    super.key,
    this.authService,
    this.repository,
    this.startupError,
  });

  final StaffAuthService? authService;
  final AdminRepository? repository;
  final String? startupError;

  @override
  Widget build(BuildContext context) {
    final service = authService;
    final repo = repository;
    final error = startupError;

    return AppLocalizationsScope(
      language: AppLanguage.english,
      child: MaterialApp(
        title: 'ZIA Connect Staff',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: (error != null || service == null || repo == null)
            ? _StartupError(message: error ?? 'Firebase is not available.')
            : AdminGate(authService: service, repository: repo),
      ),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: AppColors.error,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'The dashboard could not start',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Firebase did not start. Check the network connection and the '
                  'Firebase configuration for this web app, then reload.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
