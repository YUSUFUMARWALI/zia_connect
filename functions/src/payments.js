// Payment rules for the trusted backend.
//
// Pure logic only: no Firebase dependency, so `node --test` runs it offline.
// A payment becomes `paid` only after this module accepts a provider result
// that names a real transaction. The client can never confirm a payment.

const SUPPORTED_CURRENCIES = ['NGN'];
const MAX_AMOUNT_MINOR = 100000000; // NGN 1,000,000.00
const STATUS_TRANSITIONS = {
  created: ['pending', 'cancelled'],
  pending: ['paid', 'failed', 'cancelled'],
  paid: ['refunded'],
  failed: ['pending'],
  cancelled: [],
  refunded: [],
};

function isWholeNumber(value) {
  return typeof value === 'number' && Number.isInteger(value);
}

/**
 * Validates a payment request. Amounts are integer minor units.
 * @returns {{ok: boolean, error?: string}}
 */
function validatePaymentRequest({ amountMinor, currency, idempotencyKey, reference }) {
  if (!isWholeNumber(amountMinor) || amountMinor <= 0) {
    return { ok: false, error: 'amount-invalid' };
  }
  if (amountMinor > MAX_AMOUNT_MINOR) {
    return { ok: false, error: 'amount-too-large' };
  }
  if (typeof currency !== 'string' || !SUPPORTED_CURRENCIES.includes(currency.toUpperCase())) {
    return { ok: false, error: 'currency-invalid' };
  }
  if (
    typeof idempotencyKey !== 'string' ||
    idempotencyKey.length < 8 ||
    idempotencyKey.length > 80
  ) {
    return { ok: false, error: 'idempotency-key-invalid' };
  }
  if (typeof reference !== 'string' || !/^[A-Za-z0-9_-]{4,40}$/.test(reference)) {
    return { ok: false, error: 'reference-invalid' };
  }
  return { ok: true };
}

function canTransition(from, to) {
  return (STATUS_TRANSITIONS[from] ?? []).includes(to);
}

/**
 * Checks a provider result before a payment may become `paid`.
 *
 * A provider result must name a transaction, state `paid`, and match the
 * expected amount and currency exactly. Anything else is refused, so a
 * client-supplied "success" never becomes a payment.
 *
 * @returns {{ok: boolean, error?: string, status?: string}}
 */
function verifyProviderResult({ providerResult, expectedAmountMinor, expectedCurrency }) {
  if (!providerResult || typeof providerResult !== 'object') {
    return { ok: false, error: 'provider-result-missing' };
  }
  if (providerResult.verified !== true) {
    return { ok: false, error: 'provider-not-verified' };
  }
  if (
    typeof providerResult.transactionReference !== 'string' ||
    providerResult.transactionReference.length < 4
  ) {
    return { ok: false, error: 'transaction-reference-missing' };
  }
  if (!isWholeNumber(providerResult.amountMinor) || providerResult.amountMinor !== expectedAmountMinor) {
    return { ok: false, error: 'amount-mismatch' };
  }
  if (
    typeof providerResult.currency !== 'string' ||
    providerResult.currency.toUpperCase() !== `${expectedCurrency}`.toUpperCase()
  ) {
    return { ok: false, error: 'currency-mismatch' };
  }

  if (providerResult.status === 'paid') return { ok: true, status: 'paid' };
  if (providerResult.status === 'failed') return { ok: true, status: 'failed' };
  if (providerResult.status === 'pending') return { ok: true, status: 'pending' };
  return { ok: false, error: 'status-invalid' };
}

/**
 * Decides whether a stored payment may be updated with a verified result.
 * A repeated webhook must not apply the same change twice.
 */
function applyProviderResult({ payment, verified, expectedAmountMinor, expectedCurrency }) {
  if (!payment || typeof payment !== 'object') {
    return { ok: false, error: 'payment-missing' };
  }
  const check = verifyProviderResult({
    providerResult: verified,
    expectedAmountMinor,
    expectedCurrency,
  });
  if (!check.ok) return check;

  if (!canTransition(payment.status, check.status)) {
    return { ok: false, error: 'transition-refused' };
  }
  return { ok: true, status: check.status };
}

module.exports = {
  SUPPORTED_CURRENCIES,
  MAX_AMOUNT_MINOR,
  STATUS_TRANSITIONS,
  validatePaymentRequest,
  canTransition,
  verifyProviderResult,
  applyProviderResult,
};
