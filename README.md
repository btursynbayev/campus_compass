# Study Buddy

Study Buddy helps a university student discover books for a course and turn them into a manageable study plan. This is a new final-project app concept, not a continuation of Lab 02.

## Open and run the app

Install Flutter (3.50 or later), Android Studio with an Android emulator, and VS Code with the Flutter and Dart extensions. From Terminal, reopen this project and fetch its packages:

```sh
cd /Users/baxos/Desktop/campus_compass
code .
flutter pub get
```

Start an Android emulator in Android Studio Device Manager or VS Code device selector. Then run the reliable offline demo:

```sh
flutter run --dart-define=USE_FAKES=true
```

For live APIs, use `flutter run --dart-define-from-file=env/prod.json`; this requires internet and the MockAPI service to be available. Confirm it before relying on live mode during a defence.

On the sign-in screen, enter any email containing `@` and a password with at least four characters, for example `student@example.com` and `1234`. This is a local demo gate, not a real account. The token is saved securely so the demo opens signed in after restart. Fake study sessions reset after the app process closes; settings, photo and catalogue cache persist.

## Live API mode

The public catalogue uses Open Library. Create a CRUD resource on MockAPI or another HTTPS JSON service. Its resource must support `GET /sessions`, `POST /sessions`, `PUT /sessions/{id}` and `DELETE /sessions/{id}`, and return a generated string `id` for created sessions. The session model includes title, subject, start date, duration and optional nested book data.

Edit `env/prod.json` with the HTTPS host and actual resource path, then run:

```sh
flutter run --dart-define-from-file=env/prod.json
```

The production config points to the MockAPI.io project shown in the setup screenshot: `6b12dc87346a7b14ea757565.mockapi.io`, path `/sessions`. The student reports running GET, POST, GET-by-id, PUT, DELETE and a final collection check in Postman; place screenshots of the successful run in `docs/postman/`. Never put passwords, API keys or signing secrets in this file.

## Screens

1. Sign in: a fake-first local gate; token goes to secure storage.
2. Discover books: debounced API search-as-you-type, refresh, loading/error/empty/data states, stale cache notice, list on narrow screens and grid on wide screens.
3. Book details: nested author and subjects, Open Library link, and a button to plan a session for that book.
4. My study plan: filter all/upcoming/past; server-backed create, edit and confirmed delete.
5. Session form: inline validators, duration dropdown, date picker, keyboard handling and a dirty-form leave prompt.
6. Settings/profile: persistent theme and filter, camera permission flow, durable photo and sign out.
7. About: package version, build mode, environment, data mode, host and dependency licences.

## Architecture

1. `lib/main.dart` and `lib/app.dart` start the app and connect its top-level services.
2. `lib/core/api/` sends HTTPS requests and maps server responses to readable errors.
3. `lib/core/storage/` saves tokens, preferences, cached data and profile photos.
4. `lib/features/books/` and `lib/features/sessions/` hold models, repositories, controllers and screens.
5. `lib/features/settings/` handles profile settings; screens call controllers, which call repositories.

Key folders:

- `lib/core/api/` owns HTTPS requests, timeouts, bearer headers, status mapping and sealed API exceptions.
- `lib/core/storage/` owns secure tokens, preferences, file cache and durable profile-photo copies.
- `lib/features/books/` owns the immutable book/author models, catalogue repositories, controller and screens.
- `lib/features/sessions/` owns the joined session/book model, CRUD repositories, controller and screens.
- `lib/features/settings/` owns settings state/repository/controller and profile settings screens; `lib/main.dart` composes the app.

Start reading at `lib/main.dart`, then `lib/app.dart`, then a feature screen, its controller, repository and model. The code uses simple constructors, immutable data and small widgets so you can trace a request without a state-management package.

## Commands

```sh
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
tool/check_layers.sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=artifacts/symbols/1.1.0 --dart-define-from-file=env/prod.json
```

A local upload keystore and ignored `android/key.properties` have been generated. Back up both securely; never commit or upload them. Signing files and split symbols are gitignored. The current suite has 31 offline tests for networking, CRUD, model parsing, state controllers and UI flows.

## Latest local verification

On 2026-12-03, `flutter analyze` reported no issues, the format check reported 61 files with no changes, `flutter test` passed all 31 offline tests in under 10 seconds, and `tool/check_layers.sh` produced no output. On 2026-12-04, the signed, obfuscated production APK built, its APK v2 signature verified, and it launched on the Android API 37 Pixel emulator. This is emulator evidence, not the required physical-phone check. The iOS simulator build on this Mac still needs verification on a clean Flutter SDK because Xcode rejects extended metadata on the installed Flutter engine framework.

## Screenshots and demo

These release screenshots were captured from the signed production APK on the Android emulator. They are useful for review but do not satisfy the brief’s physical-phone evidence requirement.

| Screen | Preview |
| --- | --- |
| Sign in | ![Release sign-in](docs/screenshots/release_login_emulator.png) |
| Book catalogue | ![Live book catalogue](docs/screenshots/release_catalogue_emulator.png) |
| Study sessions | ![Live study sessions](docs/screenshots/release_sessions_emulator.png) |
| About | ![Release About screen](docs/screenshots/screenshot_about_release_emulator.png) |

[Watch the 148-second emulator walkthrough](docs/screenshots/study_buddy_release_demo_emulator.mp4). More evidence is listed in [the screenshots index](docs/screenshots/README.md).

## Decisions and team

See [the design decisions](docs/decisions.md), [the team agreement](TEAM.md) and [the proposal](PROPOSAL.md). The team and proposal name Tursunbayev Bakdaulet as the sole contributor. The instructor's written solo-work approval is still pending. Do not invent pair members, reviews or contribution history.

## Still needed for the course submission

The app code, signed release build and emulator walkthrough are prepared. These course items still need outside evidence or confirmation:

- take [the proposal](PROPOSAL.md) to the instructor and record approval or changes;
- confirm the `sessions` resource fields and verify all CRUD operations in Postman; save the screenshots in the required evidence folder;
- the confirmed ID `com.baxos.campuscompass` is configured for Android and iOS;
- attach the instructor's written solo-work decision;
- install the obfuscated release APK on a real phone over mobile data and save the About screenshot;
- obtain the earlier v1.0.0 source/build before publishing its GitHub Release; the current workspace only contains v1.1.0;
- save Postman screenshots if your instructor requests them; the 148-second emulator recording is in `docs/screenshots/`, while emulator captures do not replace the physical-phone About screenshot.

Track those checks in [`docs/release-checklist.md`](docs/release-checklist.md).

The current emulator walkthrough images are in [`docs/screenshots/`](docs/screenshots/README.md); re-capture release evidence on a physical phone before submission.
