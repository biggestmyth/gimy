# Gimy 2.7.3 — فرم منظم، انتقال CSV و اعتبارسنجی دسترس‌پذیر

این سند مرجع نسخه `2.7.3+21` اپلیکیشن **Gimy** است. همین نسخه baseline امن و
پیش‌فرض فعلی است و با tagهای تغییرناپذیر `v2.7.3` و
`safe-stable-v2.7.3` نگهداری می‌شود. tag قدیمی `safe-stable-v2.2.0` نیز
به‌عنوان fallback تاریخی بدون تغییر باقی مانده است.

Gimy یک اپلیکیشن Android برای ثبت تمرین بدنسازی است که کاملاً آفلاین کار
می‌کند. کاربر برنامه تمرینی خودش را وارد می‌کند، تمرین‌ها را به ترتیب انجام
می‌دهد و وزن، تکرار، ست‌های انجام‌شده، ست‌های ردشده، زمان استراحت و سابقه جلسات
را روی همان گوشی ذخیره می‌کند.

> Gimy برنامه تمرینی تولید نمی‌کند و جایگزین مربی یا توصیه پزشکی نیست. این نسخه
> ابزار ثبت و دنبال‌کردن برنامه‌ای است که کاربر از قبل دارد.

## مشخصات نسخه

| مورد | مقدار |
| --- | --- |
| نام اپ | Gimy |
| نسخه نمایشی | `2.7.3` |
| Android versionCode | `21` |
| Package ID نسخه release | `com.gimy.app` |
| Package ID تست دستگاه | `com.gimy.app.acceptance` |
| حداقل Android | Android 7.0 / API 24 |
| target SDK اعتبارسنجی‌شده | API 36 |
| جهت نمایش | فقط Portrait |
| زبان‌ها | فارسی و انگلیسی |
| ذخیره‌سازی | SQLite محلی، schema version 9 + Export/Import CSV و ورودی JSON قدیمی |
| نیاز به اینترنت در release | ندارد |
| حساب کاربری و backend | ندارد |
| baseline پایدار فعلی | `8ae2020aede495fcbc2fc34641e4140b0349112b` |
| tag بازیابی امن فعلی | `safe-stable-v2.7.3` |
| fallback تاریخی | `safe-stable-v2.2.0` |

## قابلیت‌های اصلی

### ۱. راه‌اندازی اولیه برنامه تمرینی

- انتخاب فارسی یا انگلیسی پیش از onboarding در اولین اجرا؛ انتخاب نصب‌های قبلی
  در migration حفظ می‌شود.
- معرفی کوتاه عملکرد اپ در زبان و جهت انتخاب‌شده.
- انتخاب تعداد روزها یا تمرین‌های مستقل برنامه از ۱ تا ۲۰.
- ساخت مرحله‌به‌مرحله هر Workout با نام دلخواه.
- افزودن حداقل یک حرکت به هر Workout.
- ثبت نام حرکت، تعداد ست، تعداد تکرار و وزن پیش‌فرض.
- اعتبارسنجی ورودی‌ها قبل از ذخیره:
  - تعداد ست: ۱ تا ۳۰
  - تعداد تکرار: ۱ تا ۱۰۰
  - وزن: ۰ تا ۵۰۰ کیلوگرم با دقت ۰٫۵ کیلوگرم
  - تعداد Drop: از ۱ تا ۱۰ کاهش بعد از مرحله اولیه
- پشتیبانی از اعداد فارسی، عربی و انگلیسی در ورودی‌ها.

### ۲. مدیریت برنامه تمرینی

- افزودن، ویرایش و حذف Workout.
- جلوگیری از حذف آخرین Workout باقی‌مانده.
- تغییر ترتیب Workoutها با Drag & Drop.
- افزودن، ویرایش و حذف حرکت‌ها.
- تغییر ترتیب حرکت‌ها.
- نمایش اخطار هنگام خروج با تغییرات ذخیره‌نشده.
- نمایش دکمه ذخیره فقط وقتی برنامه واقعاً تغییر کرده باشد.
- حفظ شناسه Workout بعدی هنگام مرتب‌سازی یا حذف برنامه‌ها.
- غیرفعال‌شدن ویرایش برنامه هنگام وجود یک جلسه فعال، برای جلوگیری از ناسازگاری
  snapshot جلسه با برنامه زنده.

