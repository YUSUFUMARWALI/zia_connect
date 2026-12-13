# ZIA Connect - Firestore rules test run

Date: 2026-12-12
Rules tested: `firestore.rules` in this working copy
Result: **95 tests, 95 passed, 0 failed**
Status: rules are SECURITY TESTED on the local emulator. They are **not
deployed**.

The run of 2026-12-12 first had 40 tests. Twenty tests were added with the
profile-create fix (see section 5) and the full suite passed again: 60 of 60.
Stage 2 added 19 role and audit tests (section 7): 79 of 79 passed.
Stage 3 added 16 tests for staff notes, status-only request changes, and the
server-only payment and QR collections (section 6): 95 of 95 passed.

## 1. What was run

The Firestore emulator (cached jar `cloud-firestore-emulator-v1.21.0.jar`,
started by `firebase-tools` 15.23.0) loaded the real `firestore.rules`.
`tool/security/rules_test.mjs` sent signed-in and signed-out requests to the
emulator and checked the result of each one.

No npm package was installed. The script uses only Node's built-in `fetch`.
Identities are unsigned JWTs that the emulator accepts. Staff identity uses a
`role: 'staff'` custom claim in the token, which is the same claim the rules
read.

Nothing was deployed. No request reached the real `zia-connect-airport`
project. The emulator used the demo project id `demo-zia-rules`.

## 2. How to repeat the run

```bash
firebase emulators:start --only firestore --project demo-zia-rules
node tool/security/rules_test.mjs
```

The script clears emulator data first, so repeated runs give the same result.
`firebase.json` now points at `firestore.rules` and sets port 8080.

If port 8080 is already in use, start the emulator from a copy of the rules on
another port and tell the test which port to use:

```bash
FIRESTORE_EMULATOR_PORT=8085 node tool/security/rules_test.mjs
```

The last run used port 8085 for that reason. The rules file was the same file
that this document describes.

## 3. Covered behaviour

Signed out:

- cannot read or list `flights`
- cannot create a profile

Profiles:

- passenger reads and updates own profile
- passenger cannot read or update another profile
- passenger creates own profile only with role `passenger`
- passenger cannot create a profile with role `staff`
- passenger cannot create a profile for another uid
- passenger cannot change own email or role
- staff reads any profile

Published data:

- passenger reads flights, announcements and support config
- passenger cannot publish or edit flights and announcements
- staff writes flights
- a signed-in user without the staff claim cannot write flights

Private requests:

- owner reads own accommodation request, other passenger cannot
- owner creates a request only with status `submitted` and a server timestamp
- passenger cannot create a request for another owner
- passenger cannot create a pre-accepted request
- passenger cannot change or delete a request
- staff changes status, and only to a known status value

Device tokens and read marks:

- owner reads and writes own tokens and read marks
- no passenger reaches another passenger's tokens or read marks
- owner deletes own token, other passenger cannot delete it
- passenger cannot write another passenger's read mark
- an unknown subcollection under a profile is closed

Default deny:

- unknown collections are closed to passengers and staff
- passengers cannot write `notifications`

## 4. Added on 2026-12-12 (profile create and recovery)

- verified passenger creates own profile (was denied before the fix)
- unverified passenger cannot create a profile that claims verification
- verified passenger repairs an existing profile
- passenger reads the repaired profile back
- passenger cannot add an unknown field on create
- passenger cannot add an unknown field on update
- passenger cannot change the stored verification state
- passenger cannot create a profile for a different uid, even when verified
- staff reads another passenger's request and lost-and-found report
- staff closes a lost-and-found report, and cannot use an unknown status
- passenger cannot change own lost-and-found status
- passenger cannot read another lost-and-found report
- user without the staff claim cannot read a private request
- staff creates a notification

## 5. Limits of this run

- The emulator does not prove the deployed project state. Deployment needs
  approval.
- Custom claims are not set by the app. A trusted backend or the Admin SDK
  method `setCustomUserClaims` must set `roles: [...]` before staff writes work
  in production. See section 6.
- Rules tests do not cover Firebase Auth itself (password policy, email
  verification enforcement). Those settings are project configuration.
- Rules tests use unsigned JWTs. They prove the rule logic, not the project
  configuration.

## 6. Added on 2026-12-12 (notes, privacy, payments)

