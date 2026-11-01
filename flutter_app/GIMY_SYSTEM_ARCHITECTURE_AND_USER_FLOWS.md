<div dir="rtl">

# معماری سیستم، توپولوژی سرویس‌ها، دیتابیس و فلوهای کامل Gimy

> مرجع فنی و محصولی نسخه `2.7.3+21` — آخرین بازبینی بر اساس کد موجود در تاریخ `2026-10-31`

این سند وضعیت واقعی نسخه فعلی Gimy را از روی کد منبع توضیح می‌دهد: سخت‌افزار و قابلیت‌های Android که اپ استفاده می‌کند، توپولوژی ماژول‌ها و سرویس‌ها، ساختار و نسخه دیتابیس، مسیر حرکت داده، چرخه کامل یک کاربر و فهرست قابلیت‌های قابل‌دسترسی اپ.

## ۱. خلاصه اجرایی

Gimy یک اپلیکیشن Android برای ساخت برنامه تمرینی، اجرای مرحله‌به‌مرحله آن و نگهداری تاریخچه تمرین است. اپ با Flutter ساخته شده و **کاملاً آفلاین** است:

- backend، API اینترنتی، حساب کاربری، ورود، همگام‌سازی ابری یا دیتابیس سروری ندارد.
- همه داده‌های اصلی در یک دیتابیس SQLite داخل فضای خصوصی اپ روی همان گوشی نگهداری می‌شوند.
- ارتباط با Android فقط برای ذخیره/انتخاب فایل، اعلان پایان استراحت، لرزش، ساعت سیستم، کیبورد و چرخه حیات اپ انجام می‌شود.
- Export قابل‌اشتراک به CSV است و Import از CSV فعلی یا JSON قدیمی پشتیبانی می‌کند.
- یک جلسه فعال به شکل snapshot ذخیره می‌شود تا با بستن یا background شدن اپ از بین نرود.
- برنامه زنده و تاریخچه از هم جدا هستند؛ تغییر برنامه، snapshot جلسه‌های قبلی را خراب نمی‌کند.

### شناسنامه نسخه

| مورد | مقدار |
| --- | --- |
| نام محصول | Gimy |
| نسخه اپ | `2.7.3+21` |
| Package ID نسخه Release | `com.gimy.app` |
| Package ID تست دستگاه | `com.gimy.app.acceptance` |
| پلتفرم فعلی | Android |
| حداقل Android | API 24 / Android 7.0 |
| Compile SDK / Target SDK | API 36 |
| جهت صفحه | Portrait ثابت |
| زبان‌ها | فارسی RTL و انگلیسی LTR |
| حالت ظاهری | روشن/تاریک مطابق تنظیم سیستم |
| مدل اجرا | تک‌پردازه، local-first و offline |
| دیتابیس اصلی | SQLite محلی با schema version `9` |
| فایل دیتابیس | `gimy_v1.db` |
| فرمت انتقال فعلی | CSV با UTF-8 BOM |
| فرمت سازگاری قدیمی | JSON envelope با format version `1` |
| سقف فایل Import | `10 MiB` |

## ۲. توپولوژی کل سیستم

Gimy میکروسرویس یا سرویس شبکه‌ای ندارد. واژه «سرویس» در این سند به ماژول‌های داخل اپ و سرویس‌های سیستم‌عامل Android اشاره دارد.

```text
┌──────────────────────────────── دستگاه Android ────────────────────────────────┐
│                                                                                │
│  کاربر                                                                         │
│    │ Tap / Scroll / Drag / Hold / Keyboard                                     │
│    ▼                                                                           │
│  Flutter UI                                                                    │
│  Pages + reusable widgets + localization + design system                       │
│    │ user intent                                                               │
│    ▼                                                                           │
│  GimyController (ChangeNotifier)                                               │
│  busy / error / LocalState / orchestration                                     │
│    ├──────────────► session_logic.dart (pure domain transitions)               │
│    ├──────────────► Backup/CSV parser, validation, merge/replace                │
│    ├──────────────► RestAlertService ─► Android Notification/Vibration          │
│    └──────────────► GimyRepository                                             │
│                           │                                                    │
│                           ▼                                                    │
│                    SqliteGimyRepository                                        │
│                           │                                                    │
│                           ▼                                                    │
│                   gimy_v1.db / SQLite v9                                       │
│                                                                                │
│  Flutter MethodChannel: gimy/system                                            │
│    └──────────────► MainActivity                                               │
│                       └─ Android Storage Access Framework                       │
│                          ACTION_CREATE_DOCUMENT / ACTION_OPEN_DOCUMENT          │
│                                                                                │
└────────────────────────────────────────────────────────────────────────────────┘

                         اینترنت / Cloud / API / Auth
                                   وجود ندارد
```

### مرزهای پردازشی

1. UI، Controller، منطق تمرین، CSV و Repository همگی داخل process اپ اجرا می‌شوند.
2. SQLite در فضای خصوصی package و از طریق `sqflite` استفاده می‌شود.
3. انتخاب و ذخیره فایل توسط Activityهای سیستم Android انجام می‌شود؛ اپ permission عمومی حافظه درخواست نمی‌کند.
4. اعلان پایان استراحت توسط `flutter_local_notifications` و Notification Manager اندروید زمان‌بندی می‌شود.
5. هیچ background service سفارشی، WebSocket، REST API یا worker ابری در معماری وجود ندارد.

## ۳. لایه‌ها و مسئولیت ماژول‌ها

| لایه | فایل‌ها/کامپوننت‌ها | مسئولیت |
| --- | --- | --- |
| Bootstrap | `lib/main.dart` | آماده‌سازی Flutter، قفل Portrait، ساخت Controller، اعلان‌ها، theme، locale و Shell |
| Presentation | `lib/features/**` | صفحه‌های زبان، setup، خانه، پلن، جلسه، تاریخچه، آمار و تنظیمات |
| Design system | `core/design_system.dart`, `core/widgets.dart` | توکن رنگ و فاصله، تم روشن/تاریک، سطح شیشه‌ای، route، popup، wheel و کنترل‌های مشترک |
| State/Application | `core/app_controller.dart` | اجرای mutationها، قفل busy، error، reload از storage و هماهنگی اعلان |
| Domain models | `core/models.dart` | Workout، Exercise، template، session، set/stage log، settings و LocalState |
| Domain logic | `core/session_logic.dart` | ساخت schedule، ثبت set/time، skip، تعویق، rest preview و rotation |
| Persistence boundary | `core/storage.dart` | interface به نام `GimyRepository` و پیاده‌سازی SQLite |
| Transfer | `core/backup.dart`, `csv_backup.dart`, `backup_transfer.dart` | encode/decode، validation، preview، merge، replace و گزارش نتیجه |
| Native file bridge | `core/backup_files.dart`, `MainActivity.kt` | MethodChannel و Storage Access Framework |
| Alert service | `core/rest_alerts.dart` | permission، schedule/cancel اعلان و بازکردن جلسه فعال از notification |
| Localization | `lib/l10n/**`, `core/localization.dart` | فارسی/انگلیسی، RTL/LTR، اعداد فارسی، parser اعداد و تاریخ شمسی |
| Analytics محلی | `features/stats/**` | محاسبه آمار از تاریخچه موجود روی گوشی، بدون ارسال داده |

