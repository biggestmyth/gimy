import 'dart:convert';

import 'models.dart';

const backupFormat = 'gimy_backup';
const backupFormatVersion = 1;
const backupDatabaseSchemaVersion = 8;
const backupAppVersion = '2.3.0+14';
const maxBackupBytes = 10 * 1024 * 1024;

enum ImportMode { merge, replace }

class BackupException implements Exception {
  const BackupException(this.code);

  final String code;
}

class BackupData {
  const BackupData({required this.workouts, required this.history});

  final List<Workout> workouts;
  final List<WorkoutSession> history;
}

class ImportResult {
  const ImportResult({
    required this.state,
    required this.workoutsAdded,
    required this.sessionsAdded,
    required this.skipped,
  });

  final LocalState state;
  final int workoutsAdded;
  final int sessionsAdded;
  final int skipped;
}

String encodeBackup(LocalState state, {DateTime? generatedAt}) =>
    const JsonEncoder.withIndent('  ').convert({
      'format': backupFormat,
      'formatVersion': backupFormatVersion,
      'appVersion': backupAppVersion,
      'databaseSchemaVersion': backupDatabaseSchemaVersion,
      'generatedAt': (generatedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'data': {
        'workouts': state.workouts.map((item) => item.toJson()).toList(),
        'history': state.history.map((item) => item.toJson()).toList(),
      },
    });

BackupData decodeBackup(String source) {
  if (utf8.encode(source).length > maxBackupBytes) {
    throw const BackupException('tooLarge');
  }
  try {
    final root = Map<String, dynamic>.from(jsonDecode(source) as Map);
    if (root['format'] != backupFormat) {
      throw const BackupException('invalid');
    }
    final version = root['formatVersion'];
    if (version is! int || version < 1) {
      throw const BackupException('invalid');
    }
    if (version > backupFormatVersion) {
      throw const BackupException('newerVersion');
    }
    final data = Map<String, dynamic>.from(root['data'] as Map);
    final workouts = (data['workouts'] as List)
        .map((item) => Workout.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList(growable: false);
    final history = (data['history'] as List)
        .map(
          (item) =>
              WorkoutSession.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(growable: false);
    _validate(workouts, history);
    return BackupData(workouts: workouts, history: history);
  } on BackupException {
    rethrow;
  } catch (_) {
    throw const BackupException('invalid');
  }
}

void _validate(List<Workout> workouts, List<WorkoutSession> history) {
  if (workouts.isEmpty || workouts.any((item) => !item.valid)) {
    throw const BackupException('invalid');
  }
  final workoutIds = workouts.map((item) => item.id).toList();
  final exerciseIds = workouts
      .expand((item) => item.exercises)
      .map((item) => item.id)
      .toList();
  final sessionIds = history.map((item) => item.id).toList();
  if (workoutIds.toSet().length != workoutIds.length ||
      exerciseIds.toSet().length != exerciseIds.length ||
      sessionIds.toSet().length != sessionIds.length) {
    throw const BackupException('duplicates');
  }
  for (final session in history) {
    if (session.id.trim().isEmpty ||
        session.workoutId.trim().isEmpty ||
        session.workoutName.trim().isEmpty ||
        session.finishedAt == null ||
        session.finishedAt!.isBefore(session.startedAt) ||
        session.exerciseIndex < session.exercises.length ||
        session.exercises.any((item) => item.exercise.name.trim().isEmpty)) {
      throw const BackupException('invalid');
    }
    for (final exercise in session.exercises) {
      final numbers = exercise.sets.map((item) => item.number).toList();
      if (numbers.toSet().length != numbers.length ||
          exercise.sets.any(
            (item) =>
                item.number < 1 ||
                item.weight < 0 ||
                item.reps < 0 ||
                (item.targetDurationSeconds != null &&
                    item.targetDurationSeconds! < 1) ||
                (item.actualDurationSeconds != null &&
                    item.actualDurationSeconds! < 0),
          )) {
        throw const BackupException('invalid');
      }
    }
  }
}

ImportResult resolveImport(
  LocalState current,
  BackupData incoming,
  ImportMode mode,
) {
  if (mode == ImportMode.replace) {
    return ImportResult(
      state: LocalState(
        workouts: incoming.workouts,
        settings: current.settings.copyWith(
          nextWorkoutIndex:
              current.settings.nextWorkoutIndex % incoming.workouts.length,
        ),
        history: incoming.history,
      ),
      workoutsAdded: incoming.workouts.length,
      sessionsAdded: incoming.history.length,
      skipped: 0,
    );
  }

  final workouts = [...current.workouts];
  final history = [...current.history];
  final workoutIds = workouts.map((item) => item.id).toSet();
  final exerciseIds = workouts
      .expand((item) => item.exercises)
      .map((item) => item.id)
      .toSet();
  final sessionIds = history.map((item) => item.id).toSet();
  var workoutsAdded = 0;
  var sessionsAdded = 0;
  var skipped = 0;
  for (final workout in incoming.workouts) {
    final ids = workout.exercises.map((item) => item.id).toSet();
    if (workoutIds.contains(workout.id) || ids.any(exerciseIds.contains)) {
      skipped++;
      continue;
    }
    workouts.add(workout);
    workoutIds.add(workout.id);
    exerciseIds.addAll(ids);
    workoutsAdded++;
  }
  for (final session in incoming.history) {
    if (!sessionIds.add(session.id)) {
      skipped++;
      continue;
    }
    history.add(session);
    sessionsAdded++;
  }
  history.sort((a, b) => b.finishedAt!.compareTo(a.finishedAt!));
  return ImportResult(
    state: LocalState(
      workouts: workouts,
      settings: current.settings,
      history: history,
    ),
    workoutsAdded: workoutsAdded,
    sessionsAdded: sessionsAdded,
    skipped: skipped,
  );
}
