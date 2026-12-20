# Known limitations and blockers

- Production Firebase is disabled; no live data and no production Firestore.
- Settings (language and appearance) are saved to `users/{uid}.preferences` and
  restored on start and sign-in. They need a signed-in account and a working
  Firestore write; a failed write shows an error and keeps the change only for
  the current session.
- Request and support history use "Load more" that raises the query limit
  (20 rows at a time, up to the repository limit). They do not use Firestore
  cursors.
- Announcement expiry is not implemented: announcements have no expiry field,
  and drafts without `publishedAt` are not returned by the passenger query.
- Lost-and-found is text only. Image upload needs the `firebase_storage`
  dependency and approved storage rules.
- Support contacts can be copied. Tap-to-call and tap-to-email need the
  `url_launcher` dependency.
- Prayer times use fixed airport coordinates. Device GPS needs the
  `geolocator` dependency. The Qiblah bearing is calculated and is not a live
  compass reading.
- Android release APK builds, but it is signed with the debug key; not Play
  Store ready. See `docs/ANDROID_SIGNING.md`.
- If a release build fails with `package dev.flutter.plugins.integration_test
  does not exist`, delete the generated gitignored file
  `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java`
  left by a debug build and rebuild.
- Android application ID is `com.ziaconnect.airport`. The Firebase Android
  registration and `lib/firebase_options.dart` still reference the old
  package `com.example.zia_connect`; registration refresh requires owner
  approval (see `docs/APP_ID_PROPOSAL.md`).
- The local `android/app/google-services.json` package name was edited to
  match the new ID. Its app ID and API key still belong to the old Firebase
  registration. It is not proof of Firebase connectivity.
- iOS has no `GoogleService-Info.plist`, no iOS entry in
  `firebase_options.dart`, no `ios/Podfile`, and no signing/provisioning on
  this Windows machine. iOS is not built.
- Native launch screens are not branded: Android `launch_background.xml` is
  the default white screen; iOS `LaunchScreen.storyboard` is the default white
  screen. The in-app splash screen uses the emerald theme and brand text.
- Physical-device verification is blocked: the Infinix X6720 device was not
  connected during this pass.
- Dart integration tests are blocked on device (auth emulator networking; no
  Android emulator installed).
- Dashboard signed-in screens are not verified in a browser (no staff account;
  no account was fabricated).
- Payment provider is not approved; the repository refuses all payment work.
- FCM delivery is not activated.
- Admin pagination Dart integration test is not written.
- Host memory is limited (8 GB). Builds are slow and the Functions emulator
  can time out on first load.
