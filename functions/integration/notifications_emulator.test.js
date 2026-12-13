// Staff notification send integration test.
//
// Runs the real send workflow against the Firestore emulator. Only Firebase
// Messaging is fake: no real push is sent. The workflow is the same function
// the deployed callable uses.
//
// Start the emulators first (one terminal):
//   firebase emulators:start --only auth,firestore,functions --project demo-zia-integration
// Then:
//   node --test integration/notifications_emulator.test.js

const test = require('node:test');
const assert = require('node:assert/strict');

const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { sendPassengerNotificationWork } = require('../src/send_notification');

const PROJECT = process.env.GCLOUD_PROJECT ?? 'demo-zia-integration';
const FIRESTORE_HOST = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8088';

process.env.FIRESTORE_EMULATOR_HOST = FIRESTORE_HOST;
const app = initializeApp({ projectId: PROJECT }, 'notification-integration');
const db = getFirestore(app);

const STAFF = {
  uid: 'staff-1',
  token: { email: 'staff@zia.example', roles: ['super_admin'] },
};

/// Fake FCM. The token prefix decides the result.
function fakeMessaging() {
  const sent = [];
  return {
    sent,
    async sendEach(messages) {
      for (const message of messages) sent.push(message);
      return {
        responses: messages.map((message) => {
          if (message.token.startsWith('bad-')) {
            return {
              success: false,
              error: { code: 'messaging/registration-token-not-registered' },
            };
          }
          if (message.token.startsWith('flaky-')) {
            return { success: false, error: { code: 'messaging/internal-error' } };
          }
          return { success: true };
        }),
      };
    },
  };
}

