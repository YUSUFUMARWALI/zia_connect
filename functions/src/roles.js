// Staff role rules for the trusted backend.
//
// This module has no Firebase dependency, so the logic can be tested offline
// with `node --test`. The callable function in `index.js` uses it and then
// writes the custom claim with the Admin SDK.
//
// A role is only ever set on the server. A client cannot grant a role, and a
// caller cannot change their own role.

const STAFF_ROLES = [
  'super_admin',
  'airport_admin',
  'operations_manager',
  'flight_operations',
  'passenger_services',
  'content_manager',
  'auditor',
];

const ROLE_PERMISSIONS = {
  super_admin: [
    'viewDashboard',
    'manageFlights',
    'manageAnnouncements',
    'manageRequests',
    'manageContent',
    'manageStaff',
    'viewAudit',
  ],
  airport_admin: [
    'viewDashboard',
    'manageFlights',
    'manageAnnouncements',
    'manageRequests',
    'manageContent',
    'viewAudit',
  ],
  operations_manager: ['viewDashboard', 'manageFlights', 'manageRequests'],
  flight_operations: ['viewDashboard', 'manageFlights'],
  passenger_services: ['viewDashboard', 'manageRequests'],
  content_manager: [
    'viewDashboard',
    'manageAnnouncements',
    'manageContent',
  ],
  auditor: ['viewDashboard', 'viewAudit'],
};

/** Reads a role claim in the shapes the dashboard accepts. */
function normaliseRoles(claim) {
  if (Array.isArray(claim)) {
    return claim.filter((role) => typeof role === 'string');
  }
  if (typeof claim === 'string') {
    return claim.split(',').map((role) => role.trim());
  }
  return [];
}

function isValidRole(role) {
  return STAFF_ROLES.includes(role);
}

function permissionsOf(roles) {
  const result = new Set();
  for (const role of roles) {
    for (const permission of ROLE_PERMISSIONS[role] ?? []) {
      result.add(permission);
    }
  }
  return [...result];
}

function can(roles, permission) {
  return permissionsOf(roles).includes(permission);
}

/**
 * Plans one role change. It does not write anything.
 *
 * @returns {{ok: boolean, error?: string, claims?: object}}
 */
function assignRolePlan({
  callerUid,
  callerRoles,
  targetUid,
  requestedRole,
  existingClaims = {},
}) {
  if (!callerUid) return { ok: false, error: 'unauthenticated' };
  if (!targetUid) return { ok: false, error: 'target-required' };
  if (!isValidRole(requestedRole)) return { ok: false, error: 'unknown-role' };

  const roles = normaliseRoles(callerRoles);
  if (!can(roles, 'manageStaff')) {
    return { ok: false, error: 'permission-denied' };
  }

  if (targetUid === callerUid) {
    return { ok: false, error: 'self-change' };
  }

  // Keep every other claim. A role change must not clear a verification flag
  // or another trusted claim.
  const claims = { ...existingClaims, roles: [requestedRole] };
  return { ok: true, claims };
}

/** Plans the removal of every staff role from an account. */
function revokeRolePlan({ callerUid, callerRoles, targetUid, existingClaims = {} }) {
  if (!callerUid) return { ok: false, error: 'unauthenticated' };
  if (!targetUid) return { ok: false, error: 'target-required' };

  const roles = normaliseRoles(callerRoles);
  if (!can(roles, 'manageStaff')) {
    return { ok: false, error: 'permission-denied' };
  }
  if (targetUid === callerUid) {
    return { ok: false, error: 'self-change' };
  }

  const claims = { ...existingClaims, roles: [] };
  return { ok: true, claims };
}

module.exports = {
  STAFF_ROLES,
  ROLE_PERMISSIONS,
  normaliseRoles,
  isValidRole,
  permissionsOf,
  can,
  assignRolePlan,
  revokeRolePlan,
};
