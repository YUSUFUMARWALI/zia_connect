import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_states.dart';
import '../../../shared/widgets/responsive.dart';
import 'login_screen.dart';

/// Shown whenever a private service is opened without a session.
class LoginRequiredScreen extends StatelessWidget {
  const LoginRequiredScreen({super.key, this.featureName});

  /// Service name shown in the title. Optional for a plain session end.
  final String? featureName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = featureName == null
        ? l10n.loginRequiredTitle
        : '${l10n.loginRequiredTitle}: $featureName';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 480,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EmptyStateView(
                icon: Icons.lock_outline,
                title: title,
                message: l10n.loginRequiredBody,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: l10n.loginOrRegister,
                icon: Icons.login,
                onPressed: () =>
                    AppNavigator.replaceAll(context, const LoginScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