### ۳. امکانات پیشرفته حرکت‌ها

#### Superset

- ساخت Superset نام‌دار با ۱ تا ۱۰ عضو در یک flow قابل اسکرول.
- نمایش فرم مستقل Add Exercise برای تعداد اعضای انتخاب‌شده.
- ساخت گروه Superset جدید یا اضافه‌کردن حرکت به گروه موجود.
- نگهداری اعضای هر Superset به‌صورت یک بلوک پیوسته.
- جابه‌جایی کل بلوک Superset در برنامه.
- اجرای حرکت‌های گروه پشت سر هم در هر دور.
- پشتیبانی از تعداد ست متفاوت بین اعضای گروه؛ عضوی که ست کمتری دارد در دورهای
  اضافه اجرا نمی‌شود.
- استراحت بعد از پایان دور گروه، نه بین اعضای همان دور.

#### Drop Set

- فعال‌کردن Drop Set برای هر حرکت.
- تعریف مرحله اولیه و حداکثر ۱۰ مرحله کاهش.
- تعیین وزن و تکرار جداگانه برای هر Stage.
- اجرای Stageها بدون استراحت داخلی.
- امکان ردکردن فقط یک Stage بدون حذف کل Set.
- ثبت نتیجه واقعی یا وضعیت ردشده هر Stage در History.

#### Pyramid

- فعال‌کردن وزن/تکرار متفاوت برای هر Set.
- تعریف مقادیر پیش‌فرض مستقل برای هر Set.
- ترکیب Pyramid با Drop Set و Superset.
- اجرای ترکیب‌ها با یک schedule قطعی بر اساس Exercise، Set و Stage.

### ۴. خانه و چرخش تمرین‌ها

- نمایش Workout پیشنهادی بعدی و فهرست حرکت‌های آن.
- نمایش تعداد جلسات ذخیره‌شده.
- اجرای برنامه بر اساس یک چرخه مستقل از روزهای هفته.
- `شروع تمرین`: جلسه را به‌عنوان بخشی از چرخه اصلی آغاز می‌کند.
- `رد کردن تمرین`: بدون ساخت جلسه، چرخه را یک Workout جلو می‌برد.
- `انتخاب تمرین دیگر`: Workout دیگری را موقتاً اجرا می‌کند و جای Workout اصلی
  در چرخه را تغییر نمی‌دهد.
- نمایش وضعیت جلسه فعال و امکان Resume بعد از برگشت به خانه یا اجرای مجدد اپ.

### ۵. ثبت جلسه تمرینی

- نمایش نام Workout، حرکت فعلی، شماره Set، شماره Stage و پیشرفت کل.
- دو Wheel بزرگ برای انتخاب وزن و تعداد تکرار:
  - وزن از ۰ تا ۵۰۰ کیلوگرم با گام ۰٫۵
  - تکرار از ۱ تا ۱۰۰
- بازخورد لرزشی سبک هنگام انتخاب Wheel و ثبت Set.
- در حرکت عادی، مقادیر واقعی آخرین Set کامل‌شده به Set بعدی منتقل می‌شوند.
- در Pyramid و Drop Set، مقدار تعریف‌شده همان Set/Stage به‌عنوان مقدار اولیه
  استفاده می‌شود.
- ذخیره هر ثبت یا Skip پیش از رفتن به مرحله بعد.
- جلوگیری از ثبت تکراری با قفل `busy` تا پایان عملیات ذخیره‌سازی.
- سه نوع حرکت: وزن/تکرار عادی، چند ست زمان‌دار و یک فعالیت فقط زمان‌دار.
- تایمر حرکت زمان‌دار با نمایش زمان هدف و سپری‌شده، پایان زودتر، Skip و ثبت
  نتیجه واقعی در snapshot و History.
- اکشن `Go to Next Exercise` باقی‌مانده حرکت فعلی را skipped می‌کند؛ داخل
  Superset باقی‌مانده کل بلوک گروه skipped می‌شود. ترتیب برنامه و نتایج
  کامل‌شده قبلی تغییر نمی‌کنند و تایمر فعال، زمان واقعی سپری‌شده را نگه می‌دارد.

#### رفتار Skip

- لمس کوتاه دکمه Skip:
  - در حرکت عادی، فقط Set فعلی را رد می‌کند.
  - در Drop Set، فقط Stage فعلی را رد می‌کند.
