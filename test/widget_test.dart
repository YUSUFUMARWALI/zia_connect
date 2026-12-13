import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/startup/app_startup.dart';
import 'package:zia_connect/features/auth/screens/login_screen.dart';
import 'package:zia_connect/features/auth/screens/register_screen.dart';
import 'package:zia_connect/main.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('app starts on the splash screen and opens sign in', (
    tester,
  ) async {
    await tester.pumpWidget(
      ZiaConnectApp(startup: StartupResult.ready(authService: FakeAuthService())),
    );
    await tester.pump();

    expect(find.text('ZIA Connect'), findsWidgets);

    // Let the splash timer finish and the route transition settle.
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LoginScreen), findsOneWidget);

    // Registration is one tap away and returns to sign in.
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
