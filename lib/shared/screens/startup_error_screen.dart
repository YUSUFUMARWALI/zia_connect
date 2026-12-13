import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../widgets/app_brand.dart';
import '../widgets/app_buttons.dart';
import '../widgets/responsive.dart';

/// Shown when Firebase cannot start, including unsupported platforms.
///
/// The screen shows a friendly message and a retry action. It never prints an
/// exception or any configuration value.
class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({
    super.key,
    required this.error,
    required this.onRetry,
    this.isRetrying = false,
  });

  final AppException error;
  final Future<void> Function() onRetry;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isUnsupported = error.kind == AppErrorKind.unsupportedPlatform;

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 520,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppBrandHeader(),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.startupTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isUnsupported ? l10n.startupUnsupported : l10n.startupBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!isUnsupported)
                AppPrimaryButton(
                  label: l10n.retry,
                  icon: Icons.refresh,
                  isLoading: isRetrying,
                  onPressed: () => onRetry(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
