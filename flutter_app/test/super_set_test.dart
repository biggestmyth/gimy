import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/session_logic.dart';
import 'package:gimy/core/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

ProgramExercise exercise(String id, {String? group, String? groupName}) =>
    ProgramExercise(
      id: id,
      name: id.toUpperCase(),
      sets: 1,
      reps: 10,
      weight: 40,
      superSetId: group,
      superSetName: groupName,
    );

void main() {
  test('named super set runs back to back and rests after the round', () {
    final now = DateTime(2026, 10, 22, 18);
    const settings = AppSettings(restEnabled: true, restSeconds: 90);
    final workout = Workout(
      id: 'w',
      name: 'Workout',
      exercises: [
        exercise('a', group: 'g', groupName: 'Chest circuit'),
        exercise('b', group: 'g', groupName: 'Chest circuit'),
        exercise('c', group: 'g', groupName: 'Chest circuit'),
        exercise('d'),
      ],
    );
    var session = beginSession(workout, followsRotation: true, now: now);

    session = recordSet(
      session,
      weight: 40,
      reps: 10,
      skip: false,
      skipExercise: false,
      settings: settings,
      now: now,
    );
    expect(session.current.exercise.id, 'b');
    expect(session.restUntil, isNull);

    session = recordSet(
      session,
      weight: 40,
      reps: 10,
      skip: false,
      skipExercise: false,
      settings: settings,
      now: now,
    );
    expect(session.current.exercise.id, 'c');
    expect(session.restUntil, isNull);

    session = recordSet(
      session,
      weight: 40,
      reps: 10,
      skip: false,
      skipExercise: false,
      settings: settings,
      now: now,
    );
    expect(session.current.exercise.id, 'd');
    expect(session.restUntil, now.add(const Duration(seconds: 90)));
    expect(
      session.exercises.take(3).every((log) => log.sets.length == 1),
      true,
    );
  });

  test(
    'deleting members preserves order indexes and a permitted lone member',
    () async {
      sqfliteFfiInit();
      final temp = Directory.systemTemp.createTempSync('gimy-super-set-');
      addTearDown(() => temp.deleteSync(recursive: true));
      final repository = SqliteGimyRepository(
        path: '${temp.path}/gimy.db',
        factory: databaseFactoryFfi,
      );
      addTearDown(repository.close);
      final initialState = await repository.load();
      final original = [
        exercise('a', group: 'g', groupName: 'Chest circuit'),
        exercise('b', group: 'g', groupName: 'Chest circuit'),
        exercise('c', group: 'g', groupName: 'Chest circuit'),
        exercise('d'),
      ];

      final afterFirstDelete = normalizeSuperSetMembership([
        original[0],
        original[2],
        original[3],
      ]);
      await repository.saveProgram([
        Workout(id: 'w', name: 'Workout', exercises: afterFirstDelete),
      ], initialState.settings);
      final database = await repository.database;
      final rows = await database.query('exercise', orderBy: 'order_index');
      expect(rows.map((row) => row['id']), ['a', 'c', 'd']);
      expect(rows.map((row) => row['order_index']), [0, 1, 2]);
      expect(rows.take(2).map((row) => row['super_set_id']).toSet(), {'g'});
      expect(rows.take(2).map((row) => row['super_set_name']).toSet(), {
        'Chest circuit',
      });

      final afterSecondDelete = normalizeSuperSetMembership([
        afterFirstDelete.first,
        afterFirstDelete.last,
      ]);
      expect(afterSecondDelete.first.superSetId, 'g');
      expect(afterSecondDelete.first.superSetName, 'Chest circuit');
    },
  );
}
