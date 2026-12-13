import 'package:flutter/material.dart';

/// Navigation helpers.
///
/// Use [replaceAll] for every authentication boundary so that no authenticated
/// screen can remain below the login screen, and no login screen can remain
/// below the authenticated shell.
class AppNavigator {
  AppNavigator._();

  /// Root navigator key, used for notification taps and session changes.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<T?> push<T>(BuildContext context, Widget screen) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: (_) => screen),
    );
  }

  static Future<T?> pushReplacement<T>(BuildContext context, Widget screen) {
    return Navigator.of(context).pushReplacement<T, dynamic>(
      MaterialPageRoute<T>(builder: (_) => screen),
    );
  }

  /// Replaces the whole stack with [screen].
  static Future<T?> replaceAll<T>(BuildContext context, Widget screen) {
    return Navigator.of(context).pushAndRemoveUntil<T>(
      MaterialPageRoute<T>(builder: (_) => screen),
      (_) => false,
    );
  }

  static void pop<T>(BuildContext context, [T? result]) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop<T>(result);
    }
  }
}
