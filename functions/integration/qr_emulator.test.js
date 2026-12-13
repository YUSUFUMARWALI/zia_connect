// QR redemption integration test.
//
// Runs the real `redeemQrPass` callable over HTTP against the Functions
// emulator, the Firestore emulator and the Auth emulator. Nothing is deployed
// and no production credential is used.
//
// Start the emulators first (one terminal):
//   firebase emulators:start --only auth,firestore,functions --project demo-zia-integration
// Then:
//   node --test integration/qr_emulator.test.js

const test = require('node:test');
const assert = require('node:assert/strict');

const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { buildQrPayload } = require('../src/qr');

const PROJECT = process.env.GCLOUD_PROJECT ?? 'demo-zia-integration';
const FIRESTORE_HOST = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8088';
const AUTH_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST ?? '127.0.0.1:9098';
const FUNCTIONS_HOST = process.env.FUNCTIONS_EMULATOR_HOST ?? '127.0.0.1:5002';
const SECRET = process.env.QR_SIGNING_SECRET ?? 'local-emulator-secret-longer-than-16-chars';
const ISSUER = process.env.QR_ISSUER_ID ?? 'zia-airport';

const DB_URL = `http://${FIRESTORE_HOST}/v1/projects/${PROJECT}/databases/(default)/documents`;
const CALL_URL = `http://${FUNCTIONS_HOST}/${PROJECT}/africa-south1/redeemQrPass`;
const SIGN_UP_URL = `http://${AUTH_HOST}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-api-key`;

process.env.FIRESTORE_EMULATOR_HOST = FIRESTORE_HOST;
const app = initializeApp({ projectId: PROJECT }, 'qr-integration');
const db = getFirestore(app);

let counter = 0;
const unique = (label) => `${label}-${Date.now()}-${counter++}`;

async function reset() {
  const response = await fetch(DB_URL.split('/v1/')[0] + `/emulator/v1/projects/${PROJECT}/databases/(default)/documents`, {
    method: 'DELETE',
  });
  assert.equal(response.ok, true, `reset failed: ${response.status}`);
}

async function signIn(label) {
  const response = await fetch(SIGN_UP_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      email: `${unique(label)}@example.com`,
      password: 'secret123',
      returnSecureToken: true,
    }),
  });
  const body = await response.json();
  assert.ok(body.idToken, `sign in failed: ${JSON.stringify(body)}`);
  return { uid: body.localId, idToken: body.idToken };
}

async function callRedeem({ idToken, payload }) {
  const headers = { 'Content-Type': 'application/json' };
  if (idToken) headers.Authorization = `Bearer ${idToken}`;
  const response = await fetch(CALL_URL, {
    method: 'POST',
    headers,
    body: JSON.stringify({ data: { payload } }),
  });
  const text = await response.text();
  let body = null;
  try {
    body = JSON.parse(text);
  } catch {
    body = null;
  }
  return { status: response.status, body, text };
}

async function seedPass({ id, ownerUid, status = 'issued', issuer = ISSUER }) {
  await db.collection('qr_passes').doc(id).set({
    ownerUid,
    issuer,
    status,
    createdAt: new Date(),
  });
}

function payloadFor({ id, ownerUid, issuedAt, ttlSeconds = 300, nonce }) {
  const result = buildQrPayload({
    id,
    ownerUid,
    issuedAt,
    ttlSeconds,
    nonce: nonce ?? unique('nonce'),
    secret: SECRET,
  });
  assert.equal(result.ok, true, JSON.stringify(result));
  return result.payload;
}

async function passDoc(id) {
  const doc = await db.collection('qr_passes').doc(id).get();
  return doc.data();
}

async function countFor(collection, passId) {
  const snapshot = await db.collection(collection).where('passId', '==', passId).get();
  return snapshot.size;
}

test.before(async () => {
  await reset();
});

test('unauthorized caller cannot redeem', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });

  const response = await callRedeem({
    payload: payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 }),
  });

  assert.equal(response.status, 401);
  assert.equal(response.body?.error?.status, 'UNAUTHENTICATED');
  assert.equal((await passDoc(id)).status, 'issued');
});

test('valid pass is redeemed and writes pass, nonce and audit record', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const payload = payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 });

  const response = await callRedeem({ idToken: owner.idToken, payload });

  assert.equal(response.status, 200, response.text);
  assert.equal(response.body.result.ok, true);
  assert.equal(response.body.result.passId, id);

  const stored = await passDoc(id);
  assert.equal(stored.status, 'redeemed');
  assert.equal(stored.redeemedBy, owner.uid);

  const nonce = await db.collection('qr_redeem_nonces').doc(payload.nonce).get();
  assert.equal(nonce.exists, true);
  assert.equal(nonce.data().redeemedBy, owner.uid);

  assert.equal(await countFor('qr_redemptions', id), 1);
});

