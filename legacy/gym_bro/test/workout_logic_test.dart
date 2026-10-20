import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bro/domain/models.dart';
import 'package:gym_bro/domain/workout_logic.dart';
import 'package:gym_bro/data/local_workout_repository.dart';

void main() {
  test('volume calculates actual completed sets', () {
    const set = CompletedSet(weightKg: 60, reps: 10);
    expect(set.volume, 600);
  });

  test('readiness is deterministic', () {
    expect(
      calculateReadiness(energy: 0, condition: 0, sleep: 0, soreness: 2),
      Readiness.recoveryNeeded,
    );
    expect(
      calculateReadiness(energy: 2, condition: 2, sleep: 2, soreness: 0),
      Readiness.normal,
    );
  });

  test('progression increases only after all sets reach top range', () {
    const target = PlannedExercise(
      exerciseId: 'bench',
      sets: 3,
      minReps: 8,
      maxReps: 10,
      targetWeightKg: 60,
      restSeconds: 90,
    );
    const exercise = SessionExercise(
      exerciseId: 'bench',
      exerciseName: 'Bench',
      target: target,
      sets: [
        CompletedSet(weightKg: 60, reps: 10),
        CompletedSet(weightKg: 60, reps: 10),
        CompletedSet(weightKg: 60, reps: 10),
      ],
    );
    expect(nextWeightSuggestion(exercise), contains('62.5'));
  });

  test('schedule override moves a workout to a chosen date', () {
    final seed = demoData();
    final date = DateTime(2026, 9, 22);
    final moved = seed.copyWith(
      schedule: [ScheduleEntry(date: date, planId: seed.plans.first.id)],
    );

    expect(planForDate(moved, date)?.id, seed.plans.first.id);
  });

  test('skipped schedule entry removes the workout only for that date', () {
    final seed = demoData();
    final monday = DateTime(2026, 9, 21);
    final skipped = seed.copyWith(
      schedule: [
        ScheduleEntry(
          date: monday,
          planId: seed.plans.first.id,
          status: ScheduleStatus.skipped,
        ),
      ],
    );

    expect(planForDate(skipped, monday), isNull);
    expect(
      planForDate(skipped, monday.add(const Duration(days: 7)))?.id,
      seed.plans.first.id,
    );
  });

  test('built-in exercise catalog is complete and internally consistent', () {
    final exercises = demoData().exercises;
    final ids = exercises.map((exercise) => exercise.id).toSet();

    expect(exercises.length, greaterThanOrEqualTo(80));
    expect(ids.length, exercises.length);
    for (final exercise in exercises) {
      expect(exercise.name.trim(), isNotEmpty);
      expect(exercise.primaryMuscle.trim(), isNotEmpty);
      expect(exercise.instructions.trim(), isNotEmpty);
      expect(
        exercise.alternativeIds.where((id) => !ids.contains(id)),
        isEmpty,
        reason: 'Unknown alternative for ${exercise.name}',
      );
    }
  });

  test('recovery readiness reduces sets and increases rest', () {
    const target = PlannedExercise(
      exerciseId: 'bench',
      sets: 3,
      minReps: 8,
      maxReps: 10,
      targetWeightKg: 60,
      restSeconds: 90,
    );

    final adapted = exercisesForReadiness(const [
      target,
    ], Readiness.recoveryNeeded).single;

    expect(adapted.sets, 2);
    expect(adapted.restSeconds, 120);
  });

  test('active workout draft survives JSON round trip', () {
    final seed = demoData();
    final draft = WorkoutDraft(
      planId: seed.plans.first.id,
      startedAt: DateTime(2026, 9, 22, 10),
      readiness: Readiness.normal,
      exercises: seed.plans.first.exercises,
      actualSets: const {
        'bench': [CompletedSet(weightKg: 60, reps: 9)],
      },
    );

    final decoded = AppData.decode(seed.copyWith(activeDraft: draft).encode());

    expect(decoded.activeDraft?.planId, seed.plans.first.id);
    expect(decoded.activeDraft?.actualSets['bench']?.single.reps, 9);
  });
}
