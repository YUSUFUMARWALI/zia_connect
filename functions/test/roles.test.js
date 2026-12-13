// Offline tests for the trusted role logic. No Firebase and no emulator.
// Run: node --test functions/test

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  STAFF_ROLES,
  normaliseRoles,
  permissionsOf,
  can,
  assignRolePlan,
  revokeRolePlan,
} = require('../src/roles');

test('accepted claim shapes', () => {
  assert.deepEqual(normaliseRoles(['super_admin']), ['super_admin']);
  assert.deepEqual(normaliseRoles('super_admin, auditor'), [
    'super_admin',
    'auditor',
  ]);
  assert.deepEqual(normaliseRoles(undefined), []);
  assert.deepEqual(normaliseRoles(42), []);
});

test('only the super administrator manages staff', () => {
  for (const role of STAFF_ROLES) {
    assert.equal(
      can([role], 'manageStaff'),
      role === 'super_admin',
      `${role} manageStaff`,
    );
  }
});

test('the auditor has read-only permissions', () => {
  assert.deepEqual(permissionsOf(['auditor']), ['viewDashboard', 'viewAudit']);
});

test('a super administrator can assign a known role', () => {
  const plan = assignRolePlan({
    callerUid: 'admin-1',
    callerRoles: ['super_admin'],
    targetUid: 'user-2',
    requestedRole: 'content_manager',
    existingClaims: { email_verified: true },
  });

  assert.equal(plan.ok, true);
  assert.deepEqual(plan.claims.roles, ['content_manager']);
  // Other claims are kept.
  assert.equal(plan.claims.email_verified, true);
});

test('a role the model does not know is refused', () => {
  const plan = assignRolePlan({
    callerUid: 'admin-1',
    callerRoles: ['super_admin'],
    targetUid: 'user-2',
    requestedRole: 'root',
  });
  assert.deepEqual(plan, { ok: false, error: 'unknown-role' });
});

test('a staff member without manageStaff cannot assign a role', () => {
  const plan = assignRolePlan({
    callerUid: 'staff-1',
    callerRoles: ['airport_admin'],
    targetUid: 'user-2',
    requestedRole: 'super_admin',
  });
  assert.deepEqual(plan, { ok: false, error: 'permission-denied' });
});

test('a caller cannot change their own role', () => {
  const plan = assignRolePlan({
    callerUid: 'admin-1',
    callerRoles: ['super_admin'],
    targetUid: 'admin-1',
    requestedRole: 'super_admin',
  });
  assert.deepEqual(plan, { ok: false, error: 'self-change' });
});

test('a signed-out caller is refused', () => {
  const plan = assignRolePlan({
    callerUid: null,
    callerRoles: [],
    targetUid: 'user-2',
    requestedRole: 'auditor',
  });
  assert.deepEqual(plan, { ok: false, error: 'unauthenticated' });
});

test('revoke clears the roles and keeps other claims', () => {
  const plan = revokeRolePlan({
    callerUid: 'admin-1',
    callerRoles: ['super_admin'],
    targetUid: 'user-2',
    existingClaims: { email_verified: true, roles: ['auditor'] },
  });

  assert.equal(plan.ok, true);
  assert.deepEqual(plan.claims.roles, []);
  assert.equal(plan.claims.email_verified, true);
});
