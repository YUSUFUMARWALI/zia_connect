import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/login_required_screen.dart';
import '../services/auth_controller.dart';

/// Shows [child] only for a signed-in passenger.
///
/// Every screen that reads or writes private records must be wrapped in this
/// gate. The gate also reacts when a session ends, so a revoked session cannot
/// leave private data on screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.child, this.featureName});

  final Widget child;
  final String? featureName;

  @override
  Widget build(BuildContext context) {
    final isSignedIn = context.watch<AuthController>().isSignedIn;

    if (!isSignedIn) {
      return LoginRequiredScreen(featureName: featureName);
    }

    return child;
  }
}
