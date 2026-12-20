# ZIA Connect - passenger application

Date: 2026-12-19. Branch: `stable-after-import-fix`.

This document describes the passenger Flutter application as it exists in this
working copy. It lists what each feature does, the backend it uses, and how it
was checked. Production Firebase is disabled, so no live project was used.

## 1. Entry points and architecture

- `lib/main.dart` starts Firebase through `lib/core/startup/app_startup.dart`,
  waits for the first authentication event, and shows the splash screen.
- `lib/shared/navigation/main_navigation.dart` is the signed-in shell with
  bottom tabs: Home, Flights, Updates, Requests, Profile.
- Screens use a service, the service uses a repository interface, and the
  Firestore implementation wraps every error in `AppException`
  (`lib/core/errors/app_exception.dart`). Widget tests replace repositories
  with fakes in `test/helpers/`.
- One theme (`lib/core/theme/app_theme.dart`) and one localization layer
  (`lib/core/localization/app_localizations.dart`, English and Hausa).

## 2. Features

| Feature | What works | Backend |
| --- | --- | --- |
| Authentication | Register, sign in, sign out, password reset, resend verification, session restore, account deletion, safe error messages | Firebase Auth, `users/{uid}` |
| Profile | Create on first sign-in, live profile, edit name and phone, verification state, delete account and profile | `users/{uid}` |
| Dashboard | Greeting and name, airport identity, service grid, request summary (open and total), next published flight, latest announcements, notification history entry, travel links, pull to refresh | `users`, `flights`, `announcements`, requests |
| Flights | Arrivals and departures, search, details, status values, refresh, honest empty state | `flights` |
| Announcements | Live list, search, category filter, details, per-passenger read marks, mark all read, refresh through the live stream | `announcements`, `users/{uid}/announcement_reads` |
| Airport guide | Search, category filter, details sheet, verified marker, refresh | `airport_services` |
| Accommodation | Verified hotels only, search, details, contact details, accommodation request form, request history | `hotels`, `accommodation_requests` |
| Ground transport | Verified providers only, search, provider details, transport request form, request history | `transport_providers`, `transport_requests` |
| Prayer and Qiblah | On-device calculation with five methods, current and next prayer, countdown, Qiblah bearing, method selector; airport coordinates and a clear "calculated, not announced" note | `app_config/prayer` (method) |
| Lost and found | Lost and found report form, private report list, status values; text only (no image upload) | `lost_found_reports` |
| Requests history | One list for accommodation, transport and lost-and-found, type filters, details sheet, "Load more" | three request collections |
| Support | Verified airport contacts only (copy action), FAQ, support request form with validation, support request history with live status, retry after error, "Load more" | `app_config/support`, `support_requests` |
| Notifications | Permission request, token save and refresh, token removal before sign-out, foreground banner, tap routing, history list, per-topic preferences saved per passenger | FCM, `users/{uid}/devices`, `users/{uid}/notification_preferences/prefs`, `notifications` |
| Settings | English/Hausa, light/dark/system theme, welcome tour, privacy note, about and version, notification preferences; saved to the account and restored on start and sign-in | `users/{uid}` preferences |

## 3. What changed in this pass (Master Prompt 5)

1. Saved language and theme are now loaded when the app starts with a restored
   session and after sign-in, and reset to defaults on sign-out
   (`lib/main.dart`). Before this pass the settings were saved but never read.
2. The dashboard now shows a request summary card (latest request, open and
   total counts, honest empty state) and a notification history button in the
   app bar (`lib/features/home/screens/home_screen.dart`).
3. Request history and support request history have "Load more" paging
   (20 rows at a time, up to the query limit) and the support history has a
   retry action after an error and pull to refresh.
4. The settings screen shows a privacy note and tells the passenger when the
   account save fails. The stale preferences note was corrected.
5. `tool/security/integration_test.mjs` now runs passenger workflows against
   the Firestore emulator: profile create/read/update, role and settings
   protection, published announcements, airport services, verified hotels and
   transport providers, read marks, accommodation and transport requests,
   lost-and-found reports, notification preferences, device token save and
   removal, and cross-passenger isolation.

## 4. Explicitly not included

- QR pass validation and payment flows. The existing code and rules for these
  are kept unchanged.
- Image upload for lost-and-found reports. `firebase_storage` is not a
  dependency, so the form is text only and does not claim an upload.
- Tap-to-call and tap-to-email links. `url_launcher` is not a dependency;
  contacts can be copied.
- Device GPS for prayer times. The verified airport coordinates are used.

## 5. Testing summary

See `docs/TEST_QA_REPORT.md` for the fresh counts of this pass. In short:
`flutter analyze` has 0 errors; unit and widget tests pass; Firestore rules
and emulator integration tests pass; Cloud Functions unit and emulator tests
pass. Dart integration tests under `integration_test/` need a device or
emulator and were not run. Physical-device checks were blocked because no
device was connected.