### مدل State Management

- `GimyController` از `ChangeNotifier` استفاده می‌کند.
- state در یک `LocalState` نگهداری می‌شود: `workouts`، `settings`، `draft` و `history`.
- هر mutation از مسیر `_run` عبور می‌کند؛ در شروع `busy=true` و در پایان `busy=false` می‌شود.
- بعد از mutation، state دوباره از Repository خوانده و `notifyListeners` اجرا می‌شود.
- قفل busy جلوی tap دوباره و ثبت تکراری عملیات را می‌گیرد.
- خطای storage به state خطا منتقل و در UI به‌صورت localized نمایش داده می‌شود.

## ۴. فلو Launch و Navigation

```text
Android Launcher
  → MainActivity / FlutterActivity
  → WidgetsFlutterBinding
  → قفل Portrait
  → ساخت LocalRestAlertService
  → ساخت SqliteGimyRepository
  → ساخت GimyController
  → initialize اعلان‌ها
  → runApp
  → controller.load از SQLite
       ├─ انتخاب زبان هنوز انجام نشده → LanguagePickerPage
       ├─ زبان انتخاب شده، پلن خالی است → SetupPage
       └─ پلن موجود است → GimyShell
                            ├─ خانه
                            ├─ تاریخچه
                            ├─ آمار
                            └─ تنظیمات
```

- navigation صفحه‌ای از `GimyPageRoute` مبتنی بر `CupertinoPageRoute` استفاده می‌کند.
- مدت transition فعلی `50ms` است.
- popupها و BottomSheetها از `showGimyBottomSheet` و `GimyPopupScaffold` مشترک استفاده می‌کنند.
- tap روی اعلان معتبر استراحت، در صورت وجود draft متناظر، صفحه جلسه فعال را باز می‌کند.
- Route observer مانع بازشدن چند نسخه همزمان از صفحه جلسه از طریق notification می‌شود.

## ۵. فلو سخت‌افزاری و سیستم‌عامل

### ۵.۱ ورودی کاربر تا ثبت در دیتابیس

```text
Touch / Wheel / Keyboard
  → Flutter gesture یا form callback
  → validation محلی
  → GimyController
  → transition خالص در session_logic
  → saveDraft یا transaction دیتابیس
  → reload state
  → notifyListeners
  → repaint UI
  → در صورت نیاز HapticFeedback
```

### ۵.۲ اجزای سخت‌افزاری و سیستمی مورد استفاده

| جزء | نحوه استفاده |
| --- | --- |
| صفحه لمسی | Tap، Scroll، Drag & Drop، wheel، swipe و Hold 900ms |
| کیبورد نرم‌افزاری | ورود نام، ست، تکرار، وزن، دقیقه و ثانیه؛ Activity از `adjustResize` استفاده می‌کند |
| موتور Haptic | feedback هنگام انتخاب wheel، ثبت و تأیید hold |
| موتور Vibration | الگوی لرزش اعلان پایان استراحت |
| ساعت سیستم | زمان شروع/پایان جلسه، deadline استراحت، تاریخچه و آمار |
| حافظه داخلی | SQLite، snapshot جلسه فعال و backup ایمنی قبل از Replace |
| Storage Access Framework | ایجاد فایل CSV و انتخاب CSV/JSON برای Import |
| Notification Manager | اعلان محلی پایان زمان استراحت |
| GPU | رندر Flutter با hardware acceleration فعال |
| چرخه حیات اپ | محاسبه مجدد deadline و reconciliation اعلان هنگام resume |

### ۵.۳ اجزایی که استفاده نمی‌شوند

- دوربین، میکروفن، GPS، بلوتوث، NFC، شتاب‌سنج و سایر sensorها
- اتصال ساعت هوشمند یا تجهیزات ورزشی
- اینترنت در manifest اصلی Release
- حافظه اشتراکی با permission قدیمی `READ/WRITE_EXTERNAL_STORAGE`

### ۵.۴ Permissionهای Android

| Permission | دلیل |
| --- | --- |
| `POST_NOTIFICATIONS` | نمایش اعلان پایان Rest در Androidهای جدید |
| `VIBRATE` | لرزش اعلان |
| `RECEIVE_BOOT_COMPLETED` | زیرساخت plugin اعلان برای بازیابی schedule بعد از boot/update |

ردشدن permission اعلان، تمرین را متوقف نمی‌کند؛ countdown داخل اپ همچنان کار می‌کند.

### ۵.۵ فلو تایمر و اعلان استراحت

1. بعد از ثبت یک unit، منطق دامنه تصمیم می‌گیرد آیا Rest لازم است.
2. `restUntil` به‌صورت یک زمان مطلق ذخیره می‌شود، نه یک شمارنده صرفاً در حافظه.
3. draft بلافاصله در `active_session` نوشته می‌شود.
4. در اولین نیاز، permission اعلان درخواست می‌شود و نتیجه درخواست در settings ثبت می‌شود.
5. اعلان با channel به نام `gimy_rest` و شناسه ثابت `7308` زمان‌بندی می‌شود.
6. schedule از `inexactAllowWhileIdle` استفاده می‌کند.
7. در Resume، زمان باقی‌مانده از اختلاف ساعت فعلی و `restUntil` محاسبه می‌شود.
8. افزودن ۳۰ ثانیه اعلان را reschedule می‌کند؛ Skip Rest، تعویق و پایان جلسه آن را cancel می‌کنند.
9. tap روی payload با prefix `active_session:` فقط draft دارای همان `restId` را باز می‌کند.

محدودیت سخت‌افزاری/سیستمی: در Doze، force-stop، DND، رد permission یا محدودیت‌های سازنده گوشی، زمان دقیق تحویل notification تضمین نمی‌شود.

### ۵.۶ فلو فایل روی Android

