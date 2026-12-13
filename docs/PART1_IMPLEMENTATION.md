# ZIA Connect - Part 1 implementation record

Date: 2026-12-10 (audit pass 2026-12-12)
Working copy: `D:\Projects\ZIA_Connect_Work`
Original project: `D:\Projects\zia_connect` (not modified)

## 1. Status summary

Part 1 builds the passenger application on the existing Flutter project.
The app compiles. `flutter analyze` reports zero errors and zero warnings. All
54 Flutter tests pass. The Firestore rules pass 40 emulator security tests.
The rules are not deployed.

Not yet proven: a run on a real device, a live Firebase project check, and
deployment of the security rules. The Android debug APK builds.

## 2. Features

### Completed (code + tests)

- Firebase startup: initialisation before `runApp`, first auth event awaited,
  safe startup error screen with retry, unsupported platform message.
- Authentication: sign in, registration, email verification, password reset,
  sign out, account deletion, session state from Firebase, friendly errors.
- Registration recovery: if the Firestore profile write fails, the passenger is
  signed out and told to sign in again. Sign-in repairs a missing profile.
- Navigation: splash to sign in or shell, sign in to shell with a cleared
  stack, registration back to sign in, sign out to sign in with no stale
  routes, private screens behind `AuthGate`.
- Design system: one theme file with light and dark themes, emerald and gold
  palette, shared cards, buttons, fields, chips, empty and error states.
- Dashboard: greeting, airport identity, service grid, next published flight,
  latest announcements, travel information links.
- Flights: arrivals and departures, search, details, status values, schedule
  notice. Data comes from the `flights` collection only.
- Airport guide: search, category filters, details sheet, verified marker.
- Announcements: live list, category filters, read and unread marks per
  passenger, details screen, mark all as read.
- Hotels: verified hotels only, details, accommodation request form, request
  written to Firestore before confirmation.
- Ground transport: verified providers only, request form with pickup,
  destination, passengers, time and contact, request written before
  confirmation.
- Prayer: on-device calculation (five methods), next prayer countdown, current
  prayer, Qiblah bearing, clear "calculated, not announced" note.
- Lost and found: lost or found report, category, description, date, location,
  contact details, private report list, status values.
- Requests: one history list for accommodation, transport and lost-and-found,
  filters, details sheet, owner-only queries.
- Profile: name, email, phone, role, verification state, edit profile, resend
  verification, sign out, account deletion.
- Support: verified airport contacts only, copy action, FAQ list, honest
  "contacts not published" state.
- Settings: English and Hausa, light, dark and system theme, welcome tour,
  about and version.
- Localization: one localization layer with 200+ keys in both languages.
- Notifications: permission request, token storage under the passenger,
  token refresh, notification tap destination handling. No sending.

### Partially implemented

- Preferences: language and theme change the app immediately, but they are
  saved to the account only when Firestore accepts the write. Local storage
  across restarts needs `shared_preferences` approval.
- Onboarding: the three-page tour exists and opens from Settings. Showing it
  once on first launch needs local storage.
- Prayer location: the airport coordinates are fixed and marked for
  verification. Device GPS needs `geolocator` approval.
- Qiblah: the bearing is calculated. A live compass needs sensor access and
  device testing.
- Notifications: receiving works through FCM, but no message is sent during
  development. Sending belongs to Part 2.
- Support contact actions: values can be copied. Tap-to-call and tap-to-email
  need `url_launcher` approval.

### Not implemented

- Airport administration dashboard and staff publishing (Part 2).
- Live flight data provider integration (needs credentials or payment).
- Interactive airport map (Part 2).
- iOS, macOS and Linux Firebase configuration (no platform entries in
  `firebase_options.dart`).
- Image upload for lost-and-found (needs `firebase_storage` approval).

## 3. Architecture

```
lib/
  core/            colours, theme, localization, errors, routing, startup,
                   settings controller, Firebase services, validators
  shared/          navigation shell, reusable widgets, startup error screen
  features/
    auth/          models, AuthService interface, Firebase implementation,
                   AuthController, screens, AuthGate
    profile/       model, repository, service, screens
    home/          dashboard
    flights/       model, repository, service, screens, card
    airport_guide/ model, repository, service, screen, card
    announcements/ model, repository, service, screens, card
    hotels/        model, repository, services, screens, card
    taxi/          transport provider model, repository, service, screens
    prayer/        model, calculator, repository, service, screen, card
    lost_found/    model, repository, service, screens, card
    bookings/      passenger request model, repository, service, screen
    support/       contact model, repository, service, screen
    settings/      preferences model, repository, service, screen
    onboarding/    welcome tour
```

Rules followed:

- Widgets never call Firestore directly. They use a service, which uses a
  repository.
- Repositories are interfaces with a Firestore implementation, so tests use
  fakes and never need a live project.
