# Permanent application ID

Approved and applied: `com.ziaconnect.airport`

## Scope of change
- Android: `applicationId` and `namespace` in `android/app/build.gradle.kts` set to `com.ziaconnect.airport`; `MainActivity.kt` moved to package `com.ziaconnect.airport`.
- iOS: `PRODUCT_BUNDLE_IDENTIFIER` set to `com.ziaconnect.airport` in `ios/Runner.xcodeproj/project.pbxproj` (main app and RunnerTests).
- macOS: aligned to `com.ziaconnect.airport`.
- Linux: `APPLICATION_ID` aligned to `com.ziaconnect.airport`.

## Firebase status
- The Firebase project `zia-connect-airport` currently registers one Android app with package name `com.example.zia_connect` and appId `1:752739545466:android:bfb85f20a4cbceed6266c3`.
- No Android app is registered yet with package name `com.ziaconnect.airport`.
- Required follow-up (not done here): register a new Android app in Firebase Console for `com.ziaconnect.airport`, download the new `google-services.json`, and update `lib/firebase_options.dart` and `firebase.json`.
- `android/app/google-services.json` `package_name` was updated to `com.ziaconnect.airport` so the Android build matches the new application ID. The `mobilesdk_app_id` and API key are unchanged and still belong to the old Firebase Android registration; treat this as a build accommodation only.
- iOS Firebase config is not present (`GoogleService-Info.plist` missing, `firebase_options.dart` throws `UnsupportedError` for iOS). Registering an iOS app with bundle id `com.ziaconnect.airport` is a separate follow-up.
- Web and Windows Firebase config is unaffected.

## Status
APPLIED for Android/iOS/macOS/Linux identifiers. Firebase registration refresh pending.