```text
Export
  Flutter CSV encoder
    → MethodChannel("gimy/system")
      → MainActivity.saveTextFile
        → ACTION_CREATE_DOCUMENT
          → کاربر محل فایل را انتخاب می‌کند
            → ContentResolver writes UTF-8 text

Import
  ACTION_OPEN_DOCUMENT
    → کاربر CSV یا JSON را انتخاب می‌کند
      → ContentResolver reads UTF-8 text
        → Flutter parser + validation
          → preview
            → انتخاب Merge یا Replace
              → mutation اتمیک SQLite
```

در `MainActivity` فقط یک عملیات فایل می‌تواند همزمان فعال باشد؛ درخواست دوم تا پایان عملیات اول با خطای `busy` رد می‌شود.

## ۶. پشته فنی و نسخه‌ها

| فناوری | نسخه/وضعیت فعلی | کاربرد |
| --- | --- | --- |
| Flutter | `3.47.5` stable | UI و runtime اصلی |
| Dart | `3.13.4` | زبان اپ |
| Material | Material 3 | پایه کامپوننت‌های UI |
| Android Gradle Plugin | `8.11.1` | build Android |
| Kotlin plugin | `2.2.20` | MainActivity و bridge native |
| Java/JVM target | `17` | compile Android |
| Android Build Tools | `36.0.0` | build APK |
| Android NDK | `28.2.13676358` | dependencyهای native Flutter |
| `sqflite` | resolved: `2.4.4+2` | دسترسی Dart به SQLite |
| `sqflite_android` | resolved: `2.4.4+1` | backend Android برای sqflite |
| `flutter_local_notifications` | `21.0.0` | اعلان پایان استراحت |
| `intl` | resolved: `0.20.3` | قالب‌بندی |
| `shamsi_date` | resolved: `1.1.1` | تاریخ شمسی |
| `uuid` | resolved: `4.6.0` | UUID v4 entityها |
| `timezone` | `0.11.2` | schedule زمانی اعلان |
| Vazirmatn | asset داخلی | فونت فارسی |

### تفاوت «نسخه SQLite» و «نسخه schema»

- schema دیتابیس Gimy دقیقاً نسخه `9` است؛ این نسخه توسط خود اپ کنترل می‌شود.
- package اتصال، `sqflite 2.4.4+2` و `sqflite_android 2.4.4+1` است.
- موتور SQLite در APK Release به‌صورت یک نسخه ثابت جداگانه bundle نشده و از SQLite پلتفرم Android استفاده می‌کند؛ بنابراین نسخه engine به نسخه Android دستگاه بستگی دارد.
- package `sqlite3` موجود در lockfile مربوط به tooling/testهای FFI است و دیتابیس runtime نسخه Android را جایگزین نمی‌کند.

## ۷. معماری دیتابیس

### ۷.۱ فایل و تنظیمات

- نام فایل: `gimy_v1.db`
- محل: مسیر databases خصوصی package که Android/sqflite تعیین می‌کند.
- schema version: `9`
- `PRAGMA foreign_keys = ON` در هر بازشدن دیتابیس فعال می‌شود.
- شناسه entityها معمولاً UUID v4 متنی هستند.
- دو entity ریشه ثابت ایجاد می‌شوند: `local-user` و `personal-program`.

### ۷.۲ نمودار روابط

```text
local_user (1)
   └── program (1)
         └── workout (N)
               └── exercise (N)

settings (singleton id=1)
active_session (singleton id=1, JSON snapshot)

session (N)
   └── session_exercise (N, snapshot حرکت)
         └── session_set (N, کلید مرکب exercise_session_id + set_number)
               └── stages_json (StageLogهای Drop/Pyramid)
```

### ۷.۳ جدول‌ها و ستون‌ها

#### `local_user`

| ستون | نوع/قید | کاربرد |
| --- | --- | --- |
| `id` | TEXT PRIMARY KEY | شناسه کاربر محلی؛ مقدار ثابت `local-user` |

#### `program`

| ستون | نوع/قید | کاربرد |
| --- | --- | --- |
| `id` | TEXT PRIMARY KEY | شناسه برنامه؛ مقدار ثابت `personal-program` |
| `user_id` | TEXT NOT NULL, FK | اتصال به `local_user.id` |

#### `workout`

| ستون | نوع/قید | کاربرد |
| --- | --- | --- |
| `id` | TEXT PRIMARY KEY | شناسه Workout |
| `program_id` | TEXT NOT NULL, FK | اتصال به برنامه محلی |
| `name` | TEXT NOT NULL | نام Workout |
| `order_index` | INTEGER NOT NULL | ترتیب در چرخه برنامه |

#### `exercise`

| ستون | نوع/قید | کاربرد |
| --- | --- | --- |
| `id` | TEXT PRIMARY KEY | شناسه حرکت |
| `workout_id` | TEXT NOT NULL, FK + ON DELETE CASCADE | والد Workout |
| `name` | TEXT NOT NULL | نام حرکت |
| `order_index` | INTEGER NOT NULL | ترتیب در Workout |
| `default_sets` | INTEGER, حداقل ۱ | تعداد ست برنامه‌ریزی‌شده |
| `default_reps` | INTEGER, حداقل ۱ | تکرار پایه |
| `default_weight` | REAL، حداقل ۰ | وزن پایه/ست اول |
| `exercise_type` | TEXT NOT NULL | `standard`، `setsAndDuration` یا `durationOnly` |
| `default_duration_seconds` | INTEGER nullable | هدف زمانی بر حسب ثانیه |
| `super_set_id` | TEXT nullable | شناسه گروه سوپرست |
| `super_set_name` | TEXT nullable | نام نمایشی سوپرست |
| `advanced_json` | TEXT JSON | drop/pyramid/set templates و metadata پیشرفته |

#### `settings` — singleton

| ستون | کاربرد |
| --- | --- |
| `id=1` | تضمین یک ردیف تنظیمات |
| `rest_enabled` | فعال بودن استراحت خودکار |
| `rest_seconds` | مدت Rest |
| `next_workout_index` | جای Workout بعدی در چرخه |
| `language_code` | `fa` یا `en` |
| `has_chosen_language` | عبور از انتخاب زبان اولیه |
| `seen_tips` | JSON array نکته‌های دیده‌شده |
| `has_seen_home_tour` | پایان آموزش خانه |
| `has_seen_workout_tour` | پایان آموزش جلسه |
| `has_requested_notification_permission` | جلوگیری از درخواست تکراری permission |

#### `active_session` — singleton

| ستون | کاربرد |
| --- | --- |
| `id=1` | فقط یک جلسه فعال همزمان |
| `snapshot` | JSON کامل `WorkoutSession` شامل ترتیب جاری، نتایج، rest و timer |

