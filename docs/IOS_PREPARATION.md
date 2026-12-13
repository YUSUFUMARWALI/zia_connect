# iOS preparation checklist (Windows environment)

## Inspected
- CFBundleDisplayName: Zia Connect
- CFBundleName: zia_connect
- IPHONEOS_DEPLOYMENT_TARGET: 13.0
- PRODUCT_BUNDLE_IDENTIFIER: com.example.ziaConnect (default, must change)
- App icon assets present and regenerated.

## Still needed on macOS/Xcode
- Update bundle identifier to the approved permanent ID.
- Add GoogleService-Info.plist and update firebase_options.dart for iOS.
- Set development team and signing.
- Review Info.plist permission descriptions.
- Configure push notification capabilities if approved.
- Build and test on macOS/Xcode.

## Status
BLOCKED: no macOS/Xcode available. Not built.
