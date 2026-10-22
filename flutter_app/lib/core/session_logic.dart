import 'models.dart';

enum RestPreviewType { nextSet, nextExercise, nextSuperset, finished }

class RestPreview {
  const RestPreview({
    required this.type,
    this.exerciseName,
    this.setNumber,
    this.totalSets,
    this.supersetNumber,
    this.superSetName,
  });

  final RestPreviewType type;
  final String? exerciseName;
  final int? setNumber;
  final int? totalSets;
  final int? supersetNumber;
  final String? superSetName;
}

WorkoutSession beginSession(
  Workout workout, {
  required bool followsRotation,
  required DateTime now,
}) {
  if (!workout.valid) {
    throw ArgumentError('Add a name and at least one valid exercise.');
  }
  return WorkoutSession(
    id: newId(),
    workoutId: workout.id,
    workoutName: workout.name,
    startedAt: now,
    followsRotation: followsRotation,
    exercises: workout.exercises.map((e) => ExerciseLog(exercise: e)).toList(),
  );
}

// A single schedule covers normal sets, superset rounds and nested drop stages.
// Logged stage numbers are the cursor, so no second mutable round pointer can drift.
Iterable<({int exercise, int set, int stage})> _schedule(
  List<ExerciseLog> logs,
) sync* {
  var start = 0;
  while (start < logs.length) {
    final group = logs[start].exercise.supersetGroupId;
    var end = start + 1;
    if (group != null) {
      while (end < logs.length && logs[end].exercise.supersetGroupId == group) {
        end++;
      }
    }
    var rounds = 0;
    for (var i = start; i < end; i++) {
      if (logs[i].exercise.sets > rounds) rounds = logs[i].exercise.sets;
    }
    for (var round = 1; round <= rounds; round++) {
      for (var i = start; i < end; i++) {
        final e = logs[i].exercise;
        if (round > e.sets) continue;
        for (var stage = 1; stage <= e.stageCountForSet(round); stage++) {
          yield (exercise: i, set: round, stage: stage);
        }
      }
    }
    start = end;
  }
}

({int exercise, int set, int stage})? _nextAction(List<ExerciseLog> logs) =>
    _schedule(logs).where((action) {
      final set = logs[action.exercise].sets
          .where((value) => value.number == action.set)
          .firstOrNull;
      return set == null ||
          !set.effectiveStages.any((stage) => stage.number == action.stage);
    }).firstOrNull;

({int start, int end}) _exerciseBlock(List<ExerciseLog> exercises, int index) {
  final group = exercises[index].exercise.supersetGroupId;
  if (group == null) return (start: index, end: index + 1);
  var start = index;
  var end = index + 1;
  while (start > 0 && exercises[start - 1].exercise.supersetGroupId == group) {
    start--;
  }
  while (end < exercises.length &&
      exercises[end].exercise.supersetGroupId == group) {
    end++;
  }
  return (start: start, end: end);
}

/// Whether the current exercise (or its whole superset) has a following block.
bool canDeferCurrentExercise(WorkoutSession session) {
  if (session.readyToFinish || session.finishedAt != null) return false;
  return _exerciseBlock(session.exercises, session.exerciseIndex).end <
      session.exercises.length;
}

/// Moves the current exercise block behind the block that follows it.
///
/// This only changes the live session snapshot. Completed sets move with their
/// exercise and the schedule cursor is derived again from those logs.
WorkoutSession deferCurrentExercise(WorkoutSession session) {
  if (!canDeferCurrentExercise(session)) return session;
  final exercises = session.exercises;
  final current = _exerciseBlock(exercises, session.exerciseIndex);
  final next = _exerciseBlock(exercises, current.end);
  final reordered = <ExerciseLog>[
    ...exercises.take(current.start),
    ...exercises.getRange(current.end, next.end),
    ...exercises.getRange(current.start, current.end),
    ...exercises.skip(next.end),
  ];
  final action = _nextAction(reordered);
  return session.copyWith(
    exercises: List.unmodifiable(reordered),
    exerciseIndex: action?.exercise ?? reordered.length,
    clearRest: true,
  );
}