این جدول عمداً snapshot کامل دارد؛ در زمان اجرای تمرین، write سریع و بازیابی دقیق state مهم‌تر از normalize کردن تک‌تک stageهای نیمه‌تمام است.

#### `session`

| ستون | کاربرد |
| --- | --- |
| `id` | شناسه جلسه کامل‌شده |
| `workout_id` | شناسه Workout مبنا |
| `workout_name` | snapshot نام |
| `started_at` | زمان شروع ISO-8601 |
| `finished_at` | زمان پایان ISO-8601 |
| `follows_rotation` | آیا جلسه بخشی از چرخه اصلی بوده است |

#### `session_exercise`

| ستون | کاربرد |
| --- | --- |
| `id` | شناسه داخلی snapshot در قالب `sessionId:index` |
| `session_id` | FK به `session.id` |
| `exercise_id` | شناسه منطقی حرکت |
| `name` | snapshot نام حرکت |
| `order_index` | ترتیب اجرا/ذخیره |
| `skipped` | حرکت رد شده است یا خیر |
| `deferred` | حرکت در جلسه به تعویق افتاده است یا خیر |
| `planned_sets` | تعداد ست برنامه‌ریزی‌شده |
| `default_reps` | snapshot تکرار پایه |
| `default_weight` | snapshot وزن پایه |
| `snapshot_json` | تعریف کامل حرکت در زمان جلسه |

#### `session_set`

| ستون | کاربرد |
| --- | --- |
| `exercise_session_id` | FK به snapshot حرکت |
| `set_number` | شماره ست؛ همراه ستون قبلی کلید اصلی مرکب است |
| `weight` | وزن واقعی/مرحله اول |
| `reps` | تکرار واقعی/مرحله اول |
| `skipped` | وضعیت رد شدن ست |
| `completed_at` | زمان ثبت |
| `stages_json` | لیست StageLogها برای Drop/Pyramid |
| `target_duration_seconds` | زمان هدف حرکت زمان‌دار |
| `actual_duration_seconds` | زمان واقعی ثبت‌شده |

### ۷.۴ تاریخچه migration

| نسخه | تغییر اصلی |
| --- | --- |
| v1 | جدول‌های پایه برنامه، تنظیمات، draft و history |
| v2 | زبان، tipها، `advanced_json` حرکت و `stages_json` ست |
| v3 | `snapshot_json` برای حرکت تاریخچه |
| v4 | وضعیت tour خانه و تمرین |
| v5 | `has_chosen_language` و سازگاری نصب‌های قدیمی |
| v6 | سه نوع حرکت و ستون‌های زمان هدف/واقعی |
| v7 | ثبت وضعیت درخواست notification permission |
| v8 | شناسه و نام Superset |
| v9 | فیلد `deferred` برای حرکت معوق در تاریخچه |

Migrationها افزایشی هستند و برنامه، draft و history قبلی را عمداً حذف نمی‌کنند.

### ۷.۵ عملیات اتمیک و تمامیت داده

- ذخیره پلن در یک transaction، exerciseها و workoutهای برنامه را با ترتیب جدید بازنویسی و settings را هماهنگ می‌کند.
- پایان جلسه در یک transaction، `session`، همه `session_exercise`ها و `session_set`ها را می‌نویسد، draft را پاک و rotation را به‌روز می‌کند.
- پایان جلسه idempotent است؛ اگر همان session ID قبلاً ثبت شده باشد، دوباره ذخیره یا rotation دوبار جلو برده نمی‌شود.
- حذف تاریخچه در یک transaction ابتدا child setها، سپس exerciseها و در پایان session را حذف می‌کند.
- ویرایش تاریخچه فقط روی session کامل و مقادیر معتبر اجرا می‌شود.
- Replace/Import با validation قبل از mutation و سپس `replaceState` انجام می‌شود.

## ۸. مدل داده دامنه

```text
LocalState
├── AppSettings
├── List<Workout>
│    └── List<ProgramExercise>
│         ├── ExerciseType
│         ├── Superset metadata
│         └── List<SetTemplate>
│              └── List<StageTemplate>
├── WorkoutSession? draft
└── List<WorkoutSession> history
     └── List<ExerciseLog>
          └── List<SetLog>
               └── List<StageLog>
```

### نوع‌های حرکت

| متن فارسی UI | enum داخلی | داده فعال |
| --- | --- | --- |
| بر حسب زمان | `durationOnly` | یک فعالیت با یک هدف زمانی؛ sets داخلی برابر ۱ |
| بر حسب زمان و ست | `setsAndDuration` | چند ست، هر ست با هدف زمانی |
| ست و تکرار و وزن | `standard` | ست، تکرار، وزن و گزینه‌های Pyramid/Drop |

### قواعد اعتبارسنجی مهم

- نام Workout و حرکت نباید خالی باشد.
- هر Workout حداقل یک حرکت دارد.
- تعداد ست: ۱ تا ۳۰؛ حرکت `durationOnly` دقیقاً یک ست دارد.
- تکرار: ۱ تا ۱۰۰.
- وزن: ۰ تا ۵۰۰ کیلوگرم، با گام معتبر ۰٫۵.
- زمان حرکت: حداقل ۱ ثانیه و حداکثر ۲۴ ساعت.
- دقیقه ورودی: ۰ تا ۱۴۴۰؛ ثانیه: ۰ تا ۵۹؛ مجموع باید ۱ تا ۸۶۴۰۰ باشد.
- مدت Rest: ۵ تا ۶۰۰ ثانیه.
- Drop count: ۱ تا ۱۰ کاهش، علاوه بر stage اولیه.
- Superset در UI فعلی: ۲ تا ۵ حرکت.
- اعضای یک Superset باید در لیست برنامه contiguous باقی بمانند.
- ورودی عددی فارسی، عربی و انگلیسی parse می‌شود.

## ۹. فلو کامل یک کاربر

### ۹.۱ اولین اجرا

1. کاربر اپ را اجرا می‌کند.
2. صفحه انتخاب زبان نمایش داده می‌شود.
3. با انتخاب فارسی، locale فارسی و جهت RTL فعال می‌شود؛ انگلیسی جهت LTR دارد.
4. کاربر وارد setup می‌شود و تعداد Workoutهای اولیه را بین ۱ تا ۲۰ تعیین می‌کند.
5. برای هر Workout نام وارد می‌کند.
6. حداقل یک حرکت به هر Workout اضافه می‌کند.
7. برای هر حرکت نوع و پارامترها را تعیین می‌کند.
8. بعد از کامل‌شدن همه Workoutها، پلن در SQLite ذخیره می‌شود.
9. Shell اصلی باز و tour تعاملی خانه نمایش داده می‌شود.