- نگه‌داشتن دکمه به‌مدت ۹۰۰ میلی‌ثانیه:
  - باقی‌مانده حرکت فعلی را رد می‌کند.
  - پیشرفت Hold به‌صورت بصری نمایش داده می‌شود.
  - بعد از کامل‌شدن Hold بازخورد لرزشی متوسط اجرا می‌شود.
- Stageها و Setهایی که قبل از Skip ثبت شده‌اند در History باقی می‌مانند.

### ۶. استراحت بین ست‌ها

- استراحت پیش‌فرض ۹۰ ثانیه است.
- presetهای آماده: ۳۰، ۶۰، ۹۰ و ۱۲۰ ثانیه.
- زمان سفارشی از ۵ ثانیه تا ۱۰ دقیقه.
- امکان خاموش‌کردن کامل استراحت خودکار.
- امکان افزودن ۳۰ ثانیه به استراحت جاری.
- امکان ردکردن استراحت.
- زمان پایان استراحت به‌صورت absolute deadline ذخیره می‌شود؛ بنابراین رفتن اپ به
  background زمان را متوقف نمی‌کند و با Resume مقدار صحیح محاسبه می‌شود.
- صفحه Rest حرکت/ست/Superset بعدی یا پیام پایان جلسه را نشان می‌دهد.
- پایان Rest با notification اختصاصی و vibration اعلام می‌شود؛ permission اعلان
  در Androidهای جدید یک بار درخواست می‌شود و رد آن مانع ادامه تمرین نیست.
- افزودن زمان، همان شناسه Rest را reschedule می‌کند. Skip Rest، Go to Next و
  پایان جلسه اعلان را cancel می‌کنند و callback با شناسه قدیمی نادیده گرفته می‌شود.
- زمان‌بندی Android از حالت `inexactAllowWhileIdle` استفاده می‌کند؛ در Doze،
  force-stop، DND، permission ردشده یا محدودیت OEM تحویل دقیق تضمین نمی‌شود.

### ۷. خلاصه و ذخیره جلسه

- بعد از تمام‌شدن schedule، صفحه Summary نمایش داده می‌شود.
- Summary شامل مدت جلسه، تعداد حرکت‌های کامل، Setهای کامل، Setهای ردشده و
  حرکت‌های ردشده است.
- بستن Summary، draft را حذف نمی‌کند و امکان Review/Save بعدی باقی می‌ماند.
- `پایان و ذخیره` در یک transaction اتمیک:
  1. جلسه و snapshot حرکت‌ها را به History اضافه می‌کند.
  2. draft فعال را حذف می‌کند.
  3. در صورت اجرای Workout پیشنهادی، چرخه را یک مرحله جلو می‌برد.
- ذخیره نهایی idempotent است؛ تلاش مجدد با همان شناسه جلسه باعث ثبت دوباره یا
  دوبار جلو رفتن چرخه نمی‌شود.

### ۸. History و Backup

- نمایش جلسات کامل‌شده از جدید به قدیم.
- نمایش تاریخ، ساعت، مدت و تعداد Setهای کامل‌شده.
- صفحه جزئیات و امکان ویرایش وزن، تکرار، زمان واقعی و وضعیت کامل/ردشده.
- حذف جلسه فقط پس از تأیید و پاک‌سازی اتمیک تمام child rowها.
- نمایش Superset، Drop Stage، وزن، تکرار و موارد Skip‌شده.
- History از snapshot مستقل نام و تنظیمات حرکت استفاده می‌کند؛ ویرایش یا حذف
  حرکت در برنامه زنده، جلسات قبلی را خراب نمی‌کند.
- Export پلن و تاریخچه به‌صورت دو CSV مستقل با هدر فارسی، جداکننده ویرگول و
  UTF-8 BOM انجام می‌شود تا فارسی در Excel درست باز شود. قرارداد کامل در
  `BACKUP_FORMAT.md` است.
- Import نوع CSV را از هدر تشخیص می‌دهد، شماره دقیق ردیف نامعتبر را گزارش می‌کند
  و برای مهاجرت، فایل‌های JSON نسخه‌های قبلی را نیز می‌خواند.
