// Server-side QR redemption.
//
// The client never redeems a pass. It sends the scanned payload, and this
// module verifies it, then claims the nonce through a store the caller
// provides. The store must refuse a second claim for the same nonce, so a
// replay and a concurrent duplicate both fail.
//
// In production the store is a Firestore transaction that creates
// `qr_redeem_nonces/{nonce}`. The tests use an in-memory store with the same
// contract.

const { verifyQrPayload } = require('./qr');

const REDEEMABLE_STATUSES = ['issued', 'active'];

/**
 * Redeems one scanned pass.
 *
 * @param {object} input
 * @param {object} input.payload Scanned payload.
 * @param {string} input.secret Server signing secret.
 * @param {number} input.now Epoch milliseconds.
 * @param {string} input.expectedOwnerUid Owner the caller expects.
 * @param {string} [input.expectedIssuerId] Issuer the caller expects.
 * @param {object} input.pass Trusted pass record (`ownerUid`, `issuer`, `status`).
 * @param {{claimNonce: Function}} input.store Nonce store.
 * @returns {Promise<{ok: boolean, error?: string, redemption?: object}>}
 */
async function redeemQrPass({
  payload,
  secret,
  now,
  expectedOwnerUid,
  expectedIssuerId,
  pass,
  store,
}) {
  if (!store || typeof store.claimNonce !== 'function') {
    return { ok: false, error: 'store-missing' };
  }

  // Order: shape, signature, time window, owner, replay.
  const check = verifyQrPayload({
    payload,
    secret,
    now,
    expectedOwnerUid,
  });
  if (!check.ok) {
    return { ok: false, error: check.error };
  }

  if (!pass) {
    return { ok: false, error: 'pass-not-found' };
  }
  if (pass.ownerUid !== payload.ownerUid) {
    return { ok: false, error: 'pass-owner-mismatch' };
  }
  if (!REDEEMABLE_STATUSES.includes(pass.status)) {
    return { ok: false, error: 'pass-not-redeemable' };
  }
  if (expectedIssuerId != null && pass.issuer !== expectedIssuerId) {
    return { ok: false, error: 'issuer-mismatch' };
  }

  const redemption = {
    passId: payload.id,
    ownerUid: payload.ownerUid,
    nonce: payload.nonce,
    redeemedAt: now,
    status: 'redeemed',
  };

  // The claim is the atomic step. A duplicate claim means a replay.
  const claimed = await store.claimNonce({
    nonce: payload.nonce,
    record: redemption,
  });
  if (!claimed || claimed.ok !== true) {
    return { ok: false, error: (claimed && claimed.error) || 'replay-refused' };
  }

  return { ok: true, redemption };
}

/**
 * In-memory nonce store for tests.
 *
 * The check and the write happen in one synchronous step, which is the same
 * guarantee a Firestore transaction gives.
 */
function createMemoryStore() {
  const claimed = new Map();
  return {
    claimed,
    async claimNonce({ nonce, record }) {
      if (typeof nonce !== 'string' || nonce.length === 0) {
        return { ok: false, error: 'nonce-invalid' };
      }
      if (claimed.has(nonce)) {
        return { ok: false, error: 'replay-refused' };
      }
      claimed.set(nonce, record);
      return { ok: true };
    },
  };
}

module.exports = {
  REDEEMABLE_STATUSES,
  redeemQrPass,
  createMemoryStore,
};