### ۹.۲ استفاده روزانه از خانه

```text
Home
├── شروع تمرین پیشنهادی
│    └── followsRotation=true؛ پس از ذخیره موفق، چرخه یک مرحله جلو می‌رود
├── رد کردن Workout پیشنهادی
│    └── بدون ساخت session فقط next_workout_index جلو می‌رود
├── انتخاب تمرین دیگر
│    └── اجرای موقت با followsRotation=false؛ جای چرخه اصلی تغییر نمی‌کند
└── Resume جلسه فعال
     └── بازیابی کامل snapshot از active_session
```

Home نام Workout بعدی، حرکت‌های آن، تعداد sessionهای ذخیره‌شده و وضعیت draft فعال را نمایش می‌دهد.

### ۹.۳ ساخت و ویرایش برنامه

1. کاربر از تنظیمات وارد «برنامه تمرینی» می‌شود.
2. اگر session فعال باشد، ویرایش برنامه غیرفعال است تا snapshot و پلن زنده ناسازگار نشوند.
3. Workoutها را اضافه، ویرایش، حذف یا با drag مرتب می‌کند.
4. حذف آخرین Workout باقی‌مانده مجاز نیست.
5. داخل هر Workout، حرکت‌ها و بلوک‌های Superset اضافه، ویرایش، حذف و مرتب می‌شوند.
6. خروج بدون ذخیره، confirmation تغییرات ذخیره‌نشده را نشان می‌دهد.
7. دکمه ذخیره فقط وقتی برنامه نسبت به state اولیه تغییر کرده باشد فعال است.
8. بعد از ذخیره، rotation با شناسه Workoutها reconcile می‌شود تا Workout بعدی تا حد ممکن حفظ شود.

### ۹.۴ افزودن یا ویرایش حرکت

1. نام حرکت وارد می‌شود.
2. نوع حرکت با یکی از سه کارت انتخاب می‌شود.
3. فیلدهای نامرتبط پنهان و فقط پارامترهای همان نوع نمایش داده می‌شوند.
4. برای نوع استاندارد، ست/تکرار/وزن در grid مشترک با ورودی عددی قرار دارد.
5. برای نوع‌های زمانی، دقیقه و ثانیه جداگانه وارد و به ثانیه کل تبدیل می‌شوند.
6. گزینه‌های پیشرفته می‌تواند Superset، Pyramid یا Drop Set را فعال کند.
7. با ذخیره، همه فیلدها validate می‌شوند؛ اولین فیلد نامعتبر scroll و focus می‌شود و پیام خطای متنی نمایش داده می‌شود.

### ۹.۵ اجرای یک جلسه استاندارد

1. `beginSession` از تعریف Workout یک snapshot مستقل می‌سازد.
2. صفحه جلسه نام Workout، حرکت فعلی، شماره ست/stage و پیشرفت را نشان می‌دهد.
3. وزن با wheel از ۰ تا ۵۰۰ و گام ۰٫۵ انتخاب می‌شود.
4. تکرار با wheel از ۱ تا ۱۰۰ انتخاب می‌شود.
5. با ثبت، نتیجه ابتدا در draft ذخیره و سپس UI به unit بعدی می‌رود.
6. در حرکت عادی، نتیجه واقعی آخرین ست کامل‌شده به‌عنوان مقدار اولیه ست بعد استفاده می‌شود.
7. اگر Rest فعال باشد و schedule به نقطه استراحت برسد، countdown و اعلان ساخته می‌شود.
8. در پایان همه unitها، Summary باز می‌شود.
9. «پایان و ذخیره» session را به history منتقل، draft را پاک و در صورت لزوم rotation را جلو می‌برد.

### ۹.۶ اجرای حرکت زمان‌دار

1. کاربر timer را شروع می‌کند؛ `timedStartedAt` در draft ذخیره می‌شود.
2. زمان سپری‌شده بر اساس ساعت واقعی محاسبه می‌شود، نه فقط tickهای UI.
3. کاربر می‌تواند تا هدف ادامه دهد، زودتر تمام کند یا واحد را رد کند.
4. target و actual duration هر دو در SetLog ذخیره می‌شوند.
5. بستن و بازکردن اپ باعث گم‌شدن زمان شروع نمی‌شود.

### ۹.۷ Skip

- tap کوتاه روی Skip، unit فعلی را رد می‌کند.
- در حرکت استاندارد unit یک set است؛ در Drop Set می‌تواند فقط stage فعلی باشد.
- نگه‌داشتن Skip به مدت ۹۰۰ میلی‌ثانیه، باقی‌مانده حرکت یا بلوک Superset فعلی را رد می‌کند.
- نتایج قبلاً ثبت‌شده حفظ می‌شوند.
- وضعیت skipped در history و CSV قابل مشاهده است.

### ۹.۸ تعویق حرکت

تعویق با Skip متفاوت است:

```text
قبل:  [A فعال] [B] [C]
بعد:  [B فعال] [A معوق] [C]
```

- حرکت فعلی فقط **یک بلوک** به جلو جابه‌جا می‌شود.
- اگر حرکت عضو Superset باشد، کل بلوک contiguous سوپرست جابه‌جا می‌شود.
- بلوک بعدی بلافاصله فعال می‌شود.
- setها و داده‌های قبلاً ثبت‌شده حرکت فعلی حفظ می‌شوند.
- flag `deferred=true` روی ExerciseLog ثبت می‌شود.
- وقتی بلوک معوق دوباره به نوبت برسد، کاربر ادامه آن را انجام می‌دهد.
- اگر بلوک فعلی آخرین بلوک قابل‌اجرا باشد، دکمه تعویق غیرفعال است.
- تعویق‌های متوالی هر بار همین swap یک‌مرحله‌ای را انجام می‌دهند.

### ۹.۹ Superset

1. کاربر گزینه Superset را فعال می‌کند.
2. تعداد حرکت‌ها را بین ۲ تا ۵ تعیین می‌کند.
3. نام اختیاری گروه و فرم مستقل هر عضو نمایش داده می‌شود.
4. هر عضو نام، نوع حرکت و پارامترهای مستقل دارد.
5. کاربر می‌تواند اعضا را مرتب کند یا تا حداقل دو عضو حذف کند.
6. پس از validation، همه اعضا با `super_set_id` مشترک ذخیره می‌شوند.
7. در اجرای جلسه، اعضای هر دور پشت سر هم و بدون Rest داخلی اجرا می‌شوند.
8. اگر تعداد ست اعضا متفاوت باشد، عضوی که ست‌هایش تمام شده در دور اضافه اجرا نمی‌شود.
9. Rest بعد از پایان دور گروه ایجاد می‌شود.
10. در پلن و تاریخچه، گروه به‌صورت یک بلوک نمایش داده می‌شود.
11. ویرایش تمرین معمولی به Superset، ویرایش Superset موجود و برگشت به حالت معمولی از همان منطق مشترک editor استفاده می‌کنند.

