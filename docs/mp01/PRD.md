<div dir="rtl">

# PRD — MP-01: چند برنامه تمرینی آفلاین

> وضعیت: Ready for implementation  
> مالک محصول: Gimy  
> baseline: `2.7.3+21`  
> Release: `R1 — Multi-program Foundation`

## ۱. Overview

Gimy اکنون تمام Workoutها را در یک برنامه ثابت با شناسه `personal-program`
نگه می‌دارد و یک `nextWorkoutIndex` سراسری دارد. این مدل برای ورزشکاری که روتین
قدیمی، برنامه جدید یا چند هدف هم‌زمان دارد کافی نیست و برای Account، Sync و
Assignment مربی نیز هویت مستقل برنامه فراهم نمی‌کند.

MP-01 یک موجودیت مستقل `TrainingProgram` اضافه می‌کند. هر برنامه نام، وضعیت
آرشیو، Workoutهای خود و rotation مستقل دارد. یک برنامه فعال است و تمام اجرای
عادی از آن آغاز می‌شود.

## ۲. Problem Statement

ورزشکار برای تغییر روتین باید برنامه فعلی را بازنویسی یا با فایل جابه‌جا کند؛ در
نتیجه بازگشت امن، نگهداری چند روتین و انتساب History به برنامه ممکن نیست. در سطح
فنی نیز داده‌های برنامه بدون owner، revision و provenance پایدار برای Sync هستند.

## ۳. Solution

- افزودن `TrainingProgram` به مدل دامنه و SQLite schema 10.
- تبدیل داده فعلی به یک برنامه فعال پیش‌فرض در migration تراکنشی.
- مدیریت ساخت، تغییر نام، فعال‌سازی، آرشیو و بازیابی.
- rotation مستقل برای هر برنامه.
- ثبت snapshot شناسه و نام برنامه در Session/History.
- Backup/CSV نسخه ۲ با حفظ identity برنامه و fallback فرمت قدیمی.

## ۴. کاربران

### کاربر اصلی

ورزشکار مستقل که حداقل دو روتین دارد یا می‌خواهد بدون حذف برنامه قبلی، برنامه
جدید را امتحان کند.

### کاربران ثانویه آینده

- مربی که برنامه نسخه‌دار تخصیص می‌دهد.
- ورزشکار عضو باشگاه که برنامه مربی را fork می‌کند.
- موتور Sync که نیازمند identity و revision پایدار است.

## ۵. Goals و Success Metrics

| Goal | معیار پذیرش |
| --- | --- |
| حفظ داده | شمار Workout/Exercise/History و Draft قبل و بعد migration برابر باشد |
| چندبرنامه‌ای واقعی | حداقل دو برنامه با Workout و rotation مستقل قابل استفاده باشند |
| ایمنی اجرا | switch/archive/edit در جلسه فعال ممکن نباشد |
| قابلیت بازیابی | برنامه آرشیوشده بدون تغییر داده restore شود |
| سازگاری انتقال | فایل جدید round-trip و فایل قدیمی به برنامه پیش‌فرض وارد شود |
| کیفیت | analyze و تمام unit/widget/storage/integrationهای Release پاس باشند |

Guardrail: هیچ قابلیت ثبت تمرین در حالت آفلاین، Superset، Pyramid، Drop Set،
Postpone، Rest، History یا CSV فعلی regression ندارد.

## ۶. Non-goals

- Account، OTP، backend یا Sync شبکه‌ای
- اشتراک برنامه بین کاربران
- Assignment مربی یا Consent
- Copy/Duplicate برنامه در R1
- حذف دائمی برنامه از UI
- merge خودکار دو برنامه در Import
- تغییر طراحی کل اپ

## ۷. Scope

### In scope

- domain model، repository، migration v9→v10
- active program و per-program rotation
- CRUD کنترل‌شده برنامه و archive/restore
- program snapshot در Draft/History
- برنامه و تاریخچه در JSON/CSV v2
- UI مدیریت برنامه در تنظیمات ← برنامه تمرینی
- تست migration از fixture نسخه امن و تست روی گوشی واقعی

### Future scope

- Duplicate program
- template در برابر assigned revision
- Sync metadata کامل، outbox و tombstone
- shared/coach provenance قابل اتصال به server

## ۸. Functional Requirements

| ID | Requirement |
| --- | --- |
| FR-01 | سیستم همیشه حداقل یک برنامه غیرآرشیوی دارد |
| FR-02 | دقیقاً یک `activeProgramId` معتبر وجود دارد |
| FR-03 | نام پس از trim بین ۱ تا ۶۰ کاراکتر و بین برنامه‌های غیرآرشیوی یکتا است |
| FR-04 | ایجاد برنامه، برنامه خالی غیرآرشیوی می‌سازد و خودکار فعال نمی‌کند |
| FR-05 | فعال‌سازی برنامه فقط بدون Draft فعال ممکن است |
| FR-06 | برنامه فعال یا تنها برنامه غیرآرشیوی آرشیو نمی‌شود |
| FR-07 | Restore نام و داده برنامه را نگه می‌دارد؛ collision نام با پیام خطا حل می‌شود |
| FR-08 | Workoutها فقط در برنامه والد ذخیره و reorder می‌شوند |
| FR-09 | `nextWorkoutIndex` در هر برنامه مستقل و پس از تغییر لیست reconcile می‌شود |
| FR-10 | شروع Session شناسه و snapshot نام برنامه فعال را ذخیره می‌کند |
| FR-11 | Finish فقط rotation همان برنامه را جلو می‌برد |
| FR-12 | History پس از rename برنامه، نام snapshot زمان اجرا را حفظ می‌کند |
| FR-13 | برنامه آرشیوشده در Home، Start و suggested workout ظاهر نمی‌شود |
| FR-14 | Export جدید identity و ترتیب برنامه/Workout را حفظ می‌کند |
| FR-15 | Import قدیمی تمام plan را داخل یک برنامه پیش‌فرض می‌گذارد |
| FR-16 | عملیات چندجدولی در transaction اتمیک است |
| FR-17 | failure migration دیتابیس قابل‌بازشدن قبلی را نیمه‌تغییر‌یافته باقی نمی‌گذارد |

