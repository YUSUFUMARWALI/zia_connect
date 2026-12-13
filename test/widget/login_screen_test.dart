import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/features/auth/screens/login_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_screen.dart';

void main() {
  group('LoginScreen', () {
    testWidgets('blocks an empty form with validation messages', (
      tester,
    ) async {
      await pumpScreen(tester, const LoginScreen());

      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(find.text('This field is required.'), findsNWidgets(2));
    });

    testWidgets('blocks a malformed email address', (tester) async {
      await pumpScreen(tester, const LoginScreen());

      await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');

      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
    });

    testWidgets('shows a safe message when the credentials are rejected', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const LoginScreen(),
        authService: FakeAuthService(failSignIn: true),
      );

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'passenger@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');

      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Sign in failed. Check your email and password.'),
        findsOneWidget,
      );
    });

    testWidgets('opens the password reset screen', (tester) async {
      await pumpScreen(tester, const LoginScreen());

      await tester.ensureVisible(find.text('Forgot password?'));
      await tester.tap(find.text('Forgot password?'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Reset your password'), findsOneWidget);
      expect(find.text('Send reset link'), findsOneWidget);
    });
  });
}