### ۹.۱۰ Pyramid

- فقط برای نوع «ست و تکرار و وزن» در دسترس است.
- فیلد وزن پیش‌فرض عمومی مخفی می‌شود؛ به جای آن وزن/تکرار هر set در templateهای مرحله‌ای قرار می‌گیرد.
- مقدار اولیه ست‌های بعدی با گام برنامه‌ریزی‌شده ساخته می‌شود و کاربر می‌تواند هر ست را دستی ویرایش کند.
- هنگام اجرا، وزن واقعی ست قبلی پایه ست بعدی می‌شود و اختلاف برنامه‌ریزی‌شده بین دو template حفظ می‌شود.
- تغییر وزن یک ست می‌تواند ست‌های بعدیِ هنوز دستی‌ویرایش‌نشده را به‌روز کند.
- set/stageهای دستی‌ویرایش‌شده override خود را حفظ می‌کنند.

### ۹.۱۱ Drop Set

- فقط برای نوع استاندارد در دسترس است.
- فیلد وزن پیش‌فرض عمومی مخفی و پارامتر هر stage جدا ثبت می‌شود.
- stage اولیه به‌علاوه ۱ تا ۱۰ drop قابل تعریف است.
- وزن و تکرار هر stage قابل ویرایش است.
- stageها داخل یک set بدون Rest اجرا می‌شوند.
- Skip کوتاه می‌تواند فقط stage فعلی را رد کند.
- تمام stageها در `stages_json` تاریخچه ذخیره می‌شوند.
- Drop Set می‌تواند همراه Pyramid و Superset استفاده شود.

### ۹.۱۲ Rest و ادامه جلسه

- Rest پیش‌فرض ۹۰ ثانیه است.
- presetهای ۳۰، ۶۰، ۹۰ و ۱۲۰ ثانیه وجود دارد.
- مقدار سفارشی بین ۵ ثانیه و ۱۰ دقیقه قابل تنظیم است.
- Rest خودکار را می‌توان کاملاً خاموش کرد.
- در Rest جاری، کاربر می‌تواند ۳۰ ثانیه اضافه یا Rest را رد کند.
- preview مرحله بعد، حرکت بعد، Superset بعد یا پایان session نمایش داده می‌شود.
- اگر اپ بسته یا background شود، draft و deadline باقی می‌مانند و جلسه قابل Resume است.

### ۹.۱۳ Summary، History و ویرایش رکورد

Summary شامل مدت جلسه، تعداد حرکت و set کامل، set ردشده و حرکت ردشده است. صرفاً بستن Summary draft را پاک نمی‌کند؛ پاک‌کردن فقط با ذخیره نهایی انجام می‌شود.

در History:

- جلسه‌ها از جدید به قدیم نمایش داده می‌شوند.
- هر رکورد کارت کلیک‌پذیر با وضعیت کامل، معوق یا ناتمام دارد.
- کارت تاریخ، ساعت، مدت و تعداد set کامل را نشان می‌دهد.
- جزئیات، حرکت‌ها، Supersetها، Drop stageها، وزن، تکرار، زمان و skip را نمایش می‌دهد.
- وزن، تکرار، actual duration و وضعیت skipped قابل ویرایش است.
- خروج با تغییر ذخیره‌نشده confirmation دارد.
- حذف بعد از تأیید و به‌صورت اتمیک انجام می‌شود.
- snapshot تاریخچه مستقل از برنامه زنده است.

### ۹.۱۴ آمار

همه آمار روی دستگاه و از history محاسبه می‌شود:

- کل Workoutهای کامل‌شده
- Workoutهای هفته و ماه جاری
- streak هفتگی
- مجموع و میانگین مدت تمرین
- حجم کل `weight × reps` روی stageهای کامل‌شده استاندارد
- setهای برنامه‌ریزی‌شده، کامل‌شده و ردشده
- درصد تکمیل
- حرکت‌های ردشده
- نمودار ۸ هفته اخیر
- Personal Best هر حرکت: وزن بیشتر، سپس تکرار بیشتر، سپس رکورد جدیدتر
- شروع هفته در فارسی شنبه و در انگلیسی دوشنبه

### ۹.۱۵ تنظیمات

- بازکردن مدیریت برنامه تمرینی
- تغییر لحظه‌ای زبان فارسی/انگلیسی
- روشن/خاموش کردن Rest خودکار
- تنظیم مدت پیش‌فرض Rest
- اجرای دوباره tour خانه و جلسه
- نمایش توضیح offline بودن اپ

## ۱۰. Export و Import

### ۱۰.۱ فلو عمومی

1. کاربر از بالای صفحه برنامه یا منوی تاریخچه گزینه انتقال را باز می‌کند.
2. «خروجی گرفتن» یا «وارد کردن» را انتخاب می‌کند.
3. Export فایل را با Storage Access Framework در محل انتخابی کاربر می‌نویسد.
4. Import ابتدا فایل را کامل parse و validate می‌کند.
5. preview تعداد Workout، Exercise، Session و اندازه فایل نمایش داده می‌شود.
6. کاربر Merge یا Replace را انتخاب می‌کند.
7. در Replace تأیید دوم گرفته و قبل از mutation یک JSON ایمنی کامل در فضای خصوصی اپ نوشته می‌شود.
8. نتیجه تعداد اضافه‌شده و ردشده را گزارش می‌کند.

Import هنگام وجود session فعال مجاز نیست. هیچ داده‌ای قبل از انتخاب mode و تأیید لازم تغییر نمی‌کند.

### ۱۰.۲ قرارداد CSV

- Encoding: UTF-8 با BOM (`U+FEFF`)
- جداکننده: ویرگول
- پایان خط: CRLF
- مقدار دارای ویرگول، کوتیشن یا newline داخل کوتیشن دوتایی قرار می‌گیرد.
- کوتیشن داخلی با دو کوتیشن escape می‌شود.
- هدرهای فارسی اصلی اجباری‌اند.
- خطای ساختار یا مقدار همراه شماره ردیف یک‌مبنایی گزارش می‌شود.
- نوع فایل plan/history از هدر تشخیص داده می‌شود.

### ۱۰.۳ ستون‌های CSV برنامه

