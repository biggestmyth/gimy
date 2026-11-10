<div dir="rtl">

# مشخصات UI/UX مدیریت برنامه‌ها

این مشخصات از design system موجود Gimy استفاده می‌کند و system جدیدی موازی
نمی‌سازد.

## Information Architecture

مسیر: `تنظیمات ← برنامه تمرینی`

صفحه دو ناحیه دارد:

1. Header شامل عنوان، توضیح کوتاه و action «برنامه جدید».
2. فهرست برنامه‌ها؛ active ابتدا، سپس سایر فعال‌ها، سپس بخش جمع‌شونده «آرشیو».

کلیک کارت برنامه فعال وارد ویرایش Workoutهای همان برنامه می‌شود. کلیک برنامه
غیرفعال جزئیات و actionهای «فعال‌کردن»، «تغییر نام» و «آرشیو» را در Bottom Sheet
مشترک باز می‌کند.

## Program Card

- `ValueKey(program.id)` برای حفظ state لیست.
- radius 20، spacing مطابق 4/8dp و همان `GlassSurface` موجود.
- نام، تعداد Workout، آخرین به‌روزرسانی و rotation summary.
- badge متنی + آیکن برای «فعال» یا «آرشیوشده».
- target کل کارت حداقل 48dp و semantics label کامل.
- active card border primary؛ archived surface muted با contrast متنی AA.
- action menu icon از خانواده موجود؛ emoji ممنوع.

## Create/Rename Sheet

- `showGimyBottomSheet` مشترک؛ overlay و sheet جدا.
- عنوان، label «نام برنامه»، hint و counter `0/60`.
- autofocus فقط پس از کامل‌شدن transition و با keyboard safe area.
- trim on submit؛ validation inline با آیکن و متن فارسی.
- Enter و CTA «ذخیره» هر دو submit می‌کنند.
- CTA ثانویه «لغو» داده را تغییر نمی‌دهد.

## Archive/Restore

- Archive نیازمند confirmation با نام برنامه است.
- برای active/only program action disabled و دلیل در همان sheet نمایش داده شود.
- Restore مستقیم است مگر collision نام؛ در collision ابتدا rename درخواست می‌شود.
- حذف دائمی نمایش داده نمی‌شود.

## Session Guard

در Draft فعال، actionهای ساختاری disabled هستند. پیام:

> «یک تمرین در حال اجراست. ابتدا آن را تمام یا لغو کنید، سپس برنامه را تغییر دهید.»

کاربر می‌تواند از پیام به صفحه تمرین فعال برود؛ هیچ action بی‌صدا fail نمی‌شود.

## States

| State | رفتار |
| --- | --- |
| Loading | skeleton کوتاه و بدون جابه‌جایی layout |
| Empty impossible | recovery برنامه اصلی بسازد و خطا را log کند |
| Empty program | illustration سبک + «اولین تمرین را اضافه کنید» |
| Saving | CTA progress، disabled duplicate submit |
| Validation error | focus اولین فیلد + پیام live/semantic |
| Storage error | Snackbar فارسی + retry؛ state قبلی حفظ شود |
| Archived empty | متن «برنامه آرشیوشده‌ای ندارید» |

## Accessibility و RTL

- Directional padding/alignment؛ استفاده نکردن از left/right ثابت.
- ترتیب focus مطابق ترتیب بصری RTL.
- متن عادی contrast حداقل 4.5:1 و control boundary حداقل 3:1.
- اندازه target در Android حداقل 48×48dp.
- Dynamic text در 200% بدون قطع CTA یا نام برنامه.
- وضعیت فقط با رنگ منتقل نمی‌شود.
- `MediaQuery.disableAnimations` transition غیرضروری را صفر می‌کند.

## Motion

- navigation مطابق token فعلی اپ.
- press feedback بدون تغییر bounds.
- insert/archive list transition کوتاه با opacity/transform و نه height سنگین.
- bottom sheet از implementation مشترک موجود استفاده می‌کند.

## Device Acceptance

- گوشی کوچک 360×640 و بزرگ 412×915
- portrait و landscape
- light/dark
- فارسی RTL و انگلیسی موجود
- text scale 1.0 و 2.0
- keyboard باز در create/rename

</div>
