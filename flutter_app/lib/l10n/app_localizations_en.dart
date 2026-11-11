// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Gimy';

  @override
  String get brandName => 'gimy';

  @override
  String get creatorCredit => 'A.H and M.S';

  @override
  String get retry => 'Retry';

  @override
  String get home => 'Home';

  @override
  String get history => 'History';

  @override
  String get insights => 'Insights';

  @override
  String get stats => 'Stats';

  @override
  String get settings => 'Settings';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get done => 'Done';

  @override
  String get skipTutorial => 'Skip tutorial';

  @override
  String tutorialStep(String current, String total) {
    return '$current of $total';
  }

  @override
  String get homeTourNextTitle => 'Your next workout';

  @override
  String get homeTourNextBody =>
      'Gimy follows your program in order and keeps the next workout ready here.';

  @override
  String get homeTourStartTitle => 'Start workout';

  @override
  String get homeTourStartBody =>
      'Open the set logger and begin the workout shown above.';

  @override
  String get homeTourSkipTitle => 'Skip this workout';

  @override
  String get homeTourSkipBody =>
      'Move to the next workout in your rotation without logging a session.';

  @override
  String get homeTourChooseTitle => 'Choose another workout';

  @override
  String get homeTourChooseBody =>
      'Train a different workout without changing your program order.';

  @override
  String get homeTourHistoryTitle => 'History';

  @override
  String get homeTourHistoryBody =>
      'Review completed workouts and every recorded set.';

  @override
  String get homeTourStatsTitle => 'Stats';

  @override
  String get homeTourStatsBody =>
      'See your training totals, streak, volume and personal bests.';

  @override
  String get homeTourSettingsTitle => 'Settings';

  @override
  String get homeTourSettingsBody =>
      'Edit your program, rest timer, language and tutorials here.';

  @override
  String get workoutTourWeightTitle => 'Set the weight';

  @override
  String get workoutTourWeightBody =>
      'Swipe up or down to choose the weight you actually used.';

  @override
  String get workoutTourRepsTitle => 'Set the reps';

  @override
  String get workoutTourRepsBody =>
      'Swipe to record the repetitions you completed.';

  @override
  String get workoutTourCompleteTitle => 'Complete the set';

  @override
  String get workoutTourCompleteBody =>
      'Save these values and move to the next set or rest period.';

  @override
  String get workoutTourSkipTitle => 'Skip a set or exercise';

  @override
  String get workoutTourSkipBody =>
      'Tap to skip this set. Hold for a moment to skip the whole exercise.';

  @override
  String get workoutTourProgressTitle => 'Workout progress';

  @override
  String get workoutTourProgressBody =>
      'This line shows how far you are through all planned sets and stages.';

  @override
  String get loadError => 'Could not open your local data. Please retry.';

  @override
  String get saveError =>
      'Could not save. Your last saved progress is safe. Please retry.';

  @override
  String get chooseWorkout => 'Choose a workout';

  @override
  String get chooseWorkoutHint => 'This session won’t change your rotation.';

  @override
  String exerciseCount(String count) {
    return '$count exercises';
  }

  @override
  String sessionCount(String count) {
    return '$count sessions';
  }

  @override
  String get nextWorkout => 'NEXT WORKOUT';

  @override
  String get readyToSave => 'READY TO SAVE';

  @override
  String get workoutInProgress => 'WORKOUT IN PROGRESS';

  @override
  String workoutExerciseSetCount(String exercises, String sets) {
    return '$exercises exercises · $sets sets';
  }

  @override
  String setsRecorded(String count) {
    return '$count sets recorded · saved on this device';
  }

  @override
  String get reviewAndSaveWorkout => 'Review & save workout';

  @override
  String get resumeWorkout => 'Resume workout';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get skipWorkout => 'Skip workout';

  @override
  String get chooseAnother => 'Choose another';

  @override
  String get yourRoutineYourPace => 'YOUR ROUTINE, YOUR PACE';

  @override
  String get bringRoutine => 'Bring your workout\nroutine into Gimy';

  @override
  String get onboardingIntroTitle => 'Enter your own program';

  @override
  String get onboardingIntroBody =>
      'Gimy doesn\'t create a plan for you. Add the workout program you already follow, and Gimy will guide you through it in order and log every set.';

  @override
  String get getStarted => 'Get started';

  @override
  String get workoutCountTitle =>
      'How many different workouts are in your program?';

  @override
  String get workoutCountHelper =>
      'Example: 4 → Leg, Chest, Back, Shoulder. They repeat in this order.';

  @override
  String get workoutsInRoutine => 'WORKOUTS IN YOUR ROUTINE';

  @override
  String get setupRoutine => 'Set up my routine';

  @override
  String workoutProgress(String current, String total) {
    return 'Workout $current of $total';
  }

  @override
  String get finishSetup => 'Finish setup';

  @override
  String get saveNextWorkout => 'Save & next workout';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String editField(String field) {
    return 'Edit $field';
  }

  @override
  String get exerciseName => 'Exercise name';

  @override
  String get exerciseNameHint => 'e.g. Dumbbell bench press';

  @override
  String get enterExerciseName => 'Enter an exercise name.';

  @override
  String get defaultSets => 'Default sets';

  @override
  String get defaultSetsHint =>
      'How many times this exercise runs in the workout';

  @override
  String get defaultReps => 'Default reps';

  @override
  String get defaultRepsHint => 'Suggested repetitions for each set';

  @override
  String get defaultWeightKg => 'Default weight (kg)';

  @override
  String get kilogramUnit => 'kg';

  @override
  String get firstSetWeightKg => 'First set weight (kg)';

  @override
  String get weightRangeHint => '0–500 kg, in 0.5 kg steps';

  @override
  String integerRangeError(String min, String max) {
    return 'Enter $min–$max.';
  }

  @override
  String get weightRangeError => 'Use 0–500 kg, in 0.5 kg steps.';

  @override
  String get setOptions => 'Advanced Options';

  @override
  String get advancedOptionsHint =>
      'Configure supersets, drop sets and a pyramid weight pattern when needed.';

  @override
  String get exerciseInformationTitle => 'Exercise information';

  @override
  String get exerciseInformationHint =>
      'Enter a clear, recognizable name for this exercise.';

  @override
  String get exerciseParametersTitle => 'Exercise parameters';

  @override
  String get exerciseParametersHint =>
      'These values adapt to the selected exercise type.';

  @override
  String get exerciseTypeLabel => 'Exercise Type';

  @override
  String get exerciseTypeStandard => 'Sets, reps and weight';

  @override
  String get exerciseTypeStandardHint =>
      'For strength work; record sets, repetitions and weight for each set.';

  @override
  String get exerciseTypeSetsAndDuration => 'Time and sets';

  @override
  String get exerciseTypeSetsAndDurationHint =>
      'Each set has its own target duration.';

  @override
  String get exerciseTypeDurationOnly => 'Time based';

  @override
  String get exerciseTypeDurationOnlyHint =>
      'Run the exercise once against one total target duration.';

  @override
  String get durationPerSet => 'Duration per set';

  @override
  String get totalDuration => 'Total duration';

  @override
  String get minutes => 'MINUTES';

  @override
  String get seconds => 'SECONDS';

  @override
  String get minutesInputError =>
      'Minutes must be a whole number of zero or more.';

  @override
  String get secondsInputError =>
      'Seconds must be a whole number from 0 to 59.';

  @override
  String get durationPartsInputError =>
      'Duration must be from 1 second to 24 hours.';

  @override
  String get durationInputHint =>
      'Use mm:ss or hh:mm:ss, from 00:01 to 24:00:00';

  @override
  String get durationInputError => 'Enter a duration from 00:01 to 24:00:00.';

  @override
  String get addToSuperset => 'Add to Superset';

  @override
  String get superSetToggle => 'Super Set';

  @override
  String get superSetName => 'Super set name';

  @override
  String get superSetNameHint => 'e.g. Chest superset';

  @override
  String get enterSuperSetName => 'Enter a super set name.';

  @override
  String get defaultSuperSetName => 'Super set';

  @override
  String get reduceSuperSetTitle => 'Remove filled movements?';

  @override
  String get reduceSuperSetBody =>
      'Reducing the movement count will discard data entered in the removed forms.';

  @override
  String get howManyExercises => 'How many exercises?';

  @override
  String get superSetCountHint =>
      'First choose 2 to 5 exercises; each exercise form appears in the next step.';

  @override
  String exerciseOfGroup(String current, String total) {
    return 'Exercise $current of $total';
  }

  @override
  String get exerciseNamePending => 'Name this exercise';

  @override
  String superSetMemberCount(String count) {
    return '$count exercises performed back to back';
  }

  @override
  String get supersetGroup => 'Superset group';

  @override
  String get createNewSuperset => 'Create new superset';

  @override
  String get currentSuperset => 'Current superset';

  @override
  String get dropSet => 'Drop Set';

  @override
  String get numberOfDrops => 'Number of drops';

  @override
  String get dropCountHint => '1 initial stage + drops (up to 10)';

  @override
  String get pyramidWeight => 'Pyramid Weight';

  @override
  String get pyramidHint =>
      'Each set uses the previous actual weight plus the planned template difference';

  @override
  String get pyramidTemplatesHint =>
      'Enter the first-set weight here. Later weights are calculated automatically and remain editable.';

  @override
  String get reusedStageDefaults =>
      'These stage defaults are reused for every set.';

  @override
  String setDefaults(String number) {
    return 'Set $number defaults';
  }

  @override
  String get stageDefaults => 'Stage defaults';

  @override
  String get initialStage => 'Initial stage';

  @override
  String dropNumber(String number) {
    return 'Drop $number';
  }

  @override
  String get weightKg => 'Weight (kg)';

  @override
  String get reps => 'Reps';

  @override
  String get cancel => 'Cancel';

  @override
  String get saveExercise => 'Save exercise';

  @override
  String get editWorkout => 'Edit workout';

  @override
  String get saveWorkout => 'Save workout';

  @override
  String get addAtLeastOneExercise => 'Add at least one exercise.';

  @override
  String setsRepsWeight(
    String sets,
    String reps,
    String weight,
    String options,
  ) {
    return '$sets sets × $reps reps · $weight kg$options';
  }

  @override
  String setsDurationSummary(String sets, String duration) {
    return '$sets sets × $duration';
  }

  @override
  String totalDurationSummary(String duration) {
    return 'Total · $duration';
  }

  @override
  String get dropSetSuffix => ' · Drop set';

  @override
  String get pyramidSuffix => ' · Pyramid';

  @override
  String exerciseOptions(String name) {
    return 'Options for $name';
  }

  @override
  String orderedName(String number, String name) {
    return '$number. $name';
  }

  @override
  String get moveUpSuperset => 'Move up in superset';

  @override
  String get moveDownSuperset => 'Move down in superset';

  @override
  String get deleteExercise => 'Delete exercise';

  @override
  String get workoutName => 'Workout name';

  @override
  String get workoutNameHint => 'e.g. Leg day';

  @override
  String get enterWorkoutName => 'Enter a workout name.';

  @override
  String get exercisesDrag => 'EXERCISES · DRAG TO REORDER';

  @override
  String get addFirstExercise => 'Add your first exercise.';

  @override
  String supersetNumber(String number) {
    return 'Superset $number';
  }

  @override
  String get supersetRoundHint => 'Exercises run together each round';

  @override
  String get saving => 'Saving…';

  @override
  String get newWorkout => 'New workout';

  @override
  String get trainingProgram => 'Training program';

  @override
  String get trainingPrograms => 'Training programs';

  @override
  String get trainingProgramsHint =>
      'The active program is used on Home and when starting a workout. Each program keeps its own order.';

  @override
  String get newProgram => 'New program';

  @override
  String get programName => 'Program name';

  @override
  String get programNameHint => 'For example, Strength program';

  @override
  String get enterProgramName => 'Enter a program name.';

  @override
  String get programNameTooLong =>
      'The program name must be 60 characters or fewer.';

  @override
  String get duplicateProgramName => 'A program with this name already exists.';

  @override
  String get createProgram => 'Create program';

  @override
  String get renameProgram => 'Rename program';

  @override
  String get activateProgram => 'Make this program active';

  @override
  String get archiveProgram => 'Archive program';

  @override
  String get restoreProgram => 'Restore program';

  @override
  String get activeProgram => 'Active';

  @override
  String get archivedProgram => 'Archived';

  @override
  String get archivedPrograms => 'Archived programs';

  @override
  String get noArchivedPrograms => 'You do not have any archived programs.';

  @override
  String programsSummary(Object count, Object name) {
    return '$count programs · Active: $name';
  }

  @override
  String programWorkoutSummary(Object count, Object name) {
    return '$count workouts · Next: $name';
  }

  @override
  String programUpdatedAt(Object date) {
    return 'Last updated: $date';
  }

  @override
  String get emptyProgramSummary =>
      'There are no workouts in this program yet.';

  @override
  String get programCreated => 'Program created successfully.';

  @override
  String get programRenamed => 'Program name updated.';

  @override
  String get programActivated => 'Active program changed.';

  @override
  String get programArchived => 'Program archived and its data was preserved.';

  @override
  String get programRestored => 'Program restored.';

  @override
  String get programActionFailed =>
      'This change could not be completed. Try again.';

  @override
  String programOptions(Object name) {
    return 'Options for $name';
  }

  @override
  String archiveProgramTitle(Object name) {
    return 'Archive “$name”?';
  }

  @override
  String get archiveProgramBody =>
      'Workouts and history will not be deleted, and you can restore the program later.';

  @override
  String get activeProgramArchiveBlocked =>
      'Activate another program first; the active program cannot be archived.';

  @override
  String get activeSessionProgramGuard =>
      'A workout is in progress. Finish or cancel it before changing programs.';

  @override
  String get goToActiveWorkout => 'Go to active workout';

  @override
  String get emptyActiveProgramTitle => 'The active program is empty';

  @override
  String get emptyActiveProgramBody =>
      'Add the first workout so it is ready to start from Home.';

  @override
  String get editActiveProgram => 'Edit program workouts';

  @override
  String get restoreNameConflict =>
      'Choose a name that is not already used before restoring this program.';

  @override
  String programCardSemantic(Object count, Object name, Object status) {
    return 'Program $name, $status, $count workouts';
  }

  @override
  String get programReorderHint =>
      'Drag to set your rotation. Tap a workout to edit its exercises.';

  @override
  String deleteWorkout(String name) {
    return 'Delete $name';
  }

  @override
  String get addWorkout => 'Add workout';

  @override
  String get saveProgram => 'Save program';

  @override
  String get workoutSaved => 'Workout saved successfully.';

  @override
  String get programEmptyTitle => 'No workouts in your plan yet';

  @override
  String get programEmptyBody =>
      'Use Add workout to create the first workout in your plan.';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesBody => 'Your unsaved changes will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get makeItYours => 'MAKE IT YOURS';

  @override
  String get training => 'TRAINING';

  @override
  String get finishActiveToEdit => 'Finish your active workout to edit.';

  @override
  String programSummary(String count) {
    return '$count workouts · edit names, order & sets';
  }

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get replayTutorial => 'Replay tutorial';

  @override
  String get replayTutorialHint => 'Show the Home and workout guides again.';

  @override
  String get tutorialReset => 'Tutorials will appear again.';

  @override
  String get english => 'English';

  @override
  String get persian => 'فارسی';

  @override
  String get recovery => 'RECOVERY';

  @override
  String get restBetweenSets => 'Rest between sets';

  @override
  String get restHint => 'A moment to reset after each set.';

  @override
  String get defaultRestDuration => 'Default rest duration';

  @override
  String get offlineDescription =>
      'Your program and sessions stay on this device.\nVersion 2.7.3 · Offline demo';

  @override
  String get restDuration => 'Rest duration';

  @override
  String get customDuration => 'CUSTOM DURATION';

  @override
  String get timeSeparator => ':';

  @override
  String get customDurationSeconds => 'Custom duration (seconds)';

  @override
  String get durationRangeError => 'Choose a duration from 00:05 to 10:00.';

  @override
  String get save => 'Save';

  @override
  String get yourTrainingLog => 'YOUR TRAINING LOG';

  @override
  String get historyEmpty =>
      'Your first session starts the story.\nCompleted workouts will appear here.';

  @override
  String get historyStatusCompleted => 'Completed';

  @override
  String get historyStatusDeferred => 'Deferred';

  @override
  String get historyStatusIncomplete => 'Incomplete';

  @override
  String historySummary(String date, String time, String minutes, String sets) {
    return '$date · $time\n$minutes min · $sets sets';
  }

  @override
  String get sessionDetails => 'Session details';

  @override
  String get sessionActions => 'Session actions';

  @override
  String get editSession => 'Edit session';

  @override
  String get editingCompletedSession => 'EDITING COMPLETED SESSION';

  @override
  String get editSetValues => 'Edit set values';

  @override
  String get editActualDuration => 'Edit actual duration';

  @override
  String get deleteSession => 'Delete session';

  @override
  String get deleteSessionTitle => 'Delete this session?';

  @override
  String deleteSessionBody(String workout, String date) {
    return 'Delete $workout from $date? This cannot be undone.';
  }

  @override
  String get sessionDeleted => 'Session deleted.';

  @override
  String get completedReadOnly => 'COMPLETED · READ ONLY';

  @override
  String historyDetailSummary(
    String date,
    String time,
    String minutes,
    String finished,
  ) {
    return '$date · $time\n$minutes min · finished $finished';
  }

  @override
  String get superset => 'SUPERSET';

  @override
  String get remainingExerciseSkipped => 'Remaining exercise skipped';

  @override
  String setNumber(String number) {
    return 'Set $number';
  }

  @override
  String get skipped => 'Skipped';

  @override
  String stageResult(String weight, String reps) {
    return '$weight kg × $reps';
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
    return 'Set $number — $actual / $target$early';
  }

  @override
  String get earlySuffix => ' · early';

  @override
  String get progressEmpty =>
      'Your progress starts here\n\nComplete a few workouts and Gimy will show your training activity and progress.';

  @override
  String get performance => 'PERFORMANCE';

  @override
  String get workouts => 'Workouts';

  @override
  String get thisWeek => 'This week';

  @override
  String get totalSets => 'Total sets';

  @override
  String get trainingTime => 'Training time';

  @override
  String hoursMinutes(String hours, String minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get recentWorkouts => 'Recent workouts';

  @override
  String recentWorkoutSummary(String sets, String date) {
    return '$sets sets · $date';
  }

  @override
  String get saveReturnHome => 'Save & return home';

  @override
  String setProgress(String done, String total) {
    return '$done / $total sets';
  }

  @override
  String supersetRound(String superset, String round) {
    return 'SUPERSET $superset · ROUND $round';
  }

  @override
  String superSetBanner(String name, String current, String total) {
    return 'SUPER SET: $name · EXERCISE $current/$total';
  }

  @override
  String get set => 'SET';

  @override
  String fraction(String current, String total) {
    return '$current / $total';
  }

  @override
  String stageOf(String current, String total) {
    return 'Stage $current of $total';
  }

  @override
  String get exerciseSkipped => 'Exercise skipped';

  @override
  String get takeABreath => 'TAKE A BREATH';

  @override
  String get nextSetReady => 'Your next set is ready when you are.';

  @override
  String upNextSet(String exercise, String setNumber, String totalSets) {
    return 'Up next: $exercise — set $setNumber of $totalSets';
  }

  @override
  String upNextExercise(String exercise) {
    return 'Up next: $exercise';
  }

  @override
  String upNextSuperset(String superset, String exercise) {
    return 'Up next: $superset → $exercise';
  }

  @override
  String get lastExerciseAlmostDone => 'Last exercise done — almost there!';

  @override
  String get restOverNotificationTitle => 'Rest over';

  @override
  String readyForExerciseNotificationBody(String exercise) {
    return 'Ready for $exercise?';
  }

  @override
  String get finishStrongNotificationBody => 'Finish strong!';

  @override
  String get addThirtySeconds => '+30 sec';

  @override
  String get skipRest => 'Skip rest';

  @override
  String get sessionSummary => 'Session summary';

  @override
  String get returnHome => 'Return home';

  @override
  String get workoutComplete => 'Workout\ncomplete.';

  @override
  String get duration => 'Duration';

  @override
  String get completedExercises => 'Completed exercises';

  @override
  String get completedSets => 'Completed sets';

  @override
  String get skippedSets => 'Skipped sets';

  @override
  String get skippedExercises => 'Skipped exercises';

  @override
  String get finishAndSave => 'Finish & save';

  @override
  String get weight => 'WEIGHT';

  @override
  String get kilogramsShort => 'kg';

  @override
  String get repsLabel => 'REPS';

  @override
  String get repetitions => 'repetitions';

  @override
  String get elapsedTime => 'ELAPSED TIME';

  @override
  String get timeRemaining => 'TIME REMAINING';

  @override
  String targetDuration(String duration) {
    return 'Target $duration';
  }

  @override
  String get startTimer => 'Start';

  @override
  String get completeTimedExercise => 'Complete';

  @override
  String get completeStage => 'Complete Stage';

  @override
  String get completeSet => 'Complete set';

  @override
  String get skipStage => 'Skip stage';

  @override
  String get skipSet => 'Skip set';

  @override
  String get sendItNext => 'Postpone';

  @override
  String get goToNextExercise => 'Postpone';

  @override
  String get goNextExerciseWarning =>
      'This exercise moves only one position toward the end of the queue. Every recorded set, rep and weight is preserved.';

  @override
  String get goNextSupersetWarning =>
      'This Superset moves as one block only one position toward the end of the queue. Every recorded value is preserved.';

  @override
  String get postponeUnavailableLast =>
      'This is the last exercise, so it cannot be postponed.';

  @override
  String get exercisePostponed =>
      'The exercise moved one position and was marked deferred.';

  @override
  String get skipHintStage => 'Tap to skip stage · hold to skip exercise';

  @override
  String get skipHintSet => 'Tap to skip set · hold to skip exercise';

  @override
  String holdToSkipExercise(String label) {
    return '$label. Hold to skip exercise.';
  }

  @override
  String get jalaliMonth1 => 'Farvardin';

  @override
  String get jalaliMonth2 => 'Ordibehesht';

  @override
  String get jalaliMonth3 => 'Khordad';

  @override
  String get jalaliMonth4 => 'Tir';

  @override
  String get jalaliMonth5 => 'Mordad';

  @override
  String get jalaliMonth6 => 'Shahrivar';

  @override
  String get jalaliMonth7 => 'Mehr';

  @override
  String get jalaliMonth8 => 'Aban';

  @override
  String get jalaliMonth9 => 'Azar';

  @override
  String get jalaliMonth10 => 'Dey';

  @override
  String get jalaliMonth11 => 'Bahman';

  @override
  String get jalaliMonth12 => 'Esfand';

  @override
  String get statsOverview => 'TRAINING OVERVIEW';

  @override
  String get statsEmpty => 'Complete your first workout to see your stats.';

  @override
  String get totalWorkoutsCompleted => 'Total workouts';

  @override
  String get thisMonth => 'This month';

  @override
  String get weeklyStreak => 'Weekly streak';

  @override
  String get totalTrainingTime => 'Total training time';

  @override
  String get averageWorkoutDuration => 'Average workout duration';

  @override
  String get totalVolumeLifted => 'Total volume lifted';

  @override
  String get completionRate => 'Completion rate';

  @override
  String get plannedSets => 'Planned sets';

  @override
  String get weeklyActivity => 'LAST 8 WEEKS';

  @override
  String get personalBests => 'PERSONAL BESTS';

  @override
  String get noPersonalBests =>
      'Complete a set with weight to record a personal best.';

  @override
  String volumeValue(String weight) {
    return '$weight kg';
  }

  @override
  String percentValue(String percent) {
    return '$percent%';
  }

  @override
  String personalBestValue(String weight, String reps) {
    return '$weight kg × $reps';
  }

  @override
  String weekActivitySummary(String date, String count) {
    return 'Week of $date: $count workouts';
  }

  @override
  String get backupActions => 'CSV import and export';

  @override
  String get transferData => 'Share and transfer';

  @override
  String get transferDataHint =>
      'Export or import a CSV file to transfer data safely.';

  @override
  String get exportData => 'Export';

  @override
  String get importData => 'Import';

  @override
  String get exportPlan => 'Export training programs';

  @override
  String get importPlan => 'Import training programs';

  @override
  String get exportHistory => 'Export history';

  @override
  String get importHistory => 'Import history';

  @override
  String get exportBackup => 'Export CSV';

  @override
  String get importBackup => 'Import CSV or legacy backup';

  @override
  String get backupExported => 'CSV file exported successfully.';

  @override
  String get backupFileError => 'The backup file could not be opened or saved.';

  @override
  String get backupInvalid => 'This is not a valid Gimy backup file.';

  @override
  String get backupNewerVersion =>
      'This backup was created by a newer version of Gimy.';

  @override
  String get backupDuplicateIds =>
      'The backup contains duplicate records and cannot be imported safely.';

  @override
  String get backupTooLarge => 'This backup is too large to import.';

  @override
  String get backupEmpty => 'This valid backup contains no importable records.';

  @override
  String get backupScopeInvalid =>
      'The declared backup scope does not match its data.';

  @override
  String get csvHeadersInvalid =>
      'The CSV required columns are missing or invalid.';

  @override
  String csvRowInvalid(String row, String reason) {
    return 'CSV row $row is invalid: $reason';
  }

  @override
  String get csvValueInvalid => 'A required column value could not be read.';

  @override
  String get finishActiveToImport =>
      'Finish the active workout before importing a backup.';

  @override
  String get planOnly => 'Plan only';

  @override
  String get historyOnly => 'History only';

  @override
  String get planAndHistory => 'Plan and history';

  @override
  String get chooseExportScope => 'Choose CSV export type';

  @override
  String get importGuideTitle => 'Before you import';

  @override
  String get importGuideBody =>
      'Choose a programs or history CSV with Gimy\'s Persian headers. UTF-8 is expected. Legacy JSON and CSV backups are detected automatically.';

  @override
  String get importFieldsGuide =>
      'Values containing commas or new lines must be double quoted. Invalid imports report the exact row number.';

  @override
  String get structurePreview => 'Structure preview';

  @override
  String get fullExample => 'View full valid example';

  @override
  String get saveExample => 'Save example CSV';

  @override
  String get chooseBackupFile => 'Choose CSV or JSON file';

  @override
  String get sampleBackupLabel => 'Sample only — contains no user records';

  @override
  String get backupScopeLabel => 'Scope';

  @override
  String get backupFormatVersionLabel => 'Backup schema version';

  @override
  String get backupAppVersionLabel => 'Producing app version';

  @override
  String get backupExportedAtLabel => 'Exported at (UTC)';

  @override
  String get backupWorkoutCountLabel => 'Workouts';

  @override
  String get backupProgramCountLabel => 'Programs';

  @override
  String get backupExerciseCountLabel => 'Exercises';

  @override
  String get backupSessionCountLabel => 'History sessions';

  @override
  String get backupFileSizeLabel => 'File size';

  @override
  String get backupWarnings => 'Warnings';

  @override
  String get mergeWarning =>
      'ID conflicts are imported as new records. Repeated imports of changed colliding records can create duplicates.';

  @override
  String get legacyBackupWarning =>
      'This is a compatible legacy combined backup.';

  @override
  String get replacePlanBody =>
      'All current training programs will be replaced. Device history and preferences stay unchanged, and the imported active program is selected.';

  @override
  String get replaceHistoryBody =>
      'Your current history will be replaced. Plan, rotation and settings stay unchanged.';

  @override
  String get replaceAllBody =>
      'Your current plan and history will be replaced. Settings stay unchanged.';

  @override
  String get importBackupTitle => 'Import backup';

  @override
  String importBackupPreview(String workouts, String sessions) {
    return 'This file contains $workouts workouts and $sessions completed sessions. Merge keeps current data; Replace overwrites plan and history.';
  }

  @override
  String get mergeBackup => 'Merge';

  @override
  String get addBackup => 'Add';

  @override
  String get replaceBackup => 'Replace';

  @override
  String get replaceBackupTitle => 'Replace plan and history?';

  @override
  String get replaceBackupBody =>
      'Your current plan and history will be replaced. Settings stay unchanged, and Gimy creates a local safety backup first.';

  @override
  String backupImported(String workouts, String sessions, String skipped) {
    return 'Imported $workouts workouts and $sessions sessions; skipped $skipped exact duplicates.';
  }
}
