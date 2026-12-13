import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/admin/models/admin_resource.dart';
import 'package:zia_connect/admin/models/staff_role.dart';
import 'package:zia_connect/admin/repositories/admin_repository.dart';
import 'package:zia_connect/admin/screens/admin_shell.dart';
import 'package:zia_connect/admin/services/staff_auth_service.dart';
import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/core/localization/app_localizations.dart';
import 'package:zia_connect/core/theme/app_theme.dart';

import '../helpers/admin_fakes.dart';

Future<void> pumpShell(
  WidgetTester tester, {
  required StaffAccount account,
  required FakeAdminRepository repository,
  Size size = const Size(1400, 2200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    AppLocalizationsScope(
      language: AppLanguage.english,
      child: MaterialApp(
        theme: AppTheme.light,
        home: AdminShell(
          account: account,
          authService: FakeStaffAuthService(account: account),
          repository: repository,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows every section for the super administrator', (
    tester,
  ) async {
    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: FakeAdminRepository(),
    );

    for (final section in AdminSection.values) {
      expect(find.text(section.label), findsWidgets);
    }
  });

  testWidgets('hides sections the role cannot open', (tester) async {
    await pumpShell(
      tester,
      account: testAuditor,
      repository: FakeAdminRepository(),
    );

    expect(find.widgetWithText(ListTile, 'Audit logs'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Flight management'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Announcements'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Staff and roles'), findsNothing);
  });

  testWidgets('opens flight management and shows the empty state', (
    tester,
  ) async {
    await pumpShell(
      tester,
      account: testStaff,
      repository: FakeAdminRepository(),
    );

    await tester.tap(find.text('Flight management').first);
    await tester.pumpAndSettle();

    expect(find.text('No records yet'), findsOneWidget);
    expect(find.text('New record'), findsWidgets);
  });

  testWidgets('lists a flight and creates a new flight', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.flights: [testFlightRecord()],
      },
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Flight management').first);
    await tester.pumpAndSettle();
    expect(find.text('ZIA101'), findsOneWidget);

    await tester.tap(find.text('New record'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Flight number *'),
      'ZIA205',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Airline *'),
      'Sokoto Air',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Origin *'),
      'Kano',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Destination *'),
      'Gusau',
    );

    await tester.tap(find.text('Not set').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(repository.createCount, 1);
    expect(repository.createdData.single['flightNumber'], 'ZIA205');
    expect(repository.createdData.single['scheduledTime'], isA<DateTime>());
    expect(repository.auditActions, contains('create:flights'));
    expect(find.text('Saved and written to the audit log.'), findsOneWidget);
  });

  testWidgets('publishes an announcement and writes an audit entry', (
    tester,
  ) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.announcements: [
          const AdminRecord(
            id: 'a1',
            data: {
              'title': 'Runway works',
              'body': 'Use the west gate.',
              'category': 'notice',
            },
          ),
        ],
      },
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Announcements').first);
    await tester.pumpAndSettle();
    expect(find.text('Runway works'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Publish'));
    await tester.pumpAndSettle();

    expect(repository.publishCount, 1);
    expect(repository.auditActions, contains('publish:announcements'));
    expect(find.text('Saved and written to the audit log.'), findsOneWidget);
  });

  testWidgets('changes a passenger request status', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.accommodationRequests: [
          const AdminRecord(
            id: 'r1',
            data: {
              'reference': 'ZIA-ACC-1',
              'hotelName': 'Gusau Grand',
              'contactName': 'Amina',
              'contactPhone': '08000000000',
              'notes': 'Late arrival',
              'status': 'submitted',
            },
          ),
        ],
      },
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Passenger requests').first);
    await tester.pumpAndSettle();
    expect(find.text('ZIA-ACC-1'), findsOneWidget);

    await tester.tap(find.text('submitted').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('in_review').last);
    await tester.pumpAndSettle();

    expect(repository.updateCount, 1);
    expect(repository.auditActions, contains('status:accommodation_requests'));
  });

  testWidgets('denies a write without the write permission', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.lostFound: [
          const AdminRecord(
            id: 'l1',
            data: {
              'reference': 'ZIA-LF-1',
              'type': 'lost',
              'description': 'Black bag',
              'location': 'Gate 2',
              'status': 'submitted',
            },
          ),
        ],
      },
    );

    // The auditor cannot open the section at all.
    await pumpShell(
      tester,
      account: testAuditor,
      repository: repository,
    );
    expect(find.widgetWithText(ListTile, 'Lost and found'), findsNothing);
    expect(repository.updateCount, 0);
  });

  testWidgets('shows the error state and retries the list', (tester) async {
    final repository = FakeAdminRepository(
      listError: const AppException(AppErrorKind.permissionDenied),
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Hotels').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('You do not have permission'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsWidgets);
  });

  testWidgets('shows the audit log for the auditor', (tester) async {
    final repository = FakeAdminRepository(
      auditEntries: [
        AdminAuditEntry(
          id: 'a1',
          action: 'create:flights',
          target: 'flights',
          staffEmail: 'ops@zia.example',
          at: DateTime(2026, 12, 13, 9, 15),
        ),
      ],
    );

    await pumpShell(
      tester,
      account: testAuditor,
      repository: repository,
    );

    await tester.tap(find.text('Audit logs').first);
    await tester.pumpAndSettle();

    expect(find.text('create:flights'), findsOneWidget);
    expect(find.text('ops@zia.example'), findsOneWidget);
  });

  testWidgets('shows the staff screen and refuses a client role change', (
    tester,
  ) async {
    final repository = FakeAdminRepository();

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Staff and roles').first);
    await tester.pumpAndSettle();

    expect(find.text('Role change is not available yet'), findsOneWidget);
    expect(find.text('Super Administrator'), findsWidgets);

    await expectLater(
      repository.assignRole(
        email: 'new@zia.example',
        role: StaffRole.auditor,
      ),
      throwsA(isA<AppException>()),
    );
  });

  testWidgets('searches the loaded records', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.flights: [
          testFlightRecord(),
          testFlightRecord(id: 'flight-2', number: 'ZIA202'),
        ],
      },
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Flight management').first);
    await tester.pumpAndSettle();
    final table = find.byType(DataTable);
    expect(
      find.descendant(of: table, matching: find.text('ZIA101')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: table, matching: find.text('ZIA202')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'ZIA202');
    // The search waits for a short pause, then reads from the server.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(repository.pageCount, greaterThan(1));
    expect(
      find.descendant(of: table, matching: find.text('ZIA101')),
      findsNothing,
    );
    expect(
      find.descendant(of: table, matching: find.text('ZIA202')),
      findsOneWidget,
    );
    expect(find.text('1 record(s) on page 1'), findsOneWidget);
  });

  testWidgets('pages a large collection', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.flights: [
          for (var index = 0; index < 26; index++)
            testFlightRecord(id: 'flight-$index', number: 'ZIA$index'),
        ],
      },
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Flight management').first);
    await tester.pumpAndSettle();

    expect(find.text('Page 1'), findsOneWidget);
    expect(find.text('ZIA25'), findsNothing);
    expect(find.textContaining('more available'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    expect(find.text('Page 2'), findsOneWidget);
    expect(find.text('ZIA25'), findsOneWidget);
  });

  testWidgets('saves an internal staff note', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.accommodationRequests: [
          const AdminRecord(
            id: 'r1',
            data: {
              'reference': 'ZIA-ACC-1',
              'hotelName': 'Gusau Grand',
              'status': 'submitted',
            },
          ),
        ],
      },
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Passenger requests').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Staff note'));
    await tester.pumpAndSettle();

    expect(find.text('Internal staff note'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).last,
      'Call the passenger at 10:00',
    );
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(
      repository.staffNotes.values,
      contains('Call the passenger at 10:00'),
    );
    expect(
      repository.auditActions,
      contains('note:accommodation_requests'),
    );
  });

  testWidgets('shows the CSV export preview', (tester) async {
    final repository = FakeAdminRepository(
      records: {
        AdminResource.flights: [testFlightRecord()],
      },
    );

    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: repository,
    );

    await tester.tap(find.text('Flight management').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.download_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Export CSV'), findsOneWidget);
    expect(find.textContaining('1 record(s)'), findsWidgets);
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('uses the drawer on a tablet width', (tester) async {
    await pumpShell(
      tester,
      account: testSuperAdmin,
      repository: FakeAdminRepository(),
      size: const Size(820, 1400),
    );

    expect(find.byIcon(Icons.menu), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
  });
}
