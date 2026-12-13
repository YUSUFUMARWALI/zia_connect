# ZIA Connect - P0 Baseline Record

Date: 2026-12-09. This file is a new note. It is not application code.
No application code was edited in this phase.

## 1. Original project (protected, read-only)

- Path: `D:\Projects\zia_connect`
- Branch: `stable-after-import-fix`
- HEAD: `b26520a993c1ed0cc0696842c2d521a1fb69f268`
- Last commit: `b26520a | 2026-08-05 06:01:01 +0530 | Build Firebase foundation and user profile integration`
- Commits: 36
- Stash: empty
- Other branches: `main` (4f0f60b), `flights-ui-upgrade` (2beb844)
- Remote: `https://github.com/YUSUFUMARWALI/zia_connect.git`

### 17 uncommitted changes (11 modified + 6 untracked)

Modified:

1. `lib/core/theme/app_theme.dart`
2. `lib/features/auth/screens/login_screen.dart`
3. `lib/features/auth/services/auth_service.dart`
4. `lib/main.dart`
5. `linux/flutter/generated_plugin_registrant.cc`
6. `linux/flutter/generated_plugins.cmake`
7. `macos/Flutter/GeneratedPluginRegistrant.swift`
8. `pubspec.lock`
9. `pubspec.yaml`
10. `windows/flutter/generated_plugin_registrant.cc`
11. `windows/flutter/generated_plugins.cmake`

Untracked:

12. `lib/constants.dart`
13. `lib/data/services/auth_service.dart`
14. `lib/home_page.dart`
15. `lib/login_page.dart`
16. `lib/signup_page.dart`
17. `lib/signup_screen.dart`

`git status --porcelain -uall` was recorded before the copy and compared after
the copy. Result: identical. The original was not changed.

## 2. Working copy

- Path: `D:\Projects\ZIA_Connect_Work`
- Method: `tar` pipe copy from the original. Excluded: `build/` (1.2 GB) and
  `.dart_tool/` (60 MB). Both are generated output. `.dart_tool` holds
  absolute paths, so a copied version would be wrong.
- 268 source/config files compared by sha256: all identical.
- Extra files in the copy: 1297 files inside `windows/flutter/ephemeral/` and
  `linux/flutter/ephemeral/`. The original has junctions there, and the copy
  expanded them. They are generated and git-ignored.
- Git: branch `stable-after-import-fix`, HEAD `b26520a`, 36 commits, same log,
  same 17 changes, same 3 branches, no stash.
- `pubspec.lock` was restored to the exact pre-copy bytes after `pub get`
  (sha256 `5641dc23...75dd0e`, identical to the original).

## 3. Baseline (measured in the copy)

Toolchain: Flutter 3.38.9, Dart 3.10.8.

`flutter pub get --offline`: OK. Resolved versions equal the working-tree lock
(`cloud_firestore 4.17.5`, `firebase_core 2.32.0`, `firebase_auth 4.16.0`).
The committed lock in HEAD is stale: it lists `firebase_storage`, `lottie`,
`url_launcher`, `shared_preferences` and `cloud_firestore 6.8.0`, which do not
match `pubspec.yaml`.

`flutter analyze`: exit 1. 79 issues = 13 errors, 1 warning, 65 info.

### 13 errors

| # | File | Line | Error |
|---|------|------|-------|
| 1 | `lib/core/firebase/storage_service.dart` | 3:8 | target URI does not exist: `package:firebase_storage/firebase_storage.dart` |
| 2-5 | `lib/core/firebase/storage_service.dart` | 10, 12, 23 | `FirebaseStorage`, `Reference`, `SettableMetadata` undefined |
| 6 | `lib/features/auth/screens/login_required_screen.dart` | 46:45 | const with non-const constructor |
| 7 | `lib/features/auth/screens/login_screen.dart` | 2:8 | target URI does not exist: `signup_screen.dart` |
| 8 | `lib/features/auth/screens/login_screen.dart` | 3:8 | target URI does not exist: `home_screen.dart` |
| 9 | `lib/features/auth/screens/login_screen.dart` | 94:87 | `SignUpScreen` undefined |
| 10 | `lib/features/auth/screens/login_screen.dart` | 115:96 | `HomeScreen` undefined |
| 11 | `lib/features/profile/screens/profile_screen.dart` | 35:41 | const with non-const constructor |
| 12 | `lib/features/splash/screens/splash_screen.dart` | 24:43 | const with non-const constructor |
| 13 | `test/widget_test.dart` | 6:35 | `ZiaConnectApp` is not a class |