- One theme system, one localization layer, one auth controller.

## 4. Firestore structure

| Collection | Owner | Read | Write |
| --- | --- | --- | --- |
| `users/{uid}` | passenger | owner, staff | owner (role fixed to `passenger`) |
| `users/{uid}/devices/{token}` | passenger | owner | owner |
| `users/{uid}/announcement_reads/{id}` | passenger | owner | owner |
| `flights` | staff | signed in | staff |
| `airlines` | staff | signed in | staff |
| `announcements` | staff | signed in | staff |
| `airport_services` | staff | signed in | staff |
| `hotels` | staff | signed in | staff |
| `transport_providers` | staff | signed in | staff |
| `app_config/support` | staff | signed in | staff |
| `app_config/prayer` | staff | signed in | staff |
| `accommodation_requests` | passenger | owner, staff | create by owner, status by staff |
| `transport_requests` | passenger | owner, staff | create by owner, status by staff |
| `lost_found_reports` | passenger | owner, staff | create by owner, status by staff |
| `notifications` | staff | signed in | staff |
| `passenger_requests` | staff | owner, staff | staff |

Field notes:

- Requests store `ownerUid`, `reference`, `status`, `createdAt`, `updatedAt`.
- `createdAt` and `updatedAt` use `FieldValue.serverTimestamp()`.
- Client-created requests must have `status == 'submitted'`.
- Staff identity comes from the `role` custom claim, never from a client field.

## 5. Security rules

`firestore.rules` is prepared in the working copy. It is **not deployed**.

Status: SECURITY TESTED on 2026-12-12 with the local Firestore emulator:
40 tests, all passed. See `docs/SECURITY_TESTING.md`. The rules are NOT
deployed.

The emulator run executes this list in `tool/security/rules_test.mjs`:

1. Passenger A cannot read passenger B's `users` document.
2. Passenger cannot create a profile with `role: 'staff'`.
3. Passenger cannot change `role` or `email` on update.
4. Passenger cannot write `flights` or `announcements`.
5. Passenger cannot read another passenger's request.
6. Passenger cannot create a request with `status: 'accepted'`.
7. Staff claim can update request status.
8. Signed-out user cannot read any collection.

## 6. Dependencies

No dependency was added, removed or upgraded. `pubspec.yaml` and
`pubspec.lock` are unchanged from the pre-P0 state.

Used as already present: `firebase_core`, `firebase_auth`, `cloud_firestore`,
`firebase_messaging`, `provider`, `intl`.

Not used, kept untouched: `go_router`, `google_fonts`, `flutter_svg`,
`flutter_animate`, `cached_network_image`, `font_awesome_flutter`,
`qr_flutter`, `shimmer`.

## 7. Checks

| Check | Result |
| --- | --- |
| `flutter analyze` | 0 errors, 0 warnings, 32 info |
| Firestore rules (emulator) | 40 tests, 40 passed, 0 failed |
| `flutter test` | 54 tests, all passed |
| Android build | Passed: `flutter build apk --debug` built `build/app/outputs/flutter-apk/app-debug.apk` (first run 21 minutes, rebuild on 2026-12-12 after the INTERNET permission fix) |
| Device test | Not done: no device or emulator available |
| Firebase live check | Not done: needs a signed-in test account and approval |

Only `lib/core/firebase/storage_service.dart` is excluded from analysis, because
it needs `firebase_storage`, which is not a dependency. The file is not
imported anywhere. The exclusion is one file, it is written in
`analysis_options.yaml` with the reason, and it is removed when
`firebase_storage` is approved. `firebase_storage` stays out of the project.

## 8. External services and approvals needed

- FlutterFire CLI and Firebase console access for iOS, macOS and Linux.
- A staff claim (`role: 'staff'`) and a staff account for Part 2.
- Approval to deploy `firestore.rules`.
- Approval for `shared_preferences` (first-run onboarding, offline preferences).
- Approval for `geolocator` (device location for prayer times).
- Approval for `url_launcher` (tap-to-call and tap-to-email).
- Approval for `firebase_storage` (lost-and-found images).
- A flight data provider with free access, or staff-published flights only.

## 9. Known limitations

- Hausa text needs review by a native speaker.
- Material's own strings (date pickers) stay in English until
  `flutter_localizations` is approved, because it needs an `intl` upgrade.
- Airport coordinates for prayer times are approximate and marked for
  verification.
- Legacy duplicate files from the original project remain in `lib/`
  (`home_page.dart`, `login_page.dart`, `signup_page.dart`,
  `signup_screen.dart`, `constants.dart`, `data/services/auth_service.dart`,
  `core/firebase/auth_service.dart`). They are not imported by the app and are
  kept because deleting user files needs approval.
- `lib/features/flights/screens/flight_screen_backup.dart` is also kept.