- در `Merge` رکورد دقیقاً یکسان رد می‌شود و collision با payload متفاوت با شناسه
  جدید و رابطه‌های بازنگاشت‌شده append می‌شود؛ ورود تکراری collision تغییرکرده
  می‌تواند duplicate بسازد. `Replace` فقط scope اعلام‌شده را اتمیک جایگزین می‌کند،
  Settings/onboarding را حفظ می‌کند و پیش از اجرا backup ایمنی ترکیبی می‌سازد.
- فایل ورودی به شناسه‌های داخلی rowهای SQLite وابسته نیست و خطاهای فایل به فارسی
  و انگلیسی نمایش داده می‌شوند.

### ۹. آمار تمرینی

- تعداد کل Workoutهای کامل‌شده.
- تعداد Workoutهای هفته و ماه جاری.
- streak هفتگی.
- مجموع و میانگین زمان تمرین.
- حجم کل تمرین بر اساس `weight × reps` تمام Stageهای کامل‌شده.
- تعداد Setهای برنامه‌ریزی‌شده، کامل‌شده و ردشده.
- درصد تکمیل برنامه.
- تعداد حرکت‌های ردشده.
- نمودار فعالیت ۸ هفته اخیر.
- Personal Best هر حرکت بر اساس بیشترین وزن، سپس بیشترین تکرار و سپس جدیدترین
  رکورد در حالت مساوی.
- شروع هفته در رابط فارسی شنبه و در رابط انگلیسی دوشنبه است.

### ۱۰. فارسی، انگلیسی و دسترس‌پذیری

- تغییر زبان در لحظه از Settings.
- RTL کامل در فارسی و LTR در انگلیسی.
- فونت Vazirmatn برای فارسی و Roboto برای انگلیسی.
- اعداد فارسی، ساعت و تاریخ شمسی در زبان فارسی.
- تاریخ میلادی و اعداد لاتین در زبان انگلیسی.
- labelهای معنایی برای کنترل‌های مهم، از جمله Skip با Hold.
- tutorial تعاملی Home و Workout با Spotlight.
- امکان اجرای دوباره tutorial از Settings.
- چیدمان تست‌شده روی viewportهای `320×568` و `412×892`.

## فلو کامل کاربر

```text
نصب و اجرای اول
  └─ انتخاب زبان
      └─ معرفی Gimy
      └─ انتخاب تعداد Workoutها
          └─ ساخت Workout 1..N
              └─ افزودن حرکت‌ها و Set Options
                  └─ ذخیره برنامه
                      └─ Home + آموزش تعاملی
```

```text
Home
  ├─ شروع Workout پیشنهادی ──────┐
  ├─ انتخاب Workout موقت ────────┤
  └─ Resume جلسه ذخیره‌شده ─────┤
                                 ▼
                    Exercise / Set / Stage
                       ├─ ثبت وزن/تکرار یا زمان واقعی
                       ├─ Skip کوتاه
                       ├─ Send to Next
                       └─ Hold برای Skip حرکت
                                 │
                    ┌────────────┴────────────┐
                    ▼                         ▼
             Rest countdown              مرحله بعد
             Skip / +30 sec                   │
                    └────────────┬────────────┘
                                 ▼
                              Summary
                                 │
                          Finish & Save
                                 │
                    History + Stats + Rotation
```

## معماری نرم‌افزار

نسخه ۲.۲ از Flutter و Material 3 استفاده می‌کند و state management آن بر پایه
`ChangeNotifier` است. مرز بین UI و داده با interface به نام `GimyRepository`
حفظ شده است.

```text
Flutter Widgets / Pages
          │ user action
          ▼
GimyController (busy/error/state)
          │
          ├─ pure transitions: session_logic.dart
          │        ├─ beginSession
          │        ├─ recordStage / recordSet
          │        └─ reconcileRotation
          │
          ▼
GimyRepository
          ▼
SqliteGimyRepository
          ▼
gimy_v1.db on Android app storage
```

### مسیر Launch نرم‌افزار

1. Flutter binding راه‌اندازی می‌شود.
2. جهت صفحه روی Portrait قفل می‌شود.
3. `SqliteGimyRepository` و `GimyController` ساخته می‌شوند.
4. UI با state بارگذاری اولیه نمایش داده می‌شود.
5. Controller داده‌های SQLite را می‌خواند.
6. اگر برنامه‌ای وجود نداشته باشد Setup نمایش داده می‌شود؛ در غیر این صورت
   Shell اصلی با Home، History، Stats و Settings باز می‌شود.
