# Passenger support requests

Status: implemented in the passenger app and the staff dashboard. Rules and
functions are tested on the local emulator only. Nothing is deployed.

## 1. Data

Collection: `support_requests/{reference}`.

The document id is the request reference. A second write with the same id is an
update, and the rules allow a passenger only to create. So a duplicate
reference cannot overwrite an existing request.

| Field | Type | Limit |
|---|---|---|
| `ownerUid` | string | must equal the caller uid |
| `reference` | string | 8 to 24 characters, `ZIA-XXXXXXXX-XXXX` |
| `category` | string | see the list below |
| `subject` | string | 5 to 120 characters |
| `description` | string | 20 to 1000 characters |
| `contactPhone` | string | 0 to 20 characters |
| `status` | string | `submitted` on create |
| `createdAt` | timestamp | server time only |
| `updatedAt` | timestamp | server time only |

Categories: `flight`, `baggage`, `terminal`, `accessibility`, `lost_item`,
`feedback`, `complaint`.

Statuses: `submitted`, `in_review`, `resolved`, `closed`. Only a staff role
with the request permission changes the status. The rules allow that change to
touch `status` and `updatedAt` only.

## 2. Reference

`generateSupportReference` builds `ZIA-` + 8 base-36 characters of the time +
4 characters from an alphabet without `0`, `O`, `1` and `I`.

The rules check the length and refuse a short or empty value. The app shows the
reference only after Firestore accepted the write.

## 3. Passenger app

- `SupportScreen` has two actions: send a request, and view my requests.
- `SupportRequestFormScreen` checks the category, subject and description
  before the write, then shows the success dialog with the reference.
- `SupportRequestHistoryScreen` watches the passenger's own requests, so a
  status change appears without a manual refresh. It has loading, empty and
  error states, and the detail dialog shows the description and timestamps.

Contact numbers are stored on the request. The rules allow only the owner and
staff to read the document, and the list query is filtered by `ownerUid`.

## 4. Staff dashboard

`support_requests` is an `AdminResource`. Staff see it in Passenger requests
and in the sidebar, if their role has `manageRequests`.

Staff can change the status and keep an internal note. Notes live in
`staff_notes/{collection}_{recordId}`, so a passenger never reads them.

## 5. Indexes

`firestore.indexes.json` has:

- `support_requests`: `ownerUid` + `createdAt` for the passenger history.
- `support_requests`: `ownerUid` + `reference` if a reference lookup is added.

The indexes are prepared, not deployed.

## 6. Tests

- `test/unit/support_notifications_test.dart`: reference format, model
  parsing, limits, service validation and failed writes.
- `test/widget/support_notifications_test.dart`: form validation, success
  dialog, failed write, empty history, listed history with status, list error.
- `tool/security/rules_test.mjs`: owner create and read, other owner denied,
  pre-resolved create denied, missing server timestamp denied, unknown
  category and field denied, passenger status change denied, staff status
  change allowed, staff subject rewrite denied, delete denied.
