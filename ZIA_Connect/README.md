# ZIA Connect

ZIA Connect is a cross-platform airport application for Zamfara International
Airport (Gusau), Zamfara State, Nigeria.

It has three parts:

1. Passenger Flutter mobile application.
2. Airport staff and admin Flutter Web dashboard.
3. Shared Firebase backend (Firestore, Auth, Cloud Functions).

## Technology stack

- Flutter (Dart) for mobile and web.
- Firebase: Authentication, Cloud Firestore, Cloud Functions, Firebase Messaging.
- Node.js for Cloud Functions.
- JavaScript for Firestore rules and integration tests.

## Project structure

The Flutter project lives at the repository root so it stays buildable.

- `lib/` - passenger app and shared code.
- `lib/admin/` and `lib/admin_main.dart` - staff dashboard.
- `functions/` - Cloud Functions.
- `firestore.rules`, `firestore.indexes.json` - Firestore rules and indexes.
- `firebase.json` - Firebase project and emulator configuration.
- `docs/` - architecture, security, backend, payments, notifications, testing.
- `test/` - Flutter unit and widget tests.
- `integration_test/` - Flutter integration tests against the Firebase Emulator.
- `tool/security/` - Firestore rules and integration tests (Node.js).
- `ZIA_Connect/` - this folder: documentation index, branding, release notes, firebase notes, tests summary.

## Local setup

```bash
flutter pub get
cd functions && npm install
```

## Emulator setup

```bash
firebase emulators:start --only auth,firestore,functions --project zia-connect-airport
```

Emulator ports: Firestore 8088, Auth 9098, Functions 5002.

## Testing commands

```bash
flutter analyze --no-pub
flutter test
cd functions && node --test test/*.test.js
FIRESTORE_EMULATOR_PORT=8088 node tool/security/rules_test.mjs
FIRESTORE_EMULATOR_PORT=8088 node tool/security/integration_test.mjs
```

## Current implementation status

- Passenger app: authentication, flights, announcements, airport guide, accommodation, transport, prayer and Qiblah, support, lost and found, notification preferences and history, profile, settings with account restore, request summaries and history paging. Details: `docs/PASSENGER_APP.md`.
- Staff dashboard: overview, flights, announcements, airport services, hotels, transport, passenger requests, lost and found, staff and roles, audit logs, settings.
- Firebase backend: rules, indexes, Cloud Functions for staff roles, payments, QR and notifications. Not deployed.
- Latest test results: `docs/TEST_QA_REPORT.md`. Blockers: `docs/KNOWN_LIMITATIONS.md`.

## Production blockers

- Production Firestore is disabled. No database created.
- Rules, indexes and Cloud Functions are not deployed.
- No trusted super_admin provisioned.
- Real FCM delivery not configured.
- Payment and storage providers not configured.
- Android release signing not configured (debug key used for release).
- iOS build not run (no macOS/Xcode in this environment).

## Security considerations

- Client role claims are never trusted; staff roles come from custom claims set by trusted backend code.
- No production credentials, service-account files, signing keys or secrets are committed.
- Emulator tests use fake FCM and local-only secrets.

## Build instructions

Passenger app:

```bash
flutter build apk
flutter build web
```

Staff dashboard:

```bash
flutter build web -t lib/admin_main.dart
```

Android release build requires a release signing configuration that is not yet present.

## Contact

Project owner: Yusuf Umar Wali (yusufumarwali7@gmail.com)