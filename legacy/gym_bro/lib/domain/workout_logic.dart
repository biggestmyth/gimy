import 'models.dart';

double workoutVolume(WorkoutSession session) => session.volume;

double consistency({required int planned, required int completed}) =>
    planned == 0 ? 0 : ((completed / planned) * 100).clamp(0, 100).toDouble();

String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

WorkoutPlan? planForDate(AppData data, DateTime date) {
  final override = data.schedule
      .where((e) => e.dayKey == dayKey(date))
      .firstOrNull;
  if (override != null) {
    if (override.status == ScheduleStatus.skipped) return null;
    return data.plans.where((p) => p.id == override.planId).firstOrNull;
  }
  return data.plans.where((p) => p.weekday == date.weekday).firstOrNull;
}

int plannedSessionsInRange(AppData data, DateTime from, DateTime to) {
  var count = 0;
  for (
    var date = DateTime(from.year, from.month, from.day);
    !date.isAfter(to);
    date = date.add(const Duration(days: 1))
  ) {
    if (planForDate(data, date) != null) count++;
  }
  return count;
}

int completedSessionsInRange(AppData data, DateTime from, DateTime to) =>
    data.sessions.where((session) {
      final date = session.completedAt;
      return !date.isBefore(from) && !date.isAfter(to);
    }).length;

double currentConsistency(AppData data, {int days = 28}) {
  final now = DateTime.now();
  final start = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(Duration(days: days - 1));
  final planned = plannedSessionsInRange(data, start, now);
  final completed = completedSessionsInRange(data, start, now);
  return consistency(planned: planned, completed: completed);
}

List<PlannedExercise> exercisesForReadiness(
  List<PlannedExercise> source,
  Readiness readiness,
) {
  if (readiness != Readiness.recoveryNeeded) return List.of(source);
  return source
      .map(
        (item) => PlannedExercise(
          exerciseId: item.exerciseId,
          sets: item.sets > 1 ? item.sets - 1 : 1,
          minReps: item.minReps,
          maxReps: item.maxReps,
          targetWeightKg: item.targetWeightKg,
          restSeconds: item.restSeconds + 30,
        ),
      )
      .toList();
}

int plannedWorkoutStreak(List<WorkoutSession> sessions) {
  if (sessions.isEmpty) return 0;
  final dates =
      sessions
          .map(
            (s) => DateTime(
              s.completedAt.year,
              s.completedAt.month,
              s.completedAt.day,
            ),
          )
          .toSet()
          .toList()
        ..sort();
  int streak = 1;
  for (var i = dates.length - 1; i > 0; i--) {
    if (dates[i].difference(dates[i - 1]).inDays <= 7) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}

Map<String, double> personalRecords(List<WorkoutSession> sessions) {
  final records = <String, double>{};
  for (final session in sessions) {
    for (final exercise in session.exercises) {
      for (final set in exercise.sets) {
        records.update(
          exercise.exerciseId,
          (old) => set.weightKg > old ? set.weightKg : old,
          ifAbsent: () => set.weightKg,
        );
      }
    }
  }
  return records;
}

String nextWeightSuggestion(SessionExercise exercise) {
  final completed = exercise.sets;
  if (completed.length < exercise.target.sets) {
    return 'Complete all planned sets before changing weight.';
  }
  final allAtTop = completed.every(
    (set) =>
        set.weightKg >= exercise.target.targetWeightKg &&
        set.reps >= exercise.target.maxReps,
  );
  final missedMinimum =
      completed.where((set) => set.reps < exercise.target.minReps).length >= 2;
  if (allAtTop) {
    return 'Increase to ${(exercise.target.targetWeightKg + 2.5).toStringAsFixed(1)} kg next time — every set reached the top of the range.';
  }
  if (missedMinimum) {
    return 'Keep the current weight next time — two or more sets missed the target minimum.';
  }
  return 'Keep the current weight and aim for more reps within the target range.';
}

Readiness calculateReadiness({
  required int energy,
  required int condition,
  required int sleep,
  required int soreness,
}) {
  final score = energy + condition + sleep - soreness;
  if (score <= 3) return Readiness.recoveryNeeded;
  if (score <= 6) return Readiness.normal;
  return Readiness.ready;
}

WorkoutSession sessionFromPlan({
  required String id,
  required WorkoutPlan plan,
  required List<Exercise> library,
  required DateTime completedAt,
  required int durationSeconds,
  required Map<String, List<CompletedSet>> actualSets,
  String note = '',
}) {
  final exerciseById = {for (final item in library) item.id: item};
  return WorkoutSession(
    id: id,
    planId: plan.id,
    name: plan.name,
    muscles: List.unmodifiable(plan.muscles),
    completedAt: completedAt,
    durationSeconds: durationSeconds,
    note: note,
    exercises: List.unmodifiable(
      plan.exercises.map(
        (target) => SessionExercise(
          exerciseId: target.exerciseId,
          exerciseName:
              exerciseById[target.exerciseId]?.name ?? 'Unknown exercise',
          target: target,
          sets: List.unmodifiable(actualSets[target.exerciseId] ?? const []),
        ),
      ),
    ),
  );
}
