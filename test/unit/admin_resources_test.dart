import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/admin/models/admin_resource.dart';
import 'package:zia_connect/admin/models/staff_role.dart';

void main() {
  group('AdminResource', () {
    test('arrivals and departures share flights with a fixed filter', () {
      expect(AdminResource.arrivals.collection, 'flights');
      expect(AdminResource.arrivals.fixedFilters, {'direction': 'arrivals'});
      expect(AdminResource.arrivals.createDefaults, {
        'direction': 'arrivals',
      });
      expect(AdminResource.departures.fixedFilters, {
        'direction': 'departures',
      });
    });

    test('passenger request resources are read-only', () {
      expect(AdminResource.accommodationRequests.readOnly, isTrue);
      expect(AdminResource.transportRequests.readOnly, isTrue);
      expect(AdminResource.lostFound.readOnly, isTrue);
      expect(AdminResource.accommodationRequests.canCreate, isFalse);
      expect(AdminResource.accommodationRequests.canChangeStatus, isTrue);
    });

    test('staff-published resources can be created', () {
      expect(AdminResource.flights.canCreate, isTrue);
      expect(AdminResource.flights.canDelete, isTrue);
      expect(AdminResource.announcements.publishField, 'publishedAt');
    });

    test('every resource has at least one list field', () {
      for (final resource in AdminResource.values) {
        expect(
          resource.listFields,
          isNotEmpty,
          reason: '${resource.name} has no list field',
        );
      }
    });
  });

  group('permission model', () {
    test('only the super administrator manages staff', () {
      for (final role in StaffRole.values) {
        final canManage = role.permissions.contains(
          StaffPermission.manageStaff,
        );
        expect(
          canManage,
          role == StaffRole.superAdmin,
          reason: '${role.label} manageStaff',
        );
      }
    });

    test('the auditor cannot change any content', () {
      expect(StaffRole.auditor.permissions, {
        StaffPermission.viewDashboard,
        StaffPermission.viewAudit,
      });
    });

    test('content roles cannot touch passenger requests', () {
      expect(
        StaffRole.can({StaffRole.contentManager}, StaffPermission.manageRequests),
        isFalse,
      );
      expect(
        StaffRole.can(
          {StaffRole.contentManager},
          StaffPermission.manageAnnouncements,
        ),
        isTrue,
      );
    });

    test('resource permissions match the role matrix', () {
      // Operations manager manages flights and requests, not announcements.
      expect(
        StaffRole.can(
          {StaffRole.operationsManager},
          AdminResource.flights.writePermission,
        ),
        isTrue,
      );
      expect(
        StaffRole.can(
          {StaffRole.operationsManager},
          AdminResource.announcements.writePermission,
        ),
        isFalse,
      );
      expect(
        StaffRole.can(
          {StaffRole.passengerServices},
          AdminResource.lostFound.writePermission,
        ),
        isTrue,
      );
      expect(
        StaffRole.can(
          {StaffRole.flightOperations},
          AdminResource.lostFound.writePermission,
        ),
        isFalse,
      );
    });
  });
}
