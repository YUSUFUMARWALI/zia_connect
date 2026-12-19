# Permanent application ID

Approved and applied: `com.ziaconnect.airport`

## Scope of change
- Android: `applicationId` and `namespace` in `android/app/build.gradle.kts` set to `com.ziaconnect.airport`; `MainActivity.kt` moved to package `com.ziaconnect.airport`.
- iOS: `PRODUCT_BUNDLE_IDENTIFIER` set to `com.ziaconnect.airport` in `ios/Runner.xcodeproj/project.pbxproj` (main app and RunnerTests).
- macOS: aligned to `com.ziaconnect.airport`.
- Linux: `APPLICATION_ID` aligned to `com.ziaconnect.airport`.

## Firebase status (checked 2026-12-19)

Firebase project: `zia-connect-airport` (project number `752739545466`).

Platform registrations represented in the current configuration:

| Platform | App ID represented | Where it is used | Registered in Firebase? |
| --- | --- | --- | --- |
| Android | `1:752739545466:android:bfb85f20a4cbceed6266c3` | `lib/firebase_options.dart` (android), `firebase.json` | Yes, one Android app with package `com.example.zia_connect` |
| Web | `1:752739545466:web:1c477a75d4b58c226266c3` | `lib/firebase_options.dart` (web), `firebase.json` | Represented in the project (web config not changed in this pass) |
| Windows | `1:752739545466:web:f1cfa20370f279486266c3` | `lib/firebase_options.dart` (windows), `firebase.json` | Uses the same web app type configuration |
| iOS / macOS / Linux | None | `firebase_options.dart` throws `UnsupportedError` | Not configured |

No Android app is registered yet with package name `com.ziaconnect.airport`.
The existing Android registration for `com.example.zia_connect` must stay
intact and must not be deleted or edited.

## Difference between local files and real Firebase registration

- `android/app/google-services.json`: `package_name` was changed locally to
  `com.ziaconnect.airport` so the Gradle build accepts the new application ID.
  Its `mobilesdk_app_id` (`1:752739545466:android:bfb85f20a4cbceed6266c3`) and
  API key are still from the old Android registration. This file is a **build
  accommodation only**, not authentic configuration for the new package.
- `lib/firebase_options.dart`: the Android `appId` still points to the old
  Android registration. The Web and Windows entries are unchanged.
- `firebase.json`: the FlutterFire section still points to the old Android
  `appId`.
- Firebase Console and Firebase services do not know about
  `com.ziaconnect.airport` yet. Runtime Firebase Auth or Firestore calls from
  the new Android app are not validated against a matching Firebase Android app
  registration until this is refreshed.
- Do not treat the edited `google-services.json` as proof of Firebase
  connectivity. No production service was enabled, created or deployed.

## Exact steps to register a second Android app (owner approval required)

Do not run these steps until the owner approves this console action.

1. Open the Firebase Console for project `zia-connect-airport`.
2. Go to **Project settings** > **General** > **Your apps**.
3. Select **Add app** > **Android**.
4. Enter Android package name: `com.ziaconnect.airport`.
5. Optional app nickname: `ZIA Connect Airport`.
6. Leave the SHA-1 / SHA-256 fields empty unless Google Sign-In or App Check is
   approved later. The project has no such configuration now.
7. Select **Register app**. Do not delete or modify the existing
   `com.example.zia_connect` app.
8. Download the new `google-services.json` and place it at
   `android/app/google-services.json`. The downloaded file can contain both
   Android clients; keep the file unchanged.
9. Read the new Android `appId` and API key from the downloaded file. Update
   `lib/firebase_options.dart` (`android` block) and `firebase.json`
   (`flutter.platforms.android.default.appId` and
   `flutter.platforms.dart.configurations.android`).
10. Do not enable Firestore, Cloud Functions, billing, or other production
    services.

## Files to download or regenerate after registration

- `android/app/google-services.json` (new download from Firebase Console).
- `lib/firebase_options.dart` (Android `appId` and API key update, or
  regeneration with FlutterFire CLI).
- `firebase.json` (Android and Dart configuration appId update, if regenerated).
- `ios/Runner/GoogleService-Info.plist` (separate iOS app registration, still
  pending).

## FlutterFire CLI status

- Installed as a Dart pub global package: `flutterfire_cli 1.4.0`
  (`dart pub global list`).
- The launcher is at
  `C:\Users\ADMIN\AppData\Local\Pub\Cache\bin\flutterfire.bat`. It is not on
  the shell PATH.
- The CLI can regenerate configuration after the console registration and a
  Firebase login. It must not create or register apps without owner approval.
- Example command after approval (check flags with `flutterfire configure
  --help` first):

  ```bash
  flutterfire configure --project=zia-connect-airport \
    --platforms=android,web,windows \
    --android-package-name=com.ziaconnect.airport \
    --out=lib/firebase_options.dart
  ```

- Review `git diff` after any regeneration. Compare every changed value before
  committing. Do not run it against production services to enable them.
- iOS registration is a separate follow-up and needs `--ios-bundle-id` with the
  same bundle identifier on macOS/Xcode.

## Status
APPLIED for Android/iOS/macOS/Linux identifiers.
PARTIALLY VERIFIED: debug APK uses `com.ziaconnect.airport` and builds.
BLOCKED: Firebase Android registration for `com.ziaconnect.airport` is not
created (owner approval pending). iOS Firebase configuration is absent.
