# Test and QA report

Date: 2026-12-19. Working tree tested: `bac0de0` plus the documentation update
from Master Prompt 4 (no application code changed).

## Fresh test results (current working tree)

- `dart analyze`: 25 issues, all `info`; 0 errors, 0 warnings.
- `flutter test`: 146 passed, 0 failed.
- Firestore rules (`node tool/security/rules_test.mjs`, demo-zia-rules on
  127.0.0.1:8088): 120 passed, 0 failed.
- Node integration (support/paging, `tool/security/integration_test.mjs`):
  40 passed, 0 failed.
- Cloud Functions unit tests (`node --test test/*.test.js`): 54 passed,
  0 failed.
- QR redemption integration (Functions + Auth + Firestore emulator):
  11 passed, 0 failed.
- Notification emulator integration: 11 passed, 0 failed.
- Android debug build: succeeded. Fresh APK verified with aapt:
  package `com.ziaconnect.airport`, versionCode `1`, versionName `1.0.0`,
  label `ZIA Connect`, launchable activity
  `com.ziaconnect.airport.MainActivity`, minSdk 24, targetSdk 36.
- Flutter Web dashboard build
  (`flutter build web -t lib/admin_main.dart --release`): succeeded
  (`build/web`).
- Android release build: not run (release signing still uses the debug key).
- iOS build: not run (no macOS/Xcode).

Note: the first Functions emulator start timed out while loading function
definitions on this low-memory host. After a restart the functions loaded and
the QR and notification integration suites passed.

## Device and browser verification

- Physical device (Infinix X6720, Android 14): the device was listed at the
  start of the audit, then disconnected before install. `adb devices` returned
  no devices for the rest of the session. No APK was installed and no device
  screens verified. Status: BLOCKED.
- Web dashboard in local browser:
  - Desktop 1440 x 900: sign-in page rendered. Branding, email/password fields
    and the Sign in button were present. Empty submit showed
    "Enter a valid email address." and "This field is required.".
  - Mobile 390 x 844: sign-in page rendered inside the viewport. Fields and
    buttons fit without visible overflow. Same validation messages appeared.
  - Signed-in screens, responsive navigation, and the role-gated pages were not
    opened in the browser. They need a real staff account. No account was
    created or bypassed. Status: BLOCKED.
- Console: only startup debug messages and one service-worker slow-load
  warning. No uncaught error appeared on the sign-in page.

## Dart integration tests (`integration_test/`)

- `smoke_test.dart`, `support_request_integration_test.dart`,
  `notification_preferences_integration_test.dart`.
- Status: BLOCKED on physical device (auth emulator networking issue remains;
  no Android emulator is installed). Not run end-to-end.

## Admin pagination Dart test

- Status: NOT STARTED. Admin pagination has widget and Node integration
  coverage in the passing suites above.

## Security regression summary

The passing suites cover:

- Passenger document reads/writes are limited to the signed-in passenger.
- Staff access is gated by role claims; super-admin role changes run only in
  trusted Cloud Functions.
- Clients cannot write redemption nonces, redemption records, notifications or
  payment results.
- QR redemption checks the signature, issuer, expiry, state, passenger binding
  and replay, including concurrent attempts.
- Support request validation and staff-only notes.

## Label key
Passed / Failed / Blocked / Not run / Previously passed, not reverified.
