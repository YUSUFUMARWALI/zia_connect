# iOS preparation checklist (Windows environment)

## Inspected (2026-12-19)
- CFBundleDisplayName: `ZIA Connect` (corrected from `Zia Connect`; not built).
- CFBundleName: `zia_connect`.
- IPHONEOS_DEPLOYMENT_TARGET: 13.0.
- PRODUCT_BUNDLE_IDENTIFIER: `com.ziaconnect.airport` (applied) and
  `com.ziaconnect.airport.RunnerTests`.
- App icon assets: 22 files generated from the approved artwork in
  `Assets.xcassets/AppIcon.appiconset`.
- `ios/Runner/GoogleService-Info.plist`: NOT PRESENT.
- `lib/firebase_options.dart`: no iOS entry; it throws `UnsupportedError` on
  iOS.
- `ios/Podfile`: NOT PRESENT. CocoaPods integration is not set up yet.
- Info.plist permission descriptions: none present. Current plugins do not use
  camera, location, or contacts, so no new description is added now. Add a
  description if such a plugin is added later.
- Push notification: no `aps-environment` entitlement and no
  `Runner.entitlements` file. FCM push is not configured.
- Launch screen: default white `LaunchScreen.storyboard` with the template
  `LaunchImage`; not branded.
- Signing: no development team or provisioning profile configured.

## macOS / Xcode handover checklist

1. Copy the repository to a Mac with Xcode and CocoaPods.
2. Run `flutter pub get`.
3. Ensure `ios/Podfile` is generated and run `pod install` (normally via
   `flutter build ios --no-codesign`).
4. Register a new iOS app in Firebase project `zia-connect-airport` with
   bundle ID `com.ziaconnect.airport` (owner approval required). Do not delete
   the existing Android registration.
5. Download `GoogleService-Info.plist` and add it to
   `ios/Runner/GoogleService-Info.plist` and to the Runner target in Xcode.
6. Regenerate Firebase options and add the iOS configuration to
   `lib/firebase_options.dart` (FlutterFire CLI or manual values).
7. Select the Apple development team and signing in Xcode. Use a provisioning
   profile that matches `com.ziaconnect.airport`.
8. If push is approved: enable the Push Notifications capability, add the
   `aps-environment` entitlement, upload the APNs key to Firebase, and verify
   on a real device.
9. Review `Info.plist` permission descriptions if new plugins need them.
10. Build and run on a simulator and a real device. Verify the in-app services,
    sign-in, Firebase connectivity and the launch screen.
11. Optionally brand the iOS launch screen with the approved logo on emerald.

## Status
BLOCKED: no macOS/Xcode available. Not built or verified.
