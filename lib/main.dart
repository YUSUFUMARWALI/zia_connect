import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/errors/app_exception.dart';
import 'core/firebase/notification_service.dart';
import 'core/localization/app_localizations.dart';
import 'core/routing/app_navigator.dart';
import 'core/settings/app_settings_controller.dart';
import 'core/startup/app_startup.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/services/auth_controller.dart';
import 'features/settings/services/settings_service.dart';
import 'features/splash/screens/splash_screen.dart';
import 'shared/screens/startup_error_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final startup = await runAppStartup();

  runApp(ZiaConnectApp(startup: startup));
}

/// Application root.
///
/// Firebase starts before this widget, so the widget tree never touches an
/// uninitialised Firebase instance. A failed start shows a safe error screen
/// with a retry action.
class ZiaConnectApp extends StatefulWidget {
  const ZiaConnectApp({
    super.key,
    required this.startup,
    this.settingsController,
    this.settingsService,
  });

  final StartupResult startup;
  final AppSettingsController? settingsController;
  final SettingsService? settingsService;

  @override
  State<ZiaConnectApp> createState() => _ZiaConnectAppState();
}

class _ZiaConnectAppState extends State<ZiaConnectApp> {
  late StartupResult _startup = widget.startup;
  late final bool _ownsSettings = widget.settingsController == null;
  late final AppSettingsController _settings =
      widget.settingsController ?? AppSettingsController();

  AuthController? _auth;
  bool _isRetrying = false;

  /// The account whose saved settings are applied, so one session does not
  /// reload the settings on every rebuild.
  String? _settingsUid;

  @override
  void initState() {
    super.initState();
    _createAuthController();
  }

  void _createAuthController() {
    final authService = _startup.authService;
    if (authService == null) {
      _auth = null;
      return;
    }
    final auth = AuthController(
      authService: authService,
      profileRepository: _startup.profileRepository,
      initialUser: authService.currentUser,
      onBeforeSignOut: NotificationService.instance.removeToken,
    );
    _auth = auth;
    _settingsUid = null;
    auth.addListener(_syncSettings);
    _syncSettings();
  }

  SettingsService? get _settingsService {
    final injected = widget.settingsService;
    if (injected != null) return injected;
    // When startup failed there is no Firebase yet, and a unit test may have
    // no profile repository. In both cases there is nothing to load.
    if (_startup.profileRepository == null) return null;
    return SettingsService();
  }

  /// Applies the language and appearance saved to the signed-in account.
  ///
  /// Runs at startup and after sign-in, so stored settings survive an app
  /// restart and a restored session. Signing out returns to the defaults.
  Future<void> _syncSettings() async {
    final auth = _auth;
    if (auth == null) return;

    final uid = auth.user?.uid;
    if (uid == _settingsUid) return;
    _settingsUid = uid;

    if (uid == null) {
      _settings.applyStored();
      return;
    }

    final service = _settingsService;
    if (service == null) return;

    try {
      final stored = await service.load(uid);
      if (!mounted || _settingsUid != uid) return;
      if (stored != null) {
        _settings.applyStored(
          languageCode: stored.languageCode,
          themeMode: stored.themeMode,
        );
      }
    } on AppException {
      // A failed load keeps the current choice. The passenger can still set
      // the language and appearance in Settings.
    }
  }

  Future<void> _retryStartup() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);

    final result = await runAppStartup();

    if (!mounted) return;

    _auth?.removeListener(_syncSettings);
    _auth?.dispose();
    _auth = null;

    setState(() {
      _startup = result;
      _isRetrying = false;
      _createAuthController();
    });
  }

  @override
  void dispose() {
    _auth?.removeListener(_syncSettings);
    _auth?.dispose();
    if (_ownsSettings) _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = _auth;

    if (auth == null) {
      return MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: StartupErrorScreen(
          error: _startup.error ?? const AppException(AppErrorKind.unknown),
          isRetrying: _isRetrying,
          onRetry: _retryStartup,
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(value: auth),
        ChangeNotifierProvider<AppSettingsController>.value(value: _settings),
      ],
      child: ListenableBuilder(
        listenable: _settings,
        builder: (context, _) {
          return AppLocalizationsScope(
            language: _settings.language,
            child: MaterialApp(
              title: AppStrings.appName,
              debugShowCheckedModeBanner: false,
              navigatorKey: AppNavigator.navigatorKey,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: _settings.themeMode,
              home: const SplashScreen(),
            ),
          );
        },
      ),
    );
  }
}
