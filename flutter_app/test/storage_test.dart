import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support.dart';

void main() {
  sqfliteFfiInit();
  test('SQLite restores active set, snapshots history, atomically finishes and preserves order', () async {
    final temp = Directory.systemTemp.createTempSync('gimy-storage-test-');
    final path = '${temp.path}/gimy.db';
    var repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    var c = GimyController(repo);
    await c.load();
    expect(c.state.workouts, isEmpty);
    await c.saveProgram([workout('a'), workout('b')]);
    await c.changeRest(false, 120);
    await c.start(c.suggested!, followsRotation: true);
    await c.logSet(60, 10);
    await repo.close();
    repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    c = GimyController(repo);
    await c.load();
    expect(c.state.draft!.setNumber, 2);
    expect(c.state.settings.restSeconds, 120);
    await c.logSet(62.5, 9);
    final completed = c.state.draft!;
    expect(await c.finish(), true);
    await repo.finish(
      completed,
      c.state.settings.copyWith(nextWorkoutIndex: 0),
    );
    await c.load();
    expect(c.state.history.length, 1);
    expect(c.suggested!.id, 'b');
    expect(c.state.draft, isNull);
    await c.saveProgram([
      Workout(
        id: 'b',
        name: 'Renamed B',
        exercises: [
          const ProgramExercise(
            id: 'new',
            name: 'New move',
            sets: 1,
            reps: 8,
            weight: 0,
          ),
        ],
      ),
    ]);
    await repo.close();
    repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    final saved = await repo.load();
    expect(saved.history.single.workoutName, 'Workout a');
    expect(saved.history.single.exercises.single.exercise.name, 'Exercise a-0');
    expect(saved.history.single.exercises.single.sets.last.weight, 62.5);
    expect(saved.workouts.single.name, 'Renamed B');
    await repo.close();
    temp.deleteSync(recursive: true);
  });

  test('invalid program never replaces stored valid data', () async {
    final repo = SqliteGimyRepository(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    await repo.saveProgram([workout('a')], const AppSettings());
    await expectLater(
      repo.saveProgram([
        const Workout(id: 'bad', name: '', exercises: []),
      ], const AppSettings()),
      throwsArgumentError,
    );
    expect((await repo.load()).workouts.single.id, 'a');
    await repo.close();
  });

  test(
    'history edits only set values and deletion removes all child rows',
    () async {
      final repo = SqliteGimyRepository(
        path: inMemoryDatabasePath,
        factory: databaseFactoryFfi,
      );
      final controller = GimyController(repo);
      await controller.load();
      final program = workout('history', sets: 1);
      await controller.saveProgram([program]);
      await controller.changeRest(false, 90);
      await controller.start(program, followsRotation: true);
      await controller.logSet(60, 10);
      await controller.finish();

      final original = controller.state.history.single;
      final exercise = original.exercises.single;
      final set = exercise.sets.single;
      final edited = original.copyWith(
        exercises: [
          ExerciseLog(
            exercise: exercise.exercise,
            sets: [
              SetLog(
                number: set.number,
                weight: 65,
                reps: 8,
                skipped: set.skipped,
                completedAt: set.completedAt,
              ),
            ],
          ),
        ],
      );

      expect(await controller.updateHistorySession(edited), true);
      expect(
        controller.state.history.single.exercises.single.sets.single.weight,
        65,
      );
      expect(controller.state.workouts.single.exercises.single.weight, 60);
      expect(controller.state.settings.nextWorkoutIndex, 0);

      expect(await controller.deleteHistorySession(original.id), true);
      expect(controller.state.history, isEmpty);
      final db = await repo.database;
      expect(await db.query('session'), isEmpty);
      expect(await db.query('session_exercise'), isEmpty);
      expect(await db.query('session_set'), isEmpty);
      await repo.close();
    },
  );

  test(
    'SQLite persists timed program, active progress and history durations',
    () async {
      final temp = Directory.systemTemp.createTempSync('gimy-timed-storage-');
      final path = '${temp.path}/timed.db';
      var repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
      var controller = GimyController(repo);
      await controller.load();
      final timedWorkout = Workout(
        id: 'timed',
        name: 'Timed workout',
        exercises: const [
          ProgramExercise(
            id: 'plank',
            name: 'Plank',
            sets: 2,
            reps: 1,
            weight: 0,
            exerciseType: ExerciseType.setsAndDuration,
            defaultDurationSeconds: 120,
          ),
          ProgramExercise(
            id: 'cycling',
            name: 'Cycling',
            sets: 1,
            reps: 1,
            weight: 0,
            exerciseType: ExerciseType.durationOnly,
            defaultDurationSeconds: 1200,
          ),
        ],
      );
      await controller.saveProgram([timedWorkout]);
      await controller.changeRest(false, 90);
      await controller.start(timedWorkout, followsRotation: true);
      await controller.logTimedSet(98);
      await repo.close();
      controller.dispose();

      repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
      controller = GimyController(repo);
      await controller.load();
      expect(
        controller.state.workouts.single.exercises.first.exerciseType,
        ExerciseType.setsAndDuration,
      );
      expect(
        controller.state.draft!.current.sets.single.actualDurationSeconds,
        98,
      );
      await controller.logTimedSet(120);
      await controller.logTimedSet(617);
      await controller.finish();
      await repo.close();
      controller.dispose();

      repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
      final history = (await repo.load()).history.single;
      expect(history.exercises.first.sets.first.targetDurationSeconds, 120);
      expect(history.exercises.first.sets.first.actualDurationSeconds, 98);
      expect(
        history.exercises.last.exercise.exerciseType,
        ExerciseType.durationOnly,
      );
      expect(history.exercises.last.sets.single.actualDurationSeconds, 617);
      await repo.close();
      temp.deleteSync(recursive: true);
    },
  );
}
