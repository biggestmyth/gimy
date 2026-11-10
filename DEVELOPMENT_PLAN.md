<div dir="rtl">

# برنامه جامع توسعه Gimy

> نسخه سند: `1.0`
>
> تاریخ تدوین: `2026-11-10`
>
> baseline مرجع: Gimy `2.7.3+21` / `safe-stable-v2.7.3`
>
> افق برنامه: پایان فاز ۱ تا آماده‌سازی فاز ۴

## ۰. هدف و روش برنامه‌ریزی

این سند Roadmap محصول را به یک برنامه قابل‌اجرا برای محصول، طراحی، توسعه، QA،
امنیت و عملیات تبدیل می‌کند. روش تدوین بر پایه Outcome-driven Roadmap، Theory of
Constraints، Cynefin و User Story Mapping است. زمان‌بندی بر اساس اسپرینت و
`engineer-week` نوشته شده است؛ تا وقتی ظرفیت واقعی تیم مشخص نشده، تاریخ تقویمی
تعهد محسوب نمی‌شود.

منابع اصلی تصمیم‌گیری:

- [نقشه راه محصول](PRODUCT_ROADMAP.md)
- [معماری و فلوهای نسخه فعلی](flutter_app/GIMY_SYSTEM_ARCHITECTURE_AND_USER_FLOWS.md)
- [گزارش QA نسخه ۲.۷.۳](flutter_app/QA_REPORT_2.7.3.md)
- [baseline امن و سیاست GitHub](SAFE_BASELINE.md)
- کد و تست‌های موجود در `flutter_app/`
- [بسته اجرای MP-01](docs/mp01/README.md)

چارچوب‌های مورد استفاده:

- `foundation-prioritized-action-plan`: تعیین یک گلوگاه اصلی و ترتیب P1 تا P5
- `roadmap-planning`: تعریف Epic، Outcome، وابستگی و Gate
- `user-story-mapping`: بریدن سفر کاربر به Releaseهای قابل‌استفاده
- `foundation-lean-canvas`: هم‌راستایی توسعه با فرضیه کسب‌وکار

## ۱. دفتر شواهد

| شناسه | شاهد دقیق | منبع |
| --- | --- | --- |
| S1 | «ثبت تمرین همیشه باید آفلاین کار کند.» | `PRODUCT_ROADMAP.md`، اصول ثابت |
| S2 | «داده تمرین متعلق به ورزشکار است.» | `PRODUCT_ROADMAP.md`، اصول ثابت |
| S3 | «پشتیبانی از چند برنامه تمرینی هم‌زمان» | `PRODUCT_ROADMAP.md`، باقی‌مانده فاز ۱ |
| S4 | «ساخت پایه‌ای که اپ ورزشکار، CRM باشگاه و پنل مربی همگی از آن استفاده کنند، بدون ازبین‌بردن مدل offline-first اپ.» | `PRODUCT_ROADMAP.md`، هدف زیرساخت مشترک |
| S5 | «backend، حساب کاربری، Sync و مدل باشگاه هنوز وجود ندارند.» | `PRODUCT_ROADMAP.md`، وضعیت فعلی |
| S6 | «state در یک `LocalState` نگهداری می‌شود: `workouts`، `settings`، `draft` و `history`.» | سند معماری، بخش ۳ |
| S7 | «داده در SQLite محلی با schema version `9` ذخیره می‌شود.» | `PRODUCT_ROADMAP.md`، وضعیت فعلی |
| S8 | «`flutter test`: پاس؛ ۱۳۱ از ۱۳۱ تست.» | `QA_REPORT_2.7.3.md` |
| S9 | «Completed changes are tested in proportion to risk, committed, and pushed to the private `biggestmyth/gimy` repository in the same task.» | `SAFE_BASELINE.md` |
| S10 | «CRM قبل از زیرساخت ساخته شود» | `PRODUCT_ROADMAP.md`، ریسک‌های اصلی |

## ۲. خلاصه اجرایی