/// Describes the work that follows an active rest period.
RestPreview restPreview(WorkoutSession session) {
  if (session.readyToFinish || session.finishedAt != null) {
    return const RestPreview(type: RestPreviewType.finished);
  }
  final current = session.current;
  if (current.exercise.supersetGroupId != null) {
    return RestPreview(
      type: RestPreviewType.nextSuperset,
      exerciseName: current.exercise.name,
      supersetNumber: session.supersetNumber,
      superSetName: current.exercise.superSetName,
    );
  }

  var latestExercise = -1;
  DateTime? latestCompletion;
  for (var index = 0; index < session.exercises.length; index++) {
    for (final set in session.exercises[index].sets) {
      for (final stage in set.effectiveStages) {
        if (latestCompletion == null ||
            stage.completedAt.isAfter(latestCompletion)) {
          latestCompletion = stage.completedAt;
          latestExercise = index;
        }
      }
    }
  }
  if (latestExercise == session.exerciseIndex && session.setNumber > 1) {
    return RestPreview(
      type: RestPreviewType.nextSet,
      exerciseName: current.exercise.name,
      setNumber: session.setNumber,
      totalSets: current.exercise.sets,
    );
  }
  return RestPreview(
    type: RestPreviewType.nextExercise,
    exerciseName: current.exercise.name,
  );
}

WorkoutSession recordStage(
  WorkoutSession session, {
  required double weight,
  required int reps,
  required bool skip,
  required bool skipExercise,
  required AppSettings settings,
  required DateTime now,
}) {
  if (session.readyToFinish || session.finishedAt != null) {
    throw StateError('Workout already complete.');
  }
  if (!StageTemplate(weight: weight, reps: reps).valid) {
    throw ArgumentError('Invalid set values.');
  }
  final current = session.current;
  final setNumber = session.setNumber;
  final stageNumber = session.stageNumber;
  final expectedStages = current.exercise.stageCountForSet(setNumber);
  final logs = [...current.sets];
  final existing = logs.where((s) => s.number == setNumber).firstOrNull;
  final stages = <StageLog>[
    ...?existing?.effectiveStages,
    StageLog(
      number: stageNumber,
      weight: weight,
      reps: reps,
      skipped: skip || skipExercise,
      completedAt: now,
    ),
  ];
  SetLog makeSet(int number, List<StageLog> values) => SetLog(
    number: number,
    weight: values.first.weight,
    reps: values.first.reps,
    skipped: values.every((s) => s.skipped),
    completedAt: now,
    stages: List.unmodifiable(values),
  );
  if (skipExercise) {
    for (var n = stageNumber + 1; n <= expectedStages; n++) {
      final t = current.exercise.templateFor(setNumber, n);
      stages.add(
        StageLog(
          number: n,
          weight: t.weight,
          reps: t.reps,
          skipped: true,
          completedAt: now,
        ),
      );
    }
    for (
      var number = setNumber + 1;
      number <= current.exercise.sets;
      number++
    ) {
      final templates = current.exercise.normalizedTemplates[number - 1].stages;
      logs.add(
        makeSet(number, [
          for (var i = 0; i < templates.length; i++)
            StageLog(
              number: i + 1,
              weight: templates[i].weight,
              reps: templates[i].reps,
              skipped: true,
              completedAt: now,
            ),
        ]),
      );
    }
  }
  logs.removeWhere((s) => s.number == setNumber);
  logs.add(makeSet(setNumber, stages));
  logs.sort((a, b) => a.number.compareTo(b.number));
  final exercises = [...session.exercises];
  exercises[session.exerciseIndex] = ExerciseLog(
    exercise: current.exercise,
    skipped: current.skipped || skipExercise,
    sets: List.unmodifiable(logs),
  );
  final next = _nextAction(exercises);
  final last = next == null;
  final setComplete = stages.length >= expectedStages;
  final sameRound =
      !last &&
      current.exercise.supersetGroupId != null &&
      exercises[next.exercise].exercise.supersetGroupId ==
          current.exercise.supersetGroupId &&
      next.set == setNumber;
  final shouldRest =
      !last &&
      setComplete &&
      !sameRound &&
      !skipExercise &&
      (!skip ||
          current.exercise.dropSetEnabled && stages.any((s) => !s.skipped)) &&
      settings.restEnabled;
  return session.copyWith(
    exercises: List.unmodifiable(exercises),
    exerciseIndex: next?.exercise ?? exercises.length,
    clearRest: !shouldRest,
    restUntil: shouldRest
        ? now.add(Duration(seconds: settings.restSeconds))
        : null,
    finishedAt: last ? now : null,
  );
}

