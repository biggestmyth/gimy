<div dir="rtl">

# ADR-003 — مالکیت، Provenance و Fork آینده

- وضعیت: Accepted
- تاریخ: 2026-11-10

## Context

تا قبل از حساب کاربری، داده باید مالک محلی داشته باشد. در آینده برنامه ممکن است
توسط کاربر ساخته، از فایل وارد یا از مربی دریافت شود. مالکیت اجرای کاربر نباید با
منشأ برنامه اشتباه شود.

## Decision

- همه داده فعلی متعلق به principal محلی `local-user` است.
- `source` برنامه یکی از `user`، `imported` یا `coach` است؛ R1 فقط user/imported می‌سازد.
- source metadata مالکیت را تغییر نمی‌دهد؛ برنامه و History اجرای کاربر همچنان user-owned است.
- برنامه مربی در آینده immutable assignment revision خواهد داشت و ویرایش کاربر
  یک fork با ID جدید می‌سازد؛ overwrite اصل ممنوع است.
- History همیشه snapshot برنامه/Workout/Exercise زمان اجرا را نگه می‌دارد و rename
  یا archive گذشته را بازنویسی نمی‌کند.
- باشگاه از membership role هیچ دسترسی ضمنی به Training History نمی‌گیرد.

## Consequences

- claim داده محلی به حساب آینده یک عملیات explicit و audit-able است.
- Import باید source را `imported` و created/updated metadata را معتبر کند.
- گزارش مربی در آینده باید assignment revision را با execution snapshot مقایسه کند.

## Rejected Alternatives

- مالک‌دانستن باشگاه برای برنامه عضو: با اصول مالکیت داده ناسازگار است.
- mutate کردن برنامه مربی توسط شاگرد: provenance و مقایسه اجرای واقعی را از بین می‌برد.
- نسبت‌دادن History به نام برنامه: rename رابطه تاریخی را می‌شکند.

</div>
