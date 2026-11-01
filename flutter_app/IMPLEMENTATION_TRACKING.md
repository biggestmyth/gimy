# Gimy improvement tracking

این سند سابقه اجرای استوری‌های بهبود از نسخه `2.3.0+14` را ثبت می‌کند. منبع
واقعیت، کد و تست‌های همین repository است. baseline امن فعلی در
`../SAFE_BASELINE.md` تعریف شده و `safe-stable-v2.2.0` فقط fallback تاریخی است.

## Baseline واقعی

- Flutter/Material 3، `ChangeNotifier` و `GimyController` لایه orchestration را
  تشکیل می‌دهند.
- `session_logic.dart` زمان‌بندی و transitionهای pure جلسه را نگه می‌دارد.
- `GimyRepository` مرز persistence است و `SqliteGimyRepository` schema نسخه ۸
  را مدیریت می‌کند.
- Plan در جدول‌های `workout` و `exercise`، History در `session`،
  `session_exercise` و `session_set` و draft به‌صورت JSON در `active_session`
  ذخیره می‌شود.
- Stats و Personal Best از History محاسبه می‌شوند و cache جداگانه ندارند؛ پس
  reload موفق state برای بازسازی آن‌ها کافی است.
- اعلان Rest با `flutter_local_notifications` و deadline مطلق انجام می‌شود.
- فایل Backup سه scope مستقل، validation قبل از mutation و نمونه تولیدشده با
  serializer اصلی دارد.
- baseline در تاریخ شروع این کار: `flutter analyze` بدون خطا و هر ۸۱ تست
  `flutter test` موفق.

## Story → module map

| Story | ماژول‌های اصلی |
| --- | --- |
| History و Backup | `history_page.dart`, `backup.dart`, `backup_files.dart`, `storage.dart`, `app_controller.dart` |
| زبان اولین اجرا | `main.dart`, `language_picker_page.dart`, `models.dart`, `storage.dart` |
| حرکت زمان‌دار | `models.dart`, `exercise_editor.dart`, `session_logic.dart`, `session_page.dart`, `storage.dart` |
| Set Options | `exercise_editor.dart` |
| Superset نام‌دار | `exercise_editor.dart`, `workout_editor.dart`, `models.dart`, `session_logic.dart` |
| Go to Next Exercise | `session_logic.dart`, `app_controller.dart`, `session_page.dart` |
| Rest preview | `session_logic.dart`, `session_page.dart` |
| اعلان Rest | `rest_alerts.dart`, `app_controller.dart`, `main.dart`, Android manifest |

## تصمیم‌های قرارداد و migration

- schema رابطه‌ای فعلاً روی نسخه ۸ می‌ماند؛ فیلدهای لازم Plan/History از قبل
  وجود دارند. وضعیت شروع تایمر و هویت Rest داخل snapshot نسخه‌پذیر draft ذخیره
  می‌شود و به migration SQL مخرب نیاز ندارد. JSON قدیمی با مقدار null/default
  خوانده خواهد شد.
- سه نوع عمومی همان `standard`، `setsAndDuration` و `durationOnly` باقی می‌ماند؛
  نوع چهارم اضافه نمی‌شود. legacy به `standard` برمی‌گردد.
- زمان هدف در بازه ۱ تا ۸۶۴۰۰ ثانیه است. رسیدن به هدف فقط UI را به وضعیت overtime
  می‌برد و completion همچنان عمل صریح کاربر است.
- تایمر در حال اجرا با timestamp ذخیره‌شده بازیابی می‌شود. ساعت منفی به صفر clamp
  می‌شود؛ pause جدیدی اضافه نمی‌شود.
- Go to Next Exercise با Skip متفاوت است: باقی‌مانده حرکت یا کل بلوک Superset را
  skipped می‌کند، نتایج قبلی را نگه می‌دارد و به بلوک بعد می‌رود.

## قرارداد Backup پیشنهادی