## ۹. UX Requirements

- زبان اصلی فارسی و Directionality برابر RTL.
- فهرست برنامه‌ها ابتدا فعال، سپس غیرآرشیوی و سپس آرشیوشده نمایش داده شود.
- active state با رنگ، آیکن و متن «فعال» مشخص شود؛ رنگ تنها نشانه نباشد.
- actionهای destructive با Bottom Sheet مشترک و تأیید واضح باشند.
- CTA «برنامه جدید» در ناحیه قابل‌دسترسی پایین و با target حداقل 48dp باشد.
- Empty، loading، saving، validation error و storage error state تعریف شود.
- برنامه آرشیوشده visually muted ولی متن آن حداقل WCAG AA باشد.
- motion از tokenهای موجود استفاده کند و `disableAnimations` را رعایت کند.

جزئیات در [UI_SPEC.md](UI_SPEC.md) است.

## ۱۰. Edge Cases

- نام خالی، فقط فاصله، فارسی، emoji، ۶۱ کاراکتر و نام تکراری
- برنامه خالی و Workout بدون Exercise
- active id خراب یا اشاره‌کننده به برنامه آرشیوی در داده قدیمی
- rotation خارج از بازه پس از حذف/reorder
- switch هنگام Rest، Timer یا Draft paused
- rename برنامه‌ای که History قدیمی دارد
- archive و restore چندباره
- Import با ID collision و name collision
- فایل قدیمی plan-only یا history-only
- کمبود فضا یا exception وسط transaction

## ۱۱. Technical Requirements

- schema 10 forward migration؛ baseline tag مرجع تغییر نمی‌کند.
- UUID محلی string و immutable؛ نام یا index هیچ‌وقت identity نیست.
- repository تنها مسیر write است؛ UI SQL اجرا نمی‌کند.
- Foreign keyها روشن و تست‌شده‌اند؛ archive soft state است.
- migration fixture قبل از upgrade checksum/count ثبت می‌کند.
- backup قبل از migration در مسیر recovery موجود می‌ماند.
- logging نباید نام Workout/Exercise یا History خصوصی را منتشر کند.

## ۱۲. Agent Execution Contract

### ترتیب تغییر

1. مدل و تست domain
2. schema 10 و migration tests
3. repository و transaction tests
4. controller guards و rotation tests
5. UI و widget tests
6. Backup/CSV v2 و compatibility tests
7. full regression، build، device acceptance، docs/version

### فایل‌های مورد انتظار

- `lib/core/models.dart`
- `lib/core/storage.dart`
- `lib/core/app_controller.dart`
- `lib/core/backup.dart`
- `lib/core/csv_backup.dart`
- featureهای program/history/home/session
- testهای model/storage/controller/backup/csv/widget/integration

### ممنوعیت‌ها

- حذف یا reset داده کاربر
- استفاده از نام برنامه به‌عنوان کلید
- update چندجدولی خارج transaction
- حفظ دو منبع حقیقت برای active program یا rotation
- ساخت UI قبل از بستن migration contract
- تغییر tag امن `safe-stable-v2.7.3`

## ۱۳. Dependencies and Risks

| ریسک | سطح | کنترل |
| --- | --- | --- |
| data loss در migration | بحرانی | fixture واقعی، transaction، count/checksum، backup |
| دو منبع حقیقت rotation | زیاد | انتقال source of truth به program و حذف مصرف global |
| history اشتباه پس از rename | زیاد | snapshot نام و id در Session |
| import collision | زیاد | preview، validation، deterministic remap |
| regression اجرای تمرین | زیاد | full session suite و device smoke |
| پیچیدگی UI | متوسط | progressive disclosure و reuse design system |

## ۱۴. Milestones

1. Contract Gate: ADRها، PRD، Story Map و QA Plan accepted.
2. Persistence Gate: schema 10 و migration pass.
3. Domain Gate: rotation و guards pass.
4. UX Gate: مدیریت برنامه فارسی RTL pass.
5. Transfer Gate: JSON/CSV v2 و legacy fallback pass.
6. Release Gate: regression، device، version، recovery و push.

## ۱۵. Open Questions و تصمیم پیش‌فرض

| سؤال | تصمیم فعلی |
| --- | --- |
| برنامه جدید خالی یا copy؟ | خالی؛ Copy خارج R1 |
| archive active program؟ | ممنوع تا برنامه دیگری فعال شود |
| duplicate name در archive؟ | نام active/non-archived یکتا؛ restore collision را متوقف می‌کند |
| برنامه Session موقت؟ | Session همیشه program snapshot دارد، حتی شروع غیرچرخشی |
| حذف دائمی؟ | در UI وجود ندارد؛ فقط archive/restore |

## ۱۶. Definition of Done

- FR-01 تا FR-17 با Test ID در QA Plan پاس‌اند.
- migration fixture از `2.7.3+21` هیچ entityای را گم نمی‌کند.
- تمام regressionها پاس و APK release روی گوشی واقعی smoke شده است.
- changelog، معماری، نسخه و recovery bundle به‌روز شده‌اند.
- commit نهایی به private GitHub push شده؛ safe tag فقط با تأیید کاربر ساخته می‌شود.

</div>
