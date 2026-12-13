import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/admin/repositories/admin_repository.dart';
import 'package:zia_connect/admin/screens/admin_gate.dart';
import 'package:zia_connect/admin/services/staff_auth_service.dart';
import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/core/theme/app_theme.dart';

import '../helpers/admin_fakes.dart';

Future<void> pumpAdmin(
  WidgetTester tester, {
  required FakeStaffAuthService auth,
  FakeAdminRepository? repository,
}) async {
  addTearDown(auth.dispose);
  await tester.pumpWidget(
    AppLocalizationsScope(
      language: AppLanguage.english,
      child: MaterialApp(
        theme: AppTheme.light,
        home: AdminGate(
          authService: auth,
          repository: repository ?? FakeAdminRepository(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the staff login when signed out', (tester) async {
    final auth = FakeStaffAuthService();

    await pumpAdmin(tester, auth: auth);

    expect(find.text('Sign in with your staff account. Passenger accounts '
        'cannot open this dashboard.'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('shows counts for a staff account', (tester) async {
    tester.view.physicalSize = const Size(1400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = FakeStaffAuthService(account: testStaff);
    final repository = FakeAdminRepository(
      overview: const AdminOverview(
        flights: 3,
        announcements: 2,
        accommodationRequests: 1,
        transportRequests: 4,
        lostFoundReports: 0,
        hotels: 2,
        transportProviders: 1,
      ),
    );

    await pumpAdmin(tester, auth: auth, repository: repository);

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(repository.loadCount, 1);
  });

  testWidgets('denies access when the token has no staff role', (tester) async {
    final auth = FakeStaffAuthService(
      account: const StaffAccount(uid: 'u', email: 'p@x.y', roles: {}),
    );

    await pumpAdmin(tester, auth: auth);

    expect(find.text('No staff access'), findsOneWidget);
    expect(find.text('Overview'), findsNothing);
  });

  testWidgets('shows the error state when the overview fails', (tester) async {
    final auth = FakeStaffAuthService(account: testStaff);
    final repository = FakeAdminRepository(
      error: const AppException(AppErrorKind.permissionDenied),
    );

    await pumpAdmin(tester, auth: auth, repository: repository);

    expect(
      find.textContaining('You do not have permission'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
