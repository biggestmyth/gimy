<div dir="rtl">

# بسته اجرای MP-01 — چند برنامه تمرینی آفلاین

این پوشه منبع تصمیم و اجرای Release R1 است. هدف MP-01 تبدیل مدل تک‌برنامه‌ای
Gimy به مدل چندبرنامه‌ای است، بدون از‌دست‌رفتن داده نسخه امن `2.7.3+21` و بدون
تغییر اصل offline-first.

## ترتیب مطالعه و اجرا

1. [PRD و قرارداد اجرا](PRD.md)
2. [ADR-001: شناسه و نسخه‌بندی](ADR-001-IDENTITY-AND-VERSIONING.md)
3. [ADR-002: مدل TrainingProgram](ADR-002-TRAINING-PROGRAM.md)
4. [ADR-003: مالکیت و منشأ](ADR-003-OWNERSHIP-AND-PROVENANCE.md)
5. [Story Map و User Storyها](USER_STORY_MAP.md)
6. [مشخصات UI/UX](UI_SPEC.md)
7. [برنامه QA و Risk Matrix](QA_PLAN.md)

## تصمیم اجرایی

- وضعیت: `Implementation in progress — Transfer Gate passed`
- baseline: `safe-stable-v2.7.3`
- نسخه دیتابیس فعلی: `10`
- نسخه هدف دیتابیس: `10`
- نسخه Backup فعلی: `2`
- نسخه Backup هدف: `2`
- برنامه جدید در R1 به‌صورت **خالی** ساخته می‌شود؛ Copy در scope آینده است.
- برنامه فعال یا تنها برنامه موجود آرشیو نمی‌شود.
- هنگام وجود جلسه فعال، تغییر برنامه فعال و تغییر ساختاری برنامه مسدود است.

## وضعیت اجرا

| Gate | وضعیت | شواهد |
| --- | --- | --- |
| Contract | پاس | PRD، ADR، Story Map و QA Plan |
| Persistence | پاس | schema 10، migration و storage tests |
| Domain | پاس | controller guards، rotation و program snapshot tests |
| UX | پاس | کاتالوگ برنامه‌ها، ساخت/تغییر نام/فعال‌سازی/آرشیو/بازیابی و widget tests |
| Transfer | پاس | JSON/CSV v2، remap برخوردها، import تکرارپذیر و fallback نسخه‌های قدیمی |
| Release | در انتظار | device acceptance، نسخه‌گذاری و baseline امن جدید |

در UX Gate، مسیر `تنظیمات ← برنامه تمرینی` به کاتالوگ چندبرنامه‌ای متصل شده
است. برنامه فعال ابتدا نمایش داده می‌شود، جلسه فعال mutationها را مسدود می‌کند و
برنامه فعال خالی بدون بازگشت اشتباه به onboarding در خانه مدیریت می‌شود.

در Transfer Gate، خروجی برنامه‌ها همه موجودیت‌های `TrainingProgram`، برنامه
فعال، rotation، وضعیت آرشیو و metadata را حفظ می‌کند. ورودی نسخه ۲ در حالت merge
هیچ رکورد موجودی را overwrite نمی‌کند و برخورد شناسه/نام را remap می‌کند؛ حالت
replace نیز تاریخچه و تنظیمات دستگاه را نگه می‌دارد. فایل‌های JSON نسخه ۱ و CSV
تک‌برنامه‌ای قبلی به یک برنامه پیش‌فرض migrate می‌شوند.

## Gate پایان بسته

- همه تصمیم‌های داده‌ای و رفتارهای مرزی بسته شده‌اند.
- هر Requirement به Acceptance Criteria و Test ID نگاشت دارد.
- migration از schema 9، تاریخچه، Draft و rotation را حفظ می‌کند.
- UI با design system فعلی، فارسی RTL و target لمسی حداقل 48dp تعریف شده است.
- موارد تجاری یا فنی نامطمئن با «فرض» علامت خورده‌اند و حقیقت تلقی نمی‌شوند.

</div>
