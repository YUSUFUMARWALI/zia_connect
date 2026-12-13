# ZIA Connect - Firebase security model

Date: 2026-12-12
Rules file: `firestore.rules` (working copy)
State: **SECURITY TESTED on the local emulator. NOT DEPLOYED.**

## 1. Trust model

- Identity comes from Firebase Authentication only. The signed-in uid is
  `request.auth.uid`.
- Passenger data belongs to one uid. The owner check is `request.auth.uid == uid`.
- Staff identity comes from the custom claim `role == 'staff'`, which only
  trusted backend code can set (Admin SDK `setCustomUserClaims`). A role field
  in a document is never trusted.
- Every unknown path is denied by the final catch-all rule.

## 2. Collections and access

| Path | Read | Write |
| --- | --- | --- |
| `users/{uid}` | owner, staff | owner only; role fixed to `passenger` |
| `users/{uid}/devices/{token}` | owner | owner |
| `users/{uid}/announcement_reads/{id}` | owner | owner |
| `flights`, `airlines` | signed in | roles `super_admin`, `airport_admin`, `operations_manager`, `flight_operations` |
| `announcements` | signed in | roles `super_admin`, `airport_admin`, `content_manager` |
| `airport_services`, `hotels`, `transport_providers`, `app_config/*` | signed in | roles `super_admin`, `airport_admin`, `content_manager` |
| `accommodation_requests`, `transport_requests`, `lost_found_reports` | owner, staff | create by owner with `status == 'submitted'` and server timestamp; status update by roles `super_admin`, `airport_admin`, `operations_manager`, `passenger_services` |
| `staff_notes/{collection}_{id}` | roles `super_admin`, `airport_admin`, `operations_manager`, `passenger_services` | same roles; staff uid and server timestamp pinned |
| `audit_logs` | roles `super_admin`, `airport_admin`, `auditor` | append only, for the signed-in staff uid, with `at == request.time`; no update, no delete |
| `payments/{id}` | owner only | never from a client |
| `payment_events/{id}` | staff | never from a client |
| `qr_passes/{id}` | owner only | never from a client |
| `staff_roles/{uid}` | staff | never from a client |
| `passenger_requests` | owner, staff | staff |
| `notifications` | signed in | staff |
| anything else | denied | denied |

Client-created private requests must use `FieldValue.serverTimestamp()` for
`createdAt`, must start at `submitted`, and must use only the listed fields.
Staff may only move a request to a known status value. The update rule uses
`request.resource.data.diff(resource.data).affectedKeys().hasOnly(['status',
'updatedAt'])`, so a staff account cannot change a passenger's contact
information or take ownership of a request. Internal notes are kept in
`staff_notes`, which a passenger cannot read.

The `roles` claim is a list such as `['super_admin']`. The rules use
`hasAnyRole([...])`, so a wrong or missing claim denies the write. The Part 1
`role: 'staff'` claim still allows staff **reads** and notifications, but it
gives no content write permission. That keeps the older claim useful and stops
it from acting as a broad write key.

## 3. Profile create and recovery (change of 2026-12-12)

### Defect

The original create condition required `emailVerified == false`. A passenger
whose email was already verified could not create or recover the `users/{uid}`
document, and the "repair the profile on sign-in" path in
`AuthController._ensureProfile` failed for that account.

### Fix

```text
allow create: if isOwner(uid)
  && request.resource.data.uid == uid
  && request.resource.data.role == 'passenger'
  && request.resource.data.emailVerified
       == request.auth.token.get('email_verified', false)
  && <field allow-list and text length checks>
```

- Ownership is unchanged: the document path must equal the signed-in uid.
- The role is unchanged: only `passenger` is accepted.
- The verified flag must equal the account token. A passenger cannot claim a
  verified profile, and a verified passenger is no longer locked out.
- The update rule now also keeps `emailVerified` as stored, so the stored flag
  cannot be changed by the client after creation.

Nothing else in the file was weakened.

## 4. Known limits

- The custom claim is not set by the app. Until a trusted backend sets it, staff
  writes fail. That is intended.
- Audit entries written by the browser are append-only and bound to the
  signed-in uid, but a determined staff account can omit its own audit entry.
  The trusted functions in `functions/` write their own entries. Use
  Cloud Audit Logs and a backend trigger for a full guarantee.
- Role assignment is not possible from the browser at all. It needs the
  callable function in `functions/`, which is prepared and tested offline but
  not deployed.
- Rules cannot rate-limit. Abuse limits belong to Firebase App Check and
  Authentication settings.
- Rules tests use unsigned JWTs accepted by the emulator. They prove rule
  logic, not project configuration.

## 5. Test result

`tool/security/rules_test.mjs`: 95 tests, 95 passed, 0 failed, 2026-12-12.
This stage added tests for staff notes, status-only request changes, and the
server-only payment and QR collections. Payment client writes are denied for
passengers and for staff.
Run with the local emulator; see `docs/SECURITY_TESTING.md`.

## Stage 4 additions

- `support_requests`: owner or staff read; owner create with a fixed status,
  server timestamp, known category, known keys and length limits; staff status
  change only; no delete.
- `users/{uid}/notification_preferences/{doc}`: owner read and write only.
- `qr_redeem_nonces` and `qr_redemptions`: staff read, client write denied.
  The redemption function writes them with the Admin SDK.
