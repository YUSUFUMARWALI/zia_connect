import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/localization/app_localizations.dart';
import '../../shared/widgets/app_states.dart';
import '../repositories/admin_repository.dart';
import '../services/staff_auth_service.dart';
import 'admin_login_screen.dart';
import 'admin_shell.dart';

/// Decides between the staff login screen and the dashboard.
///
/// The decision uses the authentication stream and the staff roles in the
/// account token only.
class AdminGate extends StatelessWidget {
  const AdminGate({
    super.key,
    required this.authService,
    required this.repository,
  });

  final StaffAuthService authService;
  final AdminRepository repository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<StaffAccount?>(
      stream: authService.authChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: LoadingView());
        }

        final account = snapshot.data;

        if (account == null) {
          return AdminLoginScreen(authService: authService);
        }

        if (!account.isStaff) {
          return _AccessDenied(
            account: account,
            authService: authService,
          );
        }

        return AdminShell(
          account: account,
          authService: authService,
          repository: repository,
        );
      },
    );
  }
}

class _AccessDenied extends StatelessWidget {
  const _AccessDenied({required this.account, required this.authService});

  final StaffAccount account;
  final StaffAuthService authService;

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
                Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No staff access',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${account.email} is signed in, but the account token has no '
                  'staff role. An administrator must assign a role.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => authService.signOut(),
                  icon: const Icon(Icons.logout),
                  label: Text(context.l10n.signOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