test('invalid signature is refused with no partial state', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const payload = payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 });
  payload.sig = `${payload.sig.slice(0, -2)}AA`;

  const response = await callRedeem({ idToken: owner.idToken, payload });

  assert.equal(response.status, 403);
  assert.equal(response.body?.error?.message, 'signature-invalid');
  assert.equal((await passDoc(id)).status, 'issued');
  assert.equal(await countFor('qr_redemptions', id), 0);
});

test('expired pass is refused', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const payload = payloadFor({
    id,
    ownerUid: owner.uid,
    issuedAt: Date.now() - 10 * 60 * 1000,
    ttlSeconds: 60,
  });

  const response = await callRedeem({ idToken: owner.idToken, payload });

  assert.equal(response.status, 403);
  assert.equal(response.body?.error?.message, 'expired');
  assert.equal((await passDoc(id)).status, 'issued');
});

test('not-yet-valid pass is refused', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const payload = payloadFor({
    id,
    ownerUid: owner.uid,
    issuedAt: Date.now() + 5 * 60 * 1000,
  });

  const response = await callRedeem({ idToken: owner.idToken, payload });

  assert.equal(response.status, 403);
  assert.equal(response.body?.error?.message, 'not-yet-valid');
  assert.equal((await passDoc(id)).status, 'issued');
});

test('another passenger cannot redeem the pass', async () => {
  const owner = await signIn('owner');
  const other = await signIn('other');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const payload = payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 });

  const response = await callRedeem({ idToken: other.idToken, payload });

  assert.equal(response.status, 403);
  assert.equal(response.body?.error?.message, 'owner-mismatch');
  assert.equal((await passDoc(id)).status, 'issued');
});

test('pass from another issuer is refused', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid, issuer: 'some-other-airport' });
  const payload = payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 });

  const response = await callRedeem({ idToken: owner.idToken, payload });

  assert.equal(response.status, 403);
  assert.equal(response.body?.error?.message, 'issuer-mismatch');
  assert.equal((await passDoc(id)).status, 'issued');
});

test('a replayed payload is refused', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const payload = payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 });

  const first = await callRedeem({ idToken: owner.idToken, payload });
  assert.equal(first.status, 200);

  const second = await callRedeem({ idToken: owner.idToken, payload });
  assert.equal(second.status, 403);
  // The pass status is checked before the nonce claim, so the second call is
  // refused as not redeemable. Either refusal is correct; it must not redeem.
  assert.ok(
    ['pass-not-redeemable', 'replay-refused'].includes(second.body?.error?.message),
    second.text,
  );
  assert.equal(await countFor('qr_redemptions', id), 1);
  const nonces = await db
    .collection('qr_redeem_nonces')
    .where('nonce', '==', payload.nonce)
    .get();
  assert.equal(nonces.size, 1);
});

test('a duplicate redemption with a fresh nonce is refused', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });

  const first = await callRedeem({
    idToken: owner.idToken,
    payload: payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 }),
  });
  assert.equal(first.status, 200);

  const second = await callRedeem({
    idToken: owner.idToken,
    payload: payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 }),
  });
  assert.equal(second.status, 403);
  assert.equal(second.body?.error?.message, 'pass-not-redeemable');
  assert.equal(await countFor('qr_redemptions', id), 1);
});

test('two simultaneous attempts redeem only once', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const issuedAt = Date.now() - 1000;

  const [left, right] = await Promise.all([
    callRedeem({
      idToken: owner.idToken,
      payload: payloadFor({ id, ownerUid: owner.uid, issuedAt }),
    }),
    callRedeem({
      idToken: owner.idToken,
      payload: payloadFor({ id, ownerUid: owner.uid, issuedAt }),
    }),
  ]);

  const statuses = [left.status, right.status].sort();
  assert.deepEqual(statuses, [200, 403]);
  assert.equal((await passDoc(id)).status, 'redeemed');
  assert.equal(await countFor('qr_redemptions', id), 1);
});

test('a second simultaneous attempt on the same nonce redeems only once', async () => {
  const owner = await signIn('owner');
  const id = unique('pass');
  await seedPass({ id, ownerUid: owner.uid });
  const payload = payloadFor({ id, ownerUid: owner.uid, issuedAt: Date.now() - 1000 });

  const [left, right] = await Promise.all([
    callRedeem({ idToken: owner.idToken, payload }),
    callRedeem({ idToken: owner.idToken, payload }),
  ]);

  assert.deepEqual([left.status, right.status].sort(), [200, 403]);
  const nonces = await db
    .collection('qr_redeem_nonces')
    .where('nonce', '==', payload.nonce)
    .get();
  assert.equal(nonces.size, 1);
});
