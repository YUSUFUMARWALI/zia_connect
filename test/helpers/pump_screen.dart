import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/core/settings/app_settings_controller.dart';
import 'package:zia_connect/core/theme/app_theme.dart';
import 'package:zia_connect/features/auth/services/auth_controller.dart';

import 'fakes.dart';

/// Pumps one screen inside the providers and theme the app uses.
Future<AuthController> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  FakeAuthService? authService,
  AppLanguage language = AppLanguage.english,
  double textScale = 1.0,
}) async {
  final service = authService ?? FakeAuthService(user: testUser);
  final auth = AuthController(
    authService: service,
    initialUser: service.currentUser,
  );
  addTearDown(auth.dispose);

  final settings = AppSettingsController(language: language);
  addTearDown(settings.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(value: auth),
        ChangeNotifierProvider<AppSettingsController>.value(value: settings),
      ],
      child: AppLocalizationsScope(
        language: language,
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: screen,
        ),
      ),
    ),
  );

  await tester.pump();
  return auth;
}
