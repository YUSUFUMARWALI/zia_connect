# ZIA Connect - notifications

Date: 2026-12-12
State: device token registration works; no notification is sent by the app.
Sending needs a trusted server and the Blaze plan.

## 1. What exists

`lib/core/firebase/notification_service.dart`:

- asks for permission on Android and iOS (no-op on web)
- reads the FCM token and stores it at `users/{uid}/devices/{token}` with the
  platform name and a server timestamp
- stores a refreshed token on `onTokenRefresh`
- re-registers the token when the signed-in user changes
- reads `data.destination` from a tapped notification and records it in
  `pendingDestination`
- reads `getInitialMessage()` for a cold start
- fails quietly: a notification problem never stops the app

`firestore.rules` lets a passenger write and delete only their own device
tokens.

## 2. What is missing

| Item | Why it is not done |
| --- | --- |
| Sending a message | needs `firebase-admin` messaging on a trusted server, which needs the Blaze plan |
| Foreground banner | needs `flutter_local_notifications`; not approved |
| Notification preferences UI | the profile field exists only as a model idea; no screen yet |
| Topic subscriptions | a product decision: per-flight or per-airport |
| Token cleanup on sign-out | planned; a stale token is harmless because it stays under the old uid |
| Deep link routing | the destination key is stored, but no screen consumes it yet |

## 3. Required server behaviour (when approved)

A trusted function, for example `onDocumentUpdated` on `flights`, must:

1. Read the changed document.
2. Build the message with a `destination` data key.
3. Send with `admin.messaging().sendEachForMulticast`.
4. Remove tokens that return `messaging/registration-token-not-registered`.
5. Write a notification record with the delivery result.

A notification is reported as delivered only when the provider returns a
message id. A client request is not a delivery.

## 4. Destination keys

| Key | Screen |
| --- | --- |
| `updates` | passenger updates list |
| `flights` | flight list |
| `request` | passenger requests |

The keys are fixed strings, so a message cannot open an arbitrary route.

## 5. Test state

The service is covered by the app startup path (`NotificationService.initialize`
is called but does not block startup). There is no widget test for FCM itself:
the plugin has no emulator. Permission denial and token failure paths are
guarded with try/catch and a debug log.

## 6. Stage 4 additions (not deployed)

### Passenger choices

`users/{uid}/notification_preferences/prefs` stores three switches:
`flightUpdates`, `announcements`, `requestUpdates`. All start on. Only the
owner reads or writes the document. The settings screen writes a switch only
after Firestore accepts it, and puts the old value back if the write fails.

### Token lifecycle

- The token is saved under `users/{uid}/devices/{token}` after sign-in.
- A token refresh replaces the stored value.
- Sign-out calls `NotificationService.removeToken()` while the passenger is
  still signed in: it deletes the device document, then deletes the local
  token. A failure is logged and never blocks the sign-out.

### Routing

`pendingDestination` holds one destination. The shell reads it, opens the
screen or tab, then clears it. Known keys: `updates`, `flights`, `requests`,
`support`, `home`. An unknown key is ignored.

A message that arrives while the app is open goes to `foregroundMessage`. The
shell shows it in a bar with a "View all" action that routes to the same
destination. A shown bar is not proof of delivery.

### Trusted send

`functions/src/notifications.js` holds the logic:

- `validateNotification` checks title (120), body (500), topic, destination
  and audience (500 accounts).
- `planDispatch` skips a passenger with no token, with the topic switched off,
  or with a token another account already claimed.
- `classifySendError` marks a dead token so the backend deletes it.
- `summariseSend` reports `accepted`, `failed`, `invalidTokens` and
  `notAttempted`. It never reports `delivered`.

`sendPassengerNotification` (callable, `africa-south1`) needs a staff token
with the announcement permission. It reads the devices and the stored choices,
sends with `sendEach`, deletes dead tokens, writes a `notifications` record
with the counts, and writes an audit entry. For `audience: 'all'` it reads up
to 200 accounts and reports `truncated` when it stops at that limit.

### History

The settings screen opens a history list of `notifications`, newest first. It
shows what the airport sent, not what a device displayed.

### Tests

`functions/test/notifications.test.js` (14 tests) covers validation, planning,
duplicates, dead-token classification and the summary that never claims
delivery.
