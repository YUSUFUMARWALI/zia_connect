// QR pass rules for the trusted backend.
//
// Pure logic plus Node's crypto. No Firebase dependency, so the tests run
// offline. The signing secret stays on the server; a client only sends the
// payload back for verification.

const crypto = require('node:crypto');

const QR_VERSION = 1;
const MIN_NONCE_LENGTH = 8;
const MAX_TTL_SECONDS = 24 * 60 * 60;

function base64url(buffer) {
  return Buffer.from(buffer).toString('base64url');
}

function signingInput({ id, ownerUid, issuedAt, expiresAt, nonce }) {
  return `${QR_VERSION}.${id}.${ownerUid}.${issuedAt}.${expiresAt}.${nonce}`;
}

function sign({ id, ownerUid, issuedAt, expiresAt, nonce, secret }) {
  return base64url(
    crypto
      .createHmac('sha256', `${secret}`)
      .update(signingInput({ id, ownerUid, issuedAt, expiresAt, nonce }))
      .digest(),
  );
}

/**
 * Builds a signed QR payload. Times are epoch milliseconds.
 */
function buildQrPayload({ id, ownerUid, issuedAt, ttlSeconds = 300, nonce, secret }) {
  if (typeof secret !== 'string' || secret.length < 16) {
    return { ok: false, error: 'secret-invalid' };
  }
  if (typeof id !== 'string' || id.length === 0 || id.length > 64) {
    return { ok: false, error: 'id-invalid' };
  }
  if (typeof ownerUid !== 'string' || ownerUid.length === 0) {
    return { ok: false, error: 'owner-invalid' };
  }
  if (!Number.isInteger(issuedAt) || issuedAt <= 0) {
    return { ok: false, error: 'issued-at-invalid' };
  }
  if (!Number.isInteger(ttlSeconds) || ttlSeconds <= 0 || ttlSeconds > MAX_TTL_SECONDS) {
    return { ok: false, error: 'ttl-invalid' };
  }
  if (typeof nonce !== 'string' || nonce.length < MIN_NONCE_LENGTH) {
    return { ok: false, error: 'nonce-invalid' };
  }

  const expiresAt = issuedAt + ttlSeconds * 1000;
  const signature = sign({ id, ownerUid, issuedAt, expiresAt, nonce, secret });

  return {
    ok: true,
    payload: { v: QR_VERSION, id, ownerUid, iat: issuedAt, exp: expiresAt, nonce, sig: signature },
  };
}

function safeEqual(left, right) {
  const a = Buffer.from(`${left}`);
  const b = Buffer.from(`${right}`);
  if (a.length !== b.length) return false;
  return crypto.timingSafeEqual(a, b);
}

/**
 * Verifies a scanned payload.
 *
 * Checks, in order: shape, signature, time window, owner and replay. A nonce
 * that the caller has already seen is refused, which blocks a replayed code.
 *
 * @returns {{ok: boolean, error?: string, id?: string, nonce?: string}}
 */
function verifyQrPayload({ payload, secret, now, expectedOwnerUid, usedNonces = [] }) {
  if (!payload || typeof payload !== 'object') {
    return { ok: false, error: 'payload-missing' };
  }
  if (payload.v !== QR_VERSION) {
    return { ok: false, error: 'version-unsupported' };
  }
  if (
    typeof payload.id !== 'string' ||
    typeof payload.ownerUid !== 'string' ||
    typeof payload.nonce !== 'string' ||
    typeof payload.sig !== 'string'
  ) {
    return { ok: false, error: 'payload-malformed' };
  }
  if (!Number.isInteger(payload.iat) || !Number.isInteger(payload.exp) || payload.exp <= payload.iat) {
    return { ok: false, error: 'payload-malformed' };
  }

  const expectedSignature = sign({
    id: payload.id,
    ownerUid: payload.ownerUid,
    issuedAt: payload.iat,
    expiresAt: payload.exp,
    nonce: payload.nonce,
    secret,
  });
  if (!safeEqual(expectedSignature, payload.sig)) {
    return { ok: false, error: 'signature-invalid' };
  }

  if (!Number.isInteger(now)) {
    return { ok: false, error: 'time-invalid' };
  }
  if (now < payload.iat) {
    return { ok: false, error: 'not-yet-valid' };
  }
  if (now >= payload.exp) {
    return { ok: false, error: 'expired' };
  }
  if (expectedOwnerUid != null && payload.ownerUid !== expectedOwnerUid) {
    return { ok: false, error: 'owner-mismatch' };
  }
  if (usedNonces.includes(payload.nonce)) {
    return { ok: false, error: 'replay-refused' };
  }

  return { ok: true, id: payload.id, nonce: payload.nonce };
}

module.exports = {
  QR_VERSION,
  buildQrPayload,
  verifyQrPayload,
  signingInput,
};