## 10. Original project

`D:\Projects\zia_connect` was not modified. It still has the same 17 recorded
changes, the same branch and the same HEAD commit.

## 11. Audit pass of 2026-12-12

Every stage of the master prompt was checked against the files, not against the
earlier report. The measured state matches the record above, with these repairs
and additions.

### Repairs

1. `flutter analyze` now reports zero errors and zero warnings.
   - Cause: `lib/core/firebase/storage_service.dart` imports
     `package:firebase_storage`, which is not a dependency.
   - The file is unused. It was kept unchanged.
   - Fix: one-file `analyzer.exclude` entry in `analysis_options.yaml`, with the
     reason and the removal condition written in the file.
   - No lint rule was disabled and no `// ignore` comment was added.
2. `android/app/src/main/AndroidManifest.xml` now declares
   `android.permission.INTERNET`.
   - Cause: Flutter puts this permission only in the debug and profile
     manifests. A release build would have had no network access, so Firebase
     would fail.
3. `firebase.json` now points at `firestore.rules` and sets a fixed emulator
   port. This is required to run or deploy the rules. Nothing was deployed.
4. Three informational lints in test files and one in `splash_screen.dart` were
   fixed (const constructors and const declarations).

### New security testing

`tool/security/rules_test.mjs` runs 40 rules tests against the local Firestore
emulator with the real `firestore.rules`. Result: 40 passed, 0 failed.
See `docs/SECURITY_TESTING.md`.

The first run found one fault in the test itself: a profile-create case used a
uid that did not match the signed-in user, so the ownership rule denied it as
designed. The fixture was corrected. The rules did not need a change.

### Remaining informational lints (32)

All of them are in the unused legacy files from the original project:
`lib/login_page.dart`, `lib/signup_page.dart` and `lib/signup_screen.dart`.
They are not imported by the app and are kept because deleting user files needs
approval. Lint kinds: `prefer_const_constructors` (23),
`use_build_context_synchronously` (5), and one each of
`use_key_in_widget_constructors`, `prefer_const_literals_to_create_immutables`,
`library_private_types_in_public_api`, `avoid_print`.

### Platform status (Inspected, not built)

| Platform | State |
| --- | --- |
| Android | Debug APK builds. Manifest fixed. Not installed on a device. |
| Web | `firebase_options.dart` has a web entry. Not built or run. |
| iOS | No `GoogleService-Info.plist`, `firebase_options.dart` throws `UnsupportedError`, bundle id is the template `com.example.ziaConnect`. Not ready. |
| macOS | Same missing configuration. The entitlements also lack `com.apple.security.network.client`, so a sandboxed build could not reach the network. Not ready. |
| Linux | `firebase_options.dart` throws `UnsupportedError`. Not ready. |

Nothing was invented for the missing platform configuration.

### Device check

`adb devices` returned an empty list on 2026-12-12. The Infinix X6720 was not
connected. No APK was installed.

## 12. Build results of the audit pass

| Build | Result |
| --- | --- |
| `flutter build apk --debug` | Passed. `app-debug.apk`, 151,928,903 bytes, 2026-12-12 21:13 |
| `flutter build apk --release` | Passed. `app-release.apk`, 53,827,160 bytes (51.3 MB), 2026-12-12 21:21 |

The release merged manifest now contains `INTERNET`, `ACCESS_NETWORK_STATE`,
`POST_NOTIFICATIONS`, `WAKE_LOCK` and the FCM receive permission. Before the fix
`INTERNET` came only from the debug manifest.

Release signing uses the debug key
(`signingConfig = signingConfigs.getByName("debug")` in
`android/app/build.gradle.kts`). The application id is the template
`com.example.zia_connect`. Both must change before any store upload.

### Extra repair in this pass

`lost_found` report queries had no limit. The query is now bounded to 100
reports per passenger (`lib/features/lost_found/repository/lost_found_repository.dart`).
All other list queries were already bounded (flights 100, hotels 50,
transport providers 50, announcements by parameter, requests 50 per
collection, airport guide 200).

### Re-run of the checks after the repairs

- `flutter analyze`: 0 errors, 0 warnings, 32 info.
- `flutter test`: 54 tests, all passed.
- Firestore rules: 40 tests, all passed.

## 13. Part 2 preparation pass of 2026-12-12

Read: this file, `P0_BASELINE.md`, `SECURITY_TESTING.md`, `firestore.rules`,
`firebase.json`, git state, analysis and test results.

Changed in this pass:

1. `firestore.rules` - profile create no longer requires
   `emailVerified == false`. It now requires the stored flag to equal the
   account token's `email_verified` claim. Ownership, the `passenger` role and
   the field allow-list are unchanged. Profile updates also keep the stored
   verification state. Not deployed.
