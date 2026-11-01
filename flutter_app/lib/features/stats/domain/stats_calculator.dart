import '../../../core/models.dart';

enum StatsWeekStart { monday, saturday }

class ExercisePersonalBest {
  const ExercisePersonalBest({
    required this.exerciseId,
    required this.nameSnapshot,
    required this.weight,
    required this.reps,
    required this.achievedAt,
  });

  final String exerciseId;
  final String nameSnapshot;
  final double weight;
  final int reps;
  final DateTime achievedAt;
}

class WeeklyWorkoutCount {
  const WeeklyWorkoutCount({required this.weekStart, required this.count});

  final DateTime weekStart;
  final int count;
}

class TrainingStats {
  const TrainingStats({
    required this.totalWorkouts,
    required this.workoutsThisWeek,
    required this.workoutsThisMonth,
    required this.weeklyStreak,
    required this.totalDuration,
    required this.averageDuration,
    required this.totalVolume,
    required this.completedSets,
    required this.totalSets,
    required this.completionRate,
    required this.skippedSets,
    required this.skippedExercises,
    required this.personalBests,
    required this.weeklyWorkouts,
  });

  final int totalWorkouts;
  final int workoutsThisWeek;
  final int workoutsThisMonth;
  final int weeklyStreak;
  final Duration totalDuration;
  final Duration averageDuration;
  final double totalVolume;
  final int completedSets;
  final int totalSets;
  final double completionRate;
  final int skippedSets;
  final int skippedExercises;
  final List<ExercisePersonalBest> personalBests;
  final List<WeeklyWorkoutCount> weeklyWorkouts;
}

TrainingStats calculateStats(
  List<WorkoutSession> sessions, {
  required DateTime now,
  required StatsWeekStart weekStart,
  int chartWeeks = 8,
}) {
  if (chartWeeks < 1) throw ArgumentError.value(chartWeeks, 'chartWeeks');
  final completed = sessions
      .where((session) => session.finishedAt != null)
      .toList();
  final currentWeek = startOfWeek(now, weekStart);
  final currentMonth = DateTime(now.year, now.month);

  var totalDuration = Duration.zero;
  var totalVolume = 0.0;
  var completedSets = 0;
  var totalSets = 0;
  var skippedSets = 0;
  var skippedExercises = 0;
  final bests = <String, ExercisePersonalBest>{};
  final activeWeeks = <DateTime>{};

  for (final session in completed) {
    final finishedAt = session.finishedAt!;
    final duration = finishedAt.difference(session.startedAt);
    if (!duration.isNegative) totalDuration += duration;
    completedSets += session.completedSets;
    skippedSets += session.skippedSets;
    skippedExercises += session.skippedExercises;
    activeWeeks.add(startOfWeek(finishedAt, weekStart));

    for (final exercise in session.exercises) {
      totalSets += exercise.exercise.sets;
      if (exercise.exercise.exerciseType != ExerciseType.standard) continue;
      for (final set in exercise.sets) {
        for (final stage in set.effectiveStages.where(
          (stage) => !stage.skipped,
        )) {
          totalVolume += stage.weight * stage.reps;
          final candidate = ExercisePersonalBest(
            exerciseId: exercise.exercise.id,
            nameSnapshot: exercise.exercise.name,
            weight: stage.weight,
            reps: stage.reps,
            achievedAt: stage.completedAt,
          );
          final current = bests[candidate.exerciseId];
          if (current == null ||
              candidate.weight > current.weight ||
              candidate.weight == current.weight &&
                  candidate.reps > current.reps ||
              candidate.weight == current.weight &&
                  candidate.reps == current.reps &&
                  candidate.achievedAt.isAfter(current.achievedAt)) {
            bests[candidate.exerciseId] = candidate;
          }
        }
      }
    }
  }

  var streakCursor = currentWeek;
  if (!activeWeeks.contains(streakCursor)) {
    streakCursor = streakCursor.subtract(const Duration(days: 7));
  }
  var weeklyStreak = 0;
  while (activeWeeks.contains(streakCursor)) {
    weeklyStreak++;
    streakCursor = streakCursor.subtract(const Duration(days: 7));
  }

  final weeklyWorkouts = List.generate(chartWeeks, (index) {
    final start = currentWeek.subtract(
      Duration(days: 7 * (chartWeeks - index - 1)),
    );
    final end = start.add(const Duration(days: 7));
    return WeeklyWorkoutCount(
      weekStart: start,
      count: completed.where((session) {
        final finished = session.finishedAt!;
        return !finished.isBefore(start) && finished.isBefore(end);
      }).length,
    );
  });

  final sortedBests = bests.values.toList()
    ..sort(
      (a, b) =>
          a.nameSnapshot.toLowerCase().compareTo(b.nameSnapshot.toLowerCase()),
    );
  return TrainingStats(
    totalWorkouts: completed.length,
    workoutsThisWeek: completed.where((session) {
      final finished = session.finishedAt!;
      return !finished.isBefore(currentWeek) &&
          finished.isBefore(currentWeek.add(const Duration(days: 7)));
    }).length,
    workoutsThisMonth: completed.where((session) {
      final finished = session.finishedAt!;
      return !finished.isBefore(currentMonth) &&
          finished.isBefore(DateTime(now.year, now.month + 1));
    }).length,
    weeklyStreak: weeklyStreak,
    totalDuration: totalDuration,
    averageDuration: completed.isEmpty
        ? Duration.zero
        : Duration(
            microseconds: totalDuration.inMicroseconds ~/ completed.length,
          ),
    totalVolume: totalVolume,
    completedSets: completedSets,
    totalSets: totalSets,
    completionRate: totalSets == 0 ? 0 : completedSets / totalSets,
    skippedSets: skippedSets,
    skippedExercises: skippedExercises,
    personalBests: List.unmodifiable(sortedBests),
    weeklyWorkouts: List.unmodifiable(weeklyWorkouts),
  );
}

DateTime startOfWeek(DateTime value, StatsWeekStart weekStart) {
  final date = DateTime(value.year, value.month, value.day);
  final offset = switch (weekStart) {
    StatsWeekStart.monday => date.weekday - DateTime.monday,
    StatsWeekStart.saturday => (date.weekday - DateTime.saturday) % 7,
  };
  return date.subtract(Duration(days: offset));
}
