# Known limitations and blockers

- Production Firebase is disabled; no live data.
- Android uses debug signing; not Play Store ready.
- Android application ID changed to com.ziaconnect.airport. Firebase Android app registration and google-services.json still reference the old package; refresh required before release.
- iOS not built (no macOS/Xcode).
- Payment provider not approved; repository refuses all requests.
- FCM delivery not activated.
- Dart integration tests blocked on device (auth emulator networking).
- Admin pagination Dart test not written.
- Host memory limits may affect future builds.
