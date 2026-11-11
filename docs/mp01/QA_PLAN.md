<div dir="rtl">

# برنامه QA و Risk Matrix — MP-01

## ۱. Scope و رویکرد

تست بر اساس ریسک است. migration و rotation سطح بحرانی دارند و قبل از UI پوشش
داده می‌شوند. تست‌ها deterministic و بدون وابستگی شبکه هستند. SQLite واقعی در
storage test و دستگاه واقعی در Release Gate استفاده می‌شود.

## ۲. Risk Matrix

امتیاز = Impact × Probability، هر کدام ۱ تا ۵.

| ریسک | اثر | احتمال | امتیاز | سطح | پوشش اجباری |
| --- | ---: | ---: | ---: | --- | --- |
| حذف/تغییر داده در migration | 5 | 4 | 20 | Critical | fixture، count/checksum، reopen، failure injection |
| rotation برنامه اشتباه | 4 | 4 | 16 | Critical | unit + storage + integration |
| Session/History با program اشتباه | 5 | 3 | 15 | Critical | snapshot و rename/archive tests |
| archive برنامه active/only | 4 | 3 | 12 | High | controller + widget |
| Import collision/overwrite | 5 | 3 | 15 | Critical | parser، preview، round-trip، legacy |
| regression session features | 5 | 2 | 10 | High | full existing suite + device smoke |
| UI RTL/accessibility | 3 | 3 | 9 | Medium | widget + manual matrix |

### Failure Mode بحرانی: Migration

- Trigger: upgrade schema 9 با داده واقعی یا exception میانه migration.
- Blast radius: تمام برنامه، Draft و History محلی.
- Detection: count/hash mismatch، FK check، reopen failure.
- Current mitigation: SQLite transaction و safe baseline.
- Gap: fixture باینری واقعی و failure injection باید در implementation اضافه شود.

### Failure Mode بحرانی: Import

- Trigger: ID یا نام مشترک بین فایل و state فعلی.
- Blast radius: برنامه موجود یا referenceهای History.
- Detection: preflight validation و referential integrity assertion.
- Current mitigation: preview/confirm، safety backup پیش از replace، remap قطعی
  شناسه و نام در merge و تشخیص import تکراری.
- پوشش: JSON/CSV v2 round-trip، فایل legacy، collision، idempotency و persistence
  اتمیک در تست خودکار پاس شده‌اند؛ smoke اشتراک فایل روی دستگاه در Release Gate
  باقی می‌ماند.

## ۳. Requirement Traceability

| Test ID | Requirement | سطح | انتظار |
| --- | --- | --- | --- |
| MIG-01 | FR-01، FR-02 | storage | schema 9 به یک active program معتبر تبدیل شود |
| MIG-02 | FR-10، FR-12 | storage | Draft/History program snapshot بگیرند |
| MIG-03 | FR-09 | storage | rotation legacy عیناً منتقل شود |
| MIG-04 | FR-16، FR-17 | storage | failure اتمیک و دیتابیس قابل reopen باشد |
| DOM-01 | FR-03 | unit | trim/length/duplicate name validation |
| DOM-02 | FR-04، FR-05 | controller | create و activate با guard |
| DOM-03 | FR-06، FR-07 | controller | archive active/only fail، restore preserve |
| DOM-04 | FR-08، FR-09 | unit | reconcile مستقل پس از remove/reorder |
| DOM-05 | FR-10، FR-11 | controller | start/finish فقط program هدف را تغییر دهد |
| DOM-06 | FR-13 | controller/widget | برنامه آرشیوشده در Home و Start ظاهر نشود |
| UI-01 | UX | widget | list order، badge، RTL و semantics |
| UI-02 | FR-03 | widget | create/rename normal، empty، long، duplicate |
| UI-03 | FR-05/06 | widget | disabled action و پیام جلسه فعال |
| XFER-01 | FR-14 | unit | JSON/CSV v2 round-trip چندبرنامه‌ای |
| XFER-02 | FR-15 | unit | JSON/CSV v1 fallback به default program |
| XFER-03 | edge | unit | invalid/empty/collision بدون mutation |
| REG-01 | guardrail | full | Superset/Pyramid/Drop/Postpone/Rest/Stats pass |
| DEV-01 | release | device | install upgrade و smoke روی گوشی واقعی |

## ۴. Migration Fixture

Fixture schema 9 باید شامل موارد زیر باشد:

- حداقل ۳ Workout با Exerciseهای standard/timed/superset/pyramid/drop
- `nextWorkoutIndex` غیرصفر
- Draft نیمه‌تمام همراه Rest یا timed state
- History کامل و ناتمام
- settings فارسی، tour و notification flags
- نام فارسی، comma و newline برای transfer regression

Assertهای قبل/بعد:

- شمار tableها و child entityها
- IDها و orderها
- JSON canonical hash برای Workout/Exercise/Set content
- Draft current index/rest/timer
- History timestamps و logs
- `PRAGMA foreign_key_check` خالی
- reopen و load دوباره موفق

## ۵. Mobile Test Matrix

| محیط | هدف |
| --- | --- |
| Flutter unit/widget | feedback سریع و edge cases |
| Android emulator API حداقل | schema upgrade و storage |
| Android نسخه هدف | UI، keyboard، lifecycle |
| گوشی واقعی متصل | upgrade release، performance، RTL و share file |

سناریوهای lifecycle: background/foreground هنگام create sheet، kill/relaunch با
Draft، rotation صفحه، storage permission/share، airplane mode کامل.

## ۶. Entry / Exit Criteria

### Entry

- ADRها accepted و fixture نسخه 9 immutable است.
- test IDs قبل از implementation ثبت شده‌اند.
- backup نسخه امن قابل بازیابی است.

### Exit

- همه Critical/High testها پاس و defect باز P0/P1 صفر است.
- full regression پاس است.
- migration روی copy داده واقعی و fixture پاس است.
- APK release روی گوشی واقعی upgrade و smoke شده است.
- failure تست‌نشده صادقانه در QA report ثبت شده است.

## ۷. چک‌لیست دستی دستگاه

1. نسخه امن را با داده نمونه باز و backup بگیر.
2. APK جدید را بدون uninstall نصب کن.
3. برنامه اصلی، Workoutها، Draft و History را مقایسه کن.
4. برنامه دوم بساز، نام فارسی وارد و فعال کن.
5. در هر برنامه Workout متفاوت بساز و rotation مستقل را اثبات کن.
6. جلسه را شروع و switch/archive/edit را امتحان کن؛ باید مسدود شود.
7. finish کن، برنامه را عوض و suggested را بررسی کن.
8. archive/restore برنامه غیر‌فعال را بررسی کن.
9. JSON/CSV جدید export/import و فایل قدیمی import کن.
10. dark/light، text scale، keyboard و landscape را smoke کن.

## ۸. Reassessment

Risk Matrix پس از هر defect migration، تغییر schema، تغییر backup contract یا
incident داده بازبینی می‌شود؛ در حالت عادی در Gate هر Release.

</div>
