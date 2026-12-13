# ZIA Connect - payments and QR architecture

Date: 2026-12-12
State: **architecture prepared, no provider selected, no charge possible.**
Every client call is refused until a provider and trusted backend are approved.

## 1. Money

- Amounts are integer **minor units**. NGN 12.50 is `amountMinor: 1250`.
- The currency is stored with the amount. `NGN` is the only accepted currency.
- `lib/core/models/money.dart` validates the amount: greater than zero, at
  most `100000000` minor units (NGN 1,000,000.00), known currency.
- No floating-point amount is stored or accepted.

## 2. Payment lifecycle

```
created -> pending -> paid -> refunded
   |          |  \-> failed -> pending
   \-> cancelled
```

Terminal states are `cancelled` and `refunded`. The transition table exists in
both places:

- Dart: `lib/core/payments/payment_models.dart`
- Server: `functions/src/payments.js`

Only trusted backend code may move a payment to `paid`, `failed` or
`refunded`. `firestore.rules` denies every client write to `payments`,
`payment_events` and `qr_passes`.

## 3. Request validation

`validatePaymentRequest` (Dart and JavaScript) checks:

| Field | Rule |
| --- | --- |
| `amountMinor` | positive integer, at most the limit |
| `currency` | `NGN` |
| `idempotencyKey` | 8 to 80 characters, sent by the client, unique per attempt |
| `reference` | `[A-Za-z0-9_-]{4,40}` |

A duplicate request with the same idempotency key must return the first result.
The functions module refuses a repeated provider result with
`transition-refused`, so a webhook cannot pay twice.

## 4. Provider verification

`verifyProviderResult` accepts a result only when all of these are true:

- `verified === true` (set by the server adapter after it calls the provider)
- a transaction reference of at least 4 characters
- the amount equals the expected amount in minor units
- the currency equals the expected currency
- the status is `paid`, `failed` or `pending`

A client-supplied "success" is refused. The client has no path that writes a
payment status.

## 5. Client interface

```dart
abstract class PaymentRepository {
  Future<PaymentIntent> initiate({...});
  Future<PaymentIntent> verify(String reference);
}
```

`UnconfiguredPaymentRepository` validates the input, then throws
`AppException(unsupportedPlatform, code: 'payment-provider-not-approved')`. It
never returns a fake success, a fake balance or a simulated transaction.

When a provider is approved, one adapter class implements this interface and
calls a callable function. The function writes `payments` and
`payment_events` with the Admin SDK.

## 6. QR passes

Payload (JSON), signed on the server with HMAC-SHA256:

```json
{"v":1,"id":"pass-1","ownerUid":"uid-a","iat":1733990400000,
 "exp":1733990700000,"nonce":"nonce-123456","sig":"base64url"}
```

The secret stays on the server. The client can:

- read the payload shape (`lib/core/payments/qr_payload.dart`)
- reject a malformed, expired, not-yet-valid or wrong-owner pass
- send the payload back to the server for the real check

The client cannot validate the signature, so it also cannot approve a pass.
`functions/src/qr.js` checks the signature (constant-time compare), the time
window, the owner and the replay list, and returns the nonce that must be
recorded as used.

Rules for a pass:

- lifetime at most 24 hours; the default is 5 minutes
- nonce at least 8 characters
- a used nonce is refused
- a pass belongs to one owner uid

## 7. What is missing

- A provider choice and its credentials.
- A server adapter that calls the provider and sets `verified`.
- A callable function for QR verification that records used nonces in
  `qr_passes/{id}.usedNonces` (or a `qr_redemptions` collection).
- Refund and reversal flow against the provider.
- Reconciliation report.
- Firestore indexes for payment history.

None of these can be added without your approval of the provider.

## 8. Stage 4: server-side redemption (not deployed)

`functions/src/qr_redeem.js` redeems a scanned pass. The client sends the
payload; it cannot change the pass.

Order of checks:

1. Payload shape.
2. HMAC signature with the server secret.
3. Time window: not yet valid, expired.
4. Intended recipient: the signed-in passenger must be the owner.
5. Pass record: exists, same owner, status `issued` or `active`, same issuer.
6. Nonce claim: one atomic write. A second claim fails with `replay-refused`.

The callable `redeemQrPass` runs the nonce claim in a Firestore transaction.
In the same transaction it creates `qr_redeem_nonces/{nonce}`, sets the pass to
`redeemed` with the time and the caller, and writes a `qr_redemptions` record.
A replay and two concurrent requests both end with one redemption.

The signing secret comes from `process.env.QR_SIGNING_SECRET`. The function
refuses to run when the secret is shorter than 16 characters.

Rules: `qr_redeem_nonces` and `qr_redemptions` are readable by staff and never
writable by a client. `qr_passes` stays server-only.

Client: `UnconfiguredQrRedemptionClient` returns a refusal with
`qr-redemption-not-configured`. No client path marks a pass redeemed.

Tests: `functions/test/qr_redeem.test.js` covers valid, expired, tampered,
malformed, wrong owner, other owner's pass, unknown or redeemed pass, wrong
issuer, replay and two concurrent attempts.
