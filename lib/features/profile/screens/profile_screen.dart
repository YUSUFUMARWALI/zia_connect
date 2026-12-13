import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/services/auth_controller.dart';
import '../../bookings/screens/bookings_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../support/screens/support_screen.dart';
import '../models/profile_model.dart';
import '../services/profile_service.dart';
import 'edit_profile_screen.dart';

/// Passenger profile, account actions and session control.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.profileService});

  final ProfileService? profileService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileService _service =
      widget.profileService ?? ProfileService();
  late final String? _uid = context.read<AuthController>().user?.uid;
  late Stream<ProfileModel?>? _profileStream =
      _uid == null ? null : _service.watchProfile(_uid!);

  bool _isBusy = false;

  void _reload() {
    final uid = _uid;
    setState(() {
      _profileStream = uid == null ? null : _service.watchProfile(uid);
    });
  }

  Future<void> _signOut() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOut),
        content: Text(l10n.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<AuthController>().signOut();
      if (!mounted) return;
      AppNavigator.replaceAll(context, const LoginScreen());
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message(l10n))),
      );
    }
  }

  Future<void> _resendVerification() async {
    final l10n = context.l10n;
    setState(() => _isBusy = true);
    try {
      await context.read<AuthController>().sendEmailVerification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.verificationSent)),
      );
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message(l10n))),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteAccountConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    try {
      await context.read<AuthController>().deleteAccount();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.deleteAccountDone)),
      );
      AppNavigator.replaceAll(context, const LoginScreen());
    } on AppException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.deleteAccountFailed)),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _editProfile(ProfileModel profile) async {
    final updated = await AppNavigator.push<bool>(
      context,
      EditProfileScreen(profile: profile, service: _service),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileUpdated)),
      );
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AuthController>().refreshUser();
              _reload();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _profileStream == null
            ? EmptyStateView(
                icon: Icons.person_off_outlined,
                title: l10n.loginRequiredTitle,
                message: l10n.loginRequiredBody,
              )
            : StreamBuilder<ProfileModel?>(
                stream: _profileStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }

                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    return ErrorStateView(
                      message: error is AppException
                          ? error.message(l10n)
                          : l10n.profileLoadError,
                      onRetry: () async => _reload(),
                    );
                  }

                  final profile = snapshot.data;
                  if (profile == null) {
                    return ErrorStateView(
                      message: l10n.profileLoadError,
                      onRetry: () async => _reload(),
                    );
                  }

                  return _ProfileBody(
                    profile: profile,
                    isBusy: _isBusy,
                    onEdit: () => _editProfile(profile),
                    onResendVerification: _resendVerification,
                    onSignOut: _signOut,
                    onDelete: _deleteAccount,
                  );
                },
              ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.profile,
    required this.isBusy,
    required this.onEdit,
    required this.onResendVerification,
    required this.onSignOut,
    required this.onDelete,
  });

  final ProfileModel profile;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onResendVerification;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.watch<AuthController>();
    final isVerified = auth.user?.emailVerified ?? profile.emailVerified;

    final initials = profile.displayName.trim().isEmpty
        ? '?'
        : profile.displayName.trim().characters.first.toUpperCase();

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        ContentWidth(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor:
                            theme.colorScheme.primary.withValues(alpha: 0.12),
                        child: Text(
                          initials,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              style: theme.textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.email,
                              style: theme.textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                StatusChip(
                                  label: l10n.rolePassenger,
                                  color: theme.colorScheme.primary,
                                ),
                                StatusChip(
                                  label: isVerified
                                      ? l10n.emailVerified
                                      : l10n.emailNotVerified,
                                  color: isVerified
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.error,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isVerified) ...[
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.emailVerificationPending,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppSecondaryButton(
                          label: l10n.verifyEmail,
                          icon: Icons.mark_email_unread_outlined,
                          onPressed: isBusy ? null : onResendVerification,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.accountSection),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.alternate_email),
                      title: Text(l10n.emailLabel),
                      subtitle: Text(profile.email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.phone_outlined),
                      title: Text(l10n.phoneLabel),
                      subtitle: Text(
                        profile.phone.isEmpty
                            ? l10n.phoneMissing
                            : profile.phone,
                      ),
                    ),
                    if (profile.createdAt != null) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.event_outlined),
                        title: Text(l10n.memberSince),
                        subtitle: Text(
                          AppFormatters.date(profile.createdAt!),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppSecondaryButton(
                label: l10n.editProfileTitle,
                icon: Icons.edit_outlined,
                onPressed: onEdit,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                label: l10n.requestsTitle,
                icon: Icons.receipt_long_outlined,
                onPressed: () =>
                    AppNavigator.push(context, const BookingsScreen()),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                label: l10n.settingsTitle,
                icon: Icons.settings_outlined,
                onPressed: () =>
                    AppNavigator.push(context, const SettingsScreen()),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                label: l10n.supportTitle,
                icon: Icons.help_outline,
                onPressed: () =>
                    AppNavigator.push(context, const SupportScreen()),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: l10n.signOut,
                icon: Icons.logout,
                onPressed: isBusy ? null : onSignOut,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: isBusy ? null : onDelete,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: Text(l10n.deleteAccount),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