وضعیت توسعه از نظر Cynefin دو بخش دارد:

- **لایه فنی فعلی: Complicated**؛ معماری و رفتار موجود قابل‌تحلیل است و با migration،
  تست و ADR می‌توان تغییرات را کنترل کرد.
- **بازار، قیمت و رفتار چندنقشی: Complex**؛ نتیجه فقط با پایلوت واقعی روشن می‌شود
  و نباید با Feature Factory جایگزین تحقیق شود.

گلوگاه اصلی توسعه، نبود «قرارداد دامنه و داده چندبرنامه‌ای و Sync-ready» است. تا
این گلوگاه رفع نشود، Account، Sync، CRM و پنل مربی روی مدل تک‌برنامه‌ای فعلی
ساخته می‌شوند و احتمال migration مخرب بالا می‌رود. بنابراین P1 اجرای Story
`MP-01` و قرارداد مالکیت/نسخه‌بندی است، نه شروع مستقیم CRM.

ترتیب توسعه:

```text
Domain Contract
  → Multi-program Offline App
    → Sync-ready Metadata
      → Backend/Auth/Sync Vertical Slice
        → Gym CRM Pilot
          → Coach Loop
            → Community
```

## ۳. هدف سیستم و مرزهای غیرقابل‌مذاکره

### هدف

ساخت پلتفرمی که ورزشکار بتواند همیشه و بدون اینترنت تمرینش را ثبت کند و در صورت
انتخاب خودش، باشگاه و مربی بتوانند فقط داده‌های مجاز و موردنیاز را در چرخه‌ای
شفاف استفاده کنند.

### Invariants معماری

1. ثبت Set، Timer، Rest، Draft و Finish ابتدا محلی انجام می‌شود.
2. قطع اینترنت نباید اجرای جلسه را متوقف کند.
3. History ورزشکار داخل tenant باشگاه قرار نمی‌گیرد.
4. دسترسی مربی به History فقط از Consent محدود و قابل‌لغو می‌آید.
5. Client مستقیماً به دیتابیس مرکزی وصل نمی‌شود.
6. عملیات Sync باید idempotent و retry-safe باشند.
7. حذف entity همگام‌شونده با soft delete و tombstone منتقل می‌شود.
8. Session snapshot نسخه برنامه در زمان شروع را نگه می‌دارد.
9. migration هیچ داده‌ای را بی‌صدا حذف یا بازنویسی نمی‌کند.
10. هر Gate انتشار شامل تست خودکار، تست migration و پذیرش روی گوشی واقعی است.

## ۴. معماری هدف

```mermaid
flowchart TB
    A[Flutter Athlete App] -->|local-first| L[(SQLite)]
    A -->|HTTPS / API v1| G[API Gateway / Application API]
    C[Gym CRM Web] -->|HTTPS / API v1| G
    P[Coach Experience] -->|HTTPS / API v1| G
    G --> AUTH[Identity and OTP]
    G --> SYNC[Sync and Idempotency]
    G --> ACL[Authorization, Consent, Tenant Rules]
    G --> JOBS[Jobs and Notifications]
    AUTH --> DB[(Central Relational DB)]
    SYNC --> DB
    ACL --> DB
    JOBS --> DB
    G --> OBS[Logs, Metrics, Audit]
```

### bounded contextهای پیشنهادی

| Context | Entityهای اصلی | مرجع داده |
| --- | --- | --- |
| Identity | User، PhoneIdentity، OTPChallenge | Server |
| Personal Training | TrainingProgram، Workout، Exercise، Session، Set | Local-first / User-owned |
| Coaching | CoachStudentRelation، Assignment، Consent، ProgramRevision | Server + local cache |
| Gym Operations | Gym، Membership، Plan، Attendance، PaymentReceipt | Server / tenant-owned |
| Community | PublicCoachProfile، Review، Conversation، Report | Server |
| Sync | Device، Operation، Cursor، Conflict، Tombstone | Server + local outbox |

