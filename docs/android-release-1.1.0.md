# Android release preparation — 1.1.0+3

Recorded: 2026-12-04

Student: Tursunbayev Bakdaulet

## Build artifact

- Application ID: `com.baxos.campuscompass`
- Version: `1.1.0+3`
- Build mode: release, split per ABI, obfuscated, production config from `env/prod.json`.
- arm64 APK: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- APK SHA-256: `7ea176a47eef9a442ff8b97da1d21b46793ad3bfad75612cdf8b8224a597ba44`
- APK signature: verified with Android APK Signature Scheme v2; one RSA-2048 signer.
- Signing certificate SHA-256: `a364982bb3a388044ff7494f0ce251c86ac2f1c2a8eae54d57d463a9c714b58f`
- Split debug symbols: `artifacts/symbols/1.1.0/`
- Symbols archive for a release attachment: `artifacts/symbols/study_buddy-1.1.0+3-symbols.zip`

## Runtime smoke check

Installed the arm64 APK on the Android API 37 `Pixel_10_Pro` emulator and launched `com.baxos.campuscompass/.MainActivity`. `adb install` returned `Success`; the app remained the resumed activity. The filtered AndroidRuntime/Flutter error log was empty.

The signed release About screen was saved as `docs/screenshots/screenshot_about_release_emulator.png`; the books, sessions, form and settings screens were also captured. This is emulator evidence only. It does not satisfy the brief's separate requirement to install the release on a physical Android phone and test over mobile data.

## Keep the signing key safe

The signing keystore is `android/app/upload-keystore.jks`; its local passwords and alias are in `android/key.properties`. Both are excluded by `.gitignore`. Back up both files securely. Never commit or upload the private keystore or `key.properties`; only the APK and symbols archive belong on a GitHub Release.

## Remaining submission evidence

- Save screenshots of the successful Postman CRUD run under `docs/postman/` (the student reports running the collection).
- Capture About and persistence evidence on a physical phone if required by the instructor.
- Obtain written instructor approval for individual work and enter the student's full name in `TEAM.md` and `PROPOSAL.md`.
- The public repository is https://github.com/btursynbayev/campus_compass. Release v1.1.0 is published at https://github.com/btursynbayev/campus_compass/releases/tag/v1.1.0 with the signed arm64 APK and the matching split-symbols archive. Both GitHub asset SHA-256 values match the local files above. v1.0.0 is not published because its original source/build is not present in this project history.
