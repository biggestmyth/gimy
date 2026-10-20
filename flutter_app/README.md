# Gimy — Android demo

Gimy is an offline workout log. A user creates ordered workouts and exercises, then records one set at a time using large weight/repetition wheels. Rotation is independent of weekdays.

## Run and build

Install Flutter compatible with Dart 3.13.4 and an Android SDK. From this directory:

```sh
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm,android-arm64,android-x64
```

The Android app id is `com.gimy.app`; it installs alongside the earlier Gym Bro app. Gimy intentionally starts with a new program and does not modify the earlier app's records. No account, network service, API key, sample program or backend is required.

The current tester build is `release/Gimy-2.1.0-universal.apk` (version 2.1.0, build 12), with its SHA-256 checksum alongside it. This signed APK contains `armeabi-v7a`, `arm64-v8a` and `x86_64` native libraries and requires Android 7.0 / API 24 or newer. It covers the common supported Android architectures; Android 6 and older and 32-bit x86 are not supported by this Flutter build. Testers can install this single APK directly without Flutter or an Android SDK. Install updates with `adb install -r`; do not uninstall the existing app.

The `A.H and M.S` creator credit appears below the app's pages and is temporarily hidden while the keyboard is open to preserve editing space. Native libraries are compressed to reduce the universal APK download size.

The release APK is `build/app/outputs/flutter-apk/app-release.apk`. With an authorized Android device connected:

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

If `android/key.properties` exists the configured release key is used. Otherwise the Android build uses the local debug key; use a distribution key before publishing.

## Product rules

- Complete or skip the suggested workout: advance one place in the circular rotation.
- Choose another workout: finish it without advancing the original rotation.
- Workout/exercise order is explicit. Reordering preserves the next workout's identity; deleting it selects its next surviving neighbor.
- Set screen: weight 0–500 kg in 0.5 kg steps; repetitions 1–100. Standard exercises carry the previous completed set's actual values forward. Pyramid/drop exercises use their configured defaults at each set/stage; wheels always remain editable.
- Set Options progressively exposes superset membership, drop stages, and per-set weight/reps. Superset groups remain contiguous; drag a group to move the whole block, use member options to reorder within it, and edit membership to move in/out.
- Supersets execute one round across members before resting, omitting members with fewer sets. Drop stages execute without internal rest and count as one set. Combined groups, drops and per-set defaults use the same deterministic execution schedule.
- Tap Skip stage in a drop set skips that stage; hold skips only that exercise's remainder. Already recorded stages stay in history. A finalized set with at least one completed stage counts as completed; an entirely skipped set counts as skipped.
- Tap Skip set to skip one set. Hold for 900 ms to skip remaining sets in the exercise, with visible progress and haptics.
- Rest defaults to 90 seconds and supports skip/+30 seconds. It stores an absolute deadline so backgrounding does not pause it.
- Every accepted set, skip, start and rest change is saved before progressing. Pending writes block duplicate taps. Finished sessions and rotation changes commit together.
- Closing on the summary keeps a reviewable draft. Finish & save writes immutable history and clears the draft atomically.
- Program editing is paused during an active session. Finish it to edit. Rest settings can still change.
- History snapshots retain names, targets, completed/skipped set numbers and timestamps after program edits or deletion.

## Structure

```text
lib/
  main.dart                       app bootstrap, app shell
  core/
    models.dart                   program/settings/session snapshots
    session_logic.dart            pure rotation and set transitions
    app_controller.dart           serialized actions and persistence boundary
    storage.dart                  repository interface and SQLite implementation
    widgets.dart                  theme, numeric wheels, shared UI
  features/
    onboarding/                   workout count and sequential setup
    program/                      workout/exercise editing and ordering
    home/                         suggested/temporary workouts and resume
    workout_session/              set input, hold-to-skip, rest, summary
    history/                      immutable lists and details
    settings/                     program access and rest preferences
test/                             logic, failure/concurrency, real SQLite, UI
integration_test/acceptance_test.dart  normal and advanced Android flows
```

Flutter `ChangeNotifier` handles app state. Business transitions are pure functions. `GimyRepository` separates the UI from local persistence; later remote implementations and coach relationships can build on stable workout, exercise, user and session IDs.

## Local database

SQLite file: `gimy_v1.db`, schema version 3. Versions 1 and 2 migrate in place. Tables: `local_user`, `program`, `workout`, `exercise`, `settings`, `active_session`, `session`, `session_exercise`, `session_set`. Historical entities have independent name/target snapshots and no dependency on live program rows. The program and sessions remain in relational tables, with nested set/stage templates, stage actuals and exercise configuration snapshots stored in JSON columns. The active draft is a complete JSON snapshot inside SQLite. No data is stored in SharedPreferences.

The current demo keeps history in memory after loading; pagination can be introduced if needed for much larger histories. There is no cloud backup: uninstalling Gimy deletes its data.

## Verification

`flutter test` covers sequence rules, skipping, elapsed rest deadlines, duplicate taps, persistence failures, SQLite close/reopen, immutable snapshots, program validation, setup, history, and a 900ms skip hold. Layout tests exercise 320×568 and 412×892 viewports and generate previews in `build/qa/`.

For readable local preview fonts, optionally use:

```sh
flutter test --dart-define=GIMY_FONT_DIR=/path/to/flutter/bin/cache/artifacts/material_fonts
```

Run the Android acceptance flow with an authorized phone:

```sh
scripts/test_android.sh DEVICE_ID
```

Debug builds use `com.gimy.app.acceptance` / **Gimy Test**, while release builds use `com.gimy.app`. The script first builds and validates the isolated APK package ID and disables Flutter's automatic uninstall. **Do not run the old raw device test command against a cached APK from another package**: Flutter caches the previous APK's identity before rebuilding and may uninstall that stale identity during cleanup. Unique test databases isolate test content; the original production database is never intentionally used by tests. Build release without `--no-pub` afterwards to regenerate the production plugin registration.

Verification for 2.1.0 is recorded in `release/Gimy-2.1.0-validation.md`. Local coverage includes 28 tests for original flows, advanced ordering/rest, different superset counts, combined structures, skips, SQLite snapshots and real v1/v2 migration fixtures. Compact 320×568 and large 412×892 layouts are checked and rendered in `build/qa/`.

The former Gym Bro sources/tests are preserved in `../legacy/gym_bro/` as a reference and are not built into Gimy. The root HTML/JS prototype is also historical.
