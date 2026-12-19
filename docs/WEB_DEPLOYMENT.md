# Web dashboard deployment checklist

## Verified (2026-12-19)
- Entry point: lib/admin_main.dart.
- Web build: `flutter build web -t lib/admin_main.dart --release` succeeded
  (build/web).
- Branding: title "ZIA Connect Staff Dashboard", manifest and generated icons
  updated.
- Firebase init uses DefaultFirebaseOptions.currentPlatform (web config).
- Local browser check of the sign-in page:
  - 1440 x 900 desktop: layout and branding rendered; empty-submit validation
    showed "Enter a valid email address." and "This field is required.".
  - 390 x 844 mobile: layout fit the viewport; same validation worked.
  - No uncaught console error appeared.

## Not verified
- Signed-in dashboard pages and role-based access were not opened in the
  browser. A real staff account is required; no account was fabricated.

## Still needed
- Deploy only after Firebase activation is approved.
- Verify signed-in screens and role-based access with a real staff account.
- Confirm no debug-only settings in release.

## Status
PARTIALLY VERIFIED: build passes and sign-in page works at both sizes;
signed-in flows are not verified.
