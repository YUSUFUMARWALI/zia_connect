import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../shared/widgets/section_header.dart';
import '../models/staff_role.dart';
import '../services/staff_auth_service.dart';
import '../widgets/admin_states.dart';

/// Staff accounts and role management.
///
/// This screen is read-only. A role is a Firebase custom claim, and only the
/// Admin SDK can set it. The prepared callable function in `functions/` does
/// that after it checks the caller. It is not deployed. Until it is, this
/// screen shows the model and refuses to change a role, so no role is ever
/// granted from the browser.
class AdminStaffScreen extends StatelessWidget {
  const AdminStaffScreen({super.key, required this.account});

  final StaffAccount account;

  @override
  Widget build(BuildContext context) {
    if (!account.can(StaffPermission.manageStaff)) {
      return const AdminPermissionDenied(
        section: 'Staff accounts',
        permission: 'manageStaff',
      );
    }

    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('Staff accounts and roles', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Roles are stored in the account token as a custom claim. A claim '
          'cannot be set from the browser.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          color: AppColors.gold.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.construction_outlined, color: AppColors.goldDark),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Role change is not available yet',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'The server function that sets a role is prepared but '
                        'not deployed. The Firestore rules and the dashboard '
                        'both refuse a client role change. Deploy the function '
                        'with the Admin SDK to enable this screen.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Signed-in account'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: const Text('Email'),
                subtitle: Text(account.email),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Roles'),
                subtitle: Text(account.roleSummary),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.fingerprint),
                title: const Text('Account id'),
                subtitle: Text(account.uid),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Role and permission matrix'),
        for (final role in StaffRole.values)
          _RoleCard(role: role),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Least privilege applies. Only the Super Administrator can manage '
          'staff. The Read-only Auditor can open the audit log and nothing '
          'else. Unknown claim values give no access.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role});

  final StaffRole role;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final permissions = role.permissions.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(role.label, style: theme.textTheme.titleSmall),
                ),
                Text(
                  role.claim,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final permission in permissions)
                  Chip(
                    label: Text(permission.name),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