async function reset() {
  const response = await fetch(
    `http://${FIRESTORE_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: 'DELETE' },
  );
  assert.equal(response.ok, true, `reset failed: ${response.status}`);
}

let counter = 0;
const unique = (label) => `${label}-${Date.now()}-${counter++}`;

async function addUser({ tokens = [], preferences = null, legacy = null }) {
  const uid = unique('uid');
  await db.collection('users').doc(uid).set({
    uid,
    fullName: `Passenger ${uid}`,
    role: 'passenger',
    emailVerified: true,
    ...(legacy === null ? {} : { preferences: { notifications: legacy } }),
  });
  for (const token of tokens) {
    await db.collection('users').doc(uid).collection('devices').doc(token).set({
      token,
      platform: 'android',
    });
  }
  if (preferences) {
    await db
      .collection('users')
      .doc(uid)
      .collection('notification_preferences')
      .doc('prefs')
      .set(preferences);
  }
  return uid;
}

function request(data, auth = STAFF) {
  return { auth, data };
}

const valid = (audience) => ({
  title: 'Gate change',
  body: 'Flight P4712 now departs from gate 4.',
  topic: 'flightUpdates',
  destination: 'flights',
  audience,
});

test.before(async () => {
  await reset();
});

test('sends to the requested audience and reports accepted only', async () => {
  const a = await addUser({ tokens: [unique('tok')] });
  const b = await addUser({ tokens: [unique('tok')] });
  const messaging = fakeMessaging();

  const result = await sendPassengerNotificationWork({
    request: request(valid([a, b])),
    firestore: db,
    messaging,
  });

  assert.equal(result.ok, true);
  assert.equal(result.accepted, 2);
  assert.equal(result.failed, 0);
  assert.equal(messaging.sent.length, 2);
  assert.equal('delivered' in result, false);

  const stored = await db.collection('notifications').get();
  assert.equal(stored.size, 1);
  const record = stored.docs[0].data();
  assert.equal(record.accepted, 2);
  assert.equal(record.failed, 0);
  assert.equal('delivered' in record, false);
  assert.equal(record.staffUid, STAFF.uid);
});

test('a switched-off topic is skipped from the stored preferences document', async () => {
  const a = await addUser({
    tokens: [unique('tok')],
    preferences: { flightUpdates: false, announcements: true, requestUpdates: true },
  });
  const b = await addUser({ tokens: [unique('tok')] });
  const messaging = fakeMessaging();

  const result = await sendPassengerNotificationWork({
    request: request(valid([a, b])),
    firestore: db,
    messaging,
  });

  assert.equal(result.accepted, 1);
  assert.equal(result.skipped, 1);
  assert.equal(messaging.sent.length, 1);
});

test('a switched-off topic is also skipped from the older profile map', async () => {
  const a = await addUser({ tokens: [unique('tok')], legacy: { flightUpdates: false } });
  const messaging = fakeMessaging();

  const result = await sendPassengerNotificationWork({
    request: request(valid([a])),
    firestore: db,
    messaging,
  });

  assert.equal(result.accepted, 0);
  assert.equal(result.skipped, 1);
  assert.equal(messaging.sent.length, 0);
});

test('a passenger with no device token is skipped', async () => {
  const a = await addUser({});
  const messaging = fakeMessaging();

  const result = await sendPassengerNotificationWork({
    request: request(valid([a])),
    firestore: db,
    messaging,
  });

  assert.equal(result.accepted, 0);
  assert.equal(result.skipped, 1);
  assert.equal(messaging.sent.length, 0);
});

test('a duplicate token is sent once', async () => {
  const token = unique('tok');
  const a = await addUser({ tokens: [token] });
  const b = await addUser({ tokens: [token] });
  const messaging = fakeMessaging();

  const result = await sendPassengerNotificationWork({
    request: request(valid([a, b])),
    firestore: db,
    messaging,
  });

  assert.equal(result.accepted, 1);
  assert.equal(result.skipped, 1);
  assert.equal(messaging.sent.length, 1);
});

test('partial failure is reported as accepted and failed', async () => {
  const good = unique('tok');
  const bad = unique('bad-tok');
  const a = await addUser({ tokens: [good] });
  const b = await addUser({ tokens: [bad] });
  const messaging = fakeMessaging();

  const result = await sendPassengerNotificationWork({
    request: request(valid([a, b])),
    firestore: db,
    messaging,
  });

  assert.equal(result.accepted, 1);
  assert.equal(result.failed, 1);

  const stored = await db.collection('notifications').orderBy('sentAt', 'desc').limit(1).get();
  assert.equal(stored.docs[0].data().accepted, 1);
  assert.equal(stored.docs[0].data().failed, 1);
});

test('a dead token is removed and a retryable error keeps its token', async () => {
  const dead = unique('bad-tok');
  const flaky = unique('flaky-tok');
  const a = await addUser({ tokens: [dead] });
  const b = await addUser({ tokens: [flaky] });
  const messaging = fakeMessaging();

  const result = await sendPassengerNotificationWork({
    request: request(valid([a, b])),
    firestore: db,
    messaging,
  });

  assert.equal(result.failed, 2);
  assert.equal((await db.collection('users').doc(a).collection('devices').doc(dead).get()).exists, false);
  assert.equal((await db.collection('users').doc(b).collection('devices').doc(flaky).get()).exists, true);
});

test('an unauthorized caller is refused', async () => {
  await assert.rejects(
    sendPassengerNotificationWork({
      request: request(valid([]), null),
      firestore: db,
      messaging: fakeMessaging(),
    }),
    (error) => error.code === 'unauthenticated',
  );
});

test('a caller without the announcement permission is refused', async () => {
  await assert.rejects(
    sendPassengerNotificationWork({
      request: request(valid([]), {
        uid: 'ops-1',
        token: { roles: ['flight_operations'] },
      }),
      firestore: db,
      messaging: fakeMessaging(),
    }),
    (error) => error.code === 'permission-denied',
  );
});

test('an invalid payload is refused before any send', async () => {
  const a = await addUser({ tokens: [unique('tok')] });
  const messaging = fakeMessaging();

  const cases = [
    { ...valid([a]), title: '' },
    { ...valid([a]), body: 'x'.repeat(501) },
    { ...valid([a]), topic: 'unknown' },
    { ...valid([a]), destination: 'elsewhere' },
    { ...valid([]), audience: [] },
    { ...valid([a]), audience: [a, 42] },
  ];

  for (const data of cases) {
    await assert.rejects(
      sendPassengerNotificationWork({ request: request(data), firestore: db, messaging }),
      (error) => error.code === 'invalid-argument',
    );
  }
  assert.equal(messaging.sent.length, 0);
});

test('the audit entry records accepted and failed counts', async () => {
  const a = await addUser({ tokens: [unique('tok')] });
  await sendPassengerNotificationWork({
    request: request(valid([a])),
    firestore: db,
    messaging: fakeMessaging(),
  });

  const audit = await db.collection('audit_logs').orderBy('at', 'desc').limit(1).get();
  const entry = audit.docs[0].data();
  assert.equal(entry.action, 'send-notification');
  assert.match(entry.detail, /^\d+ accepted, \d+ failed$/);
});
