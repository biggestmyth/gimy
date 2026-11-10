<div dir="rtl">

# ADR-002 — مدل TrainingProgram و Rotation

- وضعیت: Accepted
- تاریخ: 2026-11-10

## Context

در schema 9 جدول `program` فقط container ثابت `personal-program` است؛ Workoutها
به آن اشاره می‌کنند ولی مدل دامنه برنامه ندارد. `nextWorkoutIndex` نیز در settings
سراسری است. این دوگانگی مانع چندبرنامه‌ای واقعی است.

## Decision

مدل دامنه:

```text
TrainingProgram
  id: UUID string
  ownerId: string
  name: string
  workouts: ordered List<Workout>
  nextWorkoutIndex: int
  archivedAt: DateTime?
  source: user | imported | coach
  revision: int
  createdAt / updatedAt: UTC
```

`LocalState` شامل `programs` و `activeProgramId` است. `activeProgram`، `workouts`
و `suggestedWorkout` derived هستند؛ داده تکراری source of truth نیست.

### Invariants

- حداقل یک برنامه غیرآرشیوی وجود دارد.
- activeProgramId به برنامه غیرآرشیوی موجود اشاره می‌کند.
- rotation هر برنامه مستقل و در بازه normalize می‌شود.
- Session شناسه و نام snapshot برنامه را نگه می‌دارد.
- برنامه آرشیوشده قابل اجرا یا active شدن نیست.
- mutation ساختاری در Draft فعال ممنوع است.

### Migration v9→v10

1. transaction آغاز شود.
2. ستون‌های program اضافه و `personal-program` با نام «برنامه اصلی» تکمیل شود.
3. `settings.next_workout_index` به `program.next_workout_index` کپی شود.
4. `settings.active_program_id = personal-program` ثبت شود.
5. ستون‌های program identity به session اضافه و برای History موجود backfill شود.
6. Draft JSON قدیمی هنگام decode با program پیش‌فرض enrich شود.
7. invariant/count checks اجرا و transaction commit شود.

ستون legacy `settings.next_workout_index` در schema 10 برای backward recovery باقی
می‌ماند ولی runtime آن را source of truth نمی‌داند؛ حذف فیزیکی در migration بعدی
و پس از یک release پایدار بررسی می‌شود.

## Consequences

- Home و Controller فقط active program را مصرف می‌کنند.
- saveProgram دیگر همه Workoutهای دیتابیس را حذف نمی‌کند و فقط برنامه هدف را
  در transaction جایگزین می‌کند.
- Finish باید program rotation را update کند، نه settings را.
- History قدیمی همگی به برنامه اصلی نسبت داده می‌شوند؛ این یک migration صریح است.

## Rejected Alternatives

- نگه‌داشتن `List<Workout>` در LocalState کنار programs: دو منبع حقیقت می‌سازد.
- یک index سراسری: رفتار مستقل برنامه‌ها را نقض می‌کند.
- حذف جدول program و افزودن programId به JSON: query، FK و migration را ضعیف می‌کند.

</div>