### تصمیم‌های فنی که باید ADR شوند

| ADR | تصمیم موردنیاز | موعد بستن |
| --- | --- | --- |
| ADR-001 | UUID، شناسه محلی، revision و idempotency key | پیش از MP-01 |
| ADR-002 | مدل TrainingProgram و Rotation مستقل | پیش از schema v10 |
| ADR-003 | مالکیت، provenance و fork برنامه مربی | پیش از Sync metadata |
| ADR-004 | Backend stack و hosting | پیش از prototype backend |
| ADR-005 | PostgreSQL یا گزینه جایگزین | پیش از اولین migration server |
| ADR-006 | OTP provider، rate limit و abuse control | پیش از Auth pilot |
| ADR-007 | conflict policy هر entity | پیش از Sync دوطرفه |
| ADR-008 | tenant enforcement و RLS/application policy | پیش از CRM |
| ADR-009 | Consent scope، expiry، revoke و audit | پیش از Coach data access |
| ADR-010 | retention، حذف حساب و full export | پیش از public account launch |

## ۵. Workstreamها

| Workstream | مسئولیت | خروجی پایدار |
| --- | --- | --- |
| Mobile Core | Flutter، SQLite، session و offline UX | اپ مستقل و مقاوم به قطع شبکه |
| Platform API | API نسخه‌دار، Auth، Sync و Job | backend قابل‌مشاهده و امن |
| Gym CRM | عضویت، حضور، پرداخت و کارکنان | عملیات باشگاه با tenant isolation |
| Coach Product | برنامه، شاگرد، گزارش و Consent | چرخه کامل مربی–شاگرد |
| Data & Analytics | event contract، KPI و گزارش عملیاتی | سنجش بدون جمع‌آوری بیش‌ازحد |
| Quality | تست، migration fixtures، device matrix | Gate انتشار قابل تکرار |
| Security & Privacy | threat model، audit، secrets و access | fail-closed authorization |
| Product Discovery | مصاحبه، پایلوت، قیمت و usability | کاهش فرضیات تجاری پرریسک |

## ۶. برنامه اولویت‌دار P1 تا P5

### P1 — قرارداد دامنه و چندبرنامه‌ای آفلاین

- **چرا:** مدل تک‌برنامه‌ای مانع مشترک Account، Sync و برنامه مربی است. `[S3,S6,S7]`
- **خروجی:** TrainingProgram مستقل، برنامه فعال/آرشیو، rotation مستقل، migration
  غیرمخرب و History دارای program snapshot.
- **روش:** ADR-001 تا ADR-003؛ schema v10؛ Repository API جدید؛ UI مدیریت برنامه؛
  سازگاری CSV/JSON؛ migration fixture از ۲.۷.۳.
- **موفقیت:** ارتقای نسخه واقعی بدون از‌دست‌رفتن Workout، Draft، History یا Settings؛
  حداقل دو برنامه با rotation مستقل؛ rollback از backup.
- **برآورد:** `4–6 engineer-weeks`.
- **اعتماد:** متوسط رو به بالا؛ مسئله فنی قابل‌تحلیل است ولی migration واقعی باید
  روی fixture و گوشی اثبات شود.

### P2 — metadata آماده Sync و قرارداد API

- **چرا:** Sync بدون ownership، revision، provenance و tombstone داده را مبهم
  می‌کند. `[S4,S5]`
- **خروجی:** قرارداد entityها، OpenAPI اولیه، outbox schema و event taxonomy.
- **روش:** افزودن metadata محلی بدون network؛ API contract tests؛ threat model.
- **موفقیت:** یک mutation محلی به operation پایدار و قابل retry تبدیل شود.
- **برآورد:** `3–5 engineer-weeks`.
- **وابستگی:** P1.

### P3 — Vertical Slice حساب و Sync