```text
ترتیب، نام تمرین، ترتیب حرکت، نام حرکت، نوع حرکت، تعداد ست، تکرار، وزن، زمان،
وزن هرمی، دراپ ست، تعداد دراپ، شناسه تمرین، شناسه حرکت، شناسه سوپرست،
نام سوپرست، الگوی ست‌ها
```

ستون «الگوی ست‌ها» JSON فشرده templateهای پیشرفته را نگه می‌دارد تا round-trip Pyramid و Drop بدون از‌دست‌رفتن داده انجام شود.

### ۱۰.۴ ستون‌های CSV تاریخچه

```text
تاریخ، نام تمرین، نام حرکت، نوع حرکت، شماره ست، تکرار، وزن، زمان، وضعیت،
شناسه جلسه، شناسه تمرین، شناسه حرکت، شروع، پایان، زمان ثبت، ترتیب حرکت،
تعداد ست، تکرار پیش‌فرض، وزن پیش‌فرض، زمان هدف، مراحل
```

مقادیر وضعیت: `تکمیل‌شده`، `ردشده`، `معوق` یا `معوق و ردشده`.

### ۱۰.۵ Merge

- payload دقیقاً یکسان با همان ID دوباره وارد نمی‌شود و در شمارش skipped قرار می‌گیرد.
- اگر ID یکسان ولی payload متفاوت باشد، ID جدید ساخته می‌شود.
- رابطه Workout/Exercise/Session با IDهای جدید remap می‌شود.
- رکوردهای جدید append و history دوباره بر اساس زمان مرتب می‌شود.
- deduplication اصلی identity/payload محور است؛ فایل‌های بدون ID تاریخچه از کلید مشتق‌شده زمان شروع + نام Workout استفاده می‌کنند.

### ۱۰.۶ Replace

- فقط scope انتخاب‌شده جایگزین می‌شود؛ Replace پلن تاریخچه را حذف نمی‌کند و برعکس.
- settings، زبان و onboarding کاربر از فایل جایگزین نمی‌شوند.
- `next_workout_index` با اندازه پلن جدید سازگار می‌شود.
- قبل از Replace یک backup JSON کامل در پوشه خصوصی `backups` کنار مسیر دیتابیس نوشته می‌شود.
- این backup داخلی با uninstall یا Clear Data حذف می‌شود.

### ۱۰.۷ سازگاری JSON قدیمی

- parser اگر فایل بعد از حذف BOM با `{` شروع شود، آن را JSON در نظر می‌گیرد.
- envelope معتبر باید `format = gimy_backup` داشته باشد.
- format version فعلی `1` و database schema اعلام‌شده `9` است.
- envelope قدیمی دارای `generatedAt` و بدون `scope` نیز به‌عنوان backup کامل خوانده می‌شود.
- فایل دارای format version جدیدتر از اپ رد می‌شود.

## ۱۱. طراحی UI، RTL و دسترس‌پذیری

- تم روشن و تاریک مطابق `ThemeMode.system` است.
- سیستم بصری شامل background گرادیانی، surface شیشه‌ای، border ظریف و radiusهای ۱۲، ۱۶، ۲۰ و ۲۴ است.
- انیمیشن استاندارد interface فعلاً ۵۰ میلی‌ثانیه است و با کاهش حرکت سیستم سازگار می‌شود.
- popupها overlay تمام‌صفحه جدا از سطح محتوای تیز دارند.
- navigation اصلی چهار tab خانه، تاریخچه، آمار و تنظیمات دارد.
- فونت فارسی Vazirmatn و جهت فارسی RTL است.
- تاریخ در فارسی شمسی و اعداد فارسی نمایش داده می‌شوند.
- کنترل‌های مهم semantic label دارند.
- خطای فرم فقط رنگ نیست؛ آیکن/متن خطا و focus روی اولین ورودی نامعتبر وجود دارد.
- inputهای عددی keyboard مناسب و target لمسی بزرگ دارند.
- stateهای loading، error، empty و disabled در مسیرهای اصلی پیاده‌سازی شده‌اند.
- tour تعاملی با spotlight برای خانه و جلسه وجود دارد و قابل replay است.

## ۱۲. امنیت، حریم خصوصی و چرخه عمر داده

### تضمین‌های فعلی

- داده‌ها به هیچ serverی ارسال نمی‌شوند.
- SQLite داخل sandbox خصوصی Android است.
- اپ permission اینترنت در manifest اصلی Release ندارد.
- انتخاب فایل از SAF استفاده می‌کند و دسترسی اپ به URI انتخاب‌شده محدود است.
- عملیات حساس Replace تأیید و safety backup دارد.
- validation قبل از نوشتن Import انجام می‌شود.

### محدودیت‌های امنیتی

- دیتابیس با SQLCipher رمزگذاری نشده و به حفاظت sandbox/device encryption Android متکی است.
- CSV خروجی رمزگذاری نشده است؛ بعد از ذخیره یا share، حفاظت آن بر عهده کاربر و اپ مقصد است.
- uninstall یا Clear Data دیتابیس و backup داخلی را حذف می‌کند.
- cloud backup خودکار داخل Gimy وجود ندارد؛ نگهداری بلندمدت نیازمند Export دستی است.
- اپ تک‌کاربره است و نقش/permission داخلی یا حساب چندکاربره ندارد.

## ۱۳. مدیریت خطا و حالت‌های مرزی

| وضعیت | رفتار |
| --- | --- |
| load دیتابیس شکست بخورد | صفحه خطا با Retry نمایش داده می‌شود |
| mutation شکست بخورد | error localized؛ busy آزاد می‌شود و state قابل استفاده می‌ماند |
| tap تکراری | قفل busy مانع اجرای همزمان می‌شود |
| اعلان در دسترس نباشد | timer داخل اپ ادامه دارد |
| Import هنگام session فعال | عملیات رد و پیام پایان‌دادن جلسه نمایش داده می‌شود |
| CSV خالی/بزرگ/هدر غلط | پیش از mutation رد می‌شود |
| CSV row نامعتبر | شماره ردیف و علت عمومی فارسی نمایش داده می‌شود |
| خروج از editor با تغییرات | confirmation ذخیره‌نشده |
| تعویق آخرین بلوک | اکشن غیرفعال |
| حذف آخرین Workout | مجاز نیست |
| پایان session تکراری | به دلیل idempotency دوباره ثبت نمی‌شود |

## ۱۴. نقشه فایل‌های کلیدی

