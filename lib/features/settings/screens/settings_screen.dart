import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_navigator.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/services/auth_controller.dart';
import '../../notifications/screens/notification_history_screen.dart';
import '../../notifications/widgets/notification_preferences_card.dart';
import '../../onboarding/screens/onboarding_screen.dart';
import '../models/settings_model.dart';
import '../services/settings_service.dart';

/// Language, appearance and application information.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.settingsService});

  final SettingsService? settingsService;

  Future<void> _persist(
    BuildContext context,
    AppSettingsController controller,
  ) async {
    final uid = context.read<AuthController>().user?.uid;
    if (uid == null) return;

    final l10n = context.l10n;
    try {
      await (settingsService ?? SettingsService()).save(
        uid,
        SettingsModel(
          languageCode: controller.language.code,
          themeMode: controller.themeMode.name,
        ),
      );
    } on AppException catch (error) {
      // The change still applies on this device for now. Tell the passenger
      // that the account copy is not saved yet.
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message(l10n))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = context.watch<AppSettingsController>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            ContentWidth(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(title: l10n.notificationsLabel),
                  Builder(
                    builder: (context) {
                      final uid = context.watch<AuthController>().user?.uid;
                      if (uid == null) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.notifications_off_outlined),
                            title: Text(l10n.notificationsSignedOut),
                          ),
                        );
                      }
                      return Column(
                        children: [
                          NotificationPreferencesCard(uid: uid),
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.history),
                              title: Text(l10n.notificationHistoryTitle),
                              subtitle: Text(l10n.notificationHistoryBody),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => AppNavigator.push(
                                context,
                                const NotificationHistoryScreen(),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(title: l10n.languageLabel),
                  Card(
                    child: Column(
                      children: [
                        for (final language in AppLanguage.values)
                          RadioListTile<AppLanguage>.adaptive(
                            value: language,
                            // ignore: deprecated_member_use
                            groupValue: controller.language,
                            title: Text(
                              language == AppLanguage.english
                                  ? l10n.english
                                  : l10n.hausa,
                            ),
                            // ignore: deprecated_member_use
                            onChanged: (value) async {
                              if (value == null) return;
                              await controller.setLanguage(value);
                              if (context.mounted) {
                                await _persist(context, controller);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.preferencesNote,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(title: l10n.appearanceLabel),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(l10n.themeSystem),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(l10n.themeLight),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(l10n.themeDark),
                          ),
                        ],
                        selected: {controller.themeMode},
                        onSelectionChanged: (selection) async {
                          await controller.setThemeMode(selection.first);
                          if (context.mounted) {
                            await _persist(context, controller);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(title: l10n.aboutLabel),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.tour_outlined),
                          title: Text(l10n.tourLabel),
                          subtitle: Text(l10n.tourSubtitle),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => AppNavigator.push(
                            context,
                            const OnboardingScreen(),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.shield_outlined),
                          title: Text(l10n.settingsPrivacyTitle),
                          subtitle: Text(l10n.settingsPrivacyBody),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.info_outline),
                          title: Text(l10n.appName),
                          subtitle: Text(l10n.aboutBody),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.verified_outlined),
                          title: Text(l10n.versionLabel),
                          subtitle: const Text('1.0.0 (1)'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