- **چرا:** قبل از ساخت CRM باید فرضیه local-first روی server اثبات شود. `[S4,S10]`
- **خروجی:** OTP آزمایشی، ساخت حساب، preview migration و Sync یک entity کم‌ریسک.
- **روش:** backend skeleton؛ PostgreSQL؛ Auth؛ upload idempotent؛ pull cursor؛
  observability؛ تست شبکه ناپایدار.
- **موفقیت:** یک کاربر روی دو نصب، بدون duplicate و بدون حذف داده، entity منتخب را
  همگام کند.
- **برآورد:** `6–10 engineer-weeks`.
- **وابستگی:** P2 و ADRهای backend/security.

### P4 — پایلوت CRM باشگاه

- **چرا:** مدل درآمد B2B و جریان واقعی پذیرش فقط در باشگاه واقعی اعتبار می‌گیرد.
- **خروجی:** tenant، عضو، عضویت، پرداخت حضوری، حضور و نمایش عضویت در اپ.
- **روش:** discovery با ۳ تا ۵ باشگاه؛ prototype؛ CRM web؛ pilot کنترل‌شده؛ audit.
- **موفقیت:** یک باشگاه چرخه روزانه را بدون spreadsheet موازی برای دامنه پایلوت
  انجام دهد و هیچ دسترسی به History تمرین نداشته باشد.
- **برآورد:** `10–16 engineer-weeks` پس از pilot discovery.
- **اعتماد:** متوسط رو به پایین؛ رفتار بازار Complex است و Probe الزامی است.

### P5 — چرخه مربی و سپس کامیونیتی

- **چرا:** ارزش شبکه فقط بعد از داده معتبر رابطه و اجرای برنامه ایجاد می‌شود.
- **خروجی:** Assignment، Consent، گزارش، اصلاح برنامه؛ سپس Discovery مربی و ارتباط.
- **موفقیت:** چرخه برنامه → اجرا → بازبینی → اصلاح کامل و قابل سنجش باشد.
- **برآورد:** Coach `12–20` و Community `16–28 engineer-weeks`، پس از Discovery.
- **وابستگی:** P4 و Gateهای Consent/Moderation.

### Now / Next / Later

| افق | تعهد | علت |
| --- | --- | --- |
| Now | P1: قرارداد دامنه و چندبرنامه‌ای | گلوگاه مشترک همه فازها |
| Next | P2 و P3: metadata، API، Account و Sync slice | اثبات زیرساخت قبل از CRM |
| Later | P4: CRM pilot | وابسته به Auth/tenant/sync |
| Explore | P5: Coach و Community | نیازمند پژوهش و داده پایلوت |

### کارهایی که فعلاً انجام نمی‌شوند

- ساخت Community پیش از moderation و رابطه واقعی مربی–شاگرد
- توسعه CRM با اتصال مستقیم client به دیتابیس
- انتخاب قطعی پنل مربی پیش از prototype محیط کاری مربی
- استفاده از کد ملی به‌عنوان primary key یا identity عمومی
- ساخت موتور AI توصیه تمرین پیش از کیفیت داده و مسئله معتبر

## ۷. Release Plan و Gateها

### Release R1 — Multi-program Foundation

**Outcome:** ورزشکار چند برنامه مستقل دارد و داده فعلی سالم می‌ماند.

Epics:

1. `MP-01` مدل TrainingProgram و migration v9→v10
2. `MP-02` ساخت، تغییر نام، فعال‌کردن، آرشیو و بازیابی برنامه
3. `MP-03` rotation، draft و history وابسته به برنامه
4. `MP-04` CSV/JSON چندبرنامه‌ای و fallback قدیمی
5. `MP-05` regression و device acceptance

Gate خروج:

- migration fixture شامل plan، active draft، history و settings پاس است.
- برنامه فعال یکتا و rotation هر برنامه مستقل است.
- فایل قدیمی به برنامه پیش‌فرض وارد می‌شود.
- Import/Export جدید identity برنامه را round-trip می‌کند.
- Analyze، همه تست‌ها، Android acceptance و smoke تست دستی پاس هستند.
- نسخه، changelog، tag و recovery bundle جدید ساخته شده‌اند.

