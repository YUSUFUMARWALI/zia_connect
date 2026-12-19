# ZIA Connect - Branding and icons

Date: 2026-12-19
Status: Icons APPLIED. Native launch screen NOT branded.

## Applied artwork

- Source: `ziaconnect.app icon.png` (1254 x 1254), copied unchanged to
  `assets/icons/app_icon.png` (identical MD5).
- Tool: `flutter_launcher_icons` 0.14.4, configured in `pubspec.yaml`.
- Android: legacy mipmap `ic_launcher.png` (mdpi to xxxhdpi), adaptive icon
  `mipmap-anydpi-v26/ic_launcher.xml` with emerald `#064D30` background and
  `drawable-*/ic_launcher_foreground.png` at 16% inset. Launcher label:
  `ZIA Connect`.
- iOS: 22 files generated in
  `ios/Runner/Assets.xcassets/AppIcon.appiconset`.
- Web: `web/favicon.png` and `web/icons/Icon-192.png`,
  `Icon-512.png`, `Icon-maskable-192.png`, `Icon-maskable-512.png`.
- Web metadata: title `ZIA Connect Staff Dashboard`, manifest name
  `ZIA Connect Staff Dashboard`, short name `ZIA Connect`, theme
  `#0B6B43`, background `#064D30`.

## Not applied

- Android native launch screen: `android/app/src/main/res/drawable/
  launch_background.xml` is still the default white background.
- iOS launch screen: `ios/Runner/Base.lproj/LaunchScreen.storyboard` is still
  the default white screen with the template `LaunchImage`.
- The in-app splash screen (`lib/features/splash`) uses the dark emerald
  gradient and brand text.

## Brand colours in the app

`lib/core/constants/app_colors.dart` holds the emerald and gold palette used by
the theme. No colour was changed in this pass.

## Verification status

| Item | State |
| --- | --- |
| Android launcher icon | VERIFIED via generator output and debug APK (not viewed on device) |
| Adaptive icon | VERIFIED via generated resources and APK (not viewed on device) |
| iOS icon assets | GENERATED; not built or viewed (no macOS/Xcode) |
| Web favicon and icons | GENERATED; build succeeded |
| In-app splash branding | IMPLEMENTED in code; not viewed on device |
| Native launch screens (Android/iOS) | NOT BRANDED (default white) |
