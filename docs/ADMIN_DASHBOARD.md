# ZIA Connect - Staff administration dashboard

Date: 2026-12-13
Status: management screens IMPLEMENTED, TESTED on the local emulator and in a
real browser (login screen). Nothing is deployed. Firestore stays off in the
production project.

## 1. Entrypoint

The dashboard is a second Flutter entrypoint in the same project:

```bash
flutter run -d chrome -t lib/admin_main.dart
flutter build web -t lib/admin_main.dart
```

`lib/admin_main.dart` starts Firebase, then shows `AdminGate`. The passenger
app entrypoint `lib/main.dart` is unchanged.

## 2. Architecture

| Layer | File | Purpose |
| --- | --- | --- |
| Model | `lib/admin/models/staff_role.dart` | Seven roles, seven permissions, claim parsing |
| Model | `lib/admin/models/admin_resource.dart` | One definition per managed collection: fields, list columns, status field, publish field, permissions |
| Service | `lib/admin/services/staff_auth_service.dart` | Staff sign-in, token claim read, sign-out |
| Repository | `lib/admin/repositories/admin_repository.dart` | Counts, list, create, update, delete, publish, audit read/write, role assignment refusal |
| Format | `lib/admin/utils/admin_format.dart` | Table cell and timestamp formatting |
| Export | `lib/admin/utils/admin_export.dart` | CSV of the visible columns, with correct quoting |
| Screen | `lib/admin/screens/admin_gate.dart` | Login, dashboard or access-denied decision |
| Screen | `lib/admin/screens/admin_login_screen.dart` | Staff sign-in form |
| Screen | `lib/admin/screens/admin_shell.dart` | Responsive sidebar, top bar, section routing, account page |
| Screen | `lib/admin/screens/admin_overview_screen.dart` | Operational counts |
| Screen | `lib/admin/screens/admin_collection_screen.dart` | List, table/card, create, edit, delete, publish, status change |
| Screen | `lib/admin/screens/admin_requests_screen.dart` | Accommodation and transport request tabs |
| Screen | `lib/admin/screens/admin_staff_screen.dart` | Role and permission matrix, read-only |
| Screen | `lib/admin/screens/admin_audit_screen.dart` | Audit log, read-only |
| Screen | `lib/admin/screens/admin_settings_screen.dart` | Backend state, read-only |
| Widget | `lib/admin/widgets/admin_record_form.dart` | Create and edit dialog |
| Widget | `lib/admin/widgets/admin_states.dart` | Permission-denied state |

The dashboard is resource driven. One `AdminResource` value declares the
Firestore collection, the view permission, the write permission, the form
fields, the table columns and the status choices. `AdminCollectionScreen`
draws one management screen from that definition. A new collection therefore
needs no new screen code, and every screen gets the same loading, empty,
error and permission-denied states.

## 3. Sections

| Section | Collection | View permission | Write permission |
| --- | --- | --- | --- |
| Dashboard | counts only | `viewDashboard` | none |
| Flight management | `flights` | `manageFlights` | `manageFlights` |
| Arrivals | `flights` where `direction == arrivals` | `manageFlights` | `manageFlights` |
| Departures | `flights` where `direction == departures` | `manageFlights` | `manageFlights` |
| Airlines | `airlines` | `manageFlights` | `manageFlights` |
| Announcements | `announcements` | `manageAnnouncements` | `manageAnnouncements` |
| Airport services | `airport_services` | `manageContent` | `manageContent` |
| Hotels | `hotels` | `manageContent` | `manageContent` |
| Ground transport | `transport_providers` | `manageContent` | `manageContent` |
| Passenger requests | `accommodation_requests`, `transport_requests` | `manageRequests` | status only |
| Lost and found | `lost_found_reports` | `manageRequests` | status only |
| Staff and roles | token claim, role matrix | `manageStaff` | none |
| Audit logs | `audit_logs` | `viewAudit` | append only |
| Settings | backend state | `viewDashboard` | none |
| My account | token claim | `viewDashboard` | none |

A passenger record is never created or deleted by staff in this dashboard.
Staff change the status only. Passenger contact details stay with the record.

## 4. Roles and permissions

| Role | Claim value | Permissions |
| --- | --- | --- |
| Super Administrator | `super_admin` | all |
| Airport Administrator | `airport_admin` | dashboard, flights, announcements, requests, content, audit |
| Operations Manager | `operations_manager` | dashboard, flights, requests |
| Flight Operations Staff | `flight_operations` | dashboard, flights |
| Passenger Services Staff | `passenger_services` | dashboard, requests |
| Content Manager | `content_manager` | dashboard, announcements, content |
| Read-only Auditor | `auditor` | dashboard, audit |

Rules of the model:

- Roles come from the signed-in account token, read with
  `getIdTokenResult(true)`.
- Accepted claim shapes: `roles: ['super_admin']`, a comma-separated `roles`
  string, or `staffRoles`.
- Unknown claim values are ignored. `role: 'staff'` (the Part 1 rules claim)
  gives no dashboard role and no content write permission.
- Only the Super Administrator has `manageStaff`.
- The Read-only Auditor has no change permission.
- Navigation shows only sections whose permission is present, and each screen
  checks the permission again before it reads or writes.
- A passenger account that signs in is signed out again and told why.

## 5. Security model

Three checks stand between a staff account and a change:

1. **Navigation.** The sidebar lists a section only when the token role has
   its permission.
2. **Screen.** `AdminCollectionScreen` refuses the read and every write
   without the permission. A hidden button is not the only guard.