7. اگر draft وجود داشته باشد Home گزینه Resume یا Review & Save را نمایش
   می‌دهد.

### مسیر یک رویداد ثبت Set

```text
Touch / Wheel
  → HapticFeedback
  → SessionPage callback
  → GimyController.logSet
  → recordSet (pure state transition)
  → repository.saveDraft
  → SQLite active_session snapshot
  → repository.load
  → notifyListeners
  → rebuild UI with next stage/rest
```

Controller برای هر mutation ابتدا `busy = true` می‌کند، عملیات را در `try`
اجرا می‌کند و در `finally` حالت busy را آزاد می‌کند. اگر ذخیره شکست بخورد، state
قبلی قابل استفاده می‌ماند و ErrorBanner پیام خطای localized نشان می‌دهد.

## ارتباط نرم‌افزار با سخت‌افزار Android

| بخش سخت‌افزاری/سیستمی | استفاده در Gimy 2.3 |
| --- | --- |
| صفحه لمسی | Tap، Scroll، Drag & Drop، Wheel و Hold 900ms |
| موتور Haptic | Selection click، ثبت Set و تأیید Hold-to-skip |
| موتور Vibration | الگوی لرزش اعلان پایان Rest |
| حافظه داخلی | SQLite، snapshot جلسه و backup ایمنی پیش از Replace |
| Storage Access Framework | انتخاب محل Export و فایل Import بدون permission عمومی حافظه |
| ساعت سیستم | مدت جلسه، deadline استراحت، تاریخ History و Stats |
| چرخه حیات Android | محاسبه مجدد countdown هنگام Resume |
| GPU | Flutter rendering با hardware acceleration |
| کیبورد نرم‌افزاری | ورود نام‌ها، وزن، ست و تکرار در Editor؛ layout با `adjustResize` |
| جهت صفحه | Portrait ثابت |
| دوربین، GPS، بلوتوث، سنسورها | استفاده نمی‌شوند |
| شبکه | در نسخه release استفاده نمی‌شود |

manifest اصلی permission اینترنت ندارد. `POST_NOTIFICATIONS`، `VIBRATE` و
`RECEIVE_BOOT_COMPLETED` فقط برای اعلان محلی پایان Rest استفاده می‌شوند. manifest
نسخه Debug/Profile فقط برای ابزارهای توسعه Flutter اجازه اینترنت دارد و این
permission وارد رفتار release آفلاین نمی‌شود.

## ذخیره‌سازی و دیتابیس

فایل دیتابیس: `gimy_v1.db`

نسخه schema: `8`

جدول‌ها:

| جدول | کاربرد |
| --- | --- |
| `local_user` | شناسه ثابت کاربر محلی |
| `program` | برنامه شخصی کاربر |
| `workout` | Workoutها و ترتیب آن‌ها |
| `exercise` | حرکت‌ها، نوع زمانی، Superset نام‌دار و `advanced_json` |
| `settings` | استراحت، چرخه، زبان، tutorial و وضعیت درخواست اعلان |
| `active_session` | snapshot کامل جلسه نیمه‌تمام |
| `session` | هدر جلسات کامل‌شده |
| `session_exercise` | snapshot حرکت‌های هر جلسه |
| `session_set` | Setها، Stageها، وزن/تکرار و زمان هدف/واقعی |

Migrationهای schema نسخه‌های ۱ تا ۷ به نسخه ۸ بدون حذف برنامه، draft یا History
انجام می‌شوند. v5 انتخاب زبان نصب‌های قدیمی را ثبت می‌کند، v6 ستون‌های حرکت و
نتیجه زمان‌دار، v7 وضعیت permission اعلان و v8 شناسه/نام Superset را اضافه می‌کند.

تمام داده‌ها داخل فضای خصوصی همان package ذخیره می‌شوند. پاک‌کردن Data یا
Uninstall اپ، دیتابیس و backupهای ایمنی داخلی را حذف می‌کند؛ بنابراین برای
نگهداری خارج از اپ باید از History گزینه Export را انتخاب کرد. Cloud Backup یا
backend وجود ندارد.

## ساختار پروژه

