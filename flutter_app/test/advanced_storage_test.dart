import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'advanced_fixtures.dart' show advancedExercise;
import 'support.dart';

void main() {
  sqfliteFfiInit();
  test('fresh SQLite database requires an initial language choice', () async {
    final temp = Directory.systemTemp.createTempSync('gimy-language-fresh-');
    final path = '${temp.path}/fresh.db';
    final repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);

    final data = await repo.load();

    expect(data.settings.hasChosenLanguage, false);
    expect(data.settings.languageCode, 'en');
    expect(data.settings.hasRequestedNotificationPermission, false);
    expect(await (await repo.database).getVersion(), 10);
    await repo.close();
    temp.deleteSync(recursive: true);
  });

  test('SQLite preserves advanced program, partial stage, deadline and history snapshot', () async {
    final temp = Directory.systemTemp.createTempSync('gimy-advanced-');
    final path = '${temp.path}/advanced.db';
    var repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    var c = GimyController(repo);
    await c.load();
    final w = Workout(
      id: 'advanced',
      name: 'Advanced',
      exercises: [
        advancedExercise('A', sets: 1, group: 'g'),
        advancedExercise('B', sets: 2, group: 'g', drop: true, pyramid: true),
      ],
    );
    expect(await c.saveProgram([w]), true);
    await c.start(w, followsRotation: true);
    await c.logSet(60, 10);
    await c.logSet(41.5, 11);
    expect(c.state.draft!.stageNumber, 2);
    await repo.close();
    c.dispose();
    repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    c = GimyController(repo);
    await c.load();
    expect(c.state.workouts.single.toJson(), w.toJson());
    expect(c.state.draft!.current.exercise.id, 'B');
    expect(c.state.draft!.setNumber, 1);
    expect(c.state.draft!.stageNumber, 2);
    expect(
      c.state.draft!.current.sets.first.effectiveStages.single.weight,
      41.5,
    );
    await c.logSet(60, 10, skip: true);
    await c.logSet(50, 12);
    final deadline = c.state.draft!.restUntil;
    expect(deadline, isNotNull);
    await repo.close();
    c.dispose();
    repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    c = GimyController(repo);
    await c.load();
    expect(c.state.draft!.restUntil, deadline);
    expect(c.state.draft!.setNumber, 2);
    expect(c.state.draft!.stageNumber, 1);
    await c.skipRest();
    await c.logSet(80, 8);
    await c.logSet(65, 8);
    await c.logSet(50, 10);
    expect(c.state.draft!.completedSets, 3);
    expect(await c.finish(), true);
    await c.saveProgram([workout('replacement')]);
    await repo.close();
    c.dispose();
    repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    final history = (await repo.load()).history.single;
    expect(history.exercises[1].exercise.toJson(), w.exercises[1].toJson());
    expect(
      history.exercises[1].sets.first.effectiveStages.map((s) => s.skipped),
      [false, true, false],
    );
    expect(history.completedSets, 3);
    await repo.close();
    temp.deleteSync(recursive: true);
  });

  test('SQLite persists and resets both tutorial flags', () async {
    final temp = Directory.systemTemp.createTempSync('gimy-tours-');
    final path = '${temp.path}/tours.db';
    var repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    var controller = GimyController(repo);
    await controller.load();

    expect(controller.state.settings.hasSeenHomeTour, false);
    expect(controller.state.settings.hasSeenWorkoutTour, false);
    expect(await controller.completeHomeTour(), true);
    expect(await controller.completeWorkoutTour(), true);
    await repo.close();
    controller.dispose();

    repo = SqliteGimyRepository(path: path, factory: databaseFactoryFfi);
    controller = GimyController(repo);
    await controller.load();
    expect(controller.state.settings.hasSeenHomeTour, true);
    expect(controller.state.settings.hasSeenWorkoutTour, true);
    expect(await controller.replayTours(), true);
    expect(controller.state.settings.hasSeenHomeTour, false);
    expect(controller.state.settings.hasSeenWorkoutTour, false);

    await repo.close();
    controller.dispose();
    temp.deleteSync(recursive: true);
  });

  for (final version in [1, 2, 3, 4, 5, 6, 7, 8, 9]) {
    test(
      'real schema v$version migration preserves old program/history/active draft/settings',
      () async {
        final temp = Directory.systemTemp.createTempSync('gimy-migration-');
        final path = '${temp.path}/legacy.db';
        final db = await databaseFactoryFfi.openDatabase(
          path,
          options: OpenDatabaseOptions(
            version: version,
            onCreate: (db, _) async {
              for (final sql in [
                'CREATE TABLE local_user (id TEXT PRIMARY KEY)',
                'CREATE TABLE program (id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES local_user(id))',
                'CREATE TABLE workout (id TEXT PRIMARY KEY, program_id TEXT NOT NULL REFERENCES program(id), name TEXT NOT NULL, order_index INTEGER NOT NULL)',
                'CREATE TABLE exercise (id TEXT PRIMARY KEY, workout_id TEXT NOT NULL REFERENCES workout(id) ON DELETE CASCADE, name TEXT NOT NULL, order_index INTEGER NOT NULL, default_sets INTEGER NOT NULL CHECK(default_sets >= 1), default_reps INTEGER NOT NULL CHECK(default_reps >= 1), default_weight REAL NOT NULL CHECK(default_weight >= 0))',
                'CREATE TABLE settings (id INTEGER PRIMARY KEY CHECK(id = 1), rest_enabled INTEGER NOT NULL, rest_seconds INTEGER NOT NULL, next_workout_index INTEGER NOT NULL)',
                'CREATE TABLE active_session (id INTEGER PRIMARY KEY CHECK(id = 1), snapshot TEXT NOT NULL)',
                'CREATE TABLE session (id TEXT PRIMARY KEY, workout_id TEXT NOT NULL, workout_name TEXT NOT NULL, started_at TEXT NOT NULL, finished_at TEXT NOT NULL, follows_rotation INTEGER NOT NULL)',
                'CREATE TABLE session_exercise (id TEXT PRIMARY KEY, session_id TEXT NOT NULL REFERENCES session(id), exercise_id TEXT NOT NULL, name TEXT NOT NULL, order_index INTEGER NOT NULL, skipped INTEGER NOT NULL, planned_sets INTEGER NOT NULL, default_reps INTEGER NOT NULL, default_weight REAL NOT NULL)',
                'CREATE TABLE session_set (exercise_session_id TEXT NOT NULL REFERENCES session_exercise(id), set_number INTEGER NOT NULL, weight REAL NOT NULL, reps INTEGER NOT NULL, skipped INTEGER NOT NULL, completed_at TEXT NOT NULL, PRIMARY KEY(exercise_session_id, set_number))',
              ]) {
                await db.execute(sql);
              }
              if (version >= 2) {
                await db.execute(
                  "ALTER TABLE settings ADD COLUMN language_code TEXT NOT NULL DEFAULT 'en'",
                );
                await db.execute(
                  "ALTER TABLE settings ADD COLUMN seen_tips TEXT NOT NULL DEFAULT '[]'",
                );
                await db.execute(
                  "ALTER TABLE exercise ADD COLUMN advanced_json TEXT NOT NULL DEFAULT '{}'",
                );
                await db.execute(
                  "ALTER TABLE session_set ADD COLUMN stages_json TEXT NOT NULL DEFAULT '[]'",
                );
              }
              if (version >= 3) {
                await db.execute(
                  "ALTER TABLE session_exercise ADD COLUMN snapshot_json TEXT NOT NULL DEFAULT '{}'",
                );
              }
              if (version >= 4) {
                await db.execute(
                  'ALTER TABLE settings ADD COLUMN has_seen_home_tour INTEGER NOT NULL DEFAULT 0',
                );
                await db.execute(
                  'ALTER TABLE settings ADD COLUMN has_seen_workout_tour INTEGER NOT NULL DEFAULT 0',
                );
              }
              if (version >= 5) {
                await db.execute(
                  'ALTER TABLE settings ADD COLUMN has_chosen_language INTEGER NOT NULL DEFAULT 1',
                );
              }
              if (version >= 6) {
                await db.execute(
                  "ALTER TABLE exercise ADD COLUMN exercise_type TEXT NOT NULL DEFAULT 'standard'",
                );
                await db.execute(
                  'ALTER TABLE exercise ADD COLUMN default_duration_seconds INTEGER',
                );
                await db.execute(
                  'ALTER TABLE session_set ADD COLUMN target_duration_seconds INTEGER',
                );
                await db.execute(
                  'ALTER TABLE session_set ADD COLUMN actual_duration_seconds INTEGER',
                );
              }
              if (version >= 7) {
                await db.execute(
                  'ALTER TABLE settings ADD COLUMN has_requested_notification_permission INTEGER NOT NULL DEFAULT 0',
                );
              }
              if (version >= 8) {
                await db.execute(
                  'ALTER TABLE exercise ADD COLUMN super_set_id TEXT',
                );
                await db.execute(
                  'ALTER TABLE exercise ADD COLUMN super_set_name TEXT',
                );
              }
              if (version >= 9) {
                await db.execute(
                  'ALTER TABLE session_exercise ADD COLUMN deferred INTEGER NOT NULL DEFAULT 0',
                );
              }
            },
          ),
        );
        await db.insert('local_user', {'id': 'local-user'});
        await db.insert('program', {
          'id': 'personal-program',
          'user_id': 'local-user',
        });
        await db.insert('workout', {
          'id': 'w',
          'program_id': 'personal-program',
          'name': 'Old program',
          'order_index': 0,
        });
        await db.insert('exercise', {
          'id': 'e',
          'workout_id': 'w',
          'name': 'Squat',
          'order_index': 0,
          'default_sets': 3,
          'default_reps': 10,
          'default_weight': 60,
          if (version >= 2)
            'advanced_json': jsonEncode({'supersetGroupId': 'legacy-group'}),
        });
        await db.insert('settings', {
          'id': 1,
          'rest_enabled': 1,
          'rest_seconds': 120,
          'next_workout_index': 0,
          if (version >= 2) 'language_code': 'fa',
        });
        const stamp = '2026-10-19T18:00:00.000';
        await db.insert('session', {
          'id': 's',
          'workout_id': 'w',
          'workout_name': 'Old workout',
          'started_at': stamp,
          'finished_at': '2026-10-19T18:10:00.000',
          'follows_rotation': 1,
        });
        await db.insert('session_exercise', {
          'id': 'se',
          'session_id': 's',
          'exercise_id': 'e',
          'name': 'Original squat',
          'order_index': 0,
          'skipped': 0,
          'planned_sets': 3,
          'default_reps': 10,
          'default_weight': 60,
        });
        await db.insert('session_set', {
          'exercise_session_id': 'se',
          'set_number': 1,
          'weight': 62.5,
          'reps': 9,
          'skipped': 0,
          'completed_at': stamp,
        });
        final legacyDraft = {
          'id': 'draft',
          'workoutId': 'w',
          'workoutName': 'Old program',
          'startedAt': stamp,
          'followsRotation': true,
          'exerciseIndex': 0,
          'restUntil': '2026-10-19T18:02:00.000',
          'finishedAt': null,
          'exercises': [
            {
              'exercise': {
                'id': 'e',
                'name': 'Squat',
                'sets': 3,
                'reps': 10,
                'weight': 60,
              },
              'skipped': false,
              'sets': [
                {
                  'number': 1,
                  'weight': 62.5,
                  'reps': 9,
                  'skipped': false,
                  'completedAt': stamp,
                },
              ],
            },
          ],
        };
        await db.insert('active_session', {
          'id': 1,
          'snapshot': jsonEncode(legacyDraft),
        });
        await db.close();
        final repo = SqliteGimyRepository(
          path: path,
          factory: databaseFactoryFfi,
        );
        final data = await repo.load();
        expect(data.workouts.single.exercises.single.dropSetEnabled, false);
        expect(
          data.workouts.single.exercises.single.normalizedTemplates.length,
          3,
        );
        expect(
          data.history.single.exercises.single.exercise.name,
          'Original squat',
        );
        expect(
          data
              .history
              .single
              .exercises
              .single
              .sets
              .single
              .effectiveStages
              .single
              .weight,
          62.5,
        );
        expect(data.draft!.setNumber, 2);
        expect(data.draft!.stageNumber, 1);
        expect(data.draft!.initialWeight, 62.5);
        expect(
          data.draft!.restUntil,
          DateTime.parse('2026-10-19T18:02:00.000'),
        );
        expect(data.settings.restSeconds, 120);
        expect(data.settings.hasChosenLanguage, true);
        expect(data.settings.languageCode, version < 5 ? 'en' : 'fa');
        expect(
          data.workouts.single.exercises.single.exerciseType,
          ExerciseType.standard,
        );
        expect(
          data.workouts.single.exercises.single.defaultDurationSeconds,
          isNull,
        );
        expect(
          data.workouts.single.exercises.single.superSetId,
          version < 2 ? isNull : 'legacy-group',
        );
        expect(data.settings.hasSeenHomeTour, false);
        expect(data.settings.hasSeenWorkoutTour, false);
        expect(data.settings.hasRequestedNotificationPermission, false);
        expect(data.programs.single.id, 'personal-program');
        expect(data.programs.single.name, 'برنامه اصلی');
        expect(data.activeProgramId, 'personal-program');
        expect(data.history.single.programId, 'personal-program');
        expect(data.history.single.programName, 'برنامه اصلی');
        expect(await (await repo.database).getVersion(), 10);
        await repo.close();
        temp.deleteSync(recursive: true);
      },
    );
  }
}
