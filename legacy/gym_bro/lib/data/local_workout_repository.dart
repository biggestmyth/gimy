import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/models.dart';
import 'additional_exercise_catalog.dart';

abstract class WorkoutRepository {
  Future<AppData> load();
  Future<bool> hasSavedData();
  Future<void> save(AppData data);
  Future<void> reset();
}

class LocalWorkoutRepository implements WorkoutRepository {
  static const _key = 'gym_bro_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<AppData> load() async {
    final prefs = await _prefs;
    final saved = prefs.getString(_key);
    if (saved == null) return demoData();

    // A malformed or obsolete local payload must never prevent the app from
    // opening. Keep onboarding visible and let the user create a clean store.
    try {
      final decoded = AppData.decode(saved);
      final known = {for (final exercise in decoded.exercises) exercise.id};
      final additions = demoData().exercises.where(
        (exercise) => !known.contains(exercise.id),
      );
      final migrated = decoded.copyWith(
        exercises: [...decoded.exercises, ...additions],
      );
      final migratedIds = {
        for (final exercise in migrated.exercises) exercise.id,
      };
      final draftIsValid =
          decoded.activeDraft == null ||
          (decoded.plans.any(
                (plan) => plan.id == decoded.activeDraft!.planId,
              ) &&
              decoded.activeDraft!.exercises.isNotEmpty &&
              decoded.activeDraft!.exercises.every(
                (exercise) => migratedIds.contains(exercise.exerciseId),
              ));
      return draftIsValid
          ? migrated
          : migrated.copyWith(clearActiveDraft: true);
    } on Object {
      await prefs.remove(_key);
      return demoData();
    }
  }

  @override
  Future<bool> hasSavedData() async {
    final prefs = await _prefs;
    final saved = prefs.getString(_key);
    if (saved == null) return false;
    try {
      AppData.decode(saved);
      return true;
    } on Object {
      await prefs.remove(_key);
      return false;
    }
  }

  @override
  Future<void> save(AppData data) async {
    final prefs = await _prefs;
    await prefs.setString(_key, data.encode());
  }

  @override
  Future<void> reset() async {
    final prefs = await _prefs;
    await prefs.remove(_key);
  }
}

