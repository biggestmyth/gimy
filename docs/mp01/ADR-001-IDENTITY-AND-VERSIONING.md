<div dir="rtl">

# ADR-001 — شناسه، Revision و Idempotency

- وضعیت: Accepted
- تاریخ: 2026-11-10

## Context

شناسه‌های فعلی string هستند اما TrainingProgram مستقل، import collision و Sync
آینده نیازمند قرارداد صریح‌اند. استفاده از index، نام یا شناسه server به‌عنوان
هویت محلی، migration و offline write را شکننده می‌کند.

## Decision

1. همه entityهای قابل‌انتقال `id` immutable از نوع string UUID دارند.
2. ID در همان device و پیش از هر network ساخته می‌شود.
3. `local-user` فعلاً owner پایدار داده محلی است و قابل claim به حساب آینده خواهد بود.
4. `revision` عدد صحیح مثبت است؛ هر mutation پایدار آن را یک واحد بالا می‌برد.
5. `createdAt` immutable و `updatedAt` با mutation تغییر می‌کند؛ همه زمان‌ها UTC ISO-8601 هستند.
6. `deletedAt` برای Sync-ready entityها در R2 اضافه می‌شود؛ در R1 archive برنامه
   با `archivedAt` مدل می‌شود و حذف دائمی نداریم.
7. operation id/idempotency key در R2 اضافه می‌شود؛ فرمت پیشنهادی UUID مستقل از entity id است.
8. Import در collision ID با محتوای متفاوت، ID جدید deterministic-in-import می‌سازد و referenceها را remap می‌کند؛ overwrite بی‌صدا ممنوع است.

## Consequences

- offline creation هیچ dependency به server ندارد.
- name و order قابل تغییرند بدون شکستن referenceها.
- migration باید برای رکوردهای legacy revision و timestamp مقدار پایدار بسازد.
- تست equality نباید فقط روی نام تکیه کند.

## Rejected Alternatives

- auto-increment: برای merge چند device و Import مناسب نیست.
- phone/national ID: اطلاعات حساس، قابل‌تغییر و نامناسب برای primary key است.
- server-issued ID: اصل offline-first را می‌شکند.

</div>
