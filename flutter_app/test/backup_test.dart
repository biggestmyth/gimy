import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/backup.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support.dart';

WorkoutSession completedSession(String id, Workout plan) {
  final started = DateTime.utc(2026, 10, 20, 10);
  return WorkoutSession(
    id: id,
    workoutId: plan.id,
    workoutName: plan.name,
    startedAt: started,
    finishedAt: started.add(const Duration(minutes: 12)),
    followsRotation: true,
    exerciseIndex: plan.exercises.length,
    exercises: [
      for (final exercise in plan.exercises)
        ExerciseLog(
          exercise: exercise,
          sets: [
            SetLog(
              number: 1,
              weight: exercise.weight,
              reps: exercise.reps,
              skipped: false,
              completedAt: started.add(const Duration(minutes: 1)),
              targetDurationSeconds: exercise.defaultDurationSeconds,
              actualDurationSeconds: exercise.defaultDurationSeconds,
            ),
          ],
        ),
    ],
  );
}

void main() {
  sqfliteFfiInit();

  test('versioned backup round-trips plan, timed data and history', () {
    const timed = ProgramExercise(
      id: 'plank',
      name: 'Plank',
      sets: 2,
      reps: 1,
      weight: 0,
      exerciseType: ExerciseType.setsAndDuration,
      defaultDurationSeconds: 120,
      superSetId: 'core',
      superSetName: 'Core finisher',
    );
    final plan = Workout(id: 'a', name: 'A', exercises: const [timed]);
    final state = LocalState(
      workouts: [plan],
      history: [completedSession('session-a', plan)],
    );

    final encoded = encodeBackup(
      state,
      generatedAt: DateTime.utc(2026, 10, 20),
    );
    final decoded = decodeBackup(encoded);

    expect(encoded, contains('"format": "gimy_backup"'));
    expect(encoded, contains('"databaseSchemaVersion": 8'));
    expect(
      decoded.workouts.single.exercises.single.exerciseType,
      ExerciseType.setsAndDuration,
    );
    expect(
      decoded.workouts.single.exercises.single.superSetName,
      'Core finisher',
    );
    expect(
      decoded.history.single.exercises.single.sets.single.actualDurationSeconds,
      120,
    );
  });

  test('invalid, duplicate and future backups are rejected', () {
    expect(() => decodeBackup('{}'), throwsA(isA<BackupException>()));
    expect(
      () =>
          decodeBackup('{"format":"gimy_backup","formatVersion":99,"data":{}}'),
      throwsA(
        isA<BackupException>().having(
          (error) => error.code,
          'code',
          'newerVersion',
        ),
      ),
    );
    final plan = workout('same');
    final source = encodeBackup(LocalState(workouts: [plan, plan]));
    expect(
      () => decodeBackup(source),
      throwsA(
        isA<BackupException>().having(
          (error) => error.code,
          'code',
          'duplicates',
        ),
      ),
    );
  });

  test('merge is idempotent and replace keeps device settings', () {
    final currentPlan = workout('current');
    final importedPlan = workout('imported');
    final importedSession = completedSession('imported-session', importedPlan);
    final current = LocalState(
      workouts: [currentPlan],
      settings: const AppSettings(
        languageCode: 'fa',
        hasChosenLanguage: true,
        restSeconds: 45,
      ),
    );
    final incoming = BackupData(
      workouts: [currentPlan, importedPlan],
      history: [importedSession],
    );

    final first = resolveImport(current, incoming, ImportMode.merge);
    final second = resolveImport(first.state, incoming, ImportMode.merge);
    expect(first.workoutsAdded, 1);
    expect(first.sessionsAdded, 1);
    expect(second.workoutsAdded, 0);
    expect(second.sessionsAdded, 0);
    expect(second.state.workouts, hasLength(2));
    expect(second.state.history, hasLength(1));

    final replaced = resolveImport(current, incoming, ImportMode.replace);
    expect(replaced.state.settings.languageCode, 'fa');
    expect(replaced.state.settings.restSeconds, 45);
  });

  test('SQLite replaces plan and history in one persistent state', () async {
    final repository = SqliteGimyRepository(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    final oldPlan = workout('old');
    await repository.saveProgram([oldPlan], const AppSettings());
    final newPlan = workout('new', sets: 1, exercises: 2);
    final replacement = LocalState(
      workouts: [newPlan],
      settings: const AppSettings(languageCode: 'fa', hasChosenLanguage: true),
      history: [completedSession('new-session', newPlan)],
    );

    await repository.replaceState(replacement);
    final restored = await repository.load();
    expect(restored.workouts.single.id, 'new');
    expect(restored.history.single.id, 'new-session');
    expect(restored.history.single.exercises, hasLength(2));
    expect(restored.settings.languageCode, 'fa');
    expect(restored.draft, isNull);
    await repository.close();
  });
}
