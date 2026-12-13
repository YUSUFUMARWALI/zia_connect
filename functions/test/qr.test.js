// Offline tests for QR pass rules. No Firebase and no emulator.

const test = require('node:test');
const assert = require('node:assert/strict');

const { buildQrPayload, verifyQrPayload } = require('../src/qr');

const secret = 'test-secret-that-is-long-enough';
const issuedAt = Date.UTC(2026, 11, 12, 8, 0, 0);

function build(overrides = {}) {
  const result = buildQrPayload({
    id: 'pass-1',
    ownerUid: 'uid-a',
    issuedAt,
    ttlSeconds: 300,
    nonce: 'nonce-123456',
    secret,
    ...overrides,
  });
  assert.equal(result.ok, true);
  return result.payload;
}

test('a fresh pass verifies for its owner', () => {
  const payload = build();
  const result = verifyQrPayload({
    payload,
    secret,
    now: issuedAt + 1000,
    expectedOwnerUid: 'uid-a',
  });
  assert.deepEqual(result, { ok: true, id: 'pass-1', nonce: 'nonce-123456' });
});

test('a changed owner breaks the signature', () => {
  const payload = { ...build(), ownerUid: 'uid-b' };
  const result = verifyQrPayload({ payload, secret, now: issuedAt + 1000 });
  assert.deepEqual(result, { ok: false, error: 'signature-invalid' });
});

test('a changed time breaks the signature', () => {
  const payload = { ...build(), exp: issuedAt + 999999 };
  const result = verifyQrPayload({ payload, secret, now: issuedAt + 1000 });
  assert.deepEqual(result, { ok: false, error: 'signature-invalid' });
});

test('another secret is refused', () => {
  const payload = build();
  const result = verifyQrPayload({
    payload,
    secret: 'a-different-secret-value',
    now: issuedAt + 1000,
  });
  assert.deepEqual(result, { ok: false, error: 'signature-invalid' });
});

test('an expired pass is refused', () => {
  const payload = build();
  const result = verifyQrPayload({ payload, secret, now: issuedAt + 300000 });
  assert.deepEqual(result, { ok: false, error: 'expired' });
});

test('a pass used before its issue time is refused', () => {
  const payload = build();
  const result = verifyQrPayload({ payload, secret, now: issuedAt - 1 });
  assert.deepEqual(result, { ok: false, error: 'not-yet-valid' });
});

test('another owner is refused', () => {
  const payload = build();
  const result = verifyQrPayload({
    payload,
    secret,
    now: issuedAt + 1000,
    expectedOwnerUid: 'uid-z',
  });
  assert.deepEqual(result, { ok: false, error: 'owner-mismatch' });
});

test('a replay is refused for a used nonce', () => {
  const payload = build();
  const result = verifyQrPayload({
    payload,
    secret,
    now: issuedAt + 1000,
    usedNonces: ['nonce-123456'],
  });
  assert.deepEqual(result, { ok: false, error: 'replay-refused' });
});

test('an unsupported version is refused', () => {
  const payload = { ...build(), v: 2 };
  const result = verifyQrPayload({ payload, secret, now: issuedAt + 1000 });
  assert.deepEqual(result, { ok: false, error: 'version-unsupported' });
});

test('a short secret and a long ttl are refused at build time', () => {
  assert.deepEqual(
    buildQrPayload({ id: 'p', ownerUid: 'u', issuedAt, nonce: 'nonce-123456', secret: 'short' }),
    { ok: false, error: 'secret-invalid' },
  );
  assert.deepEqual(
    buildQrPayload({
      id: 'p',
      ownerUid: 'u',
      issuedAt,
      ttlSeconds: 90000,
      nonce: 'nonce-123456',
      secret,
    }),
    { ok: false, error: 'ttl-invalid' },
  );
});
