import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// Shown when the signed-in token does not carry the permission for a section.
///
/// The section is hidden from the sidebar, but the screen also refuses the
/// read, so a deep link or a UI bug cannot bypass the check.
class AdminPermissionDenied extends StatelessWidget {
  const AdminPermissionDenied({
    super.key,
    required this.section,
    required this.permission,
  });

  final String section;
  final String permission;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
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
                'Permission denied',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Your staff role cannot open $section. It needs the '
                '$permission permission. Ask a super administrator to change '
                'your role.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