2. `tool/security/rules_test.mjs` - 20 tests added: verified profile creation,
   verified profile repair, unverified claim rejected, unknown fields, stored
   verification state, staff reads of private requests, lost-and-found status
   handling, device-token ownership, unknown user subcollections, staff
   notification write, and a no-claim user denied a private request.
3. New `docs/FIREBASE_SECURITY.md` - trust model and the rule change.
4. New `docs/DEPLOYMENT.md` - Firestore activation plan, location options and
   the recommended `africa-south1`, rollback, cost, and blocked steps.
5. New `docs/BRANDING_AND_ICONS.md` - the icon source asset is missing, so the
   icon task is blocked.

Checks in this pass: Firestore rules 60 tests, 60 passed, 0 failed, on the local
emulator. No Dart file changed, so `flutter analyze` and `flutter test` keep
their last result (0 errors, 0 warnings, 32 info; 54 tests passed).

Not changed: no rules deployment, no database creation, no production data, no
credential, no commit.

## 14. Firebase dependency upgrade of 2026-12-12

Reason: `flutter build web` failed in the pinned web plugins
(`firebase_auth_web 5.8.13`, `package:js 0.6.7`) with
`Type 'PromiseJsImpl' not found`. Flutter 3.38.9 cannot compile those versions.
The Flutter Web dashboard needs a working web build.

Changed in `pubspec.yaml` (four lines only):

| Package | Before | After |
| --- | --- | --- |
| `firebase_core` | `^2.24.2` | `^5.1.0` |
| `firebase_auth` | `^4.16.0` | `^7.0.1` |
| `cloud_firestore` | `^4.14.0` | `^7.1.0` |
| `firebase_messaging` | `^14.7.10` | `^17.0.1` |

A comment above the block explains the reason. No other dependency, package or
file was changed by the upgrade.

`pubspec.lock` changed in 13 packages and lost one:

- direct and platform packages: `firebase_core 2.32.0 -> 5.1.0`,
  `firebase_auth 4.16.0 -> 7.0.1`, `cloud_firestore 4.17.5 -> 7.1.0`,
  `firebase_messaging 14.7.10 -> 17.0.1`
- platform interfaces and web plugins:
  `firebase_core_platform_interface 5.4.2 -> 8.1.1`,
  `firebase_core_web 2.24.0 -> 4.1.0`,
  `firebase_auth_platform_interface 7.3.0 -> 9.1.2`,
  `firebase_auth_web 5.8.13 -> 6.3.2`,
  `cloud_firestore_platform_interface 6.2.5 -> 8.1.0`,
  `cloud_firestore_web 3.12.5 -> 5.8.0`,
  `firebase_messaging_platform_interface 4.5.37 -> 4.11.1`,
  `firebase_messaging_web 3.5.18 -> 4.3.1`,
  `_flutterfire_internals 1.3.35 -> 1.3.79`
- removed: `js 0.6.7`

No other package changed. No Flutter source file needed a change.

Checks after the upgrade in the working copy: `flutter pub get` passed;
`flutter analyze` 0 errors and 0 warnings (34 info, 2 of them new deprecation
notes); `flutter test` 70 tests, all passed; `flutter build web -t
lib/admin_main.dart` passed.

### Android build repairs needed by the upgrade

The first Android attempts failed for two reasons, both from the new Firebase
Android libraries:

1. `firebase-auth 25.0.0` ships Kotlin metadata 2.4.0, but the project used the
   Kotlin plugin 2.2.20. Fix: `android/settings.gradle.kts` now uses
   `org.jetbrains.kotlin.android` 2.4.21.
2. Kotlin 2.4 rejects the old `kotlinOptions { jvmTarget = "17" }` form. Fix:
   `android/app/build.gradle.kts` now uses the `compilerOptions` block with
   `JvmTarget.JVM_17`.

Two environment repairs were also needed, and are not caused by the dependency
change:

- The Gradle JVM crashed with a native out-of-memory error (`hs_err_pid3340`)
  because `org.gradle.jvmargs` asked for 8 GB on an 8 GB computer with about
  3.5 GB free. `android/gradle.properties` now asks for 2560 MB, one 1 GB
  metaspace and 2 workers.
- The Kotlin incremental cache failed to close for `firebase_core`, so
  `kotlin.incremental=false` was added. Incremental Kotlin builds can be
  turned back on when a clean build works on this machine.

Result: `flutter build apk --debug` passed. APK:
`build/app/outputs/flutter-apk/app-debug.apk`, 154,544,394 bytes,
2026-12-13 00:11. The `.sha1` file was written next to it.

New deprecation notes from the upgrade: `getToken` and `onTokenRefresh` in
`lib/core/firebase/notification_service.dart` are deprecated in
`firebase_messaging 17`. They still work. Moving to `register()` and
`onRegistered` needs a device test, so it is not done yet.
