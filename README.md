# Gimy

A minimal, offline Android workout logger rebuilt in Flutter. Start with your workout count, define your ordered program, and track each set using numeric wheels.

The maintained app is in **`flutter_app/`**. See [its README](flutter_app/README.md) for setup, architecture, persistence, tests and Android builds.

The current tester build is [Gimy 2.1.0 Universal](flutter_app/release/Gimy-2.1.0-universal.apk), with a [SHA-256 checksum](flutter_app/release/Gimy-2.1.0-universal.apk.sha256). One signed APK supports Android 7.0 (API 24) and later on ARM 32-bit, ARM 64-bit and x86_64 devices. The footer credits `A.H and M.S`.

```sh
cd flutter_app
flutter pub get
flutter run
```

Gimy has Home, History, Insights and Settings. Set Options supports supersets, drop stages, and per-set weight/repetition defaults. It uses workout rotation, not weekdays, and stores everything in SQLite on the device.

Earlier Gym Bro source and tests are preserved in `legacy/gym_bro/`. The root HTML/CSS/JS files are the earlier web prototype and do not launch Gimy.
