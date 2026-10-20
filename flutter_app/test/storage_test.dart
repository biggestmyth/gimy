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
}