AppData demoData() {
  const bench = Exercise(
    id: 'bench',
    name: 'Bench Press',
    primaryMuscle: 'Chest',
    secondaryMuscles: ['Triceps', 'Front delts'],
    instructions: 'Keep your feet planted, lower the bar with control, then press in a smooth path.',
    alternativeIds: ['db-bench', 'chest-press'],
  );
  const incline = Exercise(
    id: 'incline',
    name: 'Incline Dumbbell Press',
    primaryMuscle: 'Chest',
    secondaryMuscles: ['Shoulders', 'Triceps'],
    instructions: 'Keep the bench slightly inclined and bring dumbbells down under control.',
    alternativeIds: ['bench', 'chest-press'],
  );
  const fly = Exercise(
    id: 'fly',
    name: 'Cable Fly',
    primaryMuscle: 'Chest',
    secondaryMuscles: ['Shoulders'],
    instructions:
        'Use a soft elbow bend and bring handles together without shrugging.',
    alternativeIds: ['pec-deck'],
  );
  const row = Exercise(
    id: 'row',
    name: 'Seated Cable Row',
    primaryMuscle: 'Back',
    secondaryMuscles: ['Biceps'],
    instructions:
        'Sit tall, pull elbows toward your hips, and avoid leaning back.',
    alternativeIds: ['lat-pulldown'],
  );
  const press = Exercise(
    id: 'chest-press',
    name: 'Chest Press',
    primaryMuscle: 'Chest',
    secondaryMuscles: ['Triceps'],
    instructions: 'Set the seat so handles align with mid-chest; press without locking harshly.',
    alternativeIds: ['bench', 'db-bench'],
  );
  const dbBench = Exercise(
    id: 'db-bench',
    name: 'Dumbbell Bench Press',
    primaryMuscle: 'Chest',
    secondaryMuscles: ['Triceps'],
    instructions: 'Maintain a stable shoulder position and press evenly.',
    alternativeIds: ['bench', 'chest-press'],
  );
  const pecDeck = Exercise(
    id: 'pec-deck',
    name: 'Pec Deck',
    primaryMuscle: 'Chest',
    secondaryMuscles: ['Shoulders'],
    instructions: 'Keep your chest up and avoid swinging the weight.',
    alternativeIds: ['fly'],
  );
  const latPull = Exercise(
    id: 'lat-pulldown',
    name: 'Lat Pulldown',
    primaryMuscle: 'Back',
    secondaryMuscles: ['Biceps'],
    instructions: 'Pull toward the upper chest and keep your ribs controlled.',
    alternativeIds: ['row'],
  );
  const squat = Exercise(
    id: 'back-squat',
    name: 'Back Squat',
    primaryMuscle: 'Quads',
    secondaryMuscles: ['Glutes', 'Hamstrings', 'Core'],
    instructions: 'Brace your core, sit between your hips, and drive through the whole foot.',
    alternativeIds: ['leg-press', 'goblet-squat'],
  );
  const legPress = Exercise(
    id: 'leg-press',
    name: 'Leg Press',
    primaryMuscle: 'Quads',
    secondaryMuscles: ['Glutes', 'Hamstrings'],
    instructions:
        'Keep your lower back supported and lower the platform under control.',
    alternativeIds: ['back-squat'],
  );
  const rdl = Exercise(
    id: 'rdl',
    name: 'Romanian Deadlift',
    primaryMuscle: 'Hamstrings',
    secondaryMuscles: ['Glutes', 'Lower back'],
    instructions:
        'Push the hips back while keeping the bar close and spine neutral.',
    alternativeIds: ['leg-curl'],
  );
  const legCurl = Exercise(
    id: 'leg-curl',
    name: 'Lying Leg Curl',
    primaryMuscle: 'Hamstrings',
    secondaryMuscles: ['Calves'],
    instructions: 'Curl smoothly, pause near the top, and lower without dropping the weight.',
    alternativeIds: ['rdl'],
  );
  const ohp = Exercise(
    id: 'overhead-press',
    name: 'Overhead Press',
    primaryMuscle: 'Shoulders',
    secondaryMuscles: ['Triceps', 'Core'],
    instructions:
        'Keep ribs down and press the weight vertically over your head.',
    alternativeIds: ['lateral-raise'],
  );
  const lateral = Exercise(
    id: 'lateral-raise',
    name: 'Lateral Raise',
    primaryMuscle: 'Shoulders',
    secondaryMuscles: ['Traps'],
    instructions: 'Raise with a soft elbow and stop around shoulder height without swinging.',
    alternativeIds: ['overhead-press'],
  );
  const curl = Exercise(
    id: 'dumbbell-curl',
    name: 'Dumbbell Curl',
    primaryMuscle: 'Biceps',
    secondaryMuscles: ['Forearms'],
    instructions: 'Keep elbows close, curl without momentum, and lower slowly.',
    alternativeIds: ['hammer-curl'],
  );
  const hammer = Exercise(
    id: 'hammer-curl',
    name: 'Hammer Curl',
    primaryMuscle: 'Brachialis',
    secondaryMuscles: ['Biceps', 'Forearms'],
    instructions:
        'Use a neutral grip and keep the upper arm still throughout the curl.',
    alternativeIds: ['dumbbell-curl'],
  );
  const pushdown = Exercise(
    id: 'triceps-pushdown',
    name: 'Cable Triceps Pushdown',
    primaryMuscle: 'Triceps',
    secondaryMuscles: ['Shoulders'],
    instructions: 'Pin the elbows to your sides and extend fully without leaning over the stack.',
    alternativeIds: ['overhead-triceps'],
  );
  const calf = Exercise(
    id: 'calf-raise',
    name: 'Standing Calf Raise',
    primaryMuscle: 'Calves',
    secondaryMuscles: ['Soleus'],
    instructions:
        'Use a full stretch and squeeze at the top instead of bouncing.',
    alternativeIds: ['leg-press'],
  );
  final library = [
    bench,
    incline,
    fly,
    row,
    press,
    dbBench,
    pecDeck,
    latPull,
    squat,
    legPress,
    rdl,
    legCurl,
    ohp,
    lateral,
    curl,
    hammer,
    pushdown,
    calf,
    ...additionalExerciseCatalog,
  ];
  const plan = WorkoutPlan(
    id: 'chest-triceps',
    name: 'Chest + Triceps',
    muscles: ['Chest', 'Triceps'],
    weekday: DateTime.monday,
    exercises: [
      PlannedExercise(
        exerciseId: 'bench',
        sets: 3,
        minReps: 8,
        maxReps: 10,
        targetWeightKg: 60,
        restSeconds: 120,
      ),
      PlannedExercise(
        exerciseId: 'incline',
        sets: 3,
        minReps: 8,
        maxReps: 12,
        targetWeightKg: 22,
        restSeconds: 90,
      ),
      PlannedExercise(
        exerciseId: 'fly',
        sets: 3,
        minReps: 10,
        maxReps: 15,
        targetWeightKg: 15,
        restSeconds: 60,
      ),
    ],
  );
  const pullPlan = WorkoutPlan(
    id: 'back-biceps',
    name: 'Back + Biceps',
    muscles: ['Back', 'Biceps'],
    weekday: DateTime.wednesday,
    exercises: [
      PlannedExercise(
        exerciseId: 'lat-pulldown',
        sets: 4,
        minReps: 8,
        maxReps: 12,
        targetWeightKg: 55,
        restSeconds: 90,
      ),
      PlannedExercise(
        exerciseId: 'row',
        sets: 3,
        minReps: 8,
        maxReps: 12,
        targetWeightKg: 50,
        restSeconds: 90,
      ),
    ],
  );
  final now = DateTime.now();
  WorkoutSession session(int daysAgo, double benchWeight) => WorkoutSession(
    id: const Uuid().v4(),
    planId: plan.id,
    name: plan.name,
    muscles: plan.muscles,
    completedAt: now.subtract(Duration(days: daysAgo)),
    durationSeconds: 3300,
    exercises: [
      SessionExercise(
        exerciseId: 'bench',
        exerciseName: bench.name,
        target: plan.exercises[0],
        sets: [
          CompletedSet(weightKg: benchWeight, reps: 10),
          CompletedSet(weightKg: benchWeight, reps: 9),
          CompletedSet(weightKg: benchWeight, reps: 8),
        ],
      ),
      SessionExercise(
        exerciseId: 'incline',
        exerciseName: incline.name,
        target: plan.exercises[1],
        sets: const [
          CompletedSet(weightKg: 22, reps: 11),
          CompletedSet(weightKg: 22, reps: 10),
          CompletedSet(weightKg: 22, reps: 9),
        ],
      ),
    ],
  );
  return AppData(
    profile: const Profile(
      name: 'Alex',
      email: 'alex@gymbro.app',
      goal: 'Muscle Gain',
      personality: BroPersonality.funny,
    ),
    exercises: library,
    plans: const [plan, pullPlan],
    sessions: [session(14, 55), session(7, 57.5), session(1, 60)],
    weightHistory: const [79.1, 78.9, 78.7, 78.5, 78.4],
    weightEntries: List.generate(
      5,
      (i) => WeightEntry(
        recordedAt: now.subtract(Duration(days: (4 - i) * 7)),
        weightKg: const [79.1, 78.9, 78.7, 78.5, 78.4][i],
      ),
    ),
    recentMessageIds: const [],
  );
}

AppData freshData(Profile profile) {
  final seed = demoData();
  return seed.copyWith(
    profile: profile,
    sessions: const [],
    weightHistory: [profile.weightKg],
    weightEntries: [
      WeightEntry(recordedAt: DateTime.now(), weightKg: profile.weightKg),
    ],
    recentMessageIds: const [],
  );
}
