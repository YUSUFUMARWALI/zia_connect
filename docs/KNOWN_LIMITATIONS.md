# Known limitations and blockers

- Production Firebase is disabled; no live data and no production Firestore.
- Android uses debug signing; not Play Store ready.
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
