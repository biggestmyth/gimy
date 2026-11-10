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
    this.exerciseType,
    this.targetDurationSeconds,
  });

  final RestPreviewType type;
  final String? exerciseName;
  final int? setNumber;
  final int? totalSets;
  final int? supersetNumber;
  final String? superSetName;
  final ExerciseType? exerciseType;
  final int? targetDurationSeconds;
}

WorkoutSession beginSession(
  Workout workout, {
  required bool followsRotation,
  required DateTime now,
  String programId = 'personal-program',
  String programName = 'برنامه اصلی',
}) {
  if (!workout.valid) {
    throw ArgumentError('Add a name and at least one valid exercise.');
  }
  return WorkoutSession(
    id: newId(),
    workoutId: workout.id,
    workoutName: workout.name,
    programId: programId,
    programName: programName,
    startedAt: now,
    followsRotation: followsRotation,
    exercises: workout.exercises.map((e) => ExerciseLog(exercise: e)).toList(),
  );
}

WorkoutSession startTimedUnit(WorkoutSession session, DateTime now) {
  if (session.readyToFinish ||
      session.current.exercise.exerciseType == ExerciseType.standard) {
    throw StateError('No timed unit is available.');
  }
  if (session.timedStartedAt != null) return session;
  return session.copyWith(timedStartedAt: now, clearRest: true);
}

int timedElapsedSeconds(WorkoutSession session, DateTime now) {
  final startedAt = session.timedStartedAt;
  if (startedAt == null) return 0;
  return now.difference(startedAt).inSeconds.clamp(0, 86400);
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
      exerciseType: current.exercise.exerciseType,
      targetDurationSeconds: current.exercise.defaultDurationSeconds,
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
      exerciseType: current.exercise.exerciseType,
      targetDurationSeconds: current.exercise.defaultDurationSeconds,
    );
  }
  return RestPreview(
    type: RestPreviewType.nextExercise,
    exerciseName: current.exercise.name,
    exerciseType: current.exercise.exerciseType,
    targetDurationSeconds: current.exercise.defaultDurationSeconds,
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
    deferred: current.deferred,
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
    restId: shouldRest ? newId() : null,
    clearTimedStart: true,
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
    deferred: current.deferred,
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
    restId: shouldRest ? newId() : null,
    clearTimedStart: true,
    finishedAt: last ? now : null,
  );
}

bool canGoToNextExercise(WorkoutSession session) {
  if (session.readyToFinish || session.finishedAt != null) return false;
  final block = _exerciseBlock(session.exercises, session.exerciseIndex);
  if (block.end >= session.exercises.length) return false;
  final nextBlock = _exerciseBlock(session.exercises, block.end);
  return _schedule(session.exercises).any(
    (action) =>
        action.exercise >= nextBlock.start && action.exercise < nextBlock.end,
  );
}

/// Swaps the current exercise (or contiguous Superset block) with the directly
/// following queue block. Existing results remain intact and the following
/// block becomes active immediately.
WorkoutSession deferCurrentExerciseBlock(WorkoutSession session) {
  if (!canGoToNextExercise(session)) return session;
  final block = _exerciseBlock(session.exercises, session.exerciseIndex);
  final nextBlock = _exerciseBlock(session.exercises, block.end);
  final deferred = [
    for (var index = block.start; index < block.end; index++)
      ExerciseLog(
        exercise: session.exercises[index].exercise,
        skipped: session.exercises[index].skipped,
        deferred: true,
        sets: session.exercises[index].sets,
      ),
  ];
  final reordered = [
    ...session.exercises.take(block.start),
    ...session.exercises.sublist(nextBlock.start, nextBlock.end),
    ...deferred,
    ...session.exercises.skip(nextBlock.end),
  ];
  final next = _nextAction(reordered);
  return session.copyWith(
    exercises: List.unmodifiable(reordered),
    exerciseIndex: next?.exercise ?? reordered.length,
    clearRest: true,
    clearTimedStart: true,
  );
}

/// Skips every unfinished unit in the current exercise or Superset block.
/// Existing results remain byte-for-byte equivalent at the domain level.
WorkoutSession skipCurrentExerciseBlock(
  WorkoutSession session, {
  required DateTime now,
  int runningTimedSeconds = 0,
}) {
  if (!canGoToNextExercise(session)) return session;
  final block = _exerciseBlock(session.exercises, session.exerciseIndex);
  final exercises = [...session.exercises];
  for (var index = block.start; index < block.end; index++) {
    final log = exercises[index];
    final sets = [...log.sets];
    for (var setNumber = 1; setNumber <= log.exercise.sets; setNumber++) {
      final existingIndex = sets.indexWhere((set) => set.number == setNumber);
      if (existingIndex >= 0) {
        final existing = sets[existingIndex];
        final expectedStages = log.exercise.stageCountForSet(setNumber);
        if (existing.effectiveStages.length >= expectedStages) continue;
        final stages = [...existing.effectiveStages];
        for (var stage = stages.length + 1; stage <= expectedStages; stage++) {
          final template = log.exercise.templateFor(setNumber, stage);
          stages.add(
            StageLog(
              number: stage,
              weight: template.weight,
              reps: template.reps,
              skipped: true,
              completedAt: now,
            ),
          );
        }
        sets[existingIndex] = SetLog(
          number: existing.number,
          weight: stages.first.weight,
          reps: stages.first.reps,
          skipped: stages.every((stage) => stage.skipped),
          completedAt: existing.completedAt,
          stages: stages,
          targetDurationSeconds: existing.targetDurationSeconds,
          actualDurationSeconds: existing.actualDurationSeconds,
        );
        continue;
      }
      if (log.exercise.exerciseType != ExerciseType.standard) {
        sets.add(
          SetLog(
            number: setNumber,
            weight: 0,
            reps: 1,
            skipped: true,
            completedAt: now,
            targetDurationSeconds: log.exercise.defaultDurationSeconds,
            actualDurationSeconds:
                index == session.exerciseIndex && setNumber == session.setNumber
                ? runningTimedSeconds.clamp(0, 86400)
                : 0,
          ),
        );
        continue;
      }
      final stageCount = log.exercise.stageCountForSet(setNumber);
      final stages = List.generate(stageCount, (stageIndex) {
        final template = log.exercise.templateFor(setNumber, stageIndex + 1);
        return StageLog(
          number: stageIndex + 1,
          weight: template.weight,
          reps: template.reps,
          skipped: true,
          completedAt: now,
        );
      });
      sets.add(
        SetLog(
          number: setNumber,
          weight: stages.first.weight,
          reps: stages.first.reps,
          skipped: true,
          completedAt: now,
          stages: stageCount == 1 ? const [] : stages,
        ),
      );
    }
    sets.sort((a, b) => a.number.compareTo(b.number));
    exercises[index] = ExerciseLog(
      exercise: log.exercise,
      skipped: sets.every((set) => set.skipped),
      deferred: log.deferred,
      sets: List.unmodifiable(sets),
    );
  }
  final next = _nextAction(exercises);
  return session.copyWith(
    exercises: List.unmodifiable(exercises),
    exerciseIndex: next?.exercise ?? exercises.length,
    clearRest: true,
    clearTimedStart: true,
    finishedAt: next == null ? now : null,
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
