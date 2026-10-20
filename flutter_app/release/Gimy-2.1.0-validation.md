# Gimy 2.1.0 (12) — validation and handoff

Date: 2026-10-20

## Deliverable

- `Gimy-2.1.0-universal.apk`, 135,472,600 bytes.
- Package `com.gimy.app`, version 2.1.0 / build 12.
- Android 7.0 / API 24 minimum, target API 36.
- Native libraries verified: armeabi-v7a, arm64-v8a, x86_64.
- APK signature verified, v2 signing, same release certificate as 2.0.1.
- Certificate SHA-256: `51086d380a02978adc905a9e7efa90a480764661ef319ff6a0c5b7d09cbb7f74`.
- APK SHA-256: `5819fdde51efc9a955f62b84ac094e5d76b585ad1422aeb34b322528d4e4179e`.
- Creator credit remains `A.H and M.S`.

## Implemented

- Contiguous superset groups with independent exercise entities, membership editing, member reordering and block reordering.
- Round execution supports different set counts and has no group member limit.
- Drop stages and per-set weight/repetition templates, including combinations within supersets.
- Minimal logger retains the wheels, adds round/set/stage context, resets wheel defaults between stages and uses Complete Stage for drops.
- Tap skips the current stage/set; hold skips only the remaining current exercise and preserves already logged values.
- Rest follows set/round boundaries, without rest between drop stages or members in one round.
- Historical snapshots retain group/template configuration and individual stage actuals/skips after program edits.
- SQLite schema 3 migrates versions 1 and 2 in place; old JSON drafts remain compatible.

## Completed checks

- `flutter analyze --no-pub`: no issues.
- All 28 local tests passed. After the final rest-layout/history boundary adjustment, all 5 affected widget/layout tests passed again and analysis remained clean.
- Actual SQLite v1 and v2 fixtures preserve program, history, settings and active legacy draft.
- Real Samsung SM-S721B: both integration acceptance tests passed (normal and advanced workflows), including the final isolated `--no-uninstall` run.
- Device advanced test exercised editor values, wheels, rounds, partial-stage database close/reopen, stage skip, long hold, rest and immutable history.
- Layouts checked at 320×568 and 412×892; screenshots in `build/qa/`.
- Release universal APK build and manifest/signature/ABI checks passed.
- Separate normal debug app cold-started with a saved partial session and displayed Resume workout after a real force-stop. The final UI assertion after tapping Resume was not run due the approval-service usage limit.

## Device incident and recovery

Flutter integration-test cleanup used the cached package identity of an older debug APK and uninstalled the production package, despite the newly built test APK having the isolated `com.gimy.app.acceptance` identity. Device log confirmed that uninstall command. This was an unintended effect of the test process.

The signed 2.0.1 APK was reinstalled. Android Backup Manager reported a successful full restore at install. The restored home screen showed the same program and one saved session as the previously retained 2.0.1 phone screenshot. This confirms recovery of that backup's data; changes newer than the backup were not independently compared.

`scripts/test_android.sh` now prebuilds the isolated APK, checks its actual package ID and passes `--no-uninstall`. Its revised complete device run passed. Debug uses `com.gimy.app.acceptance`; release uses `com.gimy.app`.

## Final device handoff

The signed 2.1.0 APK was installed over production 2.0.1 with `adb install -r`; Android reported success and retained the original install timestamp and app data. `dumpsys package` confirmed version 2.1.0 / build 12, and a production cold start completed successfully.

The production UI retained the existing `Chest` workout and one historical session, displayed the creator footer, and produced no Flutter or Android runtime crash. Final evidence is stored locally in `build/qa/gimy-production-2.1.0.png` and `build/qa/gimy-production-2.1.0.xml` (ignored by Git as generated QA output).

The disposable isolated acceptance app remains installed as `com.gimy.app.acceptance`; production `com.gimy.app` was neither cleared nor uninstalled.

Physical execution was tested on ARM64 only. ARM32 and x86_64 were built and verified in the universal APK.
