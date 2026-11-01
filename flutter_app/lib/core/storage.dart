import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'models.dart';

abstract class GimyRepository {
  Future<LocalState> load();
  Future<void> saveProgram(List<Workout> workouts, AppSettings settings);
  Future<void> saveSettings(AppSettings settings);
  Future<void> saveDraft(WorkoutSession draft);
  Future<void> finish(WorkoutSession session, AppSettings settings);
  Future<void> updateHistorySession(WorkoutSession session);
  Future<void> deleteHistorySession(String sessionId);
  Future<void> replaceState(
    LocalState state, {
    bool replacePlan = true,
    bool replaceHistory = true,
  });
}

class SqliteGimyRepository implements GimyRepository {
  SqliteGimyRepository({this.path, DatabaseFactory? factory})
    : factory = factory ?? databaseFactory;
  final String? path;
  final DatabaseFactory factory;
  Database? _database;
  Future<Database>
  get database async => _database ??= await factory.openDatabase(
    path ?? '${await getDatabasesPath()}/gimy_v1.db',
    options: OpenDatabaseOptions(
      version: 9,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE local_user (id TEXT PRIMARY KEY)');
        await db.execute(
          'CREATE TABLE program (id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES local_user(id))',
        );
        await db.execute(
          'CREATE TABLE workout (id TEXT PRIMARY KEY, program_id TEXT NOT NULL REFERENCES program(id), name TEXT NOT NULL, order_index INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE exercise (id TEXT PRIMARY KEY, workout_id TEXT NOT NULL REFERENCES workout(id) ON DELETE CASCADE, name TEXT NOT NULL, order_index INTEGER NOT NULL, default_sets INTEGER NOT NULL CHECK(default_sets >= 1), default_reps INTEGER NOT NULL CHECK(default_reps >= 1), default_weight REAL NOT NULL CHECK(default_weight >= 0), exercise_type TEXT NOT NULL DEFAULT \'standard\', default_duration_seconds INTEGER, super_set_id TEXT, super_set_name TEXT, advanced_json TEXT NOT NULL DEFAULT \'{}\')',
        );
        await db.execute(
          'CREATE TABLE settings (id INTEGER PRIMARY KEY CHECK(id = 1), rest_enabled INTEGER NOT NULL, rest_seconds INTEGER NOT NULL, next_workout_index INTEGER NOT NULL, language_code TEXT NOT NULL DEFAULT \'en\', has_chosen_language INTEGER NOT NULL DEFAULT 0, seen_tips TEXT NOT NULL DEFAULT \'[]\', has_seen_home_tour INTEGER NOT NULL DEFAULT 0, has_seen_workout_tour INTEGER NOT NULL DEFAULT 0, has_requested_notification_permission INTEGER NOT NULL DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE active_session (id INTEGER PRIMARY KEY CHECK(id = 1), snapshot TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE session (id TEXT PRIMARY KEY, workout_id TEXT NOT NULL, workout_name TEXT NOT NULL, started_at TEXT NOT NULL, finished_at TEXT NOT NULL, follows_rotation INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE session_exercise (id TEXT PRIMARY KEY, session_id TEXT NOT NULL REFERENCES session(id), exercise_id TEXT NOT NULL, name TEXT NOT NULL, order_index INTEGER NOT NULL, skipped INTEGER NOT NULL, deferred INTEGER NOT NULL DEFAULT 0, planned_sets INTEGER NOT NULL, default_reps INTEGER NOT NULL, default_weight REAL NOT NULL, snapshot_json TEXT NOT NULL DEFAULT \'{}\')',
        );
        await db.execute(
          'CREATE TABLE session_set (exercise_session_id TEXT NOT NULL REFERENCES session_exercise(id), set_number INTEGER NOT NULL, weight REAL NOT NULL, reps INTEGER NOT NULL, skipped INTEGER NOT NULL, completed_at TEXT NOT NULL, stages_json TEXT NOT NULL DEFAULT \'[]\', target_duration_seconds INTEGER, actual_duration_seconds INTEGER, PRIMARY KEY(exercise_session_id, set_number))',
        );
        await db.insert('local_user', {'id': 'local-user'});
        await db.insert('program', {
          'id': 'personal-program',
          'user_id': 'local-user',
        });
        await _putSettings(db, const AppSettings());
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE settings ADD COLUMN language_code TEXT NOT NULL DEFAULT 'en'",
          );
          await db.execute(
            "ALTER TABLE settings ADD COLUMN seen_tips TEXT NOT NULL DEFAULT '[]'",
          );
          await db.execute(
            "ALTER TABLE exercise ADD COLUMN advanced_json TEXT NOT NULL DEFAULT '{}' ",
          );
          await db.execute(
            "ALTER TABLE session_set ADD COLUMN stages_json TEXT NOT NULL DEFAULT '[]'",
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            "ALTER TABLE session_exercise ADD COLUMN snapshot_json TEXT NOT NULL DEFAULT '{}'",
          );
        }
        if (oldVersion < 4) {
          await db.execute(
            'ALTER TABLE settings ADD COLUMN has_seen_home_tour INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE settings ADD COLUMN has_seen_workout_tour INTEGER NOT NULL DEFAULT 0',
          );
        }
        if (oldVersion < 5) {
          await db.execute(
            'ALTER TABLE settings ADD COLUMN has_chosen_language INTEGER NOT NULL DEFAULT 1',
          );
          await db.update('settings', {
            'has_chosen_language': 1,
            'language_code': 'en',
          });
        }
        if (oldVersion < 6) {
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
        if (oldVersion < 7) {
          await db.execute(
            'ALTER TABLE settings ADD COLUMN has_requested_notification_permission INTEGER NOT NULL DEFAULT 0',
          );
        }
        if (oldVersion < 8) {
          await db.execute('ALTER TABLE exercise ADD COLUMN super_set_id TEXT');
          await db.execute(
            'ALTER TABLE exercise ADD COLUMN super_set_name TEXT',
          );
        }
        if (oldVersion < 9) {
          await db.execute(
            'ALTER TABLE session_exercise ADD COLUMN deferred INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
    ),
  );

  static Future<void> _putSettings(
    DatabaseExecutor db,
    AppSettings settings,
  ) async {
    await db.insert('settings', {
      'id': 1,
      'rest_enabled': settings.restEnabled ? 1 : 0,
      'rest_seconds': settings.restSeconds,
      'next_workout_index': settings.nextWorkoutIndex,
      'language_code': settings.languageCode,
      'has_chosen_language': settings.hasChosenLanguage ? 1 : 0,
      'seen_tips': jsonEncode(settings.seenTips.toList()),
      'has_seen_home_tour': settings.hasSeenHomeTour ? 1 : 0,
      'has_seen_workout_tour': settings.hasSeenWorkoutTour ? 1 : 0,
      'has_requested_notification_permission':
          settings.hasRequestedNotificationPermission ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<LocalState> load() async {
    final db = await database;
    final rows = await db.query('workout', orderBy: 'order_index');
    final workouts = <Workout>[];
    for (final row in rows) {
      final exercises = await db.query(
        'exercise',
        where: 'workout_id = ?',
        whereArgs: [row['id']],
        orderBy: 'order_index',
      );
      workouts.add(
        Workout(
          id: row['id'] as String,
          name: row['name'] as String,
          exercises: exercises.map((e) {
            final advanced = Map<String, dynamic>.from(
              jsonDecode(e['advanced_json'] as String) as Map,
            );
            return ProgramExercise.fromJson({
              ...advanced,
              'id': e['id'],
              'name': e['name'],
              'sets': e['default_sets'],
              'reps': e['default_reps'],
              'weight': e['default_weight'],
              'exerciseType': e['exercise_type'],
              'defaultDurationSeconds': e['default_duration_seconds'],
              'superSetId':
                  e['super_set_id'] ??
                  advanced['superSetId'] ??
                  advanced['supersetGroupId'],
              'superSetName': e['super_set_name'] ?? advanced['superSetName'],
            });
          }).toList(),
        ),
      );
    }
    final s = (await db.query('settings')).single;
    final settings = AppSettings(
      restEnabled: s['rest_enabled'] == 1,
      restSeconds: s['rest_seconds'] as int,
      nextWorkoutIndex: workouts.isEmpty
          ? 0
          : (s['next_workout_index'] as int) % workouts.length,
      languageCode: s['language_code'] as String? ?? 'en',
      hasChosenLanguage: s['has_chosen_language'] == 1,
      seenTips: {
        ...((jsonDecode(s['seen_tips'] as String? ?? '[]') as List)
            .cast<String>()),
      },
      hasSeenHomeTour: s['has_seen_home_tour'] == 1,
      hasSeenWorkoutTour: s['has_seen_workout_tour'] == 1,
      hasRequestedNotificationPermission:
          s['has_requested_notification_permission'] == 1,
    );
    final drafts = await db.query('active_session');
    final history = <WorkoutSession>[];
    for (final row in await db.query('session', orderBy: 'finished_at DESC')) {
      final exerciseRows = await db.query(
        'session_exercise',
        where: 'session_id = ?',
        whereArgs: [row['id']],
        orderBy: 'order_index',
      );
      final logs = <ExerciseLog>[];
      for (final e in exerciseRows) {
        final sets = await db.query(
          'session_set',
          where: 'exercise_session_id = ?',
          whereArgs: [e['id']],
          orderBy: 'set_number',
        );
        logs.add(
          ExerciseLog(
            exercise: ProgramExercise.fromJson({
              ...Map<String, dynamic>.from(
                jsonDecode(e['snapshot_json'] as String) as Map,
              ),
              'id': e['exercise_id'],
              'name': e['name'],
              'sets': e['planned_sets'],
              'reps': e['default_reps'],
              'weight': e['default_weight'],
            }),
            skipped: e['skipped'] == 1,
            deferred: e['deferred'] == 1,
            sets: sets
                .map(
                  (s) => SetLog(
                    number: s['set_number'] as int,
                    weight: (s['weight'] as num).toDouble(),
                    reps: s['reps'] as int,
                    skipped: s['skipped'] == 1,
                    completedAt: DateTime.parse(s['completed_at'] as String),
                    stages:
                        (jsonDecode(s['stages_json'] as String? ?? '[]')
                                as List)
                            .map(
                              (x) => StageLog.fromJson(
                                Map<String, dynamic>.from(x as Map),
                              ),
                            )
                            .toList(),
                    targetDurationSeconds: s['target_duration_seconds'] as int?,
                    actualDurationSeconds: s['actual_duration_seconds'] as int?,
                  ),
                )
                .toList(),
          ),
        );
      }
      history.add(
        WorkoutSession(
          id: row['id'] as String,
          workoutId: row['workout_id'] as String,
          workoutName: row['workout_name'] as String,
          startedAt: DateTime.parse(row['started_at'] as String),
          finishedAt: DateTime.parse(row['finished_at'] as String),
          followsRotation: row['follows_rotation'] == 1,
          exercises: logs,
          exerciseIndex: logs.length,
        ),
      );
    }
    return LocalState(
      workouts: workouts,
      settings: settings,
      draft: drafts.isEmpty
          ? null
          : WorkoutSession.fromJson(
              Map<String, dynamic>.from(
                jsonDecode(drafts.single['snapshot'] as String) as Map,
              ),
            ),
      history: history,
    );
  }

  @override
  Future<void> saveProgram(List<Workout> workouts, AppSettings settings) async {
    if (workouts.isEmpty || workouts.any((w) => !w.valid)) {
      throw ArgumentError(
        'Every workout needs a name and at least one exercise.',
      );
    }
    final db = await database;
    await db.transaction((tx) async {
      await tx.delete('exercise');
      await tx.delete('workout');
      for (var i = 0; i < workouts.length; i++) {
        final w = workouts[i];
        await tx.insert('workout', {
          'id': w.id,
          'program_id': 'personal-program',
          'name': w.name.trim(),
          'order_index': i,
        });
        for (var n = 0; n < w.exercises.length; n++) {
          final e = w.exercises[n];
          await tx.insert('exercise', {
            'id': e.id,
            'workout_id': w.id,
            'name': e.name.trim(),
            'order_index': n,
            'default_sets': e.sets,
            'default_reps': e.reps,
            'default_weight': e.weight,
            'exercise_type': e.exerciseType.name,
            'default_duration_seconds': e.defaultDurationSeconds,
            'super_set_id': e.superSetId,
            'super_set_name': e.superSetName,
            'advanced_json': jsonEncode({
              'superSetId': e.superSetId,
              'superSetName': e.superSetName,
              'dropSetEnabled': e.dropSetEnabled,
              'dropCount': e.dropCount,
              'pyramidEnabled': e.pyramidEnabled,
              'setTemplates': e.setTemplates.map((s) => s.toJson()).toList(),
            }),
          });
        }
      }
      await _putSettings(tx, settings);
    });
  }

  @override
  Future<void> saveSettings(AppSettings settings) async =>
      _putSettings(await database, settings);
  @override
  Future<void> saveDraft(WorkoutSession draft) async {
    await (await database).insert('active_session', {
      'id': 1,
      'snapshot': jsonEncode(draft.toJson()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> finish(WorkoutSession session, AppSettings settings) async {
    if (!session.readyToFinish || session.finishedAt == null) {
      throw StateError('Finish all sets first.');
    }
    await (await database).transaction((tx) async {
      // Idempotent: saving the summary twice never advances the rotation twice.
      if ((await tx.query(
        'session',
        where: 'id = ?',
        whereArgs: [session.id],
      )).isNotEmpty) {
        return;
      }
      await tx.insert('session', {
        'id': session.id,
        'workout_id': session.workoutId,
        'workout_name': session.workoutName,
        'started_at': session.startedAt.toIso8601String(),
        'finished_at': session.finishedAt!.toIso8601String(),
        'follows_rotation': session.followsRotation ? 1 : 0,
      });
      for (var i = 0; i < session.exercises.length; i++) {
        final e = session.exercises[i];
        final id = '${session.id}:$i';
        await tx.insert('session_exercise', {
          'id': id,
          'session_id': session.id,
          'exercise_id': e.exercise.id,
          'name': e.exercise.name,
          'order_index': i,
          'skipped': e.skipped ? 1 : 0,
          'deferred': e.deferred ? 1 : 0,
          'planned_sets': e.exercise.sets,
          'default_reps': e.exercise.reps,
          'default_weight': e.exercise.weight,
          'snapshot_json': jsonEncode(e.exercise.toJson()),
        });
        for (final s in e.sets) {
          await tx.insert('session_set', {
            'exercise_session_id': id,
            'set_number': s.number,
            'weight': s.weight,
            'reps': s.reps,
            'skipped': s.skipped ? 1 : 0,
            'completed_at': s.completedAt.toIso8601String(),
            'stages_json': jsonEncode(
              s.stages.map((stage) => stage.toJson()).toList(),
            ),
            'target_duration_seconds': s.targetDurationSeconds,
            'actual_duration_seconds': s.actualDurationSeconds,
          });
        }
      }
      await tx.delete('active_session');
      await _putSettings(tx, settings);
    });
  }

  @override
  Future<void> updateHistorySession(WorkoutSession session) async {
    final invalid = session.exercises.any(
      (exercise) =>
          !exercise.exercise.valid ||
          exercise.sets.any(
            (set) =>
                set.number < 1 ||
                set.number > exercise.exercise.sets ||
                set.weight < 0 ||
                set.weight > 500 ||
                set.reps < 1 ||
                set.reps > 100 ||
                (set.actualDurationSeconds != null &&
                    (set.actualDurationSeconds! < 0 ||
                        set.actualDurationSeconds! > 86400)) ||
                set.effectiveStages.any(
                  (stage) =>
                      stage.weight < 0 ||
                      stage.weight > 500 ||
                      stage.reps < 1 ||
                      stage.reps > 100,
                ),
          ),
    );
    if (session.finishedAt == null || invalid) {
      throw ArgumentError('Only valid completed sessions can be edited.');
    }
    await (await database).transaction((tx) async {
      for (
        var exerciseIndex = 0;
        exerciseIndex < session.exercises.length;
        exerciseIndex++
      ) {
        final exerciseSessionId = '${session.id}:$exerciseIndex';
        final exercise = session.exercises[exerciseIndex];
        final exerciseUpdated = await tx.update(
          'session_exercise',
          {
            'skipped': exercise.skipped ? 1 : 0,
            'deferred': exercise.deferred ? 1 : 0,
          },
          where: 'id = ?',
          whereArgs: [exerciseSessionId],
        );
        if (exerciseUpdated != 1) {
          throw StateError('Completed exercise no longer exists.');
        }
        for (final set in exercise.sets) {
          final updated = await tx.update(
            'session_set',
            {
              'weight': set.weight,
              'reps': set.reps,
              'skipped': set.skipped ? 1 : 0,
              'stages_json': jsonEncode(
                set.stages.map((stage) => stage.toJson()).toList(),
              ),
              'target_duration_seconds': set.targetDurationSeconds,
              'actual_duration_seconds': set.actualDurationSeconds,
            },
            where: 'exercise_session_id = ? AND set_number = ?',
            whereArgs: [exerciseSessionId, set.number],
          );
          if (updated != 1) {
            throw StateError('Completed set no longer exists.');
          }
        }
      }
    });
  }

  @override
  Future<void> deleteHistorySession(String sessionId) async {
    await (await database).transaction((tx) async {
      final exercises = await tx.query(
        'session_exercise',
        columns: ['id'],
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
      for (final exercise in exercises) {
        await tx.delete(
          'session_set',
          where: 'exercise_session_id = ?',
          whereArgs: [exercise['id']],
        );
      }
      await tx.delete(
        'session_exercise',
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
      await tx.delete('session', where: 'id = ?', whereArgs: [sessionId]);
    });
  }

  @override
  Future<void> replaceState(
    LocalState state, {
    bool replacePlan = true,
    bool replaceHistory = true,
  }) async {
    if (state.draft != null ||
        replacePlan && state.workouts.any((workout) => !workout.valid) ||
        replaceHistory &&
            state.history.any(
              (session) =>
                  session.finishedAt == null ||
                  session.exerciseIndex != session.exercises.length,
            )) {
      throw ArgumentError('Imported state is not safe to persist.');
    }
    await (await database).transaction((tx) async {
      if (replaceHistory) {
        await tx.delete('session_set');
        await tx.delete('session_exercise');
        await tx.delete('session');
      }
      if (replacePlan) {
        await tx.delete('exercise');
        await tx.delete('workout');
      }

      if (replacePlan) {
        for (
          var workoutIndex = 0;
          workoutIndex < state.workouts.length;
          workoutIndex++
        ) {
          final workout = state.workouts[workoutIndex];
          await tx.insert('workout', {
            'id': workout.id,
            'program_id': 'personal-program',
            'name': workout.name.trim(),
            'order_index': workoutIndex,
          });
          for (
            var exerciseIndex = 0;
            exerciseIndex < workout.exercises.length;
            exerciseIndex++
          ) {
            final exercise = workout.exercises[exerciseIndex];
            await tx.insert('exercise', {
              'id': exercise.id,
              'workout_id': workout.id,
              'name': exercise.name.trim(),
              'order_index': exerciseIndex,
              'default_sets': exercise.sets,
              'default_reps': exercise.reps,
              'default_weight': exercise.weight,
              'exercise_type': exercise.exerciseType.name,
              'default_duration_seconds': exercise.defaultDurationSeconds,
              'super_set_id': exercise.superSetId,
              'super_set_name': exercise.superSetName,
              'advanced_json': jsonEncode({
                'superSetId': exercise.superSetId,
                'superSetName': exercise.superSetName,
                'dropSetEnabled': exercise.dropSetEnabled,
                'dropCount': exercise.dropCount,
                'pyramidEnabled': exercise.pyramidEnabled,
                'setTemplates': exercise.setTemplates
                    .map((template) => template.toJson())
                    .toList(),
              }),
            });
          }
        }
      }

      if (replaceHistory) {
        for (final session in state.history) {
          await tx.insert('session', {
            'id': session.id,
            'workout_id': session.workoutId,
            'workout_name': session.workoutName,
            'started_at': session.startedAt.toIso8601String(),
            'finished_at': session.finishedAt!.toIso8601String(),
            'follows_rotation': session.followsRotation ? 1 : 0,
          });
          for (
            var exerciseIndex = 0;
            exerciseIndex < session.exercises.length;
            exerciseIndex++
          ) {
            final log = session.exercises[exerciseIndex];
            final exerciseSessionId = '${session.id}:$exerciseIndex';
            await tx.insert('session_exercise', {
              'id': exerciseSessionId,
              'session_id': session.id,
              'exercise_id': log.exercise.id,
              'name': log.exercise.name,
              'order_index': exerciseIndex,
              'skipped': log.skipped ? 1 : 0,
              'deferred': log.deferred ? 1 : 0,
              'planned_sets': log.exercise.sets,
              'default_reps': log.exercise.reps,
              'default_weight': log.exercise.weight,
              'snapshot_json': jsonEncode(log.exercise.toJson()),
            });
            for (final set in log.sets) {
              await tx.insert('session_set', {
                'exercise_session_id': exerciseSessionId,
                'set_number': set.number,
                'weight': set.weight,
                'reps': set.reps,
                'skipped': set.skipped ? 1 : 0,
                'completed_at': set.completedAt.toIso8601String(),
                'stages_json': jsonEncode(
                  set.stages.map((stage) => stage.toJson()).toList(),
                ),
                'target_duration_seconds': set.targetDurationSeconds,
                'actual_duration_seconds': set.actualDurationSeconds,
              });
            }
          }
        }
      }
      if (replacePlan) await _putSettings(tx, state.settings);
    });
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