3. **Server rules.** `firestore.rules` checks the `roles` claim on every write.
   A client that calls Firestore directly is refused.

Additional rules:

- Staff roles are custom claims. Only the Admin SDK can set one.
  `AdminRepository.assignRole` always throws `server-required`; the dashboard
  has no role form.
- `staff_roles/{uid}` is readable by staff and writable by nobody from a
  client.
- An audit entry can be created only for the signed-in staff uid, only with
  the server timestamp, and never changed or deleted.
- A passenger read of `audit_logs` is refused.
- Staff may change only the status of a passenger request. The rules compare
  the changed keys and refuse a contact-detail change or an owner change.
- Internal staff notes live in `staff_notes/{collection}_{recordId}`. Only a
  role with request permission can read or write them. The passenger cannot
  read that collection, so a note never appears in their own record.

## 6. Backend operations (prepared, not deployed)

`functions/` contains the trusted operations:

| File | Purpose |
| --- | --- |
| `functions/src/roles.js` | Pure role rules: known roles, permission matrix, self-change refusal, claim plan that keeps other claims |
| `functions/src/index.js` | Callable `assignStaffRole` and `revokeStaffRole` in `africa-south1`: check the caller token, set the claim with the Admin SDK, write `staff_roles/{uid}` and an audit entry |
| `functions/test/roles.test.js` | Nine offline tests with `node --test` |
| `functions/package.json` | Node 20, `firebase-admin` and `firebase-functions` |

Run the offline tests with no install:

```bash
node --test functions/test/roles.test.js
```

Deployment needs `npm install` in `functions/`, the Blaze plan and explicit
approval. The functions are NOT deployed.

Limitation: until the functions are deployed, no account can hold a role, so
no account can open the dashboard in production. This is intended.

## 7. Dashboard behaviour

- **Loading**: every screen shows the loading view while it reads.
- **Empty**: an empty collection shows a clear message and a create action.
  The dashboard never invents a record.
- **Error**: a mapped, friendly message and a retry action. No stack trace.
- **Permission denied**: the section explains which permission is missing.
- **Success**: a success message appears only after the Firestore write
  completes. If the audit entry then fails, the message says
  "Saved, but the audit entry failed."
- **Search**: a text field filters the loaded records on the client. The
  record count shows `n of m` when a filter is active.
- **Paging**: 25 records per page with previous and next controls. The sort is
  newest first. Paging is over the loaded set (limit 200) until Firestore
  indexes are approved.
- **Export**: a CSV preview of the loaded and filtered records, with only the
  columns on screen. Copy puts the text on the clipboard. There is no file
  write and no share sheet.
- **Staff notes**: request and lost-and-found rows have a `Staff note` action.
  The note is saved in `staff_notes` with the staff uid and a server
  timestamp, and the write is audited.
- Responsive: sidebar at 1000 px and wider, drawer below. Tables at 720 px and
  wider, record cards below.

## 8. Tests

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze --no-pub` | 0 errors, 0 warnings, 34 info (all in legacy files) |
| Flutter tests | `flutter test` | **107 passed, 0 failed** |
| Rules tests | `FIRESTORE_EMULATOR_PORT=8085 node tool/security/rules_test.mjs` | **95 passed, 0 failed** |
| Functions tests | `node --test functions/test/*.test.js` | **29 passed** (9 role, 10 payment, 10 QR) |
| Web build | `flutter build web -t lib/admin_main.dart` | passed, `build/web` |

New Flutter tests cover:

- every section for the super administrator, and section hiding per role
- the empty list state
- flight creation through the form, with the date picker, and the audit entry
- announcement publish
- accommodation request status change
- the auditor cannot open lost and found
- list error state with retry
- audit log rendering
- staff screen and the refusal of a client role change
- the drawer at tablet width
- resource metadata, read-only request resources, the permission matrix
- search over loaded records, and paging at 26 records
- saving an internal staff note, with its audit entry
- the CSV export preview
- money in minor units, payment validation and transitions, the unconfigured
  payment repository, QR payload parsing and checks, CSV quoting

New rules tests cover role-scoped writes for every role group, audit log
append-only behaviour, and the refusal of a client role grant.

## 9. Browser check

The web build was served on `127.0.0.1:8090` and opened in the local browser.
The staff sign-in screen renders with the emerald and gold theme. A signed-in
dashboard cannot be shown in the browser yet, because no account has a role
claim and Firestore is off. The dashboard screens are covered by widget tests
with fake data.

## 10. Approvals needed

1. Firestore activation and database creation (`africa-south1` recommended).
2. Rules deployment (`firebase deploy --only firestore:rules`).
3. Cloud Functions deployment for role assignment.
4. A first staff account with a `super_admin` claim, set once with the Admin
   SDK. Do not create one without approval.

See `docs/DEPLOYMENT.md` and `docs/FIREBASE_SECURITY.md`.

## 11. Stage 4 changes

- New section: Support requests, in Passenger requests and in the sidebar, for
  roles with `manageRequests`. Staff change the status and keep an internal
  note.
- The list reads one page at a time with a cursor. The screen shows "Page N",
  a next arrow only when the server has more, and a count for the page.
- The search asks the server for a prefix match on the resource search field.
  It does not download the collection. A short pause (400 ms) groups typing.
- The empty state separates "no records yet" from "no matching record" and
  from an empty page.
- Settings can now save the support contacts (`app_config/support`) for a role
  with `manageContent`. The save writes an audit entry, and the screen says so
  only after the write completes.
- Hotel images are unchanged. No storage provider is approved, so no upload
  path exists.
