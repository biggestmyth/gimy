// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'Gimy';

  @override
  String get brandName => 'gimy';

  @override
  String get creatorCredit => 'A.H و M.S';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get home => 'خانه';

  @override
  String get history => 'تاریخچه';

  @override
  String get insights => 'آمار';

  @override
  String get stats => 'آمار';

  @override
  String get settings => 'تنظیمات';

  @override
  String get next => 'بعدی';

  @override
  String get back => 'قبلی';

  @override
  String get done => 'تمام';

  @override
  String get skipTutorial => 'رد کردن راهنما';

  @override
  String tutorialStep(String current, String total) {
    return '$current از $total';
  }

  @override
  String get homeTourNextTitle => 'تمرین بعدی تو';

  @override
  String get homeTourNextBody =>
      'Gimy برنامه‌ات را به‌ترتیب جلو می‌برد و تمرین بعدی را اینجا آماده نگه می‌دارد.';

  @override
  String get homeTourStartTitle => 'شروع تمرین';

  @override
  String get homeTourStartBody =>
      'ثبت ست‌ها را باز کن و تمرینی را که بالا می‌بینی شروع کن.';

  @override
  String get homeTourSkipTitle => 'رد کردن این تمرین';

  @override
  String get homeTourSkipBody =>
      'بدون ثبت جلسه، به تمرین بعدی در ترتیب برنامه برو.';

  @override
  String get homeTourChooseTitle => 'انتخاب تمرین دیگر';

  @override
  String get homeTourChooseBody =>
      'تمرین دیگری انجام بده، بدون اینکه ترتیب برنامه تغییر کند.';

  @override
  String get homeTourHistoryTitle => 'تاریخچه';

  @override
  String get homeTourHistoryBody =>
      'تمرین‌های تمام‌شده و همه ست‌های ثبت‌شده را مرور کن.';

  @override
  String get homeTourStatsTitle => 'آمار';

  @override
  String get homeTourStatsBody =>
      'مجموع تمرین‌ها، تداوم هفتگی، حجم و رکوردهایت را ببین.';

  @override
  String get homeTourSettingsTitle => 'تنظیمات';

  @override
  String get homeTourSettingsBody =>
      'برنامه، استراحت، زبان و راهنماها را از اینجا تنظیم کن.';

  @override
  String get workoutTourWeightTitle => 'وزن را تنظیم کن';

  @override
  String get workoutTourWeightBody =>
      'برای انتخاب وزنی که واقعاً استفاده کردی، بالا یا پایین بکش.';

  @override
  String get workoutTourRepsTitle => 'تکرار را تنظیم کن';

  @override
  String get workoutTourRepsBody =>
      'تعداد تکرارهای انجام‌شده را با کشیدن انتخاب کن.';

  @override
  String get workoutTourCompleteTitle => 'ثبت ست';

  @override
  String get workoutTourCompleteBody =>
      'این مقادیر را ذخیره کن و به ست یا استراحت بعدی برو.';

  @override
  String get workoutTourSkipTitle => 'رد کردن ست یا حرکت';

  @override
  String get workoutTourSkipBody =>
      'برای رد کردن این ست بزن؛ برای رد کردن کل حرکت کمی نگه دار.';

  @override
  String get workoutTourProgressTitle => 'پیشرفت تمرین';

  @override
  String get workoutTourProgressBody =>
      'این خط نشان می‌دهد چه مقدار از ست‌ها و مرحله‌های برنامه را انجام داده‌ای.';

  @override
  String get loadError => 'اطلاعات محلی باز نشد. دوباره تلاش کن.';

  @override
  String get saveError =>
      'ذخیره انجام نشد. آخرین اطلاعات ذخیره‌شده امن است؛ دوباره تلاش کن.';

  @override
  String get chooseWorkout => 'انتخاب تمرین';

  @override
  String get chooseWorkoutHint => 'این جلسه ترتیب برنامه را تغییر نمی‌دهد.';

  @override
  String exerciseCount(String count) {
    return '$count حرکت';
  }

  @override
  String sessionCount(String count) {
    return '$count جلسه';
  }

  @override
  String get nextWorkout => 'تمرین بعدی';

  @override
  String get readyToSave => 'آمادهٔ ذخیره';

  @override
  String get workoutInProgress => 'تمرین در حال اجرا';

  @override
  String workoutExerciseSetCount(String exercises, String sets) {
    return '$exercises حرکت · $sets ست';
  }

  @override
  String setsRecorded(String count) {
    return '$count ست ثبت شده · ذخیره‌شده روی دستگاه';
  }

  @override
  String get reviewAndSaveWorkout => 'بازبینی و ذخیره تمرین';

  @override
  String get resumeWorkout => 'ادامه تمرین';

  @override
  String get startWorkout => 'شروع تمرین';

  @override
  String get skipWorkout => 'رد کردن تمرین';

  @override
  String get chooseAnother => 'انتخاب تمرین دیگر';

  @override
  String get yourRoutineYourPace => 'برنامهٔ تو، سرعت تو';

  @override
  String get bringRoutine => 'برنامه تمرینی‌ات را\nوارد Gimy کن';

  @override
  String get onboardingIntroTitle => 'برنامه تمرینی خودت را وارد کن';

  @override
  String get onboardingIntroBody =>
      'Gimy برایت برنامه نمی‌سازد. برنامه‌ای که الان با آن تمرین می‌کنی را وارد کن تا Gimy به‌ترتیب همراهی‌ات کند و همه ست‌ها را ثبت کند.';

  @override
  String get getStarted => 'شروع';

  @override
  String get workoutCountTitle => 'برنامه‌ات چند تمرین مختلف دارد؟';

  @override
  String get workoutCountHelper =>
      'مثلاً ۴ ← پا، سینه، پشت، سرشانه. به همین ترتیب تکرار می‌شوند.';

  @override
  String get workoutsInRoutine => 'تعداد تمرین‌های برنامه';

  @override
  String get setupRoutine => 'تنظیم برنامه تمرینی';

  @override
  String workoutProgress(String current, String total) {
    return 'تمرین $current از $total';
  }

  @override
  String get finishSetup => 'پایان تنظیمات';

  @override
  String get saveNextWorkout => 'ذخیره و تمرین بعدی';

  @override
  String get addExercise => 'افزودن حرکت';

  @override
  String get editExercise => 'ویرایش حرکت';

  @override
  String editField(String field) {
    return 'ویرایش $field';
  }

  @override
  String get exerciseName => 'نام حرکت';

  @override
  String get exerciseNameHint => 'مثلاً پرس سینه با دمبل';

  @override
  String get enterExerciseName => 'نام حرکت را وارد کن.';

  @override
  String get defaultSets => 'تعداد ست پیش‌فرض';

  @override
  String get defaultSetsHint => 'تعداد دفعات اجرای حرکت در این تمرین';

  @override
  String get defaultReps => 'تکرار پیش‌فرض';

  @override
  String get defaultRepsHint => 'تعداد تکرار پیشنهادی برای هر ست';

  @override
  String get defaultWeightKg => 'وزن پیش‌فرض (کیلوگرم)';

  @override
  String get kilogramUnit => 'کیلوگرم';

  @override
  String get firstSetWeightKg => 'وزن ست اول (کیلوگرم)';

  @override
  String get weightRangeHint => '۰ تا ۵۰۰ کیلوگرم، با گام ۰٫۵';

  @override
  String integerRangeError(String min, String max) {
    return 'عددی بین $min تا $max وارد کن.';
  }

  @override
  String get weightRangeError => 'وزن باید بین ۰ تا ۵۰۰ و با گام ۰٫۵ باشد.';

  @override
  String get setOptions => 'گزینه‌های پیشرفته';

  @override
  String get advancedOptionsHint =>
      'سوپرست، دراپ‌ست و الگوی وزن هرمی را در صورت نیاز تنظیم کن.';

  @override
  String get exerciseInformationTitle => 'اطلاعات حرکت';

  @override
  String get exerciseInformationHint =>
      'نامی روشن و قابل تشخیص برای حرکت وارد کن.';

  @override
  String get exerciseParametersTitle => 'پارامترهای حرکت';

  @override
  String get exerciseParametersHint =>
      'مقادیر این بخش با نوع حرکت انتخاب‌شده هماهنگ می‌شوند.';

  @override
  String get exerciseTypeLabel => 'نوع حرکت';

  @override
  String get exerciseTypeStandard => 'ست و تکرار و وزن';

  @override
  String get exerciseTypeStandardHint =>
      'برای حرکت‌های قدرتی؛ تعداد ست، تکرار و وزن هر ست ثبت می‌شود.';

  @override
  String get exerciseTypeSetsAndDuration => 'بر حسب زمان و ست';

  @override
  String get exerciseTypeSetsAndDurationHint =>
      'برای هر ست یک زمان هدف جداگانه در نظر گرفته می‌شود.';

  @override
  String get exerciseTypeDurationOnly => 'بر حسب زمان';

  @override
  String get exerciseTypeDurationOnlyHint =>
      'حرکت یک‌بار و بر اساس زمان کل اجرا می‌شود.';

  @override
  String get durationPerSet => 'زمان هر ست';

  @override
  String get totalDuration => 'زمان کل';

  @override
  String get minutes => 'دقیقه';

  @override
  String get seconds => 'ثانیه';

  @override
  String get minutesInputError => 'دقیقه باید عدد صحیح و صفر یا بیشتر باشد.';

  @override
  String get secondsInputError => 'ثانیه باید عدد صحیح بین ۰ تا ۵۹ باشد.';

  @override
  String get durationPartsInputError =>
      'زمان باید بین ۱ ثانیه تا ۲۴ ساعت باشد.';

  @override
  String get durationInputHint =>
      'فرمت دقیقه:ثانیه یا ساعت:دقیقه:ثانیه، از ۰۰:۰۱ تا ۲۴:۰۰:۰۰';

  @override
  String get durationInputError => 'زمانی از ۰۰:۰۱ تا ۲۴:۰۰:۰۰ وارد کن.';

  @override
  String get addToSuperset => 'افزودن به سوپرست';

  @override
  String get superSetToggle => 'سوپرست';

  @override
  String get superSetName => 'نام سوپرست';

  @override
  String get superSetNameHint => 'مثلاً سوپرست سینه';

  @override
  String get enterSuperSetName => 'نام سوپرست را وارد کن.';

  @override
  String get defaultSuperSetName => 'سوپرست';

  @override
  String get reduceSuperSetTitle => 'حرکت‌های تکمیل‌شده حذف شوند؟';

  @override
  String get reduceSuperSetBody =>
      'با کم‌کردن تعداد حرکت‌ها، اطلاعات فرم‌های حذف‌شده از بین می‌رود.';

  @override
  String get howManyExercises => 'چند حرکت؟';

  @override
  String get superSetCountHint =>
      'ابتدا تعداد حرکت‌های سوپرست را بین ۲ تا ۵ انتخاب کن؛ در مرحله بعد فرم هر حرکت نمایش داده می‌شود.';

  @override
  String exerciseOfGroup(String current, String total) {
    return 'حرکت $current از $total';
  }

  @override
  String get exerciseNamePending => 'این حرکت را نام‌گذاری کن';

  @override
  String superSetMemberCount(String count) {
    return '$count حرکت پشت سر هم';
  }

  @override
  String get supersetGroup => 'گروه سوپرست';

  @override
  String get createNewSuperset => 'ساخت سوپرست جدید';

  @override
  String get currentSuperset => 'سوپرست فعلی';

  @override
  String get dropSet => 'دراپ‌ست';

  @override
  String get numberOfDrops => 'تعداد کاهش وزن';

  @override
  String get dropCountHint => 'یک مرحلهٔ اولیه + کاهش‌ها (حداکثر ۱۰)';

  @override
  String get pyramidWeight => 'وزن هرمی';

  @override
  String get pyramidHint =>
      'وزن هر ست از وزن واقعی ست قبلی و اختلاف الگوی برنامه محاسبه می‌شود';

  @override
  String get pyramidTemplatesHint =>
      'وزن ست اول را اینجا وارد کن؛ وزن ست‌های بعدی خودکار محاسبه می‌شود و هر مقدار قابل ویرایش است.';

  @override
  String get reusedStageDefaults =>
      'مقادیر این مراحل برای همهٔ ست‌ها استفاده می‌شود.';

  @override
  String setDefaults(String number) {
    return 'مقادیر پیش‌فرض ست $number';
  }

  @override
  String get stageDefaults => 'مقادیر پیش‌فرض مراحل';

  @override
  String get initialStage => 'مرحلهٔ اولیه';

  @override
  String dropNumber(String number) {
    return 'کاهش $number';
  }

  @override
  String get weightKg => 'وزن (کیلوگرم)';

  @override
  String get reps => 'تکرار';

  @override
  String get cancel => 'انصراف';

  @override
  String get saveExercise => 'ذخیره حرکت';

  @override
  String get editWorkout => 'ویرایش تمرین';

  @override
  String get saveWorkout => 'ذخیره تمرین';

  @override
  String get addAtLeastOneExercise => 'حداقل یک حرکت اضافه کن.';

  @override
  String setsRepsWeight(
    String sets,
    String reps,
    String weight,
    String options,
  ) {
    return '$sets ست × $reps تکرار · $weight کیلوگرم$options';
  }

  @override
  String setsDurationSummary(String sets, String duration) {
    return '$sets ست × $duration';
  }

  @override
  String totalDurationSummary(String duration) {
    return 'کل · $duration';
  }

  @override
  String get dropSetSuffix => ' · دراپ‌ست';

  @override
  String get pyramidSuffix => ' · هرمی';

  @override
  String exerciseOptions(String name) {
    return 'گزینه‌های $name';
  }

  @override
  String orderedName(String number, String name) {
    return '$number. $name';
  }

  @override
  String get moveUpSuperset => 'انتقال به بالای سوپرست';

  @override
  String get moveDownSuperset => 'انتقال به پایین سوپرست';

  @override
  String get deleteExercise => 'حذف حرکت';

  @override
  String get workoutName => 'نام تمرین';

  @override
  String get workoutNameHint => 'مثلاً روز پا';

  @override
  String get enterWorkoutName => 'نام تمرین را وارد کن.';

  @override
  String get exercisesDrag => 'حرکت‌ها · برای جابه‌جایی بکش';

  @override
  String get addFirstExercise => 'اولین حرکت را اضافه کن.';

  @override
  String supersetNumber(String number) {
    return 'سوپرست $number';
  }

  @override
  String get supersetRoundHint => 'حرکت‌ها در هر دور پشت سر هم اجرا می‌شوند';

  @override
  String get saving => 'در حال ذخیره…';

  @override
  String get newWorkout => 'تمرین جدید';

  @override
  String get trainingProgram => 'برنامه تمرینی';

  @override
  String get trainingPrograms => 'برنامه‌های تمرینی';

  @override
  String get trainingProgramsHint =>
      'برنامه فعال در خانه و شروع تمرین استفاده می‌شود. هر برنامه ترتیب مستقل خودش را حفظ می‌کند.';

  @override
  String get newProgram => 'برنامه جدید';

  @override
  String get programName => 'نام برنامه';

  @override
  String get programNameHint => 'مثلاً برنامه افزایش حجم';

  @override
  String get enterProgramName => 'نام برنامه را وارد کن.';

  @override
  String get programNameTooLong => 'نام برنامه باید حداکثر ۶۰ کاراکتر باشد.';

  @override
  String get duplicateProgramName => 'برنامه‌ای با این نام وجود دارد.';

  @override
  String get createProgram => 'ساخت برنامه';

  @override
  String get renameProgram => 'تغییر نام برنامه';

  @override
  String get activateProgram => 'فعال‌کردن این برنامه';

  @override
  String get archiveProgram => 'آرشیو برنامه';

  @override
  String get restoreProgram => 'بازیابی برنامه';

  @override
  String get activeProgram => 'فعال';

  @override
  String get archivedProgram => 'آرشیوشده';

  @override
  String get archivedPrograms => 'برنامه‌های آرشیوشده';

  @override
  String get noArchivedPrograms => 'برنامه آرشیوشده‌ای ندارید.';

  @override
  String programsSummary(Object count, Object name) {
    return '$count برنامه · برنامه فعال: $name';
  }

  @override
  String programWorkoutSummary(Object count, Object name) {
    return '$count تمرین · بعدی: $name';
  }

  @override
  String programUpdatedAt(Object date) {
    return 'آخرین تغییر: $date';
  }

  @override
  String get emptyProgramSummary => 'هنوز تمرینی در این برنامه نیست.';

  @override
  String get programCreated => 'برنامه با موفقیت ساخته شد.';

  @override
  String get programRenamed => 'نام برنامه تغییر کرد.';

  @override
  String get programActivated => 'برنامه فعال تغییر کرد.';

  @override
  String get programArchived => 'برنامه آرشیو شد و داده‌هایش محفوظ ماند.';

  @override
  String get programRestored => 'برنامه بازیابی شد.';

  @override
  String get programActionFailed =>
      'انجام این تغییر ممکن نبود. دوباره تلاش کن.';

  @override
  String programOptions(Object name) {
    return 'گزینه‌های $name';
  }

  @override
  String archiveProgramTitle(Object name) {
    return 'برنامه «$name» آرشیو شود؟';
  }

  @override
  String get archiveProgramBody =>
      'تمرین‌ها و تاریخچه حذف نمی‌شوند و بعداً می‌توانی برنامه را بازیابی کنی.';

  @override
  String get activeProgramArchiveBlocked =>
      'ابتدا برنامه دیگری را فعال کن؛ برنامه فعال قابل آرشیو نیست.';

  @override
  String get activeSessionProgramGuard =>
      'یک تمرین در حال اجراست. ابتدا آن را تمام یا لغو کن، سپس برنامه را تغییر بده.';

  @override
  String get goToActiveWorkout => 'رفتن به تمرین فعال';

  @override
  String get emptyActiveProgramTitle => 'برنامه فعال خالی است';

  @override
  String get emptyActiveProgramBody =>
      'اولین تمرین این برنامه را اضافه کن تا در خانه آماده اجرا باشد.';

  @override
  String get editActiveProgram => 'ویرایش تمرین‌های برنامه';

  @override
  String get restoreNameConflict =>
      'پیش از بازیابی، نامی انتخاب کن که با برنامه‌های فعلی تکراری نباشد.';

  @override
  String programCardSemantic(Object count, Object name, Object status) {
    return 'برنامه $name، $status، $count تمرین';
  }

  @override
  String get programReorderHint =>
      'برای تنظیم ترتیب بکش. برای ویرایش حرکت‌ها روی تمرین بزن.';

  @override
  String deleteWorkout(String name) {
    return 'حذف $name';
  }

  @override
  String get addWorkout => 'افزودن تمرین';

  @override
  String get saveProgram => 'ذخیره برنامه';

  @override
  String get workoutSaved => 'تمرین با موفقیت ذخیره شد.';

  @override
  String get programEmptyTitle => 'هنوز تمرینی در برنامه نیست';

  @override
  String get programEmptyBody =>
      'با دکمه «افزودن تمرین» اولین تمرین برنامه را بساز.';

  @override
  String get discardChangesTitle => 'تغییرات ذخیره نشده‌اند. خارج می‌شوی؟';

  @override
  String get discardChangesBody => 'اگر خارج شوی، ویرایش‌ها از بین می‌روند.';

  @override
  String get discard => 'خروج بدون ذخیره';

  @override
  String get keepEditing => 'ادامه ویرایش';

  @override
  String get makeItYours => 'شخصی‌سازی';

  @override
  String get training => 'تمرین';

  @override
  String get finishActiveToEdit => 'برای ویرایش، تمرین فعال را تمام کن.';

  @override
  String programSummary(String count) {
    return '$count تمرین · ویرایش نام، ترتیب و ست‌ها';
  }

  @override
  String get language => 'زبان';

  @override
  String get chooseLanguage => 'زبانت را انتخاب کن';

  @override
  String get replayTutorial => 'نمایش دوباره راهنما';

  @override
  String get replayTutorialHint =>
      'راهنمای خانه و ثبت تمرین را دوباره نشان بده.';

  @override
  String get tutorialReset => 'راهنماها دوباره نمایش داده می‌شوند.';

  @override
  String get english => 'English';

  @override
  String get persian => 'فارسی';

  @override
  String get recovery => 'ریکاوری';

  @override
  String get restBetweenSets => 'استراحت بین ست‌ها';

  @override
  String get restHint => 'بعد از هر ست کمی نفس تازه کن.';

  @override
  String get defaultRestDuration => 'زمان پیش‌فرض استراحت';

  @override
  String get offlineDescription =>
      'برنامه و جلسه‌ها روی همین دستگاه می‌مانند.\nنسخه ۲٫۵٫۰ · آفلاین';

  @override
  String get restDuration => 'زمان استراحت';

  @override
  String get customDuration => 'زمان دلخواه';

  @override
  String get timeSeparator => ':';

  @override
  String get customDurationSeconds => 'زمان دلخواه (ثانیه)';

  @override
  String get durationRangeError => 'زمانی بین ۰۰:۰۵ تا ۱۰:۰۰ انتخاب کن.';

  @override
  String get save => 'ذخیره';

  @override
  String get yourTrainingLog => 'گزارش تمرین‌های تو';

  @override
  String get historyEmpty =>
      'اولین جلسه، شروع مسیر توست.\nتمرین‌های کامل‌شده اینجا نمایش داده می‌شوند.';

  @override
  String get historyStatusCompleted => 'انجام‌شده';

  @override
  String get historyStatusDeferred => 'معوق';

  @override
  String get historyStatusIncomplete => 'ناتمام';

  @override
  String historySummary(String date, String time, String minutes, String sets) {
    return '$date · $time\n$minutes دقیقه · $sets ست';
  }

  @override
  String get sessionDetails => 'جزئیات جلسه';

  @override
  String get sessionActions => 'گزینه‌های جلسه';

  @override
  String get editSession => 'ویرایش جلسه';

  @override
  String get editingCompletedSession => 'ویرایش جلسه تکمیل‌شده';

  @override
  String get editSetValues => 'ویرایش مقادیر ست';

  @override
  String get editActualDuration => 'ویرایش زمان واقعی';

  @override
  String get deleteSession => 'حذف جلسه';

  @override
  String get deleteSessionTitle => 'این جلسه حذف شود؟';

  @override
  String deleteSessionBody(String workout, String date) {
    return 'جلسهٔ $workout در $date حذف شود؟ این کار قابل بازگشت نیست.';
  }

  @override
  String get sessionDeleted => 'جلسه حذف شد.';

  @override
  String get completedReadOnly => 'تکمیل‌شده · فقط خواندنی';

  @override
  String historyDetailSummary(
    String date,
    String time,
    String minutes,
    String finished,
  ) {
    return '$date · $time\n$minutes دقیقه · پایان $finished';
  }

  @override
  String get superset => 'سوپرست';

  @override
  String get remainingExerciseSkipped => 'ادامهٔ حرکت رد شد';

  @override
  String setNumber(String number) {
    return 'ست $number';
  }

  @override
  String get skipped => 'رد شد';

  @override
  String stageResult(String weight, String reps) {
    return '$weight کیلوگرم × $reps';
  }

  @override
  String timedSetResult(String actual, String target, String early) {
    return '$actual / $target$early';
  }

  @override
  String timedSetHistoryLine(
    String number,
    String actual,
    String target,
    String early,
  ) {
    return 'ست $number — $actual / $target$early';
  }

  @override
  String get earlySuffix => ' · زودتر';

  @override
  String get progressEmpty =>
      'پیشرفتت از اینجا شروع می‌شود\n\nچند تمرین را کامل کن تا Gimy فعالیت و پیشرفتت را نشان دهد.';

  @override
  String get performance => 'عملکرد';

  @override
  String get workouts => 'تمرین‌ها';

  @override
  String get thisWeek => 'این هفته';

  @override
  String get totalSets => 'مجموع ست‌ها';

  @override
  String get trainingTime => 'زمان تمرین';

  @override
  String hoursMinutes(String hours, String minutes) {
    return '$hours ساعت و $minutes دقیقه';
  }

  @override
  String get recentWorkouts => 'تمرین‌های اخیر';

  @override
  String recentWorkoutSummary(String sets, String date) {
    return '$sets ست · $date';
  }

  @override
  String get saveReturnHome => 'ذخیره و بازگشت به خانه';

  @override
  String setProgress(String done, String total) {
    return '$done / $total ست';
  }

  @override
  String supersetRound(String superset, String round) {
    return 'سوپرست $superset · دور $round';
  }

  @override
  String superSetBanner(String name, String current, String total) {
    return 'سوپرست: $name · حرکت $current/$total';
  }

  @override
  String get set => 'ست';

  @override
  String fraction(String current, String total) {
    return '$current / $total';
  }

  @override
  String stageOf(String current, String total) {
    return 'مرحله $current از $total';
  }

  @override
  String get exerciseSkipped => 'حرکت رد شد';

  @override
  String get takeABreath => 'کمی نفس تازه کن';

  @override
  String get nextSetReady => 'هر وقت آماده‌ای، ست بعدی منتظر توست.';

  @override
  String upNextSet(String exercise, String setNumber, String totalSets) {
    return 'بعدی: $exercise — ست $setNumber از $totalSets';
  }

  @override
  String upNextExercise(String exercise) {
    return 'بعدی: $exercise';
  }

  @override
  String upNextSuperset(String superset, String exercise) {
    return 'بعدی: $superset ← $exercise';
  }

  @override
  String get lastExerciseAlmostDone =>
      'آخرین حرکت تموم شد — داری به پایان می‌رسی!';

  @override
  String get restOverNotificationTitle => 'استراحت تموم شد';

  @override
  String readyForExerciseNotificationBody(String exercise) {
    return 'آماده‌ای برای $exercise؟';
  }

  @override
  String get finishStrongNotificationBody => 'محکم ادامه بده!';

  @override
  String get addThirtySeconds => '+۳۰ ثانیه';

  @override
  String get skipRest => 'رد کردن استراحت';

  @override
  String get sessionSummary => 'خلاصه جلسه';

  @override
  String get returnHome => 'بازگشت به خانه';

  @override
  String get workoutComplete => 'تمرین\nتمام شد.';

  @override
  String get duration => 'مدت زمان';

  @override
  String get completedExercises => 'حرکت‌های کامل‌شده';

  @override
  String get completedSets => 'ست‌های کامل‌شده';

  @override
  String get skippedSets => 'ست‌های ردشده';

  @override
  String get skippedExercises => 'حرکت‌های ردشده';

  @override
  String get finishAndSave => 'پایان و ذخیره';

  @override
  String get weight => 'وزن';

  @override
  String get kilogramsShort => 'کیلوگرم';

  @override
  String get repsLabel => 'تکرار';

  @override
  String get repetitions => 'تکرار';

  @override
  String get elapsedTime => 'زمان سپری‌شده';

  @override
  String get timeRemaining => 'زمان باقی‌مانده';

  @override
  String targetDuration(String duration) {
    return 'هدف $duration';
  }

  @override
  String get startTimer => 'شروع';

  @override
  String get completeTimedExercise => 'پایان';

  @override
  String get completeStage => 'ثبت مرحله';

  @override
  String get completeSet => 'ثبت ست';

  @override
  String get skipStage => 'رد کردن مرحله';

  @override
  String get skipSet => 'رد کردن ست';

  @override
  String get sendItNext => 'به تعویق انداختن';

  @override
  String get goToNextExercise => 'به تعویق انداختن';

  @override
  String get goNextExerciseWarning =>
      'این حرکت فقط یک جایگاه به سمت انتهای صف جابه‌جا می‌شود. تمام ست‌ها، تکرارها و وزن‌های ثبت‌شده حفظ می‌شوند.';

  @override
  String get goNextSupersetWarning =>
      'این سوپرست به‌صورت یک بلوک، فقط یک جایگاه به سمت انتهای صف جابه‌جا می‌شود و همه داده‌های ثبت‌شده حفظ می‌شوند.';

  @override
  String get postponeUnavailableLast =>
      'این حرکت آخر صف است و امکان تعویق ندارد.';

  @override
  String get exercisePostponed => 'تمرین یک جایگاه جابه‌جا و معوق شد.';

  @override
  String get skipHintStage =>
      'برای رد کردن مرحله بزن · برای رد کردن حرکت نگه دار';

  @override
  String get skipHintSet => 'برای رد کردن ست بزن · برای رد کردن حرکت نگه دار';

  @override
  String holdToSkipExercise(String label) {
    return '$label. برای رد کردن حرکت نگه دار.';
  }

  @override
  String get jalaliMonth1 => 'فروردین';

  @override
  String get jalaliMonth2 => 'اردیبهشت';

  @override
  String get jalaliMonth3 => 'خرداد';

  @override
  String get jalaliMonth4 => 'تیر';

  @override
  String get jalaliMonth5 => 'مرداد';

  @override
  String get jalaliMonth6 => 'شهریور';

  @override
  String get jalaliMonth7 => 'مهر';

  @override
  String get jalaliMonth8 => 'آبان';

  @override
  String get jalaliMonth9 => 'آذر';

  @override
  String get jalaliMonth10 => 'دی';

  @override
  String get jalaliMonth11 => 'بهمن';

  @override
  String get jalaliMonth12 => 'اسفند';

  @override
  String get statsOverview => 'نمای کلی تمرین';

  @override
  String get statsEmpty =>
      'اولین تمرینت را کامل کن تا آمارت اینجا نمایش داده شود.';

  @override
  String get totalWorkoutsCompleted => 'مجموع تمرین‌ها';

  @override
  String get thisMonth => 'این ماه';

  @override
  String get weeklyStreak => 'تداوم هفتگی';

  @override
  String get totalTrainingTime => 'کل زمان تمرین';

  @override
  String get averageWorkoutDuration => 'میانگین زمان تمرین';

  @override
  String get totalVolumeLifted => 'مجموع حجم تمرین';

  @override
  String get completionRate => 'نرخ تکمیل';

  @override
  String get plannedSets => 'ست‌های برنامه';

  @override
  String get weeklyActivity => '۸ هفته اخیر';

  @override
  String get personalBests => 'رکوردهای شخصی';

  @override
  String get noPersonalBests =>
      'با ثبت یک ست وزنه‌دار، اولین رکوردت ساخته می‌شود.';

  @override
  String volumeValue(String weight) {
    return '$weight کیلوگرم';
  }

  @override
  String percentValue(String percent) {
    return '$percent٪';
  }

  @override
  String personalBestValue(String weight, String reps) {
    return '$weight کیلوگرم × $reps';
  }

  @override
  String weekActivitySummary(String date, String count) {
    return 'هفتهٔ $date: $count تمرین';
  }

  @override
  String get backupActions => 'خروجی و ورودی CSV';

  @override
  String get transferData => 'اشتراک و انتقال';

  @override
  String get transferDataHint =>
      'فایل CSV را برای انتقال امن داده‌ها خروجی بگیر یا وارد کن.';

  @override
  String get exportData => 'خروجی گرفتن';

  @override
  String get importData => 'وارد کردن';

  @override
  String get exportPlan => 'خروجی برنامه‌های تمرینی';

  @override
  String get importPlan => 'وارد کردن برنامه‌های تمرینی';

  @override
  String get exportHistory => 'خروجی تاریخچه';

  @override
  String get importHistory => 'وارد کردن تاریخچه';

  @override
  String get exportBackup => 'خروجی CSV';

  @override
  String get importBackup => 'ورود CSV یا پشتیبان قدیمی';

  @override
  String get backupExported => 'فایل CSV با موفقیت ذخیره شد.';

  @override
  String get backupFileError => 'بازکردن یا ذخیره فایل پشتیبان ممکن نبود.';

  @override
  String get backupInvalid => 'این فایل، پشتیبان معتبر Gimy نیست.';

  @override
  String get backupNewerVersion =>
      'این پشتیبان با نسخه جدیدتری از Gimy ساخته شده است.';

  @override
  String get backupDuplicateIds =>
      'فایل پشتیبان رکورد تکراری دارد و ورود امن آن ممکن نیست.';

  @override
  String get backupTooLarge =>
      'حجم این فایل پشتیبان برای ورود بیش از حد زیاد است.';

  @override
  String get backupEmpty =>
      'این پشتیبان معتبر است، اما هیچ رکورد قابل ورودی ندارد.';

  @override
  String get backupScopeInvalid =>
      'محدوده اعلام‌شده پشتیبان با داده‌های آن هماهنگ نیست.';

  @override
  String get csvHeadersInvalid =>
      'ستون‌های الزامی فایل CSV کامل یا معتبر نیستند.';

  @override
  String csvRowInvalid(String row, String reason) {
    return 'ردیف $row فایل CSV نامعتبر است: $reason';
  }

  @override
  String get csvValueInvalid =>
      'مقدار یکی از ستون‌های الزامی قابل خواندن نیست.';

  @override
  String get finishActiveToImport =>
      'پیش از ورود پشتیبان، تمرین فعال را تمام کن.';

  @override
  String get planOnly => 'فقط برنامه';

  @override
  String get historyOnly => 'فقط تاریخچه';

  @override
  String get planAndHistory => 'برنامه و تاریخچه';

  @override
  String get chooseExportScope => 'نوع CSV خروجی را انتخاب کن';

  @override
  String get importGuideTitle => 'پیش از ورود فایل';

  @override
  String get importGuideBody =>
      'یک فایل CSV برنامه‌ها یا تاریخچه انتخاب کن. فایل باید UTF-8 و دارای هدرهای فارسی خروجی Gimy باشد. فایل‌های JSON و CSV نسخه‌های قبلی نیز خودکار پشتیبانی می‌شوند.';

  @override
  String get importFieldsGuide =>
      'مقادیر دارای ویرگول یا خط جدید باید داخل کوتیشن دوتایی باشند. هنگام خطا، شماره ردیف نامعتبر نمایش داده می‌شود.';

  @override
  String get structurePreview => 'نمای کوتاه ساختار';

  @override
  String get fullExample => 'نمایش نمونه کامل معتبر';

  @override
  String get saveExample => 'ذخیره نمونه CSV';

  @override
  String get chooseBackupFile => 'انتخاب فایل CSV یا JSON';

  @override
  String get sampleBackupLabel => 'فقط نمونه — بدون اطلاعات کاربر';

  @override
  String get backupScopeLabel => 'محدوده';

  @override
  String get backupFormatVersionLabel => 'نسخه قرارداد پشتیبان';

  @override
  String get backupAppVersionLabel => 'نسخه برنامه سازنده';

  @override
  String get backupExportedAtLabel => 'زمان خروجی (UTC)';

  @override
  String get backupWorkoutCountLabel => 'تمرین‌ها';

  @override
  String get backupProgramCountLabel => 'برنامه‌ها';

  @override
  String get backupExerciseCountLabel => 'حرکت‌ها';

  @override
  String get backupSessionCountLabel => 'جلسه‌های تاریخچه';

  @override
  String get backupFileSizeLabel => 'حجم فایل';

  @override
  String get backupWarnings => 'هشدارها';

  @override
  String get mergeWarning =>
      'تعارض شناسه به‌صورت رکورد تازه وارد می‌شود. ورود تکراری رکوردهای متعارض و تغییرکرده می‌تواند نسخه تکراری بسازد.';

  @override
  String get legacyBackupWarning =>
      'این فایل یک پشتیبان ترکیبی قدیمی و سازگار است.';

  @override
  String get replacePlanBody =>
      'همه برنامه‌های تمرینی فعلی جایگزین می‌شوند. تاریخچه و تنظیمات دستگاه حفظ می‌شوند و برنامه فعال از فایل ورودی انتخاب می‌شود.';

  @override
  String get replaceHistoryBody =>
      'تاریخچه فعلی جایگزین می‌شود. برنامه، چرخش و تنظیمات حفظ می‌شوند.';

  @override
  String get replaceAllBody =>
      'برنامه و تاریخچه فعلی جایگزین می‌شوند. تنظیمات حفظ می‌شوند.';

  @override
  String get importBackupTitle => 'ورود فایل پشتیبان';

  @override
  String importBackupPreview(String workouts, String sessions) {
    return 'این فایل شامل $workouts تمرین و $sessions جلسه تکمیل‌شده است. ادغام، داده‌های فعلی را نگه می‌دارد؛ جایگزینی، برنامه و تاریخچه را بازنویسی می‌کند.';
  }

  @override
  String get mergeBackup => 'ادغام';

  @override
  String get addBackup => 'افزودن';

  @override
  String get replaceBackup => 'جایگزینی';

  @override
  String get replaceBackupTitle => 'برنامه و تاریخچه جایگزین شوند؟';

  @override
  String get replaceBackupBody =>
      'برنامه و تاریخچه فعلی جایگزین می‌شوند. تنظیمات تغییری نمی‌کنند و Gimy ابتدا یک پشتیبان ایمنی محلی می‌سازد.';

  @override
  String backupImported(String workouts, String sessions, String skipped) {
    return '$workouts تمرین و $sessions جلسه وارد شد؛ $skipped مورد دقیقاً تکراری رد شد.';
  }
}
