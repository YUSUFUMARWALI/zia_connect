// ZIA Connect - Firestore security rules tests.
//
// Runs against the local Firestore emulator with the real `firestore.rules`.
// No npm packages are needed: it uses Node's built-in fetch and crypto-free
// unsigned JWTs, which the emulator accepts.
//
// Start the emulator first (separate terminal):
//   firebase emulators:start --only firestore --project demo-zia-rules
// Then run:
//   node tool/security/rules_test.mjs
//
// Nothing is deployed. Nothing touches the real project.

const PROJECT = process.env.RULES_TEST_PROJECT ?? 'demo-zia-rules';
const PORT = process.env.FIRESTORE_EMULATOR_PORT ?? '8080';
const HOST = process.env.FIRESTORE_EMULATOR_HOST ?? `127.0.0.1:${PORT}`;
const BASE = `http://${HOST}/v1/projects/${PROJECT}/databases/(default)/documents`;
const DOC_PREFIX = `projects/${PROJECT}/databases/(default)/documents`;

const b64 = (value) => Buffer.from(JSON.stringify(value)).toString('base64url');

function token(uid, claims = {}) {
  const now = Math.floor(Date.now() / 1000);
  const payload = {
    iss: `https://securetoken.google.com/${PROJECT}`,
    aud: PROJECT,
    iat: now,
    exp: now + 3600,
    auth_time: now,
    sub: uid,
    user_id: uid,
    firebase: { identities: {}, sign_in_provider: 'password' },
    ...claims,
  };
  const header = b64({ alg: 'HS256', typ: 'JWT' });
  const body = b64(payload);
  return `${header}.${body}.${b64('signature')}`;
}