### Release R2 — Sync-ready Local Model

**Outcome:** داده محلی بدون تغییر تجربه آفلاین، قابلیت انتساب و Sync دارد.

Epics:

- ownership محلی پایدار و قابل claim
- `createdAt`، `updatedAt`، revision، provenance و `deletedAt`
- outbox محلی و operation ID
- sync state قابل‌مشاهده ولی غیرمزاحم
- قرارداد migration و conflict fixtures

Gate خروج:

- همه writeهای دامنه operation پایدار تولید می‌کنند.
- retry یک operation اثر تکراری ندارد.
- airplane mode تمام قابلیت‌های جلسه را حفظ می‌کند.
- حذف نرم در backup و restore قابل اثبات است.

### Release R3 — Account & Sync Alpha

**Outcome:** کاربر داده محلی را با رضایت به حساب منتقل می‌کند.

Epics:

- Auth/OTP و device registration
- migration preview و claim ownership
- push/pull و cursor
- conflict UI محدود
- logs، metrics، audit و recovery

Gate خروج:

- migration قابل retry و بدون duplicate است.
- دو device و شبکه قطع/وصل‌شونده تست شده‌اند.
- خطای server ثبت تمرین محلی را متوقف نمی‌کند.
- rate limit و abuse test OTP پاس است.

### Release R4 — Gym CRM Pilot

**Outcome:** اولین باشگاه عملیات عضو و حضور را با Gimy انجام می‌دهد.

Epics:

- tenant و کارکنان
- عضو و پلن عضویت
- پرداخت حضوری و رسید
- حضور و کسر جلسه
- membership cache در اپ
- coach assignment ساده

Gate خروج:

- cross-tenant security suite پاس است.
- reconciliation حضور/جلسه و پرداخت قابل audit است.
- History تمرین از تمام endpointهای باشگاه غیرقابل‌دسترسی است.
- پایلوت حداقل دو چرخه صورتحساب/عضویت را بدون خطای بحرانی طی می‌کند.

### Release R5 — Coach Loop

**Outcome:** مربی چرخه کامل برنامه تا اصلاح را داخل محصول انجام می‌دهد.

Gateهای اصلی: versioned assignment، fork ورزشکار، Consent قابل لغو، گزارش مبتنی بر
اجرای واقعی، جلوگیری از double billing.

### Release R6 — Discovery & Community

**Outcome:** ورزشکار مربی مناسب پیدا می‌کند و رابطه قابل‌کنترل می‌سازد.

Gateهای اصلی: پروفایل عمومی کنترل‌شده، review فقط از رابطه واقعی، chat، block،
report، moderation SLA و جداسازی کامل داده عمومی/خصوصی.

## ۸. شش اسپرینت اجرایی بعدی

فرض برنامه‌ریزی: اسپرینت دو‌هفته‌ای، یک جریان توسعه اصلی؛ این جدول ترتیب است، نه
تعهد تاریخ انتشار.

| Sprint | هدف | خروجی قابل‌Review | معیار خروج |
| --- | --- | --- | --- |
| 1 | قرارداد MP-01 | ADR-001..003، مدل، migration plan و fixtures | قرارداد و edge caseها تأیید شوند |
| 2 | Persistence | schema v10، repository چندبرنامه‌ای، migration tests | داده ۲.۷.۳ عیناً حفظ شود |
| 3 | Controller/Domain | active program، rotation مستقل و guards | unit/storage tests پاس |
| 4 | UI مدیریت برنامه | list/create/rename/activate/archive/restore | فارسی RTL و session guard پاس |
| 5 | Transfer/History | CSV/JSON v2، history snapshot و legacy fallback | round-trip و فایل قدیمی پاس |
| 6 | Hardening/Release | regression، device QA، docs، version و safe tag | Release Gate کامل |

## ۹. Backlog فنی Story MP-01

### User Story

