# Android release signing plan

Current state: release build uses the debug signing key
(`signingConfig = signingConfigs.getByName("debug")` in
`android/app/build.gradle.kts`). This is not Play Store ready. No production
keystore exists.

## Debug signing versus release signing

- Debug key: created by the Android tool chain on this machine. It is fine for
  local builds and testing. It cannot be used for a Play Store upload.
- Release key (upload key): a private key that you generate and keep. Play
  requires every uploaded bundle to be signed with the same upload key.

## Upload keystore requirements

- Use a dedicated key, for example `zia-connect-upload.jks`.
- Use RSA 2048 and a validity of 10000 days.
- Keep the keystore file off this computer and out of the repository.
- Record the store password, key alias and key password in a secure password
  manager.

Example command (run locally by the owner, not by the agent):

```bash
keytool -genkeypair -v -keystore zia-connect-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias zia-connect-upload
```

## Secure local password storage and environment variables

- Do not put passwords in source files, in the shell history, or in Git.
- Create an untracked `android/key.properties` file with `storeFile`,
  `storePassword`, `keyAlias` and `keyPassword`, or read the same values from
  environment variables in CI.
- `android/app/build.gradle.kts` is not wired to `key.properties` yet. Add that
  wiring only when the owner approves release signing.

## Git exclusions

`.gitignore` already excludes:

- `*.jks`
- `*.keystore`
- `key.properties`
- `android/key.properties`

Check `git status` before every commit. Do not commit a keystore or password
file.

## Backup and recovery

- Keep at least two offline backups of the keystore and its passwords.
- If the upload key is lost, Play Console upload key reset is required. That
  delays every future update.
- Keep a record of who holds the key and its expiry.

## Future Play Console requirements

- Enroll in Play App Signing. Google holds the app signing key; you keep the
  upload key.
- Build an Android App Bundle (`flutter build appbundle --release`) after
  release signing is configured.
- Complete the store listing, privacy policy, data safety form, content rating,
  and target API level requirements.
- Test a signed release build before the first upload.
- Do not claim Play Store readiness while the debug key is used.

## Status
NOT STARTED: no production keystore exists; release build still uses the debug
key. Not Play Store ready.