- envelope: `format`, `formatVersion`, `appVersion`, `exportedAt`, `scope`, `data`.
- `formatVersion` مستقل از schema SQLite است و نسخه فعلی قرارداد ۱ باقی می‌ماند.
- scope یکی از `plan`, `history`, `all` است؛ section نامرتبط اجباری نیست.
- parser فایل‌های ترکیبی قبلی Gimy با `generatedAt` و بدون `scope` را به‌عنوان
  legacy `all` می‌پذیرد.
- Replace فقط همان scope را در transaction عوض می‌کند و Settings/onboarding را
  نگه می‌دارد. جایگزینی Plan، rotation را به یک index معتبر reconcile می‌کند.
- Merge رکورد برابر با ID و payload برابر را duplicate می‌داند؛ collision با
  payload متفاوت را با ID جدید و remap رابطه‌ها append می‌کند. این رفتار در
  preview و مستندات اعلام می‌شود.
- سقف فایل ۱۰ MiB است. validation پیش از mutation انجام می‌شود.
- sample خالی توسط همان serializer ساخته می‌شود؛ قابل parse است ولی apply آن با
  نتیجه روشن `empty` رد می‌شود تا چیزی پاک نشود.

## Test plan

- migration v1..v9 و بازیابی draft قدیمی.
- boundary زمان ۱ و ۸۶۴۰۰، early/overtime و process recreation.
- Skip فعلی در برابر تعویق و انتقال بلوک به انتهای صف، Superset نامساوی و rapid tap.
- schedule/reschedule/cancel، token قدیمی، permission denial و resume reconcile.
- History edit/delete، استقلال Plan/rotation، skipped status و rollback.
- round-trip CSV پلن/تاریخچه و fallback JSON، malformed/type/enum/date/order، empty/oversize،
  replace scope-safe، collision/remap و repeated merge.
- RTL/LTR، راهنمای CSV و viewportهای کوچک/بزرگ.
- `flutter analyze`, `flutter test`, تست integration ایزوله و build Android.

## Checklist

- [x] Milestone 0: discovery، baseline و requirements map
- [x] Milestone 1: domain contract و compatibility
- [x] Milestone 2: locale/form/Superset refinements
- [x] Milestone 3: timed execution و Go to Next و Rest preview
- [x] Milestone 4: Rest notification identity/reconcile
- [x] Milestone 5: History status editing
- [x] Milestone 6: scoped Backup، guide، sample، preview و merge/remap
- [x] Milestone 7: regression، Android QA و مستندات نهایی

## نتیجه نهایی QA در ۲۰۲۶-۱۰-۲۷

- `flutter analyze`: بدون issue.
- `flutter test`: هر ۹۰ تست موفق.
- `scripts/test_android.sh R5CY146TKHF`: هر دو سناریوی integration روی
  `SM S721B` / Android 16 موفق.
- APK release universal با package `com.gimy.app`، نسخه `2.3.0+14` و target 36
  build و با `adb install -r` بدون حذف داده‌های کاربر نصب شد.
- اجرای Home، History، راهنمای Import و انتخاب سه scope Export روی دستگاه smoke
  test شد؛ crash/runtime error در logcat پردازش اپ دیده نشد.
- اعلان Rest در package آزمایشی جدا، یک بار در background و یک بار روی lock
  screen با Rest ده‌ثانیه‌ای تست شد. Android notification با عنوان `Rest over`،
  نام Workout/حرکت، channel با importance بالا و الگوی سه‌مرحله‌ای vibration را
  ثبت کرد؛ log سیستم پایان موفق هر سه pulse لرزش را نشان داد.

## محدودیت‌های محیطی شناخته‌شده

- Android 16 روی دستگاه `SM S721B` در دسترس است.
- delivery اعلان زمان‌بندی‌شده تحت force-stop، DND و محدودیت OEM تضمین‌پذیر نیست؛
  تست خودکار reboot/force-stop/DND انجام نشده و تحویل exact ادعا نمی‌شود.
- پروژه هنگام build درباره نسخه آینده AGP/Kotlin و NDK پیشنهادی integration_test
  هشدار می‌دهد؛ baseline با همین toolchain build و تست شده و این کار SDK را صرفاً
  برای حذف هشدار ارتقا نمی‌دهد.
