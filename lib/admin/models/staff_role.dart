/// Staff roles and permissions for the ZIA Connect administration dashboard.
///
/// Roles come from the signed-in account's custom claim. The claim is set by
/// trusted backend code with the Admin SDK (`setCustomUserClaims`). A value
/// sent from the Flutter client is never trusted.
///
/// The claim shape is `roles: ['super_admin']`, or a single `role: 'staff'`
/// for the Part 1 passenger rules. A `role: 'staff'` claim alone gives no
/// dashboard permission, because it does not name a job role.
library;

/// One privileged capability in the dashboard.
enum StaffPermission {
  viewDashboard,
  manageFlights,
  manageAnnouncements,
  manageRequests,
  manageContent,
  manageStaff,
  viewAudit,
}

/// Job roles used by Zamfara International Airport staff.
enum StaffRole {
  superAdmin(
    claim: 'super_admin',
    label: 'Super Administrator',
    permissions: {
      StaffPermission.viewDashboard,
      StaffPermission.manageFlights,
      StaffPermission.manageAnnouncements,
      StaffPermission.manageRequests,
      StaffPermission.manageContent,
      StaffPermission.manageStaff,
      StaffPermission.viewAudit,
    },
  ),
  airportAdmin(
    claim: 'airport_admin',
    label: 'Airport Administrator',
    permissions: {
      StaffPermission.viewDashboard,
      StaffPermission.manageFlights,
      StaffPermission.manageAnnouncements,
      StaffPermission.manageRequests,
      StaffPermission.manageContent,
      StaffPermission.viewAudit,
    },
  ),
  operationsManager(
    claim: 'operations_manager',
    label: 'Operations Manager',
    permissions: {
      StaffPermission.viewDashboard,
      StaffPermission.manageFlights,
      StaffPermission.manageRequests,
    },
  ),
  flightOperations(
    claim: 'flight_operations',
    label: 'Flight Operations Staff',
    permissions: {
      StaffPermission.viewDashboard,
      StaffPermission.manageFlights,
    },
  ),
  passengerServices(
    claim: 'passenger_services',
    label: 'Passenger Services Staff',
    permissions: {
      StaffPermission.viewDashboard,
      StaffPermission.manageRequests,
    },
  ),
  contentManager(
    claim: 'content_manager',
    label: 'Content Manager',
    permissions: {
      StaffPermission.viewDashboard,
      StaffPermission.manageAnnouncements,
      StaffPermission.manageContent,
    },
  ),
  auditor(
    claim: 'auditor',
    label: 'Read-only Auditor',
    permissions: {
      StaffPermission.viewDashboard,
      StaffPermission.viewAudit,
    },
  );

  const StaffRole({
    required this.claim,
    required this.label,
    required this.permissions,
  });

  /// The value used in the custom claim.
  final String claim;

  /// Human-readable role name for the dashboard.
  final String label;

  /// Capabilities of this role. Least privilege by default.
  final Set<StaffPermission> permissions;

  static StaffRole? fromClaim(String? value) {
    if (value == null) return null;
    for (final role in StaffRole.values) {
      if (role.claim == value) return role;
    }
    return null;
  }

  /// Reads the role list from the account token claims.
  ///
  /// Accepts `roles: ['super_admin']` and also a comma-separated `roles`
  /// string. Unknown values are ignored, so a typo cannot grant access.
  static Set<StaffRole> rolesFromClaims(Map<String, dynamic> claims) {
    final raw = claims['roles'] ?? claims['staffRoles'];
    final values = <String>[];

    if (raw is Iterable) {
      for (final item in raw) {
        if (item is String) values.add(item);
      }
    } else if (raw is String) {
      values.addAll(raw.split(','));
    } else if (claims['role'] is String) {
      values.add(claims['role'] as String);
    }

    final roles = <StaffRole>{};
    for (final value in values) {
      final role = fromClaim(value.trim());
      if (role != null) roles.add(role);
    }
    return roles;
  }

  /// True when at least one role grants the capability.
  static bool can(
    Set<StaffRole> roles,
    StaffPermission permission,
  ) {
    for (final role in roles) {
      if (role.permissions.contains(permission)) return true;
    }
    return false;
  }
}
