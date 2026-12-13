# ZIA Connect - Release notes

## Current version

- Version name: 1.0.0
- Version code: 1
- Status: Pre-release (not published).

## Android

- Application ID: com.example.zia_connect (ties to current Firebase config; change requires Firebase reconfiguration).
- Min/target SDK: Flutter defaults.
- Signing: release build uses the debug signing key. A production signing key is required before release.
- App icon: Flutter template icon (192x192). The approved 1254x1254 source asset is in ZIA_Connect/branding but has not been applied to the launcher icons.
- Cleartext traffic: enabled only in the debug manifest.

## iOS

- Not built in this environment (no macOS/Xcode).
- Bundle identifier and provisioning must be configured on macOS.

## Web (staff dashboard)

- Build: flutter build web -t lib/admin_main.dart.
- Manifest and title updated to ZIA Connect branding.
- Favicon is the default 16x16 Flutter icon.

## Known blockers

- Production Firestore disabled.
- Rules, indexes and Cloud Functions not deployed.
- No trusted super_admin provisioned.
- Real FCM and payment providers not configured.
- Android release signing not configured.
- iOS build not verified.