async function call(path, { method = 'GET', as = null, body } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (as === 'admin') headers.Authorization = 'Bearer owner';
  else if (as) headers.Authorization = `Bearer ${token(as.uid, as.claims ?? {})}`;

  const response = await fetch(`${BASE}${path}`, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  return { status: response.status, text };
}

const S = (value) => ({ stringValue: value });
const I = (value) => ({ integerValue: String(value) });
const B = (value) => ({ booleanValue: value });
const T = (value) => ({ timestampValue: value });

async function seed(path, fields, as = 'admin') {
  const index = path.lastIndexOf('/');
  const collection = path.slice(0, index);
  const id = path.slice(index + 1);
  const mask = Object.keys(fields)
    .map((field) => `updateMask.fieldPaths=${field}`)
    .join('&');
  const response = await call(`/${collection}/${id}?${mask}`, {
    method: 'PATCH',
    as,
    body: { fields },
  });
  if (response.status !== 200) {
    throw new Error(`seed failed for ${path}: ${response.status} ${response.text}`);
  }
}

// Create a document with server timestamps, which is what the app does.
async function createWithServerTime(path, fields, as, transforms = ['createdAt', 'updatedAt']) {
  return call(':commit', {
    method: 'POST',
    as,
    body: {
      writes: [
        {
          update: { name: `${DOC_PREFIX}/${path}`, fields },
          updateTransforms: transforms.map((fieldPath) => ({
            fieldPath,
            setToServerValue: 'REQUEST_TIME',
          })),
        },
      ],
    },
  });
}

async function patch(path, fields, as) {
  const mask = Object.keys(fields)
    .map((field) => `updateMask.fieldPaths=${field}`)
    .join('&');
  return call(`/${path}?${mask}`, {
    method: 'PATCH',
    as,
    body: { fields },
  });
}

const results = [];

function record(name, response, allowed) {
  const ok = allowed ? response.status < 300 : response.status === 403;
  results.push({ name, ok, status: response.status, allowed });
  const label = ok ? 'PASS' : 'FAIL';
  const expected = allowed ? 'allowed' : 'denied';
  console.log(`${label}  ${name}  (expected ${expected}, got ${response.status})`);
  if (!ok) console.log(`      body: ${response.text.slice(0, 300)}`);
}

const allow = (name, response) => record(name, response, true);
const deny = (name, response) => record(name, response, false);

const userFields = (uid, role = 'passenger', emailVerified = true) => ({
  uid: S(uid),
  fullName: S(`Passenger ${uid}`),
  email: S(`${uid}@example.com`),
  phone: S('08011111111'),
  role: S(role),
  photoUrl: S(''),
  emailVerified: B(emailVerified),
  createdAt: T('2026-12-01T00:00:00Z'),
  updatedAt: T('2026-12-01T00:00:00Z'),
});

const requestFields = (ownerUid, status = 'submitted') => ({
  ownerUid: S(ownerUid),
  reference: S('ACC-TEST01'),
  status: S(status),
  hotelId: S('hotel-1'),
  hotelName: S('Airport View Hotel'),
  checkIn: T('2027-01-10T00:00:00Z'),
  checkOut: T('2027-01-12T00:00:00Z'),
  rooms: I(1),
  guests: I(2),
  contactName: S('Passenger A'),
  contactPhone: S('08011111111'),
  contactEmail: S('a@example.com'),
  notes: S(''),
});

async function main() {
  const passengerA = { uid: 'uid-a' };
  const passengerB = { uid: 'uid-b' };
  // Full staff account: the Part 1 claim and the Part 2 role claims.
  const staff = {
    uid: 'staff-1',
    claims: { role: 'staff', roles: ['super_admin'] },
  };
  const staffWithoutClaim = { uid: 'staff-2' };
  const flightOps = { uid: 'fo-1', claims: { roles: ['flight_operations'] } };
  const contentManager = { uid: 'cm-1', claims: { roles: ['content_manager'] } };
  const passengerServices = {
    uid: 'ps-1',
    claims: { roles: ['passenger_services'] },
  };
  const auditor = { uid: 'au-1', claims: { roles: ['auditor'] } };
  const legacyStaff = { uid: 'legacy-1', claims: { role: 'staff' } };

  // Start from a clean database so the run is repeatable.
  const reset = await fetch(`http://${HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`, {
    method: 'DELETE',
  });
  if (!reset.ok) throw new Error(`reset failed: ${reset.status}`);

  // Seed data with the emulator owner token, which bypasses rules.
  await seed('users/uid-a', userFields('uid-a'));
  await seed('users/uid-b', userFields('uid-b'));
  await seed('flights/f1', {
    airline: S('Air Peace'),
    flightNumber: S('P4712'),
    status: S('scheduled'),
  });
  await seed('announcements/a1', { title: S('Welcome'), body: S('Test') });
  await seed('app_config/support', { contactPhone: S('08011111111') });
  await seed('accommodation_requests/req-a', requestFields('uid-a'));
  await seed('lost_found_reports/report-a', {
    ownerUid: S('uid-a'),
    reference: S('LF-TEST01'),
    type: S('lost'),
    category: S('bag'),
    description: S('Black bag with a blue tag'),
    location: S('Departure hall'),
    incidentDate: T('2026-12-01T00:00:00Z'),
    contactName: S('Passenger A'),
    contactPhone: S('08011111111'),
    contactEmail: S('a@example.com'),
    status: S('submitted'),
  });
  await seed('users/uid-b/devices/tok-b', { platform: S('android') });
  await seed('users/uid-b/announcement_reads/a1', { readAt: T('2026-12-01T00:00:00Z') });

  // --- Signed out
  deny('signed out cannot read flights', await call('/flights/f1'));
  deny('signed out cannot list flights', await call('/flights'));
  deny('signed out cannot create a user profile',
    await createWithServerTime('users/uid-z', userFields('uid-z', 'passenger', false), null));

  // --- Profiles
  allow('passenger reads own profile', await call('/users/uid-a', { as: passengerA }));
  deny('passenger cannot read another profile', await call('/users/uid-b', { as: passengerA }));
  allow('passenger creates own profile',
    await createWithServerTime('users/uid-c', userFields('uid-c', 'passenger', false), { uid: 'uid-c' }));
  deny('passenger cannot create a profile with staff role',
    await createWithServerTime('users/uid-d', userFields('uid-d', 'staff', false), { uid: 'uid-d' }));
  deny('passenger cannot create a profile for another uid',
    await createWithServerTime('users/uid-e', userFields('uid-e', 'passenger', false), passengerB));
  allow('passenger updates own phone',
    await patch('users/uid-a', { phone: S('08099999999'), updatedAt: T('2026-12-02T00:00:00Z') }, passengerA));
  deny('passenger cannot change own role to staff',
    await patch('users/uid-a', { role: S('staff') }, passengerA));
  deny('passenger cannot change own email',
    await patch('users/uid-a', { email: S('attacker@example.com') }, passengerA));
  deny('passenger cannot update another profile',
    await patch('users/uid-b', { phone: S('08000000000') }, passengerA));
  allow('staff reads a passenger profile', await call('/users/uid-b', { as: staff }));

  // --- Verified passenger creation and profile recovery
  const verified = { uid: 'uid-v', claims: { email_verified: true } };
  const unverified = { uid: 'uid-u', claims: { email_verified: false } };
  allow('verified passenger creates own profile',
    await createWithServerTime('users/uid-v', userFields('uid-v', 'passenger', true), verified));
  deny('unverified passenger cannot claim a verified profile',
    await createWithServerTime('users/uid-u', userFields('uid-u', 'passenger', true), unverified));
  allow('verified passenger repairs an existing profile',
    await patch('users/uid-v', { fullName: S('Passenger V Updated') }, verified));
  allow('passenger reads the profile back after repair',
    await call('/users/uid-v', { as: verified }));
  deny('passenger cannot add an unknown field on create',
    await createWithServerTime('users/uid-w',
      { ...userFields('uid-w', 'passenger', false), isAdmin: B(true) }, { uid: 'uid-w' }));
  deny('passenger cannot add an unknown field on update',
    await patch('users/uid-v', { isAdmin: B(true) }, verified));
  deny('passenger cannot change the stored verification state',
    await patch('users/uid-v', { emailVerified: B(false) }, verified));
  deny('passenger cannot create a profile for another passenger',
    await createWithServerTime('users/uid-x', userFields('uid-x', 'passenger', false), verified));

  // --- Staff-published data
  allow('passenger reads flights', await call('/flights/f1', { as: passengerA }));
  allow('passenger reads announcements', await call('/announcements/a1', { as: passengerA }));
  allow('passenger reads support config', await call('/app_config/support', { as: passengerA }));
  deny('passenger cannot publish a flight',
    await createWithServerTime('flights/f2', { airline: S('Max Air') }, passengerA, []));
  deny('passenger cannot edit an announcement',
    await patch('announcements/a1', { title: S('Changed') }, passengerA));
  allow('staff publishes a flight',
    await createWithServerTime('flights/f3', { airline: S('Max Air') }, staff, []));
  deny('user without staff claim cannot publish a flight',
    await createWithServerTime('flights/f4', { airline: S('Max Air') }, staffWithoutClaim, []));

  // --- Private requests
  allow('passenger reads own accommodation request',
    await call('/accommodation_requests/req-a', { as: passengerA }));
  deny('another passenger cannot read that request',
    await call('/accommodation_requests/req-a', { as: passengerB }));
  deny('passenger cannot list another passenger request',
    await call('/accommodation_requests', { as: passengerB }));
  allow('passenger creates own accommodation request',
    await createWithServerTime('accommodation_requests/req-b', requestFields('uid-a'), passengerA));
  deny('passenger cannot create a pre-accepted request',
    await createWithServerTime('accommodation_requests/req-c',
      requestFields('uid-a', 'accepted'), passengerA));
  deny('passenger cannot create a request for another owner',
    await createWithServerTime('accommodation_requests/req-d', requestFields('uid-b'), passengerA));
  deny('passenger cannot create a request without a server timestamp',
    await createWithServerTime('accommodation_requests/req-e', requestFields('uid-a'), passengerA, []));
  deny('passenger cannot change own request status',
    await patch('accommodation_requests/req-a', { status: S('cancelled') }, passengerA));
  allow('staff updates request status',
    await patch('accommodation_requests/req-a', { status: S('in_review') }, staff));
  deny('staff cannot move a request to an unknown status',
    await patch('accommodation_requests/req-a', { status: S('hacked') }, staff));
  deny('passenger cannot delete own request',
    await call('/accommodation_requests/req-a', { method: 'DELETE', as: passengerA }));
  deny('passenger cannot delete another request',
    await call('/accommodation_requests/req-a', { method: 'DELETE', as: passengerB }));

  // --- Staff authorization on private records
  allow('staff reads another passenger request',
    await call('/accommodation_requests/req-a', { as: staff }));
  allow('staff reads a lost and found report',
    await call('/lost_found_reports/report-a', { as: staff }));
  allow('staff closes a lost and found report',
    await patch('lost_found_reports/report-a', { status: S('closed') }, staff));
  deny('staff cannot use an unknown lost and found status',
    await patch('lost_found_reports/report-a', { status: S('deleted') }, staff));
  deny('passenger cannot change own lost and found status',
    await patch('lost_found_reports/report-a', { status: S('matched') }, passengerA));
  deny('passenger cannot read another lost and found report',
    await call('/lost_found_reports/report-a', { as: passengerB }));
  deny('user without staff claim cannot read a private request',
    await call('/accommodation_requests/req-a', { as: staffWithoutClaim }));
  allow('staff creates a notification',
    await createWithServerTime('notifications/n2', { title: S('Gate change') }, staff, []));

  // --- Device tokens and read marks
  allow('passenger writes own device token',
    await createWithServerTime('users/uid-a/devices/tok-a',
      { platform: S('android') }, passengerA, []));
  deny('passenger cannot write another device token',
    await createWithServerTime('users/uid-b/devices/tok-x',
      { platform: S('android') }, passengerA, []));
  deny('passenger cannot read another device list',
    await call('/users/uid-b/devices', { as: passengerA }));
  deny('passenger cannot read another read marks',
    await call('/users/uid-b/announcement_reads/a1', { as: passengerA }));
  allow('passenger writes own read mark',
    await createWithServerTime('users/uid-a/announcement_reads/a1',
      { readAt: T('2026-12-03T00:00:00Z') }, passengerA, []));
  deny('passenger cannot delete another device token',
    await call('/users/uid-b/devices/tok-b', { method: 'DELETE', as: passengerA }));
  allow('passenger deletes own device token',
    await call('/users/uid-a/devices/tok-a', { method: 'DELETE', as: passengerA }));
  deny('passenger cannot write another read mark',
    await createWithServerTime('users/uid-b/announcement_reads/a2',
      { readAt: T('2026-12-03T00:00:00Z') }, passengerA, []));
  deny('unknown user subcollection stays closed',
    await createWithServerTime('users/uid-a/payments/p1', { amount: I(1) }, passengerA, []));

  // --- Role-based write permissions (Part 2)
  allow('flight operations publishes a flight',
    await createWithServerTime('flights/f5', { airline: S('Max Air') }, flightOps, []));
  deny('content manager cannot publish a flight',
    await createWithServerTime('flights/f6', { airline: S('Max Air') }, contentManager, []));
  allow('content manager publishes an announcement',
    await createWithServerTime('announcements/a2',
      { title: S('Runway works'), body: S('Use the west gate') }, contentManager, []));
  deny('flight operations cannot publish an announcement',
    await createWithServerTime('announcements/a3',
      { title: S('Fake'), body: S('Fake') }, flightOps, []));
  allow('content manager publishes a hotel',
    await createWithServerTime('hotels/h1', { name: S('Gusau Grand') }, contentManager, []));
  deny('flight operations cannot publish a hotel',
    await createWithServerTime('hotels/h2', { name: S('Fake Hotel') }, flightOps, []));
  allow('passenger services closes a lost and found report',
    await patch('lost_found_reports/report-a', { status: S('matched') }, passengerServices));
  deny('flight operations cannot change a request',
    await patch('accommodation_requests/req-a', { status: S('accepted') }, flightOps));
  deny('auditor cannot change a request',
    await patch('accommodation_requests/req-a', { status: S('completed') }, auditor));
  deny('legacy staff claim cannot publish a flight',
    await createWithServerTime('flights/f7', { airline: S('Max Air') }, legacyStaff, []));

  // --- Audit log
  const auditFields = (uid) => ({
    action: S('create:flights'),
    target: S('flights'),
    detail: S(''),
    staffUid: S(uid),
    staffEmail: S(`${uid}@zia.example`),
  });
  allow('super administrator writes an audit entry for self',
    await createWithServerTime('audit_logs/e1', auditFields('staff-1'), staff, ['at']));
  deny('staff cannot write an audit entry for another account',
    await createWithServerTime('audit_logs/e2', auditFields('someone-else'), staff, ['at']));
  deny('audit entry without a server timestamp is refused',
    await createWithServerTime('audit_logs/e3', auditFields('staff-1'), staff, []));
  deny('staff cannot change an audit entry',
    await patch('audit_logs/e1', { action: S('changed') }, staff));
  deny('staff cannot delete an audit entry',
    await call('/audit_logs/e1', { method: 'DELETE', as: staff }));
  deny('passenger cannot read the audit log',
    await call('/audit_logs/e1', { as: passengerA }));
  allow('auditor reads the audit log',
    await call('/audit_logs/e1', { as: auditor }));
  deny('auditor cannot write an audit entry',
    await createWithServerTime('audit_logs/e4', auditFields('au-1'), auditor, ['at']));
  deny('staff cannot grant a role through a client write',
    await createWithServerTime('staff_roles/uid-a',
      { roles: S('super_admin') }, legacyStaff, []));

  // --- Staff notes and status-only request changes
  const noteFields = (staffUid) => ({
    collection: S('accommodation_requests'),
    requestId: S('req-a'),
    note: S('Call the passenger at 10:00'),
    staffUid: S(staffUid),
    staffEmail: S('staff@zia.example'),
  });
  allow('staff writes an internal note',
    await createWithServerTime('staff_notes/accommodation_requests_req-a',
      noteFields('staff-1'), staff, ['updatedAt']));
  allow('staff reads an internal note',
    await call('/staff_notes/accommodation_requests_req-a', { as: staff }));
  deny('passenger cannot read an internal note',
    await call('/staff_notes/accommodation_requests_req-a', { as: passengerA }));
  deny('passenger cannot write an internal note',
    await createWithServerTime('staff_notes/x1',
      { ...noteFields('uid-a'), staffEmail: S('a@example.com') }, passengerA, ['updatedAt']));
  deny('staff cannot write a note for another account',
    await createWithServerTime('staff_notes/x2', noteFields('someone-else'), staff, ['updatedAt']));
  deny('staff cannot change a passenger contact detail',
    await patch('accommodation_requests/req-a', { contactPhone: S('08000000000') }, staff));
  deny('staff cannot take ownership of a request',
    await patch('accommodation_requests/req-a', { ownerUid: S('staff-1') }, staff));

  // --- Payments and QR passes are server-only
  await seed('payments/pay-a', {
    ownerUid: S('uid-a'),
    amountMinor: I(1250),
    currency: S('NGN'),
    status: S('pending'),
    idempotencyKey: S('idem-12345678'),
  });
  allow('passenger reads own payment',
    await call('/payments/pay-a', { as: passengerA }));
  deny('passenger cannot read another payment',
    await call('/payments/pay-a', { as: passengerB }));
  deny('passenger cannot mark a payment paid',
    await patch('payments/pay-a', { status: S('paid') }, passengerA));
  deny('staff cannot change a payment from a client',
    await patch('payments/pay-a', { status: S('paid') }, staff));
  deny('client cannot create a payment',
    await createWithServerTime('payments/pay-b', { ownerUid: S('uid-a') }, passengerA, []));
  deny('client cannot create a qr pass',
    await createWithServerTime('qr_passes/q1', { ownerUid: S('uid-a') }, passengerA, []));
  await seed('qr_passes/q2', { ownerUid: S('uid-a') });
  allow('passenger reads own qr pass',
    await call('/qr_passes/q2', { as: passengerA }));
  deny('passenger cannot read another qr pass',
    await call('/qr_passes/q2', { as: passengerB }));
  deny('client cannot write a payment event',
    await createWithServerTime('payment_events/e1', { status: S('paid') }, staff, []));

  // --- Passenger support requests
  const supportFields = (ownerUid, extra = {}) => ({
    ownerUid: S(ownerUid),
    reference: S('ZIA-M9K2-7QX4'),
    category: S('baggage'),
    subject: S('Bag did not arrive'),
    description: S('My black bag was not on the belt at 14:00.'),
    contactPhone: S('08011111111'),
    status: S('submitted'),
    ...extra,
  });
  allow('passenger creates own support request',
    await createWithServerTime('support_requests/sup-a', supportFields('uid-a'), passengerA));
  allow('passenger reads own support request',
    await call('/support_requests/sup-a', { as: passengerA }));
  deny('another passenger cannot read that support request',
    await call('/support_requests/sup-a', { as: passengerB }));
  deny('passenger cannot create a support request for another owner',
    await createWithServerTime('support_requests/sup-b', supportFields('uid-b'), passengerA));
  deny('passenger cannot create a resolved support request',
    await createWithServerTime('support_requests/sup-c',
      supportFields('uid-a', { status: S('resolved') }), passengerA));
  deny('passenger cannot create a support request without a server timestamp',
    await createWithServerTime('support_requests/sup-d', supportFields('uid-a'), passengerA, []));
  deny('passenger cannot create a support request with an unknown category',
    await createWithServerTime('support_requests/sup-e',
      supportFields('uid-a', { category: S('refund') }), passengerA));
  deny('passenger cannot create a support request with an unknown field',
    await createWithServerTime('support_requests/sup-f',
      supportFields('uid-a', { priority: S('urgent') }), passengerA));
  deny('passenger cannot create a support request with an empty reference',
    await createWithServerTime('support_requests/sup-g',
      supportFields('uid-a', { reference: S('ZIA') }), passengerA));
  deny('passenger cannot change own support request status',
    await patch('support_requests/sup-a', { status: S('closed') }, passengerA));
  allow('staff moves a support request to review',
    await patch('support_requests/sup-a', { status: S('in_review') }, staff));
  allow('passenger services resolves a support request',
    await patch('support_requests/sup-a', { status: S('resolved') }, passengerServices));
  deny('staff cannot rewrite a support request subject',
    await patch('support_requests/sup-a', { subject: S('Changed') }, staff));
  deny('staff cannot read a support request without a staff claim',
    await call('/support_requests/sup-a', { as: staffWithoutClaim }));
  deny('passenger cannot delete own support request',
    await call('/support_requests/sup-a', { method: 'DELETE', as: passengerA }));
  allow('staff reads a support request', await call('/support_requests/sup-a', { as: staff }));

  // --- Notification preferences
  allow('passenger writes own notification preferences',
    await createWithServerTime('users/uid-a/notification_preferences/prefs',
      { flightUpdates: B(true), announcements: B(false), requestUpdates: B(true) },
      passengerA, ['updatedAt']));
  allow('passenger reads own notification preferences',
    await call('/users/uid-a/notification_preferences/prefs', { as: passengerA }));
  deny('passenger cannot read another notification preference',
    await call('/users/uid-a/notification_preferences/prefs', { as: passengerB }));
  deny('passenger cannot write another notification preference',
    await createWithServerTime('users/uid-b/notification_preferences/prefs',
      { flightUpdates: B(true) }, passengerA, ['updatedAt']));

  // --- QR redemption is server-only
  await seed('qr_redeem_nonces/seed-nonce', { passId: S('pass-1') });
  await seed('qr_redemptions/seed-redemption', { passId: S('pass-1') });
  deny('client cannot create a redemption nonce',
    await createWithServerTime('qr_redeem_nonces/n1',
      { passId: S('pass-1'), ownerUid: S('uid-a') }, passengerA, []));
  deny('staff cannot create a redemption nonce from a client',
    await createWithServerTime('qr_redeem_nonces/n2',
      { passId: S('pass-1') }, staff, []));
  deny('client cannot create a redemption record',
    await createWithServerTime('qr_redemptions/r1',
      { passId: S('pass-1'), status: S('redeemed') }, staff, []));
  deny('passenger cannot read redemption records',
    await call('/qr_redemptions/seed-redemption', { as: passengerA }));
  allow('staff reads redemption records',
    await call('/qr_redemptions/seed-redemption', { as: staff }));

  // --- Default deny
  deny('unknown collection stays closed', await call('/secrets/x', { as: passengerA }));
  deny('unknown collection stays closed for staff', await call('/secrets/x', { as: staff }));
  deny('passenger cannot write notifications',
    await createWithServerTime('notifications/n1', { title: S('Fake') }, passengerA, []));
}

try {
  await main();
} catch (error) {
  console.error('Test run stopped:', error.message);
  process.exitCode = 2;
}

const failed = results.filter((item) => !item.ok);
console.log(`\n${results.length - failed.length} passed, ${failed.length} failed`);
if (failed.length > 0) {
  process.exitCode = 1;
}
