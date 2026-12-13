# Proposed permanent application ID

Current (default, must not ship): com.example.zia_connect (Android), com.example.ziaConnect (iOS).

Proposed (pending owner approval): com.ziaconnect.airport

## Implications
- Android: update applicationId and namespace in android/app/build.gradle.kts.
- iOS: update PRODUCT_BUNDLE_IDENTIFIER in ios/Runner.xcodeproj/project.pbxproj.
- Firebase: register new Android and iOS apps in Firebase Console, download new google-services.json and GoogleService-Info.plist, update lib/firebase_options.dart.
- Web and Windows Firebase config is unaffected.
- Play Store/App Store: the ID becomes permanent for the listing.

## Status
BLOCKED: waiting for owner approval before any change.
