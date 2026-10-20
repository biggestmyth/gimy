# Gym Bro

An offline-first fitness tracking MVP built as a responsive mobile web application. It uses no backend or third-party runtime services: demo data, profile preferences, body-weight history, workout sessions, plan status, and achievements persist in `localStorage`.

## Run

Open `index.html` in a browser, or serve this directory with any static server:

```bash
python3 -m http.server 4173
```

## Architecture

The app uses a small presentation/domain/store separation in `app.js`:

- Domain functions calculate volume, streaks, personal records, achievements, and immutable completed-session snapshots.
- `Store` abstracts local persistence, providing a single swap point for a future SQLite/API repository.
- Screen renderers are presentation-only and read/write through the store functions.

The exercise plan is kept separately from completed sessions. Completing a workout copies the planned exercise configuration into a session snapshot, so later plan edits cannot mutate historical data.

## Included demo flows

- Sample-data or fresh-start onboarding
- Local Gym Bro message service with Chill, Funny (default), and Savage personalities; recently used message IDs are persisted to reduce repetition
- Today dashboard and workout execution with set weight/reps
- Completion snapshots, volume calculation, PR detection, streaks, and achievement updates
- Calendar status, skip, and reschedule controls
- Weight check-in and body-weight chart
- Training metrics, workout history, profile/settings, and plan editor

## Flutter / Android app

The maintained app is in `flutter_app/`. It is an offline-first Flutter app with multiple weekly plans, per-session exercise customization, crash-safe workout drafts, calendar overrides, dated body-weight tracking, real consistency metrics, JSON backup/restore, and local profile/preferences.

Run checks and build Android with:

```bash
cd flutter_app
flutter test
flutter build apk --release
```