16 tests were added. Run: 95 of 95 passed.

Covered behaviour:

- a staff member with request permission writes and reads an internal note
- a passenger cannot read or write a note, and cannot use another staff uid
- staff cannot change a passenger contact detail or take ownership of a request
- the owner reads their own payment and QR pass; another passenger cannot
- a passenger and a staff account cannot create or change a payment
- a client cannot create a payment event or a QR pass

## 7. Added on 2026-12-13 (staff roles and audit log)

19 tests were added for the Part 2 dashboard. All passed: 79 of 79.

Staff claims in the tests:

| Test account | Claim |
| --- | --- |
| Super administrator | `role: 'staff'`, `roles: ['super_admin']` |
| Flight operations | `roles: ['flight_operations']` |
| Content manager | `roles: ['content_manager']` |
| Passenger services | `roles: ['passenger_services']` |
| Auditor | `roles: ['auditor']` |
| Legacy staff | `role: 'staff'` only |

Covered behaviour:

- flight operations publishes a flight; content manager is refused
- content manager publishes an announcement and a hotel; flight operations is
  refused for both
- passenger services changes a lost-and-found status
- flight operations and the auditor cannot change a request
- the legacy `role: 'staff'` claim cannot publish a flight
- a super administrator writes an audit entry for their own account
- a staff account cannot write an audit entry for another account
- an audit entry without the server timestamp is refused
- no staff account can change or delete an audit entry
- a passenger cannot read the audit log; the auditor can
- the auditor cannot write an audit entry
- a client cannot grant a role through `staff_roles/{uid}`

## Stage 4

- Rules tests: 120 (`FIRESTORE_EMULATOR_PORT=8085 node tool/security/rules_test.mjs`).
- Function tests: 54 (`cd functions && node --test test/*.test.js`).
- Flutter tests: 146 (`flutter test`).

New rules coverage: support request create, read, owner isolation, pre-set
status, missing server timestamp, unknown category, unknown field, short
reference, staff status change, staff subject rewrite, delete; notification
preferences owner-only; redemption nonces and records closed to every client
and readable by staff.

The redemption transaction and the notification send callable need Firebase
Admin credentials. Their decision logic is tested offline; the transaction
itself is not yet run against an emulator.

## Stage 4.5 - emulator integration verification

The earlier note is now out of date. The redemption transaction and the
notification send workflow have run against a local emulator.

Emulator ports for this project are Firestore 8088, Auth 9098 and Functions
5002. Start them with:

```
firebase emulators:start --only auth,firestore,functions --project demo-zia-integration
```

The emulator reads `functions/.env`, which holds a local-only signing secret.
That file is ignored by git. The project stays on the Spark plan and nothing is
deployed.

Tests:

| Suite | Command | Count |
| --- | --- | --- |
| QR callable, real HTTP + transaction | `node --test functions/integration/qr_emulator.test.js` | 11 |
| Notification send, real Firestore + fake FCM | `node --test functions/integration/notifications_emulator.test.js` | 11 |
| Support requests and paging queries | `node tool/security/integration_test.mjs` | 40 |
| Firestore rules | `node tool/security/rules_test.mjs` | 120 |
| Function unit tests | `cd functions && node --test test/*.test.js` | 54 |
| Flutter | `flutter test` | 146 |

QR checks run through the deployed-style callable over HTTP with an Auth
emulator token. They cover a valid redemption, a bad signature, an expired
pass, a pass that is not yet valid, the wrong passenger, the wrong issuer, a
replayed payload, a second redemption, two simultaneous attempts and a caller
with no token. Each refused call is checked for no partial state: the pass
stays `issued` and no redemption record appears.

The notification send runs the same workflow the callable uses, with a fake
messaging object. It checks the stored preference document
`users/{uid}/notification_preferences/prefs`, the older profile map, a missing
token, a duplicate token, partial failure, dead-token cleanup, retryable
errors, an unauthorized caller and an invalid payload. Results report
`accepted` and `failed` only. No message says `delivered` and no real push is
sent.

The rules change in this stage adds a minimum length to a support subject (5)
and description (20), so a malformed request is refused by the server, not only
by the form.

Not covered by an emulator run: the Flutter repository classes are not driven
by a device or browser against the emulator. The paging test sends the same
query shape, not the Dart code, and it uses value cursors, not document
snapshots.
