// Offline tests for payment rules. No Firebase and no emulator.

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  validatePaymentRequest,
  canTransition,
  verifyProviderResult,
  applyProviderResult,
} = require('../src/payments');

const base = {
  amountMinor: 1250,
  currency: 'NGN',
  idempotencyKey: 'idem-12345678',
  reference: 'ZIA-PAY-1',
};

test('a normal request passes', () => {
  assert.deepEqual(validatePaymentRequest(base), { ok: true });
});

test('amount must be a positive whole number of minor units', () => {
  assert.deepEqual(validatePaymentRequest({ ...base, amountMinor: 0 }), {
    ok: false,
    error: 'amount-invalid',
  });
  assert.deepEqual(validatePaymentRequest({ ...base, amountMinor: 12.5 }), {
    ok: false,
    error: 'amount-invalid',
  });
  assert.deepEqual(validatePaymentRequest({ ...base, amountMinor: -100 }), {
    ok: false,
    error: 'amount-invalid',
  });
});

test('an amount above the limit is refused', () => {
  assert.deepEqual(validatePaymentRequest({ ...base, amountMinor: 100000001 }), {
    ok: false,
    error: 'amount-too-large',
  });
});

test('only the supported currency is accepted', () => {
  assert.deepEqual(validatePaymentRequest({ ...base, currency: 'USD' }), {
    ok: false,
    error: 'currency-invalid',
  });
  assert.equal(validatePaymentRequest({ ...base, currency: 'ngn' }).ok, true);
});

test('the idempotency key must be present and usable', () => {
  assert.deepEqual(validatePaymentRequest({ ...base, idempotencyKey: 'short' }), {
    ok: false,
    error: 'idempotency-key-invalid',
  });
});

test('the reference must be a safe token', () => {
  assert.deepEqual(validatePaymentRequest({ ...base, reference: 'bad ref!' }), {
    ok: false,
    error: 'reference-invalid',
  });
});

test('status transitions follow the lifecycle', () => {
  assert.equal(canTransition('created', 'pending'), true);
  assert.equal(canTransition('pending', 'paid'), true);
  assert.equal(canTransition('paid', 'refunded'), true);
  assert.equal(canTransition('paid', 'pending'), false);
  assert.equal(canTransition('refunded', 'paid'), false);
  assert.equal(canTransition('unknown', 'paid'), false);
});

test('a provider result needs verification, a transaction and matching values', () => {
  const amountMinor = 1250;
  const currency = 'NGN';

  assert.deepEqual(
    verifyProviderResult({ providerResult: null, expectedAmountMinor: amountMinor, expectedCurrency: currency }),
    { ok: false, error: 'provider-result-missing' },
  );
  assert.deepEqual(
    verifyProviderResult({
      providerResult: { status: 'paid', amountMinor, currency },
      expectedAmountMinor: amountMinor,
      expectedCurrency: currency,
    }),
    { ok: false, error: 'provider-not-verified' },
  );
  assert.deepEqual(
    verifyProviderResult({
      providerResult: { verified: true, status: 'paid', amountMinor, currency },
      expectedAmountMinor: amountMinor,
      expectedCurrency: currency,
    }),
    { ok: false, error: 'transaction-reference-missing' },
  );
  assert.deepEqual(
    verifyProviderResult({
      providerResult: { verified: true, status: 'paid', transactionReference: 'TX-1', amountMinor: 100, currency },
      expectedAmountMinor: amountMinor,
      expectedCurrency: currency,
    }),
    { ok: false, error: 'amount-mismatch' },
  );
  assert.deepEqual(
    verifyProviderResult({
      providerResult: { verified: true, status: 'paid', transactionReference: 'TX-1', amountMinor, currency: 'USD' },
      expectedAmountMinor: amountMinor,
      expectedCurrency: currency,
    }),
    { ok: false, error: 'currency-mismatch' },
  );
});

test('a verified provider result is accepted once', () => {
  const payment = { status: 'pending' };
  const verified = {
    verified: true,
    status: 'paid',
    transactionReference: 'TX-1',
    amountMinor: 1250,
    currency: 'NGN',
  };

  const first = applyProviderResult({ payment, verified, expectedAmountMinor: 1250, expectedCurrency: 'NGN' });
  assert.deepEqual(first, { ok: true, status: 'paid' });

  // A repeated webhook cannot pay twice.
  const replay = applyProviderResult({
    payment: { status: 'paid' },
    verified,
    expectedAmountMinor: 1250,
    expectedCurrency: 'NGN',
  });
  assert.deepEqual(replay, { ok: false, error: 'transition-refused' });
});

test('a client-supplied success is refused', () => {
  const result = applyProviderResult({
    payment: { status: 'pending' },
    verified: { verified: false, status: 'paid', transactionReference: 'TX-CLIENT', amountMinor: 1250, currency: 'NGN' },
    expectedAmountMinor: 1250,
    expectedCurrency: 'NGN',
  });
  assert.deepEqual(result, { ok: false, error: 'provider-not-verified' });
});