```text
flutter_app/
├── android/
│   ├── app/build.gradle.kts               package، SDK، signing و build
│   └── app/src/main/
│       ├── AndroidManifest.xml            permission و Activity/receiverها
│       └── kotlin/.../MainActivity.kt     bridge فایل و version
├── assets/fonts/                          Vazirmatn
├── integration_test/                      تست‌های Android واقعی
├── lib/
│   ├── main.dart                          bootstrap، shell و navigation
│   ├── core/
│   │   ├── app_controller.dart            orchestration و state
│   │   ├── backup.dart                    JSON، validation و merge/replace
│   │   ├── backup_files.dart              MethodChannel و safety backup
│   │   ├── backup_transfer.dart           popup و flow انتقال
│   │   ├── csv_backup.dart                CSV فارسی
│   │   ├── design_system.dart             token، modal و route
│   │   ├── localization.dart              عدد و تاریخ
│   │   ├── models.dart                    مدل‌های دامنه
│   │   ├── rest_alerts.dart               اعلان Rest
│   │   ├── session_logic.dart             schedule/skip/defer/rest
│   │   ├── storage.dart                   SQLite schema/migration
│   │   └── widgets.dart                   تم و widgetهای عمومی
│   ├── features/
│   │   ├── onboarding/                    زبان و setup
│   │   ├── home/                          rotation/start/resume
│   │   ├── program/                       پلن و editorها
│   │   ├── workout_session/               اجرای session
│   │   ├── history/                       کارت/جزئیات/ویرایش/حذف
│   │   ├── stats/                         آمار و Personal Best
│   │   └── settings/                      زبان، Rest، پلن و tour
│   └── l10n/                              ترجمه فارسی/انگلیسی
├── test/                                  unit/widget/storage/regression
├── BACKUP_FORMAT.md                       قرارداد انتقال داده
├── QA_REPORT_2.7.3.md                     گزارش QA نسخه
└── pubspec.yaml                           نسخه و dependencyها
```

## ۱۵. قابلیت‌های فعال و موارد خارج از محدوده

### قابلیت‌های فعال قابل‌دسترسی کاربر

- انتخاب زبان و onboarding
- ساخت و مدیریت چند Workout
- ساخت سه نوع حرکت
- Superset، Pyramid و Drop Set
- ثبت وزن، تکرار، زمان، set و stage
- Skip کوتاه، Hold-to-skip و تعویق یک‌مرحله‌ای
- Rest قابل تنظیم و اعلان محلی
- Resume جلسه فعال
- Summary و ذخیره اتمیک
- تاریخچه، جزئیات، ویرایش و حذف
- آمار و Personal Best
- Export/Import پلن و تاریخچه
- تم روشن/تاریک، RTL/LTR و tour تعاملی

### مواردی که Gimy فعلاً انجام نمی‌دهد

- تولید برنامه تمرینی یا توصیه پزشکی/مربی‌گری خودکار
- ثبت‌نام، login یا چند کاربر
- sync ابری یا همکاری چند دستگاه
- share مستقیم از داخل اپ؛ share از طریق فایل ذخیره‌شده و ابزارهای Android انجام می‌شود
- اتصال به wearable یا sensor
- نسخه رسمی iOS/Web/Desktop در این پروژه Android
- رمزگذاری اختصاصی دیتابیس یا CSV
- پردازش server-side یا analytics خارجی

فایل `features/insights/insights_page.dart` در source وجود دارد، اما در Shell فعلی route/tab ندارد؛ بنابراین به‌عنوان قابلیت قابل‌دسترسی کاربر این نسخه محسوب نمی‌شود.

## ۱۶. تست و شواهد کیفیت

پوشش تست موجود شامل این حوزه‌ها است:

- مدل‌ها، validation و parser عددی
- برنامه، rotation و editor
- standard/timed exercise
- Superset، Pyramid و Drop Set
- skip، hold 900ms و تعویق یک‌مرحله‌ای
- Rest، deadline و اعلان
- SQLite create/reopen/migration
- snapshot مستقل history
- CSV/JSON round-trip، فایل نامعتبر، merge/replace و idempotency
- فارسی، RTL، تاریخ شمسی و localization
- viewport کوچک/بزرگ و regressionهای modal
- آمار و Personal Best
- acceptance روی package ایزوله Android

در آخرین اجرای ثبت‌شده نسخه `2.7.3`، مجموعه unit/widget تست‌ها `131/131` پاس و `flutter analyze` بدون issue بوده است. جزئیات در `QA_REPORT_2.7.3.md` نگهداری می‌شود. این عدد تضمین ریاضی «نبود هر باگ ممکن» نیست و تست دستی روی مدل‌ها و نسخه‌های مختلف Android همچنان لازم است.

## ۱۷. نکات عملیاتی و بازیابی

- baseline امن و پیش‌فرض فعلی با tag تغییرناپذیر `safe-stable-v2.7.3` نگهداری
  می‌شود؛ `safe-stable-v2.2.0` fallback تاریخی باقی مانده است.
- نصب update با `adb install -r` فقط در صورت سازگاری signature و versionCode داده را حفظ می‌کند.
- downgrade معمولاً نیازمند uninstall است و uninstall داده محلی را حذف می‌کند؛ قبل از آن Export بگیرید.
- Release عمومی باید با keystore واقعی امضا شود؛ fallback debug key فقط برای build محلی است.
- APK universal برای `android-arm`، `android-arm64` و `android-x64` قابل ساخت است.

## ۱۸. واژه‌نامه

| واژه | تعریف در Gimy |
| --- | --- |
| Workout | یک روز/جلسه برنامه‌ریزی‌شده شامل چند حرکت |
| Exercise | یک حرکت داخل Workout |
| Set | واحد تکرارشونده یک حرکت |
| Stage | زیرمرحله یک Set، مخصوصاً در Drop/Pyramid |
| Superset | بلوک contiguous از ۲ تا ۵ حرکت با اجرای دوری |
| Draft / Active Session | snapshot جلسه‌ای که هنوز نهایی نشده است |
| History Session | جلسه نهایی‌شده با snapshot مستقل |
| Rotation | شاخص Workout پیشنهادی بعدی، مستقل از روز هفته |
| Skip | ثبت واحد/باقی‌مانده به‌عنوان ردشده |
| Defer | جابه‌جایی بلوک فعلی یک جایگاه به جلو بدون حذف داده |
| Merge | افزودن داده ورودی با dedupe/remap شناسه |
| Replace | جایگزینی اتمیک فقط scope انتخاب‌شده |

---

این سند باید با تغییر schema، version، dependency، flow جلسه یا قابلیت قابل‌دسترسی UI به‌روز شود. مرجع نهایی رفتار اجرایی، کدهای `models.dart`، `session_logic.dart`، `storage.dart` و تست‌های متناظر هستند.

</div>