```text
flutter_app/
├── android/                         تنظیمات native Android و signing
├── assets/fonts/                    فونت Vazirmatn
├── integration_test/                سناریوهای واقعی Android
├── lib/
│   ├── main.dart                    bootstrap، theme، shell و navigation
│   ├── core/
│   │   ├── app_controller.dart      state، serialization و persistence boundary
│   │   ├── backup.dart              فرمت، validation و merge/replace پشتیبان
│   │   ├── backup_files.dart        SAF اندروید و backup ایمنی محلی
│   │   ├── csv_backup.dart          CSV فارسی پلن/تاریخچه و fallback ورودی JSON
│   │   ├── coach_mark_tour.dart     tutorialهای Spotlight
│   │   ├── localization.dart        اعداد فارسی/عربی، تاریخ شمسی و parser
│   │   ├── models.dart              مدل برنامه، template، session و history
│   │   ├── rest_alerts.dart         اعلان و لرزش محلی پایان استراحت
│   │   ├── session_logic.dart       schedule و transitionهای pure
│   │   ├── storage.dart             Repository و SQLite schema/migration
│   │   └── widgets.dart             theme، NumericWheel و widgetهای مشترک
│   ├── features/
│   │   ├── onboarding/              ورود اولیه برنامه
│   │   ├── program/                 ویرایش Workout، Exercise و Set Options
│   │   ├── home/                    چرخش، انتخاب و Resume
│   │   ├── workout_session/         logger، Skip، Rest و Summary
│   │   ├── history/                 History، ویرایش/حذف و Export/Import
│   │   ├── stats/                   محاسبه و نمایش آمار
│   │   └── settings/                زبان، برنامه، استراحت و tutorial
│   └── l10n/                        رشته‌های فارسی و انگلیسی
├── scripts/test_android.sh          اجرای acceptance روی گوشی ایزوله
├── test/                            unit/widget/storage/layout tests
├── pubspec.yaml                     نسخه و dependencyها
└── README.md                        همین سند
```

## پیش‌نیاز توسعه

- Linux، macOS یا Windows با Flutter SDK سازگار با Dart `3.13.4` یا جدیدتر در
  بازه تعریف‌شده پروژه.
- Android SDK و Build Tools.
- Java 17.
- برای اجرای روی گوشی: USB debugging و تأیید RSA دستگاه.
- برای release قابل انتشار: keystore و فایل `android/key.properties`.

Dependencyهای اصلی:

- `sqflite`: دیتابیس SQLite روی Android
- `uuid`: شناسه پایدار entityها
- `intl`: قالب‌بندی انگلیسی
- `shamsi_date`: تاریخ شمسی
- `flutter_localizations`: فارسی/انگلیسی و RTL/LTR
- `flutter_local_notifications`: اعلان و vibration محلی پایان Rest

## اجرای پروژه در حالت توسعه

از پوشه `flutter_app`:

```bash
flutter pub get
flutter run
```

دیدن دستگاه‌های متصل:

```bash
flutter devices
adb devices -l
```

## تحلیل و تست

```bash
flutter analyze
flutter test
```

مجموعه تست خودکار این بخش‌ها را پوشش می‌دهد:

- ساخت و ویرایش برنامه
- rotation و حفظ Workout بعدی
- Set، Stage، Superset، Drop Set و Pyramid
- Skip کوتاه و Hold-to-skip با زمان ۹۰۰ms
- deadline استراحت و تغییر مدت آن
- خطاهای persistence و جلوگیری از double action
- بستن و بازکردن واقعی SQLite
- migration دیتابیس‌های قدیمی
- snapshot مستقل History
- فارسی، RTL، اعداد فارسی و تاریخ شمسی
- Stats و Personal Best
- tutorialها
- viewport کوچک و بزرگ بدون overflow
- انتخاب زبان اولین اجرا و migration نصب قدیمی
- حرکت‌های زمان‌دار و persistence زمان واقعی
- Superset نام‌دار ۱ تا ۱۰ عضوی، Go to Next و preview صفحه Rest
- lifecycle اعلان و cancel شدن آن
- round-trip، validation، idempotency و persistence مربوط به Export/Import

برای تست پذیرش روی Android واقعی:

```bash
scripts/test_android.sh DEVICE_ID
```

این script ابتدا یک APK با package ایزوله `com.gimy.app.acceptance` می‌سازد،
هویت package را بررسی می‌کند و تست را با `--no-uninstall` اجرا می‌کند تا داده‌های
نسخه production دست‌کاری نشوند.

## ساخت APK release

