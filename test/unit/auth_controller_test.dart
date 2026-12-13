import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/features/auth/services/auth_controller.dart';

import '../helpers/fakes.dart';

void main() {
  group('AuthController', () {
    test('sign in opens a session and creates a missing profile', () async {
      final profiles = FakeProfileRepository();
      final controller = AuthController(
        authService: FakeAuthService(),
        profileRepository: profiles,
      );
      addTearDown(controller.dispose);

      expect(controller.isSignedIn, isFalse);

      await controller.signIn(
        email: 'passenger@example.com',
        password: 'secret123',
      );

      expect(controller.isSignedIn, isTrue);
      expect(controller.user?.email, 'passenger@example.com');
      expect(profiles.createCalls, 1);
      expect(profiles.profile?.role, 'passenger');
    });

    test('sign in does not overwrite an existing profile', () async {
      final profiles = FakeProfileRepository(
        profile: testProfile,
      );
      final controller = AuthController(
        authService: FakeAuthService(),
        profileRepository: profiles,
      );
      addTearDown(controller.dispose);

      await controller.signIn(
        email: 'passenger@example.com',
        password: 'secret123',
      );

      expect(profiles.profile?.fullName, 'Test Passenger');
      expect(controller.isSignedIn, isTrue);
    });

    test('failed sign in keeps the session closed and throws a safe error',
        () async {
      final controller = AuthController(
        authService: FakeAuthService(failSignIn: true),
        profileRepository: FakeProfileRepository(),
      );
      addTearDown(controller.dispose);

      await expectLater(
        controller.signIn(email: 'passenger@example.com', password: 'wrong'),
        throwsA(isA<AppException>()),
      );

      expect(controller.isSignedIn, isFalse);
    });

    test('registration reports success when the profile is written', () async {
      final profiles = FakeProfileRepository();
      final controller = AuthController(
        authService: FakeAuthService(),
        profileRepository: profiles,
      );
      addTearDown(controller.dispose);

      final result = await controller.register(
        fullName: 'Aisha Sani',
        email: 'aisha@example.com',
        password: 'secret123',
      );

      expect(result, RegisterResult.success);
      expect(profiles.profile?.fullName, 'Aisha Sani');
      expect(controller.isSignedIn, isTrue);
    });

    test('registration signs out when the profile cannot be written', () async {
      final auth = FakeAuthService();
      final controller = AuthController(
        authService: auth,
        profileRepository: FakeProfileRepository(failCreate: true),
      );
      addTearDown(controller.dispose);

      final result = await controller.register(
        fullName: 'Aisha Sani',
        email: 'aisha@example.com',
        password: 'secret123',
      );

      expect(result, RegisterResult.profileIncomplete);
      expect(auth.signOutCount, 1);
      expect(controller.isSignedIn, isFalse);
    });

    test('account deletion removes the profile before the account', () async {
      final auth = FakeAuthService(user: testUser);
      final profiles = FakeProfileRepository(profile: testProfile);
      final controller = AuthController(
        authService: auth,
        profileRepository: profiles,
        initialUser: testUser,
      );
      addTearDown(controller.dispose);

      await controller.deleteAccount();

      expect(profiles.deleteCalls, 1);
      expect(auth.signOutCount, 1);
    });

    test('account deletion requires a signed-in passenger', () async {
      final controller = AuthController(
        authService: FakeAuthService(),
        profileRepository: FakeProfileRepository(),
      );
      addTearDown(controller.dispose);

      await expectLater(
        controller.deleteAccount(),
        throwsA(isA<AppException>()),
      );
    });
  });
}