به‌عنوان ورزشکار، می‌خواهم چند برنامه تمرینی مستقل داشته باشم و یکی را فعال کنم
تا بدون حذف برنامه قبلی، روتینم را تغییر دهم و بعداً به آن برگردم.

### Acceptance Criteria سطح محصول

1. ارتقای کاربر ۲.۷.۳ یک برنامه فعال پیش‌فرض می‌سازد و همه داده را حفظ می‌کند.
2. کاربر برنامه خالی می‌سازد، نام آن را تغییر می‌دهد و فعالش می‌کند.
3. هر برنامه Workoutها و `nextWorkoutIndex` مستقل دارد.
4. برنامه آرشیوشده اجرا نمی‌شود اما قابل بازیابی و داده‌اش محفوظ است.
5. برنامه فعال یا تنها برنامه قابل آرشیو نیست.
6. هنگام active session، switch/archive/edit برنامه مسدود است.
7. History شناسه و snapshot نام برنامه را نگه می‌دارد.
8. CSV/JSON جدید چند برنامه را حفظ و فرمت قبلی را به برنامه پیش‌فرض migrate می‌کند.
9. Superset، Pyramid، Drop، Defer، Rest و Stats regression ندارند.

### Edge Caseها

- نام خالی، تکراری، بسیار طولانی و دارای فاصله/فارسی
- برنامه بدون Workout و Workout بدون Exercise
- حذف/آرشیو آخرین برنامه
- switch هنگام timer یا rest فعال
- archive برنامه دارای history
- Import فایل تک‌برنامه‌ای و collision شناسه برنامه
- migration قطع‌شده یا کمبود فضای ذخیره‌سازی
- rotation پس از حذف یا reorder Workout

## ۱۰. Definition of Ready و Definition of Done

### Ready

- Problem، persona و outcome مشخص‌اند.
- Acceptance Criteria و non-goal نوشته شده‌اند.
- migration، privacy و offline impact بررسی شده‌اند.
- وابستگی‌ها و ADRهای لازم بسته یا ثبت شده‌اند.
- design stateهای loading/empty/error/RTL را پوشش می‌دهد.
- test strategy قبل از implementation مشخص است.

### Done

- کد و migration review شده‌اند.
- unit، widget، storage، integration و regression مناسب پاس‌اند.
- accessibility پایه، فارسی RTL و themeها بررسی شده‌اند.
- تغییر schema/API در مستندات و backup contract ثبت شده است.
- نسخه روی گوشی واقعی نصب و smoke test شده است.
- changelog و QA report به‌روز شده‌اند.
- commit به `main` خصوصی push شده و tag امن فقط پس از تأیید ساخته شده است.

## ۱۱. استراتژی تست

| سطح | پوشش الزامی |
| --- | --- |
| Unit | validation، rotation، conflict rules، parser و domain transitions |
| Storage | create/reopen، migration همه نسخه‌ها، transaction و rollback |
| Widget | فرم‌ها، RTL، focus، modal، empty/error/loading و accessibility |
| Integration | onboarding تا finish، multi-program، import/export و resume |
| Contract | OpenAPI، backward compatibility و idempotency |
| Security | authz، consent، cross-tenant، rate limit و audit |
| Resilience | airplane mode، timeout، retry، duplicated operation و clock skew |
| Device | Android API 24، نسخه هدف، صفحه کوچک/بزرگ و دستگاه واقعی |

Fixture دائمی `safe-stable-v2.7.3` باید در تست migration نگهداری شود. هیچ تغییر
schema بدون fixture قبلی و rollback/safety-backup قابل Release نیست.

## ۱۲. CI/CD، نسخه و انتشار

Pipeline حداقلی هر Pull/Commit:

```text
format check
  → flutter analyze
    → unit/widget/storage tests
      → migration fixtures
        → Android build
          → artifact hash + QA summary
```

قواعد:

