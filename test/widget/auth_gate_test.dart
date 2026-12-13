import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/features/auth/widgets/auth_gate.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_screen.dart';

void main() {
  group('AuthGate', () {
    testWidgets('hides private content when signed out', (tester) async {
      await pumpScreen(
        tester,
        const AuthGate(child: Text('private content')),
        authService: FakeAuthService(),
      );

      expect(find.text('private content'), findsNothing);
      expect(find.text('Sign in required'), findsWidgets);
    });

    testWidgets('shows private content for a signed-in passenger', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const AuthGate(child: Text('private content')),
        authService: FakeAuthService(user: testUser),
      );

      expect(find.text('private content'), findsOneWidget);
    });

    testWidgets('drops private content when the session ends', (tester) async {
      final auth = await pumpScreen(
        tester,
        const AuthGate(child: Text('private content')),
        authService: FakeAuthService(user: testUser),
      );

      expect(find.text('private content'), findsOneWidget);

      await auth.signOut();
      await tester.pump();
      await tester.pump();

      expect(find.text('private content'), findsNothing);
      expect(find.text('Sign in required'), findsWidgets);
    });
  });
}
