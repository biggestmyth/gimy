import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Gimy'**
  String get appTitle;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'gimy'**
  String get brandName;

  /// No description provided for @creatorCredit.
  ///
  /// In en, this message translates to:
  /// **'A.H and M.S'**
  String get creatorCredit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @skipTutorial.
  ///
  /// In en, this message translates to:
  /// **'Skip tutorial'**
  String get skipTutorial;

  /// No description provided for @tutorialStep.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String tutorialStep(String current, String total);

  /// No description provided for @homeTourNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Your next workout'**
  String get homeTourNextTitle;

  /// No description provided for @homeTourNextBody.
  ///
  /// In en, this message translates to:
  /// **'Gimy follows your program in order and keeps the next workout ready here.'**
  String get homeTourNextBody;

  /// No description provided for @homeTourStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get homeTourStartTitle;

  /// No description provided for @homeTourStartBody.
  ///
  /// In en, this message translates to:
  /// **'Open the set logger and begin the workout shown above.'**
  String get homeTourStartBody;

  /// No description provided for @homeTourSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip this workout'**
  String get homeTourSkipTitle;

  /// No description provided for @homeTourSkipBody.
  ///
  /// In en, this message translates to:
  /// **'Move to the next workout in your rotation without logging a session.'**
  String get homeTourSkipBody;

  /// No description provided for @homeTourChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose another workout'**
  String get homeTourChooseTitle;

  /// No description provided for @homeTourChooseBody.
  ///
  /// In en, this message translates to:
  /// **'Train a different workout without changing your program order.'**
  String get homeTourChooseBody;

  /// No description provided for @homeTourHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get homeTourHistoryTitle;

  /// No description provided for @homeTourHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Review completed workouts and every recorded set.'**
  String get homeTourHistoryBody;

  /// No description provided for @homeTourStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get homeTourStatsTitle;

  /// No description provided for @homeTourStatsBody.
  ///
  /// In en, this message translates to:
  /// **'See your training totals, streak, volume and personal bests.'**
  String get homeTourStatsBody;

  /// No description provided for @homeTourSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeTourSettingsTitle;

  /// No description provided for @homeTourSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Edit your program, rest timer, language and tutorials here.'**
  String get homeTourSettingsBody;

  /// No description provided for @workoutTourWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the weight'**
  String get workoutTourWeightTitle;

  /// No description provided for @workoutTourWeightBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe up or down to choose the weight you actually used.'**
  String get workoutTourWeightBody;

  /// No description provided for @workoutTourRepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the reps'**
  String get workoutTourRepsTitle;

  /// No description provided for @workoutTourRepsBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe to record the repetitions you completed.'**
  String get workoutTourRepsBody;

  /// No description provided for @workoutTourCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete the set'**
  String get workoutTourCompleteTitle;

  /// No description provided for @workoutTourCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Save these values and move to the next set or rest period.'**
  String get workoutTourCompleteBody;

  /// No description provided for @workoutTourSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip a set or exercise'**
  String get workoutTourSkipTitle;

  /// No description provided for @workoutTourSkipBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to skip this set. Hold for a moment to skip the whole exercise.'**
  String get workoutTourSkipBody;

  /// No description provided for @workoutTourProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout progress'**
  String get workoutTourProgressTitle;

  /// No description provided for @workoutTourProgressBody.
  ///
  /// In en, this message translates to:
  /// **'This line shows how far you are through all planned sets and stages.'**
  String get workoutTourProgressBody;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not open your local data. Please retry.'**
  String get loadError;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your last saved progress is safe. Please retry.'**
  String get saveError;

  /// No description provided for @chooseWorkout.
  ///
  /// In en, this message translates to:
  /// **'Choose a workout'**
  String get chooseWorkout;

  /// No description provided for @chooseWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'This session won’t change your rotation.'**
  String get chooseWorkoutHint;

  /// No description provided for @exerciseCount.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises'**
  String exerciseCount(String count);

  /// No description provided for @sessionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String sessionCount(String count);

  /// No description provided for @nextWorkout.
  ///
  /// In en, this message translates to:
  /// **'NEXT WORKOUT'**
  String get nextWorkout;

  /// No description provided for @readyToSave.
  ///
  /// In en, this message translates to:
  /// **'READY TO SAVE'**
  String get readyToSave;

  /// No description provided for @workoutInProgress.
  ///
  /// In en, this message translates to:
  /// **'WORKOUT IN PROGRESS'**
  String get workoutInProgress;

  /// No description provided for @workoutExerciseSetCount.
  ///
  /// In en, this message translates to:
  /// **'{exercises} exercises · {sets} sets'**
  String workoutExerciseSetCount(String exercises, String sets);

  /// No description provided for @setsRecorded.
  ///
  /// In en, this message translates to:
  /// **'{count} sets recorded · saved on this device'**
  String setsRecorded(String count);

  /// No description provided for @reviewAndSaveWorkout.
  ///
  /// In en, this message translates to:
  /// **'Review & save workout'**
  String get reviewAndSaveWorkout;

  /// No description provided for @resumeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Resume workout'**
  String get resumeWorkout;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @skipWorkout.
  ///
  /// In en, this message translates to:
  /// **'Skip workout'**
  String get skipWorkout;

  /// No description provided for @chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get chooseAnother;

  /// No description provided for @yourRoutineYourPace.
  ///
  /// In en, this message translates to:
  /// **'YOUR ROUTINE, YOUR PACE'**
  String get yourRoutineYourPace;

  /// No description provided for @bringRoutine.
  ///
  /// In en, this message translates to:
  /// **'Bring your workout\nroutine into Gimy'**
  String get bringRoutine;

  /// No description provided for @onboardingIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your own program'**
  String get onboardingIntroTitle;

  /// No description provided for @onboardingIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Gimy doesn\'t create a plan for you. Add the workout program you already follow, and Gimy will guide you through it in order and log every set.'**
  String get onboardingIntroBody;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @workoutCountTitle.
  ///
  /// In en, this message translates to:
  /// **'How many different workouts are in your program?'**
  String get workoutCountTitle;

  /// No description provided for @workoutCountHelper.
  ///
  /// In en, this message translates to:
  /// **'Example: 4 → Leg, Chest, Back, Shoulder. They repeat in this order.'**
  String get workoutCountHelper;

  /// No description provided for @workoutsInRoutine.
  ///
  /// In en, this message translates to:
  /// **'WORKOUTS IN YOUR ROUTINE'**
  String get workoutsInRoutine;

  /// No description provided for @setupRoutine.
  ///
  /// In en, this message translates to:
  /// **'Set up my routine'**
  String get setupRoutine;

  /// No description provided for @workoutProgress.
  ///
  /// In en, this message translates to:
  /// **'Workout {current} of {total}'**
  String workoutProgress(String current, String total);

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get finishSetup;

  /// No description provided for @saveNextWorkout.
  ///
  /// In en, this message translates to:
  /// **'Save & next workout'**
  String get saveNextWorkout;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @editExercise.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get editExercise;

  /// No description provided for @editField.
  ///
  /// In en, this message translates to:
  /// **'Edit {field}'**
  String editField(String field);

  /// No description provided for @exerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise name'**
  String get exerciseName;

  /// No description provided for @enterExerciseName.
  ///
  /// In en, this message translates to:
  /// **'Enter an exercise name.'**
  String get enterExerciseName;

  /// No description provided for @defaultSets.
  ///
  /// In en, this message translates to:
  /// **'Default sets'**
  String get defaultSets;

  /// No description provided for @defaultReps.
  ///
  /// In en, this message translates to:
  /// **'Default reps'**
  String get defaultReps;

  /// No description provided for @defaultWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Default weight (kg)'**
  String get defaultWeightKg;

  /// No description provided for @weightRangeHint.
  ///
  /// In en, this message translates to:
  /// **'0–500 kg, in 0.5 kg steps'**
  String get weightRangeHint;

  /// No description provided for @integerRangeError.
  ///
  /// In en, this message translates to:
  /// **'Enter {min}–{max}.'**
  String integerRangeError(String min, String max);

  /// No description provided for @weightRangeError.
  ///
  /// In en, this message translates to:
  /// **'Use 0–500 kg, in 0.5 kg steps.'**
  String get weightRangeError;

  /// No description provided for @setOptions.
  ///
  /// In en, this message translates to:
  /// **'Set Options'**
  String get setOptions;

  /// No description provided for @exerciseTypeStandard.
  ///
  /// In en, this message translates to:
  /// **'Sets · reps · weight'**
  String get exerciseTypeStandard;

  /// No description provided for @exerciseTypeSetsAndDuration.
  ///
  /// In en, this message translates to:
  /// **'Sets · duration'**
  String get exerciseTypeSetsAndDuration;

  /// No description provided for @exerciseTypeDurationOnly.
  ///
  /// In en, this message translates to:
  /// **'Total duration'**
  String get exerciseTypeDurationOnly;

  /// No description provided for @durationPerSet.
  ///
  /// In en, this message translates to:
  /// **'Duration per set (mm:ss)'**
  String get durationPerSet;

  /// No description provided for @totalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total duration'**
  String get totalDuration;

  /// No description provided for @durationInputHint.
  ///
  /// In en, this message translates to:
  /// **'Use mm:ss, from 00:01 to 59:59'**
  String get durationInputHint;

  /// No description provided for @durationInputError.
  ///
  /// In en, this message translates to:
  /// **'Enter a duration from 00:01 to 59:59.'**
  String get durationInputError;

  /// No description provided for @addToSuperset.
  ///
  /// In en, this message translates to:
  /// **'Add to Superset'**
  String get addToSuperset;

  /// No description provided for @superSetToggle.
  ///
  /// In en, this message translates to:
  /// **'Super Set'**
  String get superSetToggle;

  /// No description provided for @superSetName.
  ///
  /// In en, this message translates to:
  /// **'Super set name'**
  String get superSetName;

  /// No description provided for @superSetNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Chest superset'**
  String get superSetNameHint;

  /// No description provided for @enterSuperSetName.
  ///
  /// In en, this message translates to:
  /// **'Enter a super set name.'**
  String get enterSuperSetName;

  /// No description provided for @howManyExercises.
  ///
  /// In en, this message translates to:
  /// **'How many exercises?'**
  String get howManyExercises;

  /// No description provided for @exerciseOfGroup.
  ///
  /// In en, this message translates to:
  /// **'Exercise {current} of {total}'**
  String exerciseOfGroup(String current, String total);

  /// No description provided for @exerciseNamePending.
  ///
  /// In en, this message translates to:
  /// **'Name this exercise'**
  String get exerciseNamePending;

  /// No description provided for @superSetMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises performed back to back'**
  String superSetMemberCount(String count);

  /// No description provided for @supersetGroup.
  ///
  /// In en, this message translates to:
  /// **'Superset group'**
  String get supersetGroup;

  /// No description provided for @createNewSuperset.
  ///
  /// In en, this message translates to:
  /// **'Create new superset'**
  String get createNewSuperset;

  /// No description provided for @currentSuperset.
  ///
  /// In en, this message translates to:
  /// **'Current superset'**
  String get currentSuperset;

  /// No description provided for @dropSet.
  ///
  /// In en, this message translates to:
  /// **'Drop Set'**
  String get dropSet;

  /// No description provided for @numberOfDrops.
  ///
  /// In en, this message translates to:
  /// **'Number of drops'**
  String get numberOfDrops;

  /// No description provided for @dropCountHint.
  ///
  /// In en, this message translates to:
  /// **'1 initial stage + drops (up to 10)'**
  String get dropCountHint;

  /// No description provided for @pyramidWeight.
  ///
  /// In en, this message translates to:
  /// **'Pyramid Weight'**
  String get pyramidWeight;

  /// No description provided for @pyramidHint.
  ///
  /// In en, this message translates to:
  /// **'Different weight and reps for each set'**
  String get pyramidHint;

  /// No description provided for @reusedStageDefaults.
  ///
  /// In en, this message translates to:
  /// **'These stage defaults are reused for every set.'**
  String get reusedStageDefaults;

  /// No description provided for @setDefaults.
  ///
  /// In en, this message translates to:
  /// **'Set {number} defaults'**
  String setDefaults(String number);

  /// No description provided for @stageDefaults.
  ///
  /// In en, this message translates to:
  /// **'Stage defaults'**
  String get stageDefaults;

  /// No description provided for @initialStage.
  ///
  /// In en, this message translates to:
  /// **'Initial stage'**
  String get initialStage;

  /// No description provided for @dropNumber.
  ///
  /// In en, this message translates to:
  /// **'Drop {number}'**
  String dropNumber(String number);

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightKg;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveExercise.
  ///
  /// In en, this message translates to:
  /// **'Save exercise'**
  String get saveExercise;

  /// No description provided for @editWorkout.
  ///
  /// In en, this message translates to:
  /// **'Edit workout'**
  String get editWorkout;

  /// No description provided for @saveWorkout.
  ///
  /// In en, this message translates to:
  /// **'Save workout'**
  String get saveWorkout;

  /// No description provided for @addAtLeastOneExercise.
  ///
  /// In en, this message translates to:
  /// **'Add at least one exercise.'**
  String get addAtLeastOneExercise;

  /// No description provided for @setsRepsWeight.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets × {reps} reps · {weight} kg{options}'**
  String setsRepsWeight(
    String sets,
    String reps,
    String weight,
    String options,
  );

  /// No description provided for @setsDurationSummary.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets × {duration}'**
  String setsDurationSummary(String sets, String duration);

  /// No description provided for @totalDurationSummary.
  ///
  /// In en, this message translates to:
  /// **'Total · {duration}'**
  String totalDurationSummary(String duration);

  /// No description provided for @dropSetSuffix.
  ///
  /// In en, this message translates to:
  /// **' · Drop set'**
  String get dropSetSuffix;

  /// No description provided for @pyramidSuffix.
  ///
  /// In en, this message translates to:
  /// **' · Pyramid'**
  String get pyramidSuffix;

  /// No description provided for @exerciseOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String exerciseOptions(String name);

  /// No description provided for @orderedName.
  ///
  /// In en, this message translates to:
  /// **'{number}. {name}'**
  String orderedName(String number, String name);

  /// No description provided for @moveUpSuperset.
  ///
  /// In en, this message translates to:
  /// **'Move up in superset'**
  String get moveUpSuperset;

  /// No description provided for @moveDownSuperset.
  ///
  /// In en, this message translates to:
  /// **'Move down in superset'**
  String get moveDownSuperset;

  /// No description provided for @deleteExercise.
  ///
  /// In en, this message translates to:
  /// **'Delete exercise'**
  String get deleteExercise;

  /// No description provided for @workoutName.
  ///
  /// In en, this message translates to:
  /// **'Workout name'**
  String get workoutName;

  /// No description provided for @workoutNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Leg day'**
  String get workoutNameHint;

  /// No description provided for @enterWorkoutName.
  ///
  /// In en, this message translates to:
  /// **'Enter a workout name.'**
  String get enterWorkoutName;

  /// No description provided for @exercisesDrag.
  ///
  /// In en, this message translates to:
  /// **'EXERCISES · DRAG TO REORDER'**
  String get exercisesDrag;

  /// No description provided for @addFirstExercise.
  ///
  /// In en, this message translates to:
  /// **'Add your first exercise.'**
  String get addFirstExercise;

  /// No description provided for @supersetNumber.
  ///
  /// In en, this message translates to:
  /// **'Superset {number}'**
  String supersetNumber(String number);

  /// No description provided for @supersetRoundHint.
  ///
  /// In en, this message translates to:
  /// **'Exercises run together each round'**
  String get supersetRoundHint;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @newWorkout.
  ///
  /// In en, this message translates to:
  /// **'New workout'**
  String get newWorkout;

  /// No description provided for @trainingProgram.
  ///
  /// In en, this message translates to:
  /// **'Training program'**
  String get trainingProgram;

  /// No description provided for @programReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to set your rotation. Tap a workout to edit its exercises.'**
  String get programReorderHint;

  /// No description provided for @deleteWorkout.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteWorkout(String name);

  /// No description provided for @addWorkout.
  ///
  /// In en, this message translates to:
  /// **'Add workout'**
  String get addWorkout;

  /// No description provided for @saveProgram.
  ///
  /// In en, this message translates to:
  /// **'Save program'**
  String get saveProgram;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesBody.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get discardChangesBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @makeItYours.
  ///
  /// In en, this message translates to:
  /// **'MAKE IT YOURS'**
  String get makeItYours;

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'TRAINING'**
  String get training;

  /// No description provided for @finishActiveToEdit.
  ///
  /// In en, this message translates to:
  /// **'Finish your active workout to edit.'**
  String get finishActiveToEdit;

  /// No description provided for @programSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} workouts · edit names, order & sets'**
  String programSummary(String count);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @replayTutorial.
  ///
  /// In en, this message translates to:
  /// **'Replay tutorial'**
  String get replayTutorial;

  /// No description provided for @replayTutorialHint.
  ///
  /// In en, this message translates to:
  /// **'Show the Home and workout guides again.'**
  String get replayTutorialHint;

  /// No description provided for @tutorialReset.
  ///
  /// In en, this message translates to:
  /// **'Tutorials will appear again.'**
  String get tutorialReset;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @persian.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get persian;

  /// No description provided for @recovery.
  ///
  /// In en, this message translates to:
  /// **'RECOVERY'**
  String get recovery;

  /// No description provided for @restBetweenSets.
  ///
  /// In en, this message translates to:
  /// **'Rest between sets'**
  String get restBetweenSets;

  /// No description provided for @restHint.
  ///
  /// In en, this message translates to:
  /// **'A moment to reset after each set.'**
  String get restHint;

  /// No description provided for @defaultRestDuration.
  ///
  /// In en, this message translates to:
  /// **'Default rest duration'**
  String get defaultRestDuration;

  /// No description provided for @offlineDescription.
  ///
  /// In en, this message translates to:
  /// **'Your program and sessions stay on this device.\nVersion 2.2.0 · Offline demo'**
  String get offlineDescription;

  /// No description provided for @restDuration.
  ///
  /// In en, this message translates to:
  /// **'Rest duration'**
  String get restDuration;

  /// No description provided for @customDuration.
  ///
  /// In en, this message translates to:
  /// **'CUSTOM DURATION'**
  String get customDuration;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'MINUTES'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'SECONDS'**
  String get seconds;

  /// No description provided for @timeSeparator.
  ///
  /// In en, this message translates to:
  /// **':'**
  String get timeSeparator;

  /// No description provided for @customDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'Custom duration (seconds)'**
  String get customDurationSeconds;

  /// No description provided for @durationRangeError.
  ///
  /// In en, this message translates to:
  /// **'Choose a duration from 00:05 to 10:00.'**
  String get durationRangeError;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @yourTrainingLog.
  ///
  /// In en, this message translates to:
  /// **'YOUR TRAINING LOG'**
  String get yourTrainingLog;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your first session starts the story.\nCompleted workouts will appear here.'**
  String get historyEmpty;

  /// No description provided for @historySummary.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}\n{minutes} min · {sets} sets'**
  String historySummary(String date, String time, String minutes, String sets);

  /// No description provided for @sessionDetails.
  ///
  /// In en, this message translates to:
  /// **'Session details'**
  String get sessionDetails;

  /// No description provided for @sessionActions.
  ///
  /// In en, this message translates to:
  /// **'Session actions'**
  String get sessionActions;

  /// No description provided for @editSession.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get editSession;

  /// No description provided for @editingCompletedSession.
  ///
  /// In en, this message translates to:
  /// **'EDITING COMPLETED SESSION'**
  String get editingCompletedSession;

  /// No description provided for @editSetValues.
  ///
  /// In en, this message translates to:
  /// **'Edit set values'**
  String get editSetValues;

  /// No description provided for @editActualDuration.
  ///
  /// In en, this message translates to:
  /// **'Edit actual duration'**
  String get editActualDuration;

  /// No description provided for @deleteSession.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get deleteSession;

  /// No description provided for @deleteSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this session?'**
  String get deleteSessionTitle;

  /// No description provided for @deleteSessionBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {workout} from {date}? This cannot be undone.'**
  String deleteSessionBody(String workout, String date);

  /// No description provided for @sessionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Session deleted.'**
  String get sessionDeleted;

  /// No description provided for @completedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED · READ ONLY'**
  String get completedReadOnly;

  /// No description provided for @historyDetailSummary.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}\n{minutes} min · finished {finished}'**
  String historyDetailSummary(
    String date,
    String time,
    String minutes,
    String finished,
  );

  /// No description provided for @superset.
  ///
  /// In en, this message translates to:
  /// **'SUPERSET'**
  String get superset;

  /// No description provided for @remainingExerciseSkipped.
  ///
  /// In en, this message translates to:
  /// **'Remaining exercise skipped'**
  String get remainingExerciseSkipped;

  /// No description provided for @setNumber.
  ///
  /// In en, this message translates to:
  /// **'Set {number}'**
  String setNumber(String number);

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @stageResult.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg × {reps}'**
  String stageResult(String weight, String reps);

  /// No description provided for @timedSetResult.
  ///
  /// In en, this message translates to:
  /// **'{actual} / {target}{early}'**
  String timedSetResult(String actual, String target, String early);

  /// No description provided for @timedSetHistoryLine.
  ///
  /// In en, this message translates to:
  /// **'Set {number} — {actual} / {target}{early}'**
  String timedSetHistoryLine(
    String number,
    String actual,
    String target,
    String early,
  );

  /// No description provided for @earlySuffix.
  ///
  /// In en, this message translates to:
  /// **' · early'**
  String get earlySuffix;

  /// No description provided for @progressEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your progress starts here\n\nComplete a few workouts and Gimy will show your training activity and progress.'**
  String get progressEmpty;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'PERFORMANCE'**
  String get performance;

  /// No description provided for @workouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workouts;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @totalSets.
  ///
  /// In en, this message translates to:
  /// **'Total sets'**
  String get totalSets;

  /// No description provided for @trainingTime.
  ///
  /// In en, this message translates to:
  /// **'Training time'**
  String get trainingTime;

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String hoursMinutes(String hours, String minutes);

  /// No description provided for @recentWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Recent workouts'**
  String get recentWorkouts;

  /// No description provided for @recentWorkoutSummary.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets · {date}'**
  String recentWorkoutSummary(String sets, String date);

  /// No description provided for @saveReturnHome.
  ///
  /// In en, this message translates to:
  /// **'Save & return home'**
  String get saveReturnHome;

  /// No description provided for @setProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} sets'**
  String setProgress(String done, String total);

  /// No description provided for @supersetRound.
  ///
  /// In en, this message translates to:
  /// **'SUPERSET {superset} · ROUND {round}'**
  String supersetRound(String superset, String round);

  /// No description provided for @superSetBanner.
  ///
  /// In en, this message translates to:
  /// **'SUPER SET: {name} · EXERCISE {current}/{total}'**
  String superSetBanner(String name, String current, String total);

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'SET'**
  String get set;

  /// No description provided for @fraction.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String fraction(String current, String total);

  /// No description provided for @stageOf.
  ///
  /// In en, this message translates to:
  /// **'Stage {current} of {total}'**
  String stageOf(String current, String total);

  /// No description provided for @exerciseSkipped.
  ///
  /// In en, this message translates to:
  /// **'Exercise skipped'**
  String get exerciseSkipped;

  /// No description provided for @takeABreath.
  ///
  /// In en, this message translates to:
  /// **'TAKE A BREATH'**
  String get takeABreath;

  /// No description provided for @nextSetReady.
  ///
  /// In en, this message translates to:
  /// **'Your next set is ready when you are.'**
  String get nextSetReady;

  /// No description provided for @upNextSet.
  ///
  /// In en, this message translates to:
  /// **'Up next: {exercise} — set {setNumber} of {totalSets}'**
  String upNextSet(String exercise, String setNumber, String totalSets);

  /// No description provided for @upNextExercise.
  ///
  /// In en, this message translates to:
  /// **'Up next: {exercise}'**
  String upNextExercise(String exercise);

  /// No description provided for @upNextSuperset.
  ///
  /// In en, this message translates to:
  /// **'Up next: {superset} → {exercise}'**
  String upNextSuperset(String superset, String exercise);

  /// No description provided for @lastExerciseAlmostDone.
  ///
  /// In en, this message translates to:
  /// **'Last exercise done — almost there!'**
  String get lastExerciseAlmostDone;

  /// No description provided for @restOverNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest over'**
  String get restOverNotificationTitle;

  /// No description provided for @readyForExerciseNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Ready for {exercise}?'**
  String readyForExerciseNotificationBody(String exercise);

  /// No description provided for @finishStrongNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Finish strong!'**
  String get finishStrongNotificationBody;

  /// No description provided for @addThirtySeconds.
  ///
  /// In en, this message translates to:
  /// **'+30 sec'**
  String get addThirtySeconds;

  /// No description provided for @skipRest.
  ///
  /// In en, this message translates to:
  /// **'Skip rest'**
  String get skipRest;

  /// No description provided for @sessionSummary.
  ///
  /// In en, this message translates to:
  /// **'Session summary'**
  String get sessionSummary;

  /// No description provided for @returnHome.
  ///
  /// In en, this message translates to:
  /// **'Return home'**
  String get returnHome;

  /// No description provided for @workoutComplete.
  ///
  /// In en, this message translates to:
  /// **'Workout\ncomplete.'**
  String get workoutComplete;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @completedExercises.
  ///
  /// In en, this message translates to:
  /// **'Completed exercises'**
  String get completedExercises;

  /// No description provided for @completedSets.
  ///
  /// In en, this message translates to:
  /// **'Completed sets'**
  String get completedSets;

  /// No description provided for @skippedSets.
  ///
  /// In en, this message translates to:
  /// **'Skipped sets'**
  String get skippedSets;

  /// No description provided for @skippedExercises.
  ///
  /// In en, this message translates to:
  /// **'Skipped exercises'**
  String get skippedExercises;

  /// No description provided for @finishAndSave.
  ///
  /// In en, this message translates to:
  /// **'Finish & save'**
  String get finishAndSave;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'WEIGHT'**
  String get weight;

  /// No description provided for @kilogramsShort.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kilogramsShort;

  /// No description provided for @repsLabel.
  ///
  /// In en, this message translates to:
  /// **'REPS'**
  String get repsLabel;

  /// No description provided for @repetitions.
  ///
  /// In en, this message translates to:
  /// **'repetitions'**
  String get repetitions;

  /// No description provided for @elapsedTime.
  ///
  /// In en, this message translates to:
  /// **'ELAPSED TIME'**
  String get elapsedTime;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'TIME REMAINING'**
  String get timeRemaining;

  /// No description provided for @targetDuration.
  ///
  /// In en, this message translates to:
  /// **'Target {duration}'**
  String targetDuration(String duration);

  /// No description provided for @startTimer.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTimer;

  /// No description provided for @completeTimedExercise.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeTimedExercise;

  /// No description provided for @completeStage.
  ///
  /// In en, this message translates to:
  /// **'Complete Stage'**
  String get completeStage;

  /// No description provided for @completeSet.
  ///
  /// In en, this message translates to:
  /// **'Complete set'**
  String get completeSet;

  /// No description provided for @skipStage.
  ///
  /// In en, this message translates to:
  /// **'Skip stage'**
  String get skipStage;

  /// No description provided for @skipSet.
  ///
  /// In en, this message translates to:
  /// **'Skip set'**
  String get skipSet;

  /// No description provided for @sendItNext.
  ///
  /// In en, this message translates to:
  /// **'Send it next'**
  String get sendItNext;

  /// No description provided for @skipHintStage.
  ///
  /// In en, this message translates to:
  /// **'Tap to skip stage · hold to skip exercise'**
  String get skipHintStage;

  /// No description provided for @skipHintSet.
  ///
  /// In en, this message translates to:
  /// **'Tap to skip set · hold to skip exercise'**
  String get skipHintSet;

  /// No description provided for @holdToSkipExercise.
  ///
  /// In en, this message translates to:
  /// **'{label}. Hold to skip exercise.'**
  String holdToSkipExercise(String label);

  /// No description provided for @jalaliMonth1.
  ///
  /// In en, this message translates to:
  /// **'Farvardin'**
  String get jalaliMonth1;

  /// No description provided for @jalaliMonth2.
  ///
  /// In en, this message translates to:
  /// **'Ordibehesht'**
  String get jalaliMonth2;

  /// No description provided for @jalaliMonth3.
  ///
  /// In en, this message translates to:
  /// **'Khordad'**
  String get jalaliMonth3;

  /// No description provided for @jalaliMonth4.
  ///
  /// In en, this message translates to:
  /// **'Tir'**
  String get jalaliMonth4;

  /// No description provided for @jalaliMonth5.
  ///
  /// In en, this message translates to:
  /// **'Mordad'**
  String get jalaliMonth5;

  /// No description provided for @jalaliMonth6.
  ///
  /// In en, this message translates to:
  /// **'Shahrivar'**
  String get jalaliMonth6;

  /// No description provided for @jalaliMonth7.
  ///
  /// In en, this message translates to:
  /// **'Mehr'**
  String get jalaliMonth7;

  /// No description provided for @jalaliMonth8.
  ///
  /// In en, this message translates to:
  /// **'Aban'**
  String get jalaliMonth8;

  /// No description provided for @jalaliMonth9.
  ///
  /// In en, this message translates to:
  /// **'Azar'**
  String get jalaliMonth9;

  /// No description provided for @jalaliMonth10.
  ///
  /// In en, this message translates to:
  /// **'Dey'**
  String get jalaliMonth10;

  /// No description provided for @jalaliMonth11.
  ///
  /// In en, this message translates to:
  /// **'Bahman'**
  String get jalaliMonth11;

  /// No description provided for @jalaliMonth12.
  ///
  /// In en, this message translates to:
  /// **'Esfand'**
  String get jalaliMonth12;

  /// No description provided for @statsOverview.
  ///
  /// In en, this message translates to:
  /// **'TRAINING OVERVIEW'**
  String get statsOverview;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete your first workout to see your stats.'**
  String get statsEmpty;

  /// No description provided for @totalWorkoutsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Total workouts'**
  String get totalWorkoutsCompleted;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @weeklyStreak.
  ///
  /// In en, this message translates to:
  /// **'Weekly streak'**
  String get weeklyStreak;

  /// No description provided for @totalTrainingTime.
  ///
  /// In en, this message translates to:
  /// **'Total training time'**
  String get totalTrainingTime;

  /// No description provided for @averageWorkoutDuration.
  ///
  /// In en, this message translates to:
  /// **'Average workout duration'**
  String get averageWorkoutDuration;

  /// No description provided for @totalVolumeLifted.
  ///
  /// In en, this message translates to:
  /// **'Total volume lifted'**
  String get totalVolumeLifted;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get completionRate;

  /// No description provided for @plannedSets.
  ///
  /// In en, this message translates to:
  /// **'Planned sets'**
  String get plannedSets;

  /// No description provided for @weeklyActivity.
  ///
  /// In en, this message translates to:
  /// **'LAST 8 WEEKS'**
  String get weeklyActivity;

  /// No description provided for @personalBests.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL BESTS'**
  String get personalBests;

  /// No description provided for @noPersonalBests.
  ///
  /// In en, this message translates to:
  /// **'Complete a set with weight to record a personal best.'**
  String get noPersonalBests;

  /// No description provided for @volumeValue.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg'**
  String volumeValue(String weight);

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String percentValue(String percent);

  /// No description provided for @personalBestValue.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg × {reps}'**
  String personalBestValue(String weight, String reps);

  /// No description provided for @weekActivitySummary.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}: {count} workouts'**
  String weekActivitySummary(String date, String count);

  /// No description provided for @backupActions.
  ///
  /// In en, this message translates to:
  /// **'Plan and history backup'**
  String get backupActions;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export plan & history'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import plan & history'**
  String get importBackup;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully.'**
  String get backupExported;

  /// No description provided for @backupFileError.
  ///
  /// In en, this message translates to:
  /// **'The backup file could not be opened or saved.'**
  String get backupFileError;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid Gimy backup file.'**
  String get backupInvalid;

  /// No description provided for @backupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was created by a newer version of Gimy.'**
  String get backupNewerVersion;

  /// No description provided for @backupDuplicateIds.
  ///
  /// In en, this message translates to:
  /// **'The backup contains duplicate records and cannot be imported safely.'**
  String get backupDuplicateIds;

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This backup is too large to import.'**
  String get backupTooLarge;

  /// No description provided for @finishActiveToImport.
  ///
  /// In en, this message translates to:
  /// **'Finish the active workout before importing a backup.'**
  String get finishActiveToImport;

  /// No description provided for @importBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get importBackupTitle;

  /// No description provided for @importBackupPreview.
  ///
  /// In en, this message translates to:
  /// **'This file contains {workouts} workouts and {sessions} completed sessions. Merge keeps current data; Replace overwrites plan and history.'**
  String importBackupPreview(String workouts, String sessions);

  /// No description provided for @mergeBackup.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeBackup;

  /// No description provided for @replaceBackup.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceBackup;

  /// No description provided for @replaceBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace plan and history?'**
  String get replaceBackupTitle;

  /// No description provided for @replaceBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Your current plan and history will be replaced. Settings stay unchanged, and Gimy creates a local safety backup first.'**
  String get replaceBackupBody;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'Imported {workouts} workouts and {sessions} sessions; skipped {skipped} duplicates.'**
  String backupImported(String workouts, String sessions, String skipped);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
