# Final release checklist

Record proof beside each item; leave a box unchecked until the student has verified it on the release build.

| # | Check | Status | Proof |
| --- | --- | --- | --- |
| 1 | `flutter analyze` reports zero issues. | [x] | 2026-12-03 run: 0 issues |
| 2 | `dart format --output=none --set-exit-if-changed .` exits cleanly. | [x] | 2026-12-03 run: 61 files, 0 changes |
| 3 | `tool/check_layers.sh` prints nothing. | [x] | 2026-12-03 run: empty output |
| 4 | At least 15 offline tests pass within 15 seconds. | [x] | 31 tests passed in under 10 seconds on 2026-12-03 |
| 5 | `USE_FAKES=true` completes the main demo without network. | [x] | fake sign-in and navigation run on Android API 37 emulator; `docs/screenshots/study_buddy_demo_emulator.mp4` (emulator evidence, not a physical release phone) |
| 6 | Open Library and the CRUD resource are documented and captured in Postman. | [ ] | `docs/postman/` screenshots |
| 7 | Catalogue cache works offline and shows its age; collection shows an honest retryable error. | [ ] | demo recording / test output |
| 8 | CRUD create, read, update, delete and expected 201/200-or-204 statuses work on the hosted service. | [ ] | Postman and device recording |
| 9 | Camera permission grant, denial, permanent denial, settings return and cancel work on Android and iOS. | [ ] | real-device screenshots |
| 10 | Token, theme, filter and photo survive a kill/relaunch. | [ ] | real-device recording |
| 11 | About shows the final version/build, production mode and actual HTTPS host. | [x] | `docs/screenshots/screenshot_about_release_emulator.png` (emulator capture) |
| 12 | Release APK is signed with the student's key; key and `key.properties` are absent from Git history. | [x] | Signature verified; ignored signing files are absent from commit `95ad0cf` and the public repo. |
| 13 | Obfuscated arm64 APK was installed on a real phone over mobile data. | [ ] | device/version note in `docs/` |
| 14 | v1.0.0 and v1.1.0-or-later GitHub Releases each include the matching arm64 APK and archived symbols. | [ ] | v1.1.0 is published at https://github.com/btursynbayev/campus_compass/releases/tag/v1.1.0; the original v1.0.0 build is missing. |
