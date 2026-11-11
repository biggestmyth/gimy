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
      scope: BackupScope.all,
      appVersion: '2.3.0+14',
      exportedAt: DateTime.utc(2026, 10, 20),
    );
    final decoded = decodeBackup(encoded);

    expect(encoded, contains('"format": "gimy_backup"'));
    expect(encoded, contains('"databaseSchemaVersion": 10'));
    expect(encoded, contains('"formatVersion": 2'));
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
    final source = encodeBackup(
      LocalState(workouts: [plan, plan]),
      scope: BackupScope.plan,
      appVersion: 'test',
    );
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
      scope: BackupScope.all,
      workouts: [currentPlan, importedPlan],
      history: [importedSession],
    );

    final first = resolveImport(current, incoming, ImportMode.merge);
    final second = resolveImport(first.state, incoming, ImportMode.merge);
    expect(first.programsAdded, 1);
    expect(first.workoutsAdded, 2);
    expect(first.sessionsAdded, 1);
    expect(second.workoutsAdded, 0);
    expect(second.sessionsAdded, 0);
    expect(second.state.programs, hasLength(2));
    expect(
      second.state.programs.expand((program) => program.workouts),
      hasLength(3),
    );
    expect(second.state.history, hasLength(1));

    final replaced = resolveImport(current, incoming, ImportMode.replace);
    expect(replaced.state.settings.languageCode, 'fa');
    expect(replaced.state.settings.restSeconds, 45);
  });

  test('scope-safe replacement preserves unrelated data and settings', () {
    final currentPlan = workout('current');
    final importedPlan = workout('imported');
    final existingSession = completedSession('existing', currentPlan);
    final current = LocalState(
      workouts: [currentPlan],
      history: [existingSession],
      settings: const AppSettings(nextWorkoutIndex: 4, languageCode: 'fa'),
    );

    final planResult = resolveImport(
      current,
      BackupData(
        scope: BackupScope.plan,
        workouts: [importedPlan],
        history: const [],
      ),
      ImportMode.replace,
    );
    expect(planResult.state.workouts.single.id, 'imported');
    expect(planResult.state.history.single.id, 'existing');
    expect(planResult.state.settings.languageCode, 'fa');

    final importedSession = completedSession('new-history', importedPlan);
    final historyResult = resolveImport(
      current,
      BackupData(
        scope: BackupScope.history,
        workouts: const [],
        history: [importedSession],
      ),
      ImportMode.replace,
    );
    expect(historyResult.state.workouts.single.id, 'current');
    expect(historyResult.state.history.single.id, 'new-history');
    expect(historyResult.state.settings.nextWorkoutIndex, 4);
  });

  test('empty sample is valid to preview but rejected before mutation', () {
    final decoded = decodeBackup(
      encodeEmptyBackupExample(
        appVersion: 'test',
        exportedAt: DateTime.utc(2026),
      ),
    );
    expect(decoded.isEmpty, true);
    expect(
      () => resolveImport(
        LocalState(workouts: [workout('current')]),
        decoded,
        ImportMode.replace,
      ),
      throwsA(
        isA<BackupException>().having((error) => error.code, 'code', 'empty'),
      ),
    );
  });

  test('merge remaps conflicting IDs instead of overwriting records', () {
    final currentPlan = workout('same');
    final conflictingPlan = Workout(
      id: 'same',
      name: 'Different payload',
      exercises: const [
        ProgramExercise(
          id: 'same-0',
          name: 'Different exercise',
          sets: 1,
          reps: 8,
          weight: 20,
        ),
      ],
    );
    final result = resolveImport(
      LocalState(workouts: [currentPlan]),
      BackupData(
        scope: BackupScope.plan,
        workouts: [conflictingPlan],
        history: const [],
      ),
      ImportMode.merge,
    );
    expect(result.state.programs, hasLength(2));
    final importedProgram = result.state.programs.last;
    expect(importedProgram.workouts.single.id, isNot('same'));
    expect(
      importedProgram.workouts.single.exercises.single.id,
      isNot('same-0'),
    );
    expect(result.remapped, 3);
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

  test('SQLite scoped replacement preserves unrelated records', () async {
    final repository = SqliteGimyRepository(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    addTearDown(repository.close);
    final oldPlan = workout('old', sets: 1);
    await repository.replaceState(
      LocalState(
        workouts: [oldPlan],
        history: [completedSession('old-session', oldPlan)],
      ),
    );
    final newPlan = workout('new', sets: 1);
    await repository.replaceState(
      LocalState(workouts: [newPlan]),
      replaceHistory: false,
    );
    var restored = await repository.load();
    expect(restored.workouts.single.id, 'new');
    expect(restored.history.single.id, 'old-session');

    await repository.replaceState(
      LocalState(
        workouts: [newPlan],
        history: [completedSession('new-session', newPlan)],
      ),
      replacePlan: false,
    );
    restored = await repository.load();
    expect(restored.workouts.single.id, 'new');
    expect(restored.history.single.id, 'new-session');
  });

  test(
    'SQLite import transaction rolls back completely on insert failure',
    () async {
      final repository = SqliteGimyRepository(
        path: inMemoryDatabasePath,
        factory: databaseFactoryFfi,
      );
      addTearDown(repository.close);
      final oldPlan = workout('old');
      await repository.saveProgram([oldPlan], const AppSettings());
      const duplicateExercise = ProgramExercise(
        id: 'duplicate',
        name: 'Duplicate',
        sets: 1,
        reps: 10,
        weight: 20,
      );
      final invalidAcrossWorkouts = LocalState(
        workouts: const [
          Workout(id: 'one', name: 'One', exercises: [duplicateExercise]),
          Workout(id: 'two', name: 'Two', exercises: [duplicateExercise]),
        ],
      );

      await expectLater(
        repository.replaceState(invalidAcrossWorkouts),
        throwsA(anything),
      );
      final restored = await repository.load();
      expect(restored.workouts.single.id, 'old');
    },
  );
}
