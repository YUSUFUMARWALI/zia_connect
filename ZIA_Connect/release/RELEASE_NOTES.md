# ZIA Connect - Release notes

## Current version

- Version name: 1.0.0
- Version code: 1
- Status: Pre-release (not published).

## Passenger application (2026-12-19)

- Language and appearance are saved to the passenger account and restored on
  start and sign-in. Sign-out returns to the defaults.
- Dashboard shows a passenger request summary and a notification history
  entry.
- Request history and support request history have "Load more" paging (20 rows
  at a time). Support history has retry after error and pull to refresh.
- Settings shows a privacy note and an error when the account save fails.
- Lost-and-found reports are text only; no image upload.
- QR validation and payment flows are unchanged and out of this scope.

## Android

- Application ID: `com.ziaconnect.airport` (Firebase Android registration
  refresh pending owner approval).
- Min/target SDK: 24 / 36 (Flutter defaults).
- Signing: release build uses the debug signing key. A production signing key
  is required before release.
- App icon: generated from the approved `ziaconnect.app icon.png` artwork
  (Android legacy, adaptive foreground/background and iOS set).
- Launcher label: `ZIA Connect`.
- Cleartext traffic: enabled only in the debug manifest. Release manifest does
  not set it.
- Native launch screen: default white Flutter launch screen (not branded).
- In-app splash screen: dark emerald theme with brand text.

## iOS

- Not built in this environment (no macOS/Xcode).
- Bundle identifier set to `com.ziaconnect.airport`; display name `ZIA Connect`.
- No `GoogleService-Info.plist`, no iOS Firebase options, no Podfile, no
  signing/provisioning. See `docs/IOS_PREPARATION.md`.

## Web (staff dashboard)

- Build: `flutter build web -t lib/admin_main.dart --release`.
- Manifest, title and generated icons use ZIA Connect branding.
- Sign-in page verified in a local browser at 1440 x 900 and 390 x 844.
- Signed-in screens not verified (no staff account).

## Known blockers

- Firebase Android registration still points to the old package.
- Production Firestore disabled.
- Rules, indexes and Cloud Functions not deployed.
- No trusted super_admin provisioned.
- Real FCM and payment providers not configured.
- Android release signing not configured.
- Android/iOS native launch screens not branded.
- Physical-device verification not done in this pass.
- iOS build not verified.
