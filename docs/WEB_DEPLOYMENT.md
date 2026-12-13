# Web dashboard deployment checklist

## Verified
- Entry point: lib/admin_main.dart.
- Web build: flutter build web -t lib/admin_main.dart --release succeeded (build/web).
- Branding: title "ZIA Connect Staff Dashboard", manifest and icons updated.
- Firebase init uses DefaultFirebaseOptions.currentPlatform (web config).

## Still needed
- Deploy only after Firebase activation is approved.
- Review role-based access with a real staff account.
- Test at 1440px and 390px widths.
- Confirm no debug-only settings in release.

## Status
PARTIALLY VERIFIED: build passes; signed-in flows not verified.
