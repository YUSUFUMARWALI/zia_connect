# Known limitations and blockers

- Production Firebase is disabled; no live data.
- Android uses debug signing; not Play Store ready.
- Default app ID com.example.zia_connect must change before release.
- iOS not built (no macOS/Xcode).
- Payment provider not approved; repository refuses all requests.
- FCM delivery not activated.
- Dart integration tests blocked on device (auth emulator networking).
- Admin pagination Dart test not written.
- Host memory limits may affect future builds.