WorkoutSession recordSet(
  WorkoutSession session, {
  required double weight,
  required int reps,
  required bool skip,
  required bool skipExercise,
  required AppSettings settings,
  required DateTime now,
}) => recordStage(
  session,
  weight: weight,
  reps: reps,
  skip: skip,
  skipExercise: skipExercise,
  settings: settings,
  now: now,
);

WorkoutSession recordTimedSet(
  WorkoutSession session, {
  required int actualDurationSeconds,
  required bool skip,
  required bool skipExercise,
  required AppSettings settings,
  required DateTime now,
}) {
  if (session.readyToFinish || session.finishedAt != null) {
    throw StateError('Workout already complete.');
  }
  final current = session.current;
  if (current.exercise.exerciseType == ExerciseType.standard ||
      actualDurationSeconds < 0 ||
      actualDurationSeconds > 86400) {
    throw ArgumentError('Invalid timed set values.');
  }
  final target = current.exercise.defaultDurationSeconds!;
  final setNumber = session.setNumber;
  final logs = [...current.sets];
  logs.add(
    SetLog(
      number: setNumber,
      weight: 0,
      reps: 1,
      skipped: skip || skipExercise,
      completedAt: now,
      targetDurationSeconds: target,
      actualDurationSeconds: actualDurationSeconds,
    ),
  );
  if (skipExercise) {
    for (
      var number = setNumber + 1;
      number <= current.exercise.sets;
      number++
    ) {
      logs.add(
        SetLog(
          number: number,
          weight: 0,
          reps: 1,
          skipped: true,
          completedAt: now,
          targetDurationSeconds: target,
          actualDurationSeconds: 0,
        ),
      );
    }
  }
  final exercises = [...session.exercises];
  exercises[session.exerciseIndex] = ExerciseLog(
    exercise: current.exercise,
    skipped: current.skipped || skipExercise,
    sets: List.unmodifiable(logs),
  );
  final next = _nextAction(exercises);
  final last = next == null;
  final sameRound =
      !last &&
      current.exercise.supersetGroupId != null &&
      exercises[next.exercise].exercise.supersetGroupId ==
          current.exercise.supersetGroupId &&
      next.set == setNumber;
  final shouldRest =
      !last && !sameRound && !skip && !skipExercise && settings.restEnabled;
  return session.copyWith(
    exercises: List.unmodifiable(exercises),
    exerciseIndex: next?.exercise ?? exercises.length,
    clearRest: !shouldRest,
    restUntil: shouldRest
        ? now.add(Duration(seconds: settings.restSeconds))
        : null,
    finishedAt: last ? now : null,
  );
}

int reconcileRotation(
  List<Workout> before,
  List<Workout> after,
  int nextIndex,
) {
  if (after.isEmpty || before.isEmpty) return 0;
  for (var offset = 0; offset < before.length; offset++) {
    final id = before[(nextIndex + offset) % before.length].id;
    final index = after.indexWhere((w) => w.id == id);
    if (index >= 0) return index;
  }
  return 0;
}
