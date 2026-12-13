# Android release signing plan

Current state: release build uses the debug signing key. This is not Play Store ready.

## Generate an upload keystore (owner action, locally)
keytool -genkeypair -v -keystore zia-connect-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias zia-connect-upload

## Store secrets securely
- Keep the keystore file and passwords out of Git.
- Add key.properties (untracked) with storeFile, storePassword, keyAlias, keyPassword.
- Or use environment variables in CI.

## Configure signing
- Add a key.properties entry to .gitignore (already ignores *.jks? add if missing).
- Update android/app/build.gradle.kts to read key.properties when present and fall back to debug only for local dev.

## Backup and recovery
- Back up the keystore and passwords in a secure, offline location.
- Losing the upload key blocks Play Store updates.

## Status
NOT STARTED: no production keystore exists yet.
