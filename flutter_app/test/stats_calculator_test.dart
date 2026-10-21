import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/features/stats/domain/stats_calculator.dart';

ProgramExercise exercise(String id, String name, {int sets = 1}) =>
    ProgramExercise(id: id, name: name, sets: sets, reps: 10, weight: 50);

SetLog setLog(
  int number,
  double weight,
  int reps,
  DateTime at, {
  bool skipped = false,
}) => SetLog(
  number: number,
  weight: weight,
  reps: reps,
  skipped: skipped,
  completedAt: at,
);

WorkoutSession session({
  required String id,
  required DateTime finishedAt,
  required Duration duration,
  required List<ExerciseLog> exercises,
}) => WorkoutSession(
  id: id,
  workoutId: 'workout-$id',
  workoutName: 'Workout $id',
  startedAt: finishedAt.subtract(duration),
  finishedAt: finishedAt,
  followsRotation: true,
  exerciseIndex: exercises.length,
  exercises: exercises,
);

void main() {
  test('empty history returns zero values and eight empty weeks', () {
    final stats = calculateStats(
      const [],
      now: DateTime(2026, 10, 21),
      weekStart: StatsWeekStart.monday,
    );

    expect(stats.totalWorkouts, 0);
    expect(stats.averageDuration, Duration.zero);
    expect(stats.completionRate, 0);
    expect(stats.personalBests, isEmpty);
    expect(stats.weeklyWorkouts, hasLength(8));
    expect(stats.weeklyWorkouts.every((week) => week.count == 0), true);
  });

  test('calculates totals, skips, volume, durations and personal bests', () {
    final squat = exercise('squat', 'Squat', sets: 2);
    final bench = exercise('bench', 'Bench');
    final current = DateTime(2026, 10, 20, 19);
    final history = [
      session(
        id: '1',
        finishedAt: current,
        duration: const Duration(minutes: 60),
        exercises: [
          ExerciseLog(
            exercise: squat,
            sets: [
              setLog(1, 100, 5, current),
              setLog(2, 90, 5, current, skipped: true),
            ],
          ),
          ExerciseLog(
            exercise: bench,
            skipped: true,
            sets: [setLog(1, 70, 8, current, skipped: true)],
          ),
        ],
      ),
      session(
        id: '2',
        finishedAt: DateTime(2026, 10, 13, 18),
        duration: const Duration(minutes: 30),
        exercises: [
          ExerciseLog(
            exercise: exercise('squat', 'Back squat'),
            sets: [setLog(1, 110, 3, DateTime(2026, 10, 13, 18))],
          ),
        ],
      ),
      session(
        id: '3',
        finishedAt: DateTime(2026, 10, 6, 18),
        duration: const Duration(minutes: 45),
        exercises: [
          ExerciseLog(
            exercise: bench,
            sets: [setLog(1, 60, 10, DateTime(2026, 10, 6, 18))],
          ),
        ],
      ),
      session(
        id: '4',
        finishedAt: DateTime(2026, 9, 22, 18),
        duration: const Duration(minutes: 20),
        exercises: [
          ExerciseLog(
            exercise: bench,
            sets: [setLog(1, 50, 10, DateTime(2026, 9, 22, 18))],
          ),
        ],
      ),
      WorkoutSession(
        id: 'active',
        workoutId: 'active',
        workoutName: 'Active',
        startedAt: DateTime(2026, 10, 21),
        followsRotation: true,
        exercises: [ExerciseLog(exercise: squat)],
      ),
    ];

    final stats = calculateStats(
      history,
      now: DateTime(2026, 10, 21, 12),
      weekStart: StatsWeekStart.monday,
    );

    expect(stats.totalWorkouts, 4);
    expect(stats.workoutsThisWeek, 1);
    expect(stats.workoutsThisMonth, 3);
    expect(stats.weeklyStreak, 3);
    expect(stats.totalDuration, const Duration(minutes: 155));
    expect(stats.averageDuration, const Duration(minutes: 38, seconds: 45));
    expect(stats.completedSets, 4);
    expect(stats.totalSets, 6);
    expect(stats.completionRate, closeTo(4 / 6, .0001));
    expect(stats.skippedSets, 2);
    expect(stats.skippedExercises, 1);
    expect(stats.totalVolume, 1930);
    expect(stats.personalBests, hasLength(2));
    final squatBest = stats.personalBests.singleWhere(
      (best) => best.exerciseId == 'squat',
    );
    expect(squatBest.nameSnapshot, 'Back squat');
    expect(squatBest.weight, 110);
    expect(squatBest.reps, 3);
  });

  test('uses locale-specific week starts and keeps last week streak alive', () {
    expect(
      startOfWeek(DateTime(2026, 10, 18), StatsWeekStart.monday),
      DateTime(2026, 10, 12),
    );
    expect(
      startOfWeek(DateTime(2026, 10, 18), StatsWeekStart.saturday),
      DateTime(2026, 10, 17),
    );

    final finished = DateTime(2026, 10, 16);
    final stats = calculateStats(
      [
        session(
          id: 'last-week',
          finishedAt: finished,
          duration: const Duration(minutes: 30),
          exercises: [
            ExerciseLog(
              exercise: exercise('a', 'A'),
              sets: [setLog(1, 10, 10, finished)],
            ),
          ],
        ),
      ],
      now: DateTime(2026, 10, 21),
      weekStart: StatsWeekStart.monday,
    );
    expect(stats.workoutsThisWeek, 0);
    expect(stats.weeklyStreak, 1);
  });
}