### 1 warning

- `lib/data/services/auth_service.dart:2:8` unused import `flutter/material.dart`

### Info (65), by rule

50 `prefer_const_constructors` (35 in `login_screen.dart`), 5
`use_build_context_synchronously`, 2 `use_key_in_widget_constructors`, 2
`prefer_const_literals_to_create_immutables`, 2
`library_private_types_in_public_api`, 2 `avoid_print`, 1
`deprecated_member_use` (`withOpacity`), 1 `depend_on_referenced_packages`.

`flutter test`: exit 1. The only test cannot compile:
`Error: Couldn't find constructor 'ZiaConnectApp'. test/widget_test.dart:6:35`.

## 4. Facts that drive P0

- `lib/main.dart` defines `MyApp`. It calls `Firebase.initializeApp()` without
  options and routes to the legacy `LoginPage` / `HomePage` prototype.
  `LoginPage` and `SignUpPage` do call real Firebase Auth. `HomePage` is a
  single "Welcome" screen. So the app currently runs a prototype, not the
  layered UI.
- `lib/shared/navigation/main_navigation.dart` (`MainNavigation`, 4 tabs) is
  referenced only by `register_screen.dart`. It is unreachable from `main.dart`.
- `SplashScreen` is referenced by nothing. It always pushes `LoginScreen` after
  3 s and accepts no parameters.
- `LoginScreen` is a stub: `_handleLogin()` only calls `print()`, and both
  relative imports point to files that do not exist there.
  The real targets are `features/auth/screens/register_screen.dart` and
  `shared/navigation/main_navigation.dart`.
- 3 of the 13 errors come from one cause: `LoginScreen` has no const
  constructor, so `const LoginScreen()` fails in 3 other files.
- `AuthService` exists three times:
  - `lib/features/auth/services/auth_service.dart` - static API
    (`isLoggedIn`, `currentUser`, `register`, `login`, `logout`). Used by
    `home_screen.dart`, `profile_screen.dart`, `register_screen.dart`.
  - `lib/core/firebase/auth_service.dart` - singleton, unused.
  - `lib/data/services/auth_service.dart` - instance API that returns error
    strings, unused. Untracked file.
- `StorageService` is dead code. `firebase_storage` is not in `pubspec.yaml`,
  so the 5 storage errors cannot be fixed without a dependency decision.
- Google Fonts are used only by `ZIATheme` (navy palette), which is unused.
  All live screens use `AppColors` (green `#006B3F`). The splash screen also
  uses green.
- `test/widget_test.dart` imports `package:zia_connect/main.dart` and expects
  the text `ZIA Connect`. `SplashScreen` shows that text.

## 5. P0 plan (not started)

Goal: the app starts, shows the splash screen, routes by login state, and the
login and register buttons call real Firebase Auth. `flutter analyze` has 0
errors and `flutter test` passes.

| Step | File | Change | Expected result |
|------|------|--------|-----------------|
| P0-1 | `lib/main.dart` | Import `firebase_options.dart`, `splash_screen.dart`, `app_colors.dart`. Call `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`. Rename `MyApp` to `ZiaConnectApp`. Set `home: SplashScreen()` and a Material 3 green theme. | Errors 13 gone. Test finds `ZiaConnectApp`. Web and Windows start with the right options. |
| P0-2 | `lib/features/auth/screens/login_screen.dart` | Add `const LoginScreen({super.key})`. Fix the 2 imports. Replace the `print()` login with `AuthService.login(...)`, a loading state, and simple error text. "Explore as Guest" opens `MainNavigation`. Dispose the controllers. | Errors 6, 7, 8, 9, 10, 11, 12 gone. Login is real, not a mock. |
| P0-3 | `lib/features/splash/screens/splash_screen.dart` | After the 3 s timer, choose `MainNavigation` when `AuthService.currentUser != null`, else `LoginScreen`. | A signed-in user skips login. |
| P0-4 | `lib/features/auth/screens/register_screen.dart` | No change needed. It already calls `AuthService.register` and opens `MainNavigation`. Confirm only. | Register writes `users/{uid}` in Firestore. |
| P0-5 | `test/widget_test.dart` | Keep as is if P0-1 makes it pass. If Google Fonts network use breaks it, add `GoogleFonts.config.allowRuntimeFetching = false`. | Test passes. |
| P0-6 | `lib/core/firebase/storage_service.dart` | Blocked: needs a dependency decision (see 6A). | 5 storage errors remain until then. |

