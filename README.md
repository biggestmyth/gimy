# Gimy

اسناد برنامه‌ریزی و اجرای محصول:

- [نقشه راه محصول](PRODUCT_ROADMAP.md)
- [برنامه توسعه](DEVELOPMENT_PLAN.md)
- [برنامه کسب‌وکار](BUSINESS_PLAN.md)
- [استوری‌بورد محصول](PRODUCT_STORYBOARD.md)
- [بسته اجرای MP-01: چند برنامه تمرینی](docs/mp01/README.md)

A minimal, offline Android workout logger rebuilt in Flutter. Start with your workout count, define your ordered program, and track each set using numeric wheels.

The current default and safe baseline is **Gimy `2.7.3+21`**, pinned by the
immutable tags `v2.7.3` and `safe-stable-v2.7.3`. See
[SAFE_BASELINE.md](SAFE_BASELINE.md) for the recovery and GitHub workflow.

The product direction from the offline personal logger through shared
infrastructure, gym CRM, coach tooling and community is documented in
[PRODUCT_ROADMAP.md](PRODUCT_ROADMAP.md).

Execution and product-planning artifacts:

- [DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md) — architecture, workstreams,
  release gates, the next six sprints and the MP-01 implementation backlog.
- [BUSINESS_PLAN.md](BUSINESS_PLAN.md) — evidence-aware lean canvas, revenue
  hypotheses, market-sizing formulas, pilot and go-to-market plan.
- [PRODUCT_STORYBOARD.md](PRODUCT_STORYBOARD.md) — persona narratives, complete
  user story maps, release slices and the product/service blueprint.

The maintained app is in **`flutter_app/`**. See [its README](flutter_app/README.md) for setup, architecture, persistence, tests and Android builds.

The maintained release is `2.7.3+21`. Its universal APK is intentionally kept
outside Git because release binaries and signing material are ignored. One APK
supports Android 7.0 (API 24) and later on ARM 32-bit, ARM 64-bit and x86_64
devices. The footer credits `A.H and M.S`.

```sh
cd flutter_app
flutter pub get
flutter run
```

Gimy has Home, History, Stats and Settings. Advanced Options supports timed
exercises, supersets, drop stages, pyramid sets and per-set weight/repetition
defaults. It uses workout rotation, not weekdays, and stores everything in
SQLite on the device.

Earlier Gym Bro source and tests are preserved in `legacy/gym_bro/`. The root HTML/CSS/JS files are the earlier web prototype and do not launch Gimy.
