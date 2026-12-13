const test = require('node:test');
const assert = require('node:assert/strict');

const { buildQrPayload } = require('../src/qr');
const { redeemQrPass, createMemoryStore } = require('../src/qr_redeem');

const SECRET = 'test-secret-longer-than-16-characters';
const NOW = 1_800_000_000_000;

function freshPayload(overrides = {}) {
  const result = buildQrPayload({
    id: 'pass-1',
    ownerUid: 'uid-a',
    issuedAt: NOW - 1000,
    ttlSeconds: 300,
    nonce: 'nonce-123456',
    secret: SECRET,
    ...overrides,
  });
  assert.equal(result.ok, true);
  return result.payload;
}

const pass = { ownerUid: 'uid-a', issuer: 'zia-airport', status: 'issued' };

test('redeems a valid pass once', async () => {
  const store = createMemoryStore();
  const result = await redeemQrPass({
    payload: freshPayload(),
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    expectedIssuerId: 'zia-airport',
    pass,
    store,
  });
  assert.equal(result.ok, true);
  assert.equal(result.redemption.passId, 'pass-1');
  assert.equal(result.redemption.status, 'redeemed');
  assert.equal(store.claimed.size, 1);
});

test('refuses an expired pass', async () => {
  const store = createMemoryStore();
  const result = await redeemQrPass({
    payload: freshPayload(),
    secret: SECRET,
    now: NOW + 400_000,
    expectedOwnerUid: 'uid-a',
    pass,
    store,
  });
  assert.deepEqual(result, { ok: false, error: 'expired' });
  assert.equal(store.claimed.size, 0);
});

test('refuses a tampered signature', async () => {
  const store = createMemoryStore();
  const payload = { ...freshPayload(), sig: 'tampered-signature' };
  const result = await redeemQrPass({
    payload,
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    pass,
    store,
  });
  assert.equal(result.ok, false);
  assert.equal(result.error, 'signature-invalid');
});

test('refuses a malformed payload', async () => {
  const store = createMemoryStore();
  for (const payload of [null, {}, { v: 2 }, { v: 1, id: 5 }]) {
    const result = await redeemQrPass({
      payload,
      secret: SECRET,
      now: NOW,
      expectedOwnerUid: 'uid-a',
      pass,
      store,
    });
    assert.equal(result.ok, false);
  }
});

test('refuses the wrong owner', async () => {
  const store = createMemoryStore();
  const payload = freshPayload();
  const result = await redeemQrPass({
    payload,
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-b',
    pass: { ...pass, ownerUid: 'uid-b' },
    store,
  });
  assert.deepEqual(result, { ok: false, error: 'owner-mismatch' });
});

test('refuses a pass that belongs to another passenger', async () => {
  const store = createMemoryStore();
  const result = await redeemQrPass({
    payload: freshPayload(),
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    pass: { ...pass, ownerUid: 'uid-b' },
    store,
  });
  assert.deepEqual(result, { ok: false, error: 'pass-owner-mismatch' });
});

test('refuses an unknown or redeemed pass', async () => {
  const store = createMemoryStore();
  const missing = await redeemQrPass({
    payload: freshPayload(),
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    pass: undefined,
    store,
  });
  assert.deepEqual(missing, { ok: false, error: 'pass-not-found' });

  const redeemed = await redeemQrPass({
    payload: freshPayload({ nonce: 'nonce-abcdef' }),
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    pass: { ...pass, status: 'redeemed' },
    store,
  });
  assert.deepEqual(redeemed, { ok: false, error: 'pass-not-redeemable' });
});

test('refuses a pass from another issuer', async () => {
  const store = createMemoryStore();
  const result = await redeemQrPass({
    payload: freshPayload(),
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    expectedIssuerId: 'other-airport',
    pass,
    store,
  });
  assert.deepEqual(result, { ok: false, error: 'issuer-mismatch' });
});

test('refuses a replayed nonce', async () => {
  const store = createMemoryStore();
  const payload = freshPayload();
  const first = await redeemQrPass({
    payload,
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    pass,
    store,
  });
  assert.equal(first.ok, true);

  const second = await redeemQrPass({
    payload,
    secret: SECRET,
    now: NOW + 1000,
    expectedOwnerUid: 'uid-a',
    pass,
    store,
  });
  assert.deepEqual(second, { ok: false, error: 'replay-refused' });
});

test('only one of two concurrent requests redeems', async () => {
  const store = createMemoryStore();
  const payload = freshPayload({ nonce: 'nonce-concurrent' });

  const results = await Promise.all([
    redeemQrPass({
      payload,
      secret: SECRET,
      now: NOW,
      expectedOwnerUid: 'uid-a',
      pass,
      store,
    }),
    redeemQrPass({
      payload,
      secret: SECRET,
      now: NOW,
      expectedOwnerUid: 'uid-a',
      pass,
      store,
    }),
  ]);

  assert.equal(results.filter((item) => item.ok).length, 1);
  assert.equal(results.filter((item) => !item.ok).length, 1);
  assert.equal(store.claimed.size, 1);
});

test('refuses a pass without a nonce store', async () => {
  const result = await redeemQrPass({
    payload: freshPayload(),
    secret: SECRET,
    now: NOW,
    expectedOwnerUid: 'uid-a',
    pass,
    store: null,
  });
  assert.deepEqual(result, { ok: false, error: 'store-missing' });
});
