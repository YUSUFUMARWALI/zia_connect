import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/core/settings/app_settings_controller.dart';
import 'package:zia_connect/core/startup/app_startup.dart';
import 'package:zia_connect/features/settings/models/settings_model.dart';
import 'package:zia_connect/features/settings/services/settings_service.dart';
import 'package:zia_connect/main.dart';

import '../helpers/fakes.dart';

void main() {
  test('applyStored sets a saved language and appearance', () {
    final controller = AppSettingsController();
    addTearDown(controller.dispose);

    controller.applyStored(languageCode: 'ha', themeMode: 'dark');

    expect(controller.language, AppLanguage.hausa);
    expect(controller.themeMode, ThemeMode.dark);

    controller.applyStored(languageCode: 'xx', themeMode: 'other');
    expect(controller.language, AppLanguage.english);
    expect(controller.themeMode, ThemeMode.system);
  });

  testWidgets('saved settings are restored for a signed-in passenger', (
    tester,
  ) async {
    final controller = AppSettingsController();
    addTearDown(controller.dispose);
    final repository = FakeSettingsRepository()
      ..stored = const SettingsModel(languageCode: 'ha', themeMode: 'dark');
    final authService = FakeAuthService(user: testUser);

    await tester.pumpWidget(
      ZiaConnectApp(
        startup: StartupResult.ready(
          authService: authService,
          profileRepository: FakeProfileRepository(profile: testProfile),
        ),
        settingsController: controller,
        settingsService: SettingsService(repository: repository),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(controller.language, AppLanguage.hausa);
    expect(controller.themeMode, ThemeMode.dark);

    // Remove the app before the splash timer routes to the shell.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('signing out returns the language and appearance to defaults', (
    tester,
  ) async {
    final controller = AppSettingsController();
    addTearDown(controller.dispose);
    final repository = FakeSettingsRepository()
      ..stored = const SettingsModel(languageCode: 'ha', themeMode: 'dark');
    final authService = FakeAuthService(user: testUser);

    await tester.pumpWidget(
      ZiaConnectApp(
        startup: StartupResult.ready(
          authService: authService,
          profileRepository: FakeProfileRepository(profile: testProfile),
        ),
        settingsController: controller,
        settingsService: SettingsService(repository: repository),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(controller.language, AppLanguage.hausa);

    await authService.signOut();
    await tester.pump();

    expect(controller.language, AppLanguage.english);
    expect(controller.themeMode, ThemeMode.system);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a signed-out start keeps the default settings', (tester) async {
    final controller = AppSettingsController();
    addTearDown(controller.dispose);
    final repository = FakeSettingsRepository()
      ..stored = const SettingsModel(languageCode: 'ha', themeMode: 'dark');

    await tester.pumpWidget(
      ZiaConnectApp(
        startup: StartupResult.ready(
          authService: FakeAuthService(),
          profileRepository: FakeProfileRepository(),
        ),
        settingsController: controller,
        settingsService: SettingsService(repository: repository),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(controller.language, AppLanguage.english);
    expect(controller.themeMode, ThemeMode.system);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