APK یونیورسال برای ARM 32-bit، ARM64 و x86_64:

```bash
flutter build apk \
  --release \
  --target-platform android-arm,android-arm64,android-x64
```

نسخه obfuscated همراه symbolهای crash decoding:

```bash
flutter build apk \
  --release \
  --obfuscate \
  --split-debug-info=build/symbols-v2.7.3
```

خروجی پیش‌فرض:

```text
build/app/outputs/flutter-apk/app-release.apk
```

اگر `android/key.properties` موجود باشد release با keystore تنظیم‌شده امضا
می‌شود؛ در غیر این صورت تنظیم فعلی پروژه برای build محلی از debug key استفاده
می‌کند. APK عمومی نباید با debug key منتشر شود.

## نصب روی گوشی

نصب تمیز:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

به‌روزرسانی با حفظ داده، در صورتی که signature یکسان و versionCode جدیدتر یا
مساوی باشد:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Android نصب نسخه‌ای با versionCode پایین‌تر را برای release رد می‌کند. برای
Downgrade معمولاً باید اپ فعلی Uninstall شود؛ این کار داده‌های داخلی Gimy را پاک
می‌کند.

APK تأییدشده نسخه Safe فعلی:

```text
/home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/Gimy-v2.7.3+21-universal.apk
```

SHA-256:

```text
6a1f95babcb2653482709a9ae3af8a925f4d47101903f4e87d00db3e424ab296
```

## نسخه Safe و روش Recovery

tag امن فعلی همیشه باید به این commit اشاره کند:

```text
safe-stable-v2.7.3
8ae2020aede495fcbc2fc34641e4140b0349112b
```

قبل از هر reset، تغییرات کاری جدید را commit یا backup کنید. سپس برای برگشت
دقیق به baseline:

```bash
git reset --hard safe-stable-v2.7.3
flutter clean
flutter pub get
flutter analyze
flutter test
```

یک Git bundle مستقل با تاریخچه کامل نیز در این مسیر نگهداری می‌شود:

```text
/home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/gimy-safe-stable-v2.7.3.bundle
```

اعتبارسنجی bundle:

```bash
git bundle verify \
  /home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/gimy-safe-stable-v2.7.3.bundle
```

بازیابی در یک پوشه جدید:

```bash
git clone \
  --branch safe-stable-v2.7.3 \
  /home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/gimy-safe-stable-v2.7.3.bundle \
  gym-codex-recovered
```

## محدودیت‌های آگاهانه نسخه ۲.۳

- فقط Android پشتیبانی می‌شود.
- فقط حالت Portrait پشتیبانی می‌شود.
- حرکت زمان‌دار پشتیبانی می‌شود، اما مسافت، GPS، ضربان قلب و سایر tracking
  typeهای متصل به سنسور وجود ندارند.
- کتابخانه آماده حرکت وجود ندارد؛ حرکت‌ها دستی وارد می‌شوند.
- حساب کاربری، مربی آنلاین، sync و backend وجود ندارند.
- Cloud Backup وجود ندارد؛ Export/Import دستی و کاملاً آفلاین است.
- واحد اصلی وزن کیلوگرم است و تنظیم واحد imperial وجود ندارد.
- برنامه پیشنهادی، AI، ویدئوی آموزشی و توصیه پزشکی وجود ندارند.
- Uninstall یا Clear Data اطلاعات محلی را حذف می‌کند.

## چک‌لیست سلامت baseline نسخه Safe

برای تأیید اینکه سورس همان baseline پایدار است:

```bash
git rev-parse safe-stable-v2.7.3^{}
# expected: 8ae2020aede495fcbc2fc34641e4140b0349112b

grep '^version:' pubspec.yaml
# در checkout امن expected: version: 2.7.3+21

flutter analyze
flutter test
```

برای تأیید نسخه نصب‌شده روی گوشی:

```bash
adb shell dumpsys package com.gimy.app | grep -E 'versionCode|versionName'
# expected: versionCode=21
# expected: versionName=2.7.3
```

---

- **وضعیت این نسخه:** نسخه ۲٫۷٫۳، Stable / Safe و baseline پیش‌فرض فعلی
- **سازندگان درج‌شده در اپ:** A.H and M.S
- **مدل داده:** Local-first, offline-only
- **هدف:** ثبت ساده، قابل‌اعتماد و قابل‌بازیابی تمرین روی Android