Verification after P0: `flutter analyze`, `flutter test`. A device build is
separate and needs approval.

Nothing is deleted. Legacy files (`login_page.dart`, `signup_page.dart`,
`home_page.dart`, `signup_screen.dart`, `constants.dart`,
`flight_screen.bak`, `flight_screen_backup.dart`, `splash_screen.bakv`) stay.

## 6. Items that need approval

- 6A `firebase_storage`: add `firebase_storage: ^11.6.0` (matches
  `firebase_core 2.32.0`) and run `flutter pub get`, or leave the 5 errors.
- 6B Android package id `com.example.zia_connect` and debug signing in the
  release build: change later, not in P0.
- 6C iOS has no Firebase options (`firebase_options.dart` throws
  `UnsupportedError`). Needs the FlutterFire CLI and console access.
- 6D Brand colour: green (`AppColors`) or navy (`ZIATheme`)? P0 keeps green.

---

## P0-1 to P0-3 result (working copy only)

Applied on 2026-12-09.

| Step | File | Change |
| --- | --- | --- |
| P0-1 | `lib/main.dart` | App class renamed to `ZiaConnectApp`. `Firebase.initializeApp` now uses `DefaultFirebaseOptions.currentPlatform`. `home` is `SplashScreen`. Legacy `LoginPage`/`HomePage`/`constants.dart` imports removed. Green theme from `AppColors`. |
| P0-2 | `lib/features/auth/screens/login_screen.dart` | Stub replaced. Const constructor added (this also clears the 3 const errors). Broken imports `signup_screen.dart` and `home_screen.dart` removed. Login now calls `AuthService.login` and goes to `MainNavigation`. Sign Up opens `RegisterScreen`. Error text shown on failure. `print` and `withOpacity` removed. Guest button removed (it opened a screen that does not exist). |
| P0-3 | `lib/features/splash/screens/splash_screen.dart` | After 3 s it sends a logged-in user to `MainNavigation`, other users to `LoginScreen`. Timer still cancelled in `dispose`. |
| Test | `test/widget_test.dart` | Same check, now compiles. Screen removed at the end so the 3 s timer is cancelled. |

### Storage check (option A declined)

`StorageService` and `storage_service.dart` are named only inside
`lib/core/firebase/storage_service.dart`. No screen, repository, service or
feature imports it. The running app does not need it.

Decision: file kept as is, `firebase_storage` not added. `pubspec.yaml` and
`pubspec.lock` are byte-identical to the copy state.

### Results

- `flutter analyze`: exit 1, 40 issues (5 errors, 0 warnings, 35 info).
  All 5 errors are in `lib/core/firebase/storage_service.dart` (unused).
  All compile errors in live code are gone.
- `flutter test`: exit 0, 1 test passed.
- Original `D:\Projects\zia_connect`: branch `stable-after-import-fix`,
  HEAD `b26520a`, 17 changes, not touched.

## 6. Recheck on 2026-12-12

The baseline above is the record of 2026-12-09 and is kept unchanged. The
current state was measured again:

- `flutter analyze`: 0 errors, 0 warnings, 32 info. The 13 baseline errors are
  gone. The only file excluded from analysis is the unused
  `lib/core/firebase/storage_service.dart`; see `analysis_options.yaml`.
- `flutter test`: 54 tests, all passed.
- Firestore rules: 40 emulator security tests, all passed.
  See `docs/SECURITY_TESTING.md`.
- Android debug and release APKs build.
- `adb devices` shows no device.
- Original project `D:\Projects\zia_connect`: still 17 changes, HEAD `b26520a`,
  empty stash.
- Working copy: 120 changes (modified, new and untracked), HEAD `b26520a`.
  Nothing is committed or pushed.
