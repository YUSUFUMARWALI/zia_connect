import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/admin/models/admin_resource.dart';
import 'package:zia_connect/admin/screens/admin_shell.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/core/theme/app_theme.dart';

import '../helpers/admin_fakes.dart';

Future<void> pumpShell(
  WidgetTester tester,
  FakeAdminRepository repository,
) async {
  tester.view.physicalSize = const Size(1400, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    AppLocalizationsScope(
      language: AppLanguage.english,
      child: MaterialApp(
        theme: AppTheme.light,
        home: AdminShell(
          account: testSuperAdmin,
          authService: FakeStaffAuthService(account: testSuperAdmin),
          repository: repository,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openFlights(WidgetTester tester) async {
  await tester.tap(find.text('Flight management').first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a full page hides the next arrow', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.flights: [
          for (var index = 0; index < 25; index++)
            testFlightRecord(id: 'flight-$index', number: 'ZIA$index'),
        ],
      },
    );

    await pumpShell(tester, repository);
    await openFlights(tester);

    expect(find.text('25 record(s) on page 1'), findsOneWidget);
    expect(find.textContaining('more available'), findsNothing);
    // A full last page has no pager, so there is no next arrow.
    expect(find.text('Page 1'), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('the next page shows the rest and goes back', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.flights: [
          for (var index = 0; index < 26; index++)
            testFlightRecord(id: 'flight-$index', number: 'ZIA$index'),
        ],
      },
    );

    await pumpShell(tester, repository);
    await openFlights(tester);

    expect(find.textContaining('more available'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    expect(find.text('Page 2'), findsOneWidget);
    expect(find.text('ZIA25'), findsOneWidget);
    expect(find.text('1 record(s) on page 2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();

    expect(find.text('Page 1'), findsOneWidget);
    expect(find.text('ZIA25'), findsNothing);
  });

  testWidgets('an empty page shows the empty state, not a blank table', (
    tester,
  ) async {
    await pumpShell(tester, FakeAdminRepository());
    await openFlights(tester);

    expect(find.text('No records yet'), findsOneWidget);
    expect(find.byType(DataTable), findsNothing);
  });

  testWidgets('two records with the same id both show', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.flights: [
          testFlightRecord(id: 'same-id', number: 'ZIA777'),
          testFlightRecord(id: 'same-id', number: 'ZIA777'),
        ],
      },
    );

    await pumpShell(tester, repository);
    await openFlights(tester);

    expect(find.text('2 record(s) on page 1'), findsOneWidget);
    expect(find.text('ZIA777'), findsNWidgets(2));
  });

  testWidgets('settings loads and saves the support contacts', (tester) async {
    final repository = FakeAdminRepository()
      ..supportConfig = {
        'phone': '08011111111',
        'emergencyPhone': '112',
        'email': 'help@zia.example',
        'address': 'Information desk',
        'verified': true,
      };

    await pumpShell(tester, repository);
    await tester.tap(find.widgetWithText(ListTile, 'Settings').first);
    await tester.pumpAndSettle();

    expect(find.text('Support contacts'), findsOneWidget);
    expect(find.text('08011111111'), findsOneWidget);
    expect(find.text('help@zia.example'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Airport phone'),
      '08099999999',
    );
    await tester.ensureVisible(find.text('Save contacts'));
    await tester.tap(find.text('Save contacts'));
    await tester.pumpAndSettle();

    expect(repository.supportSaveCount, 1);
    expect(repository.supportConfig['phone'], '08099999999');
    expect(
      repository.auditActions.contains('update:app_config'),
      isTrue,
    );
    expect(find.textContaining('Saved'), findsOneWidget);
  });
}
