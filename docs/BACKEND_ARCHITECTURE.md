# ZIA Connect - shared backend architecture

Date: 2026-12-12
State: prepared and tested locally. **Nothing is deployed and production
Firestore stays off.**

## 1. One data contract for two apps

The passenger app (`lib/main.dart`) and the staff dashboard
(`lib/admin_main.dart`) use the same Firebase project, the same collections and
the same field names. The dashboard has no private copy of the data.

| Collection | Written by | Read by |
| --- | --- | --- |
| `users/{uid}` | passenger (own profile only) | passenger, staff |
| `users/{uid}/devices/{token}` | passenger | passenger |
| `users/{uid}/announcement_reads/{id}` | passenger | passenger |
| `flights`, `airlines` | staff role | signed-in users |
| `announcements` | staff role | signed-in users |
| `airport_services`, `hotels`, `transport_providers` | staff role | signed-in users |
| `app_config/{doc}` | staff role | signed-in users |
| `accommodation_requests`, `transport_requests`, `lost_found_reports` | passenger creates; staff changes status only | owner, staff |
| `staff_notes/{collection}_{recordId}` | staff (request permission) | staff only |
| `audit_logs` | staff append only; functions append | auditor roles |
| `staff_roles/{uid}` | Admin SDK only | staff |
| `notifications` | staff | signed-in users |
| `payments`, `payment_events`, `qr_passes` | trusted backend only | owner (payments, passes), staff (events) |

## 2. Layers

| Layer | Passenger app | Staff dashboard |
| --- | --- | --- |
| Model | `lib/features/*/models` | `lib/admin/models/admin_resource.dart` |
| Repository | `lib/features/*/repository` | `lib/admin/repositories/admin_repository.dart` |
| Service | `lib/features/*/services` | `lib/admin/services/staff_auth_service.dart` |
| Screen | `lib/features/*/screens` | `lib/admin/screens` |

Both layers follow the same rules:

- The repository talks to Firestore. The screen never builds a query itself.
- A failed read or write becomes an `AppException` with a safe message. Raw
  exception text never reaches a screen.
- Timestamps are `FieldValue.serverTimestamp()`. A client never supplies its
  own trusted time for a new record.
- A success message appears only after the write completes.

## 3. Ownership and permissions

- A passenger record carries `ownerUid`. The rules check
  `request.auth.uid == resource.data.ownerUid` on read, and on create they
  check the submitted value equals the caller.
- Staff permissions come from the `roles` custom claim, never from a document.
- A staff member cannot change a passenger's contact details or the owner of a
  request. The rules allow a status change and nothing else.
- Internal notes live in `staff_notes`, not on the passenger record, so a
  passenger cannot read them even though they own the request.

## 4. Validation

Two levels, always:

1. **Client** for fast feedback: required fields, length, date order, a valid
   integer amount, a safe reference.
2. **Rules and functions** for authority: field allow-lists, string lengths,
   allowed status values, server timestamps, claim checks.

The client check is never the only check, and the server never trusts a value
that the client declares about itself (role, balance, verification, payment
state).

## 5. Privileged operations

| Operation | Where | State |
| --- | --- | --- |
| Assign or revoke a staff role | `functions/src/index.js` callable | prepared, not deployed |
| Write an audit entry after a client write | dashboard repository | works, append only |
| Verify a payment | `functions/src/payments.js` | pure logic tested, no provider |
| Verify a QR pass | `functions/src/qr.js` and `redeemQrPass` callable | pure logic and emulator tested, not deployed |
| Send a notification | `functions/src/send_notification.js` and `sendPassengerNotification` callable | emulator tested with fake messaging, not deployed |

## 6. Error and state model

Every list screen has explicit loading, empty, error and permission-denied
states. A count is a real Firestore count. A payment is `pending` until a
verified provider result arrives. A notification is not shown as delivered
because a client asked for it.

## 7. What is not decided yet

- A payment provider. The interface and the rules exist; the provider adapter
  does not.
- A push delivery service beyond FCM itself (the FCM send call needs a trusted
  server and the Blaze plan).
- Firestore indexes for large collections. The dashboard sorts and pages the
  loaded set on the client until indexes are approved.
- Data retention and export policy for passenger records.

See `docs/PAYMENTS_AND_QR.md`, `docs/NOTIFICATIONS.md` and
`docs/FIREBASE_SECURITY.md`.

## 8. Stage 4 collections

| Path | Writer | Reader |
|---|---|---|
| `support_requests/{reference}` | passenger create, staff status | owner, staff |
| `users/{uid}/notification_preferences/prefs` | owner | owner |
| `qr_redeem_nonces/{nonce}` | redemption function only | staff |
| `qr_redemptions/{id}` | redemption function only | staff |
| `notifications/{id}` | staff or trusted backend | signed-in passengers, staff |

## 9. Server-side paging

`AdminRepository.page` reads one page with a Firestore cursor:

- Order by `createdAt` descending, or by the search field when a search term
  is given.
- Ask for `pageSize + 1` documents. The extra document only tells the screen
  that a next page exists. No count of the whole collection is made.
- A search is a prefix range on the resource search field:
  `>= term` and `<= term + \uf8ff`, with a matching `orderBy`.
- A resource without a search field filters only the loaded page, and the
  screen says so.

`firestore.indexes.json` holds the composite indexes these queries need. It is
prepared and not deployed. An equality filter plus a range on another field
needs one of those indexes; the flights lists have it for `direction` with
`createdAt` and with `flightNumber`.

## Stage 4.5 - notification preferences read path

The send callable reads the passenger's choices from
`users/{uid}/notification_preferences/prefs`, which is the document the app
writes. A profile-level `preferences.notifications` map from an older build is
still read as a fallback. The workflow lives in `functions/src/send_notification.js`
so the emulator test can run it with a fake messaging object; the callable in
`functions/src/index.js` only supplies the Firebase services.

The QR callable now checks the pass issuer against `QR_ISSUER_ID` (default
`zia-airport`). A pass from another issuer is refused before the transaction.

`firebase.json` gained the `functions` source and local emulator ports. This is
local configuration only. No rules, index or function was deployed.

## 10. Passenger integration notes (2026-12-19)

- Passenger settings live in `users/{uid}.preferences` (`languageCode`,
  `themeMode`). The app loads them at startup for a restored session and after
  sign-in, and returns to defaults on sign-out. Only the owner can write them;
  the rules preserve the role, email and verification state on update.
- The dashboard reads requests and support history through the existing
  owner-scoped queries. The passenger request history reads the three request
  collections filtered by `ownerUid`; support history reads `support_requests`
  by `ownerUid` ordered by `createdAt`. Both increase the query limit by 20
  when the passenger taps "Load more".
- `tool/security/integration_test.mjs` now exercises the passenger workflow
  queries and writes against the local Firestore emulator with the real
  `firestore.rules`: profile create/read/update, role and settings protection,
  announcements, airport services, verified hotels and transport providers,
  read marks, accommodation and transport requests, lost-and-found reports,
  notification preferences, device tokens, and cross-passenger isolation.
- Nothing in this section was deployed or applied to production.
