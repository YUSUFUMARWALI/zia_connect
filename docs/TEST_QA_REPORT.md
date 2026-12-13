# Test and QA report

## Latest run results
- flutter analyze --no-pub: 40 issues, all info, 0 errors, 0 warnings.
- flutter test: 146 passed, 0 failed.
- Firestore rules (demo-zia-rules): 120 passed, 0 failed.
- Node integration (support/paging): 40 passed, 0 failed.
- Cloud Functions (node --test): 54 passed, 0 failed.
- QR redemption integration (emulator): 11 passed, 0 failed.
- Android debug build: succeeded (app-debug.apk).
- Flutter Web dashboard build: succeeded (build/web).
- Android release build: not run (debug signing only).
- iOS build: not run (no macOS/Xcode).

## Dart integration tests (integration_test/)
- smoke_test.dart, support_request_integration_test.dart, notification_preferences_integration_test.dart.
- Status: BLOCKED on physical device (auth emulator unreachable). Not run end-to-end.

## Admin pagination Dart test
- Status: NOT STARTED.

## Label key
Passed / Failed / Blocked / Not run / Previously passed, not reverified.
