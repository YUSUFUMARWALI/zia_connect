import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/admin/models/staff_role.dart';
import 'package:zia_connect/admin/services/staff_auth_service.dart';

void main() {
  group('StaffRole.rolesFromClaims', () {
    test('reads a roles list', () {
      final roles = StaffRole.rolesFromClaims({
        'roles': ['airport_admin', 'auditor'],
      });

      expect(roles, {StaffRole.airportAdmin, StaffRole.auditor});
    });

    test('reads a comma separated string', () {
      final roles = StaffRole.rolesFromClaims({
        'roles': 'content_manager, flight_operations',
      });

      expect(roles, {StaffRole.contentManager, StaffRole.flightOperations});
    });

    test('ignores unknown role names', () {
      final roles = StaffRole.rolesFromClaims({
        'roles': ['super_admin', 'root', ''],
      });

      expect(roles, {StaffRole.superAdmin});
    });

    test('a passenger role gives no staff access', () {
      final roles = StaffRole.rolesFromClaims({'roles': ['passenger']});

      expect(roles, isEmpty);
    });

    test('the Part 1 staff claim gives no dashboard role', () {
      final roles = StaffRole.rolesFromClaims({'role': 'staff'});

      expect(roles, isEmpty);
    });

    test('an empty token gives no role', () {
      expect(StaffRole.rolesFromClaims(const {}), isEmpty);
    });
  });

  group('permissions', () {
    test('flight operations can publish flights only', () {
      const roles = {StaffRole.flightOperations};

      expect(StaffRole.can(roles, StaffPermission.manageFlights), isTrue);
      expect(StaffRole.can(roles, StaffPermission.manageRequests), isFalse);
      expect(StaffRole.can(roles, StaffPermission.manageStaff), isFalse);
      expect(StaffRole.can(roles, StaffPermission.viewAudit), isFalse);
    });

    test('only the super administrator manages staff', () {
      for (final role in StaffRole.values) {
        expect(
          role.permissions.contains(StaffPermission.manageStaff),
          role == StaffRole.superAdmin,
          reason: role.claim,
        );
      }
    });

    test('the auditor cannot change records', () {
      const roles = {StaffRole.auditor};

      expect(StaffRole.can(roles, StaffPermission.viewDashboard), isTrue);
      expect(StaffRole.can(roles, StaffPermission.viewAudit), isTrue);
      expect(StaffRole.can(roles, StaffPermission.manageFlights), isFalse);
      expect(StaffRole.can(roles, StaffPermission.manageAnnouncements), isFalse);
      expect(StaffRole.can(roles, StaffPermission.manageRequests), isFalse);
      expect(StaffRole.can(roles, StaffPermission.manageContent), isFalse);
    });

    test('combined roles add their permissions', () {
      const roles = {StaffRole.passengerServices, StaffRole.contentManager};

      expect(StaffRole.can(roles, StaffPermission.manageRequests), isTrue);
      expect(StaffRole.can(roles, StaffPermission.manageAnnouncements), isTrue);
      expect(StaffRole.can(roles, StaffPermission.manageFlights), isFalse);
    });

    test('an empty role set has no permission', () {
      for (final permission in StaffPermission.values) {
        expect(StaffRole.can(const {}, permission), isFalse);
      }
    });
  });

  group('StaffAccount', () {
    test('is staff only with at least one role', () {
      const noRoles = StaffAccount(
        uid: 'u1',
        email: 'a@b.c',
        roles: {},
      );
      const withRole = StaffAccount(
        uid: 'u2',
        email: 's@b.c',
        roles: {StaffRole.contentManager},
      );

      expect(noRoles.isStaff, isFalse);
      expect(withRole.isStaff, isTrue);
      expect(withRole.can(StaffPermission.manageContent), isTrue);
      expect(withRole.roleSummary, 'Content Manager');
    });
  });
}