- `main` شاخه integration است؛ تغییر کامل همان تسک commit و push می‌شود.
- secret، keystore، APK و build output وارد Git نمی‌شوند.
- schema و backup format مستقل version می‌گیرند.
- tag `safe-stable-*` تغییرناپذیر است.
- انتشار production نیازمند signing واقعی، release notes و recovery bundle است.
- backend migrationها forward-only و همراه backup/restore rehearsal هستند.

## ۱۳. Observability و KPI فنی

### اپ

- crash-free sessions
- draft resume success
- finish transaction success
- migration failure/data-loss count
- import/export success
- sync queue depth و oldest pending operation

### backend

- API availability و p95 latency
- OTP delivery/success/abuse rejection
- sync success، duplicate و conflict rate
- denied authorization و cross-tenant probes
- job failure و dead-letter depth
- backup restore RPO/RTO exercise

اطلاعات تمرین خصوصی نباید در log خام، analytics event یا crash payload قرار گیرد.

## ۱۴. Pre-mortem

| شکست فرضی | احتمال | اثر | علامت زودهنگام | کنترل |
| --- | --- | --- | --- | --- |
| migration برنامه فعلی را ناقص کند | متوسط | بحرانی | mismatch تعداد entity پیش/پس | fixture واقعی، transaction، backup و checksum |
| Sync duplicate یا overwrite بسازد | متوسط | بحرانی | رشد operation تکراری/conflict | idempotency، revision و chaos test شبکه |
| CRM قبل از فهم workflow ساخته شود | زیاد | زیاد | باشگاه spreadsheet موازی نگه دارد | discovery و pilot کوچک پیش از scale |
| نقش باشگاه به History راه پیدا کند | کم | بحرانی | endpoint با tenant role داده تمرین برگرداند | context separation و security test fail-closed |
| Scope همزمان چند فاز باز شود | زیاد | زیاد | WIP بالا و Gateهای نیمه‌کاره | یک P1، WIP limit و defer list |
| قیمت‌گذاری قبل از ارزش اثبات شود | متوسط | زیاد | تخفیف‌های مداوم و conversion کم | WTP interviews و pilot pricing bands |
| Community بدون moderation رشد کند | متوسط | بحرانی | report بدون SLA و abuse | انتشار پس از block/report/moderation |

## ۱۵. سؤال‌های باز و مالک تصمیم

| اولویت | سؤال | چرا مهم است | زمان تصمیم |
| --- | --- | --- | --- |
| 1 | برنامه جدید خالی باشد یا قابلیت Copy هم در R1 باشد؟ | Scope و migration/UX | پیش از Sprint 4؛ پیش‌فرض: خالی |
| 2 | ظرفیت واقعی تیم و نقش‌ها چیست؟ | تبدیل effort به تاریخ | پیش از برنامه تقویمی |
| 3 | backend/hosting کدام است؟ | هزینه، عملیات و hiring | پیش از R3 |
| 4 | نگهداری کد ملی واقعاً الزام حقوقی دارد؟ | ریسک حریم خصوصی | پیش از Auth production |
| 5 | اولین شهر/نوع باشگاه پایلوت چیست؟ | Discovery و SAM واقعی | پیش از R4 |
| 6 | پنل مربی وب است یا ترکیبی؟ | UX و هزینه توسعه | در Discovery فاز ۳ |

## ۱۶. Evidence Map و بازبینی

| تصمیم | شاهد |
| --- | --- |
| P1 چندبرنامه‌ای است | S3، S6، S7 |
| Account/Sync قبل از CRM است | S4، S5، S10 |
| QA و migration بخشی از Gate است | S8، S9 |
| Offline-first و user ownership invariant هستند | S1، S2 |

موارد بدون شاهد واقعی بازار—اندازه بازار، willingness-to-pay، CAC و retention—در
[Business Plan](BUSINESS_PLAN.md) به‌عنوان فرضیه مشخص شده‌اند و باید با پایلوت
اندازه‌گیری شوند. بازبینی این سند در پایان هر Release Gate یا هنگام تغییر اصول
مالکیت/آفلاین انجام می‌شود.

</div>
