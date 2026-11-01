import 'dart:convert';

import 'models.dart';

const backupFormat = 'gimy_backup';
const backupFormatVersion = 1;
const backupDatabaseSchemaVersion = 9;
const maxBackupBytes = 10 * 1024 * 1024;

enum BackupScope { plan, history, all }

extension BackupScopeAccess on BackupScope {
  bool get includesPlan => this != BackupScope.history;
  bool get includesHistory => this != BackupScope.plan;
}

enum ImportMode { merge, replace }

class BackupException implements Exception {
  const BackupException(this.code, {this.row});
  final String code;
  final int? row;
}

class BackupData {
  const BackupData({
    required this.scope,
    required this.workouts,
    required this.history,
    this.appVersion = 'unknown',
    this.exportedAt,
    this.fileSizeBytes = 0,
    this.legacyEnvelope = false,
  });

  final BackupScope scope;
  final List<Workout> workouts;
  final List<WorkoutSession> history;
  final String appVersion;
  final DateTime? exportedAt;
  final int fileSizeBytes;
  final bool legacyEnvelope;
  int get exerciseCount =>
      workouts.fold(0, (sum, workout) => sum + workout.exercises.length);
  bool get isEmpty =>
      (!scope.includesPlan || workouts.isEmpty) &&
      (!scope.includesHistory || history.isEmpty);
}

BackupData narrowBackupScope(BackupData source, BackupScope scope) {
  if (scope == BackupScope.all) return source;
  if (scope == BackupScope.plan && !source.scope.includesPlan ||
      scope == BackupScope.history && !source.scope.includesHistory) {
    throw const BackupException('scope');
  }
  return BackupData(
    scope: scope,
    workouts: scope == BackupScope.plan ? source.workouts : const [],
    history: scope == BackupScope.history ? source.history : const [],
    appVersion: source.appVersion,
    exportedAt: source.exportedAt,
    fileSizeBytes: source.fileSizeBytes,
    legacyEnvelope: source.legacyEnvelope,
  );
}

class ImportResult {
  const ImportResult({
    required this.state,
    required this.scope,
    required this.workoutsAdded,
    required this.sessionsAdded,
    required this.skipped,
    required this.remapped,
  });

  final LocalState state;
  final BackupScope scope;
  final int workoutsAdded;
  final int sessionsAdded;
  final int skipped;
  final int remapped;
}

String encodeBackup(
  LocalState state, {
  required BackupScope scope,
  required String appVersion,
  DateTime? exportedAt,
}) => const JsonEncoder.withIndent('  ').convert({
  'format': backupFormat,
  'formatVersion': backupFormatVersion,
  'appVersion': appVersion,
  'databaseSchemaVersion': backupDatabaseSchemaVersion,
  'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
  'scope': scope.name,
  'data': {
    if (scope.includesPlan)
      'workouts': state.workouts.map((item) => item.toJson()).toList(),
    if (scope.includesHistory)
      'history': state.history.map((item) => item.toJson()).toList(),
  },
});

String encodeEmptyBackupExample({
  required String appVersion,
  DateTime? exportedAt,
}) => encodeBackup(
  const LocalState(),
  scope: BackupScope.all,
  appVersion: appVersion,
  exportedAt: exportedAt,
);

BackupData decodeBackup(String source) {
  final fileSize = utf8.encode(source).length;
  if (fileSize > maxBackupBytes) throw const BackupException('tooLarge');
  try {
    final decoded = jsonDecode(source);
    if (decoded is! Map) throw const BackupException('invalid');
    final root = Map<String, dynamic>.from(decoded);
    if (root['format'] != backupFormat) throw const BackupException('invalid');
    final version = root['formatVersion'];
    if (version is! int || version < 1) {
      throw const BackupException('invalid');
    }
    if (version > backupFormatVersion) {
      throw const BackupException('newerVersion');
    }
    final appVersion = root['appVersion'];
    if (appVersion is! String || appVersion.trim().isEmpty) {
      throw const BackupException('invalid');
    }
    final legacyEnvelope = root['scope'] == null && root['generatedAt'] != null;
    final scope = legacyEnvelope
        ? BackupScope.all
        : BackupScope.values.firstWhere(
            (item) => item.name == root['scope'],
            orElse: () => throw const BackupException('scope'),
          );
    final exportedValue = root['exportedAt'] ?? root['generatedAt'];
    if (exportedValue is! String) throw const BackupException('invalid');
    final exportedAt = DateTime.tryParse(exportedValue);
    if (exportedAt == null) throw const BackupException('invalid');
    final rawData = root['data'];
    if (rawData is! Map) throw const BackupException('invalid');
    final data = Map<String, dynamic>.from(rawData);
    if (scope.includesPlan && data['workouts'] is! List) {
      throw const BackupException('scope');
    }
    if (scope.includesHistory && data['history'] is! List) {
      throw const BackupException('scope');
    }
    final workouts = scope.includesPlan
        ? (data['workouts'] as List)
              .map(
                (item) =>
                    Workout.fromJson(Map<String, dynamic>.from(item as Map)),
              )
              .toList(growable: false)
        : const <Workout>[];
    final history = scope.includesHistory
        ? (data['history'] as List)
              .map(
                (item) => WorkoutSession.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList(growable: false)
        : const <WorkoutSession>[];
    _validate(workouts, history, scope);
    return BackupData(
      scope: scope,
      workouts: workouts,
      history: history,
      appVersion: appVersion,
      exportedAt: exportedAt.toUtc(),
      fileSizeBytes: fileSize,
      legacyEnvelope: legacyEnvelope,
    );
  } on BackupException {
    rethrow;
  } catch (_) {
    throw const BackupException('invalid');
  }
}

void _validate(
  List<Workout> workouts,
  List<WorkoutSession> history,
  BackupScope scope,
) {
  if (scope.includesPlan && workouts.any((item) => !item.valid)) {
    throw const BackupException('invalid');
  }
  final workoutIds = workouts.map((item) => item.id).toList();
  final exerciseIds = workouts
      .expand((item) => item.exercises)
      .map((item) => item.id)
      .toList();
  final sessionIds = history.map((item) => item.id).toList();
  if (workoutIds.any((id) => id.trim().isEmpty) ||
      exerciseIds.any((id) => id.trim().isEmpty) ||
      sessionIds.any((id) => id.trim().isEmpty) ||
      workoutIds.toSet().length != workoutIds.length ||
      exerciseIds.toSet().length != exerciseIds.length ||
      sessionIds.toSet().length != sessionIds.length) {
    throw const BackupException('duplicates');
  }
  for (final session in history) {
    if (session.workoutId.trim().isEmpty ||
        session.workoutName.trim().isEmpty ||
        session.finishedAt == null ||
        session.finishedAt!.isBefore(session.startedAt) ||
        session.exerciseIndex != session.exercises.length ||
        session.restUntil != null ||
        session.exercises.any((item) => !item.exercise.valid)) {
      throw const BackupException('invalid');
    }
    final snapshotIds = session.exercises
        .map((item) => item.exercise.id)
        .toList();
    if (snapshotIds.toSet().length != snapshotIds.length) {
      throw const BackupException('duplicates');
    }
    for (final exercise in session.exercises) {
      final numbers = exercise.sets.map((item) => item.number).toList();
      if (numbers.toSet().length != numbers.length ||
          exercise.sets.any((item) => !_validSet(item, exercise.exercise))) {
        throw const BackupException('invalid');
      }
    }
  }
}

bool _validSet(SetLog item, ProgramExercise exercise) {
  final stages = item.stages;
  return item.number >= 1 &&
      item.number <= exercise.sets &&
      item.weight >= 0 &&
      item.weight <= 500 &&
      item.reps >= 1 &&
      item.reps <= 100 &&
      (item.targetDurationSeconds == null ||
          item.targetDurationSeconds! >= 1 &&
              item.targetDurationSeconds! <= 86400) &&
      (item.actualDurationSeconds == null ||
          item.actualDurationSeconds! >= 0 &&
              item.actualDurationSeconds! <= 86400) &&
      stages.map((stage) => stage.number).toSet().length == stages.length &&
      stages.every(
        (stage) =>
            stage.number >= 1 &&
            stage.weight >= 0 &&
            stage.weight <= 500 &&
            stage.reps >= 1 &&
            stage.reps <= 100,
      );
}

ImportResult resolveImport(
  LocalState current,
  BackupData incoming,
  ImportMode mode,
) {
  if (incoming.isEmpty) throw const BackupException('empty');
  if (mode == ImportMode.replace) {
    final workouts = incoming.scope.includesPlan
        ? incoming.workouts
        : current.workouts;
    final history = incoming.scope.includesHistory
        ? incoming.history
        : current.history;
    final settings = incoming.scope.includesPlan
        ? current.settings.copyWith(
            nextWorkoutIndex: workouts.isEmpty
                ? 0
                : current.settings.nextWorkoutIndex % workouts.length,
          )
        : current.settings;
    return ImportResult(
      state: LocalState(
        workouts: workouts,
        settings: settings,
        history: history,
      ),
      scope: incoming.scope,
      workoutsAdded: incoming.scope.includesPlan ? incoming.workouts.length : 0,
      sessionsAdded: incoming.scope.includesHistory
          ? incoming.history.length
          : 0,
      skipped: 0,
      remapped: 0,
    );
  }

  final workouts = [...current.workouts];
  final history = [...current.history];
  final workoutById = {for (final item in workouts) item.id: item};
  final exerciseIds = workouts
      .expand((item) => item.exercises)
      .map((item) => item.id)
      .toSet();
  final sessionById = {for (final item in history) item.id: item};
  final workoutIdMap = <String, String>{};
  final exerciseIdMap = <String, String>{};
  var workoutsAdded = 0;
  var sessionsAdded = 0;
  var skipped = 0;
  var remapped = 0;

  for (final original in incoming.workouts) {
    final exact = workoutById[original.id];
    if (exact != null && _sameJson(exact.toJson(), original.toJson())) {
      skipped++;
      continue;
    }
    var workoutId = original.id;
    if (workoutById.containsKey(workoutId)) {
      workoutId = newId();
      workoutIdMap[original.id] = workoutId;
      remapped++;
    }
    final importedExercises = <ProgramExercise>[];
    for (final exercise in original.exercises) {
      var exerciseId = exercise.id;
      if (exerciseIds.contains(exerciseId)) {
        exerciseId = newId();
        exerciseIdMap[exercise.id] = exerciseId;
        remapped++;
      }
      importedExercises.add(
        _copyExercise(
          exercise,
          id: exerciseId,
          superSetId: exercise.superSetId,
        ),
      );
      exerciseIds.add(exerciseId);
    }
    final imported = Workout(
      id: workoutId,
      name: original.name,
      exercises: importedExercises,
    );
    workouts.add(imported);
    workoutById[workoutId] = imported;
    workoutsAdded++;
  }

  for (final original in incoming.history) {
    final exact = sessionById[original.id];
    if (exact != null && _sameJson(exact.toJson(), original.toJson())) {
      skipped++;
      continue;
    }
    var sessionId = original.id;
    if (sessionById.containsKey(sessionId)) {
      sessionId = newId();
      remapped++;
    }
    final imported = _copySession(
      original,
      id: sessionId,
      workoutId: workoutIdMap[original.workoutId] ?? original.workoutId,
      exerciseIdMap: exerciseIdMap,
    );
    history.add(imported);
    sessionById[sessionId] = imported;
    sessionsAdded++;
  }
  history.sort((a, b) => b.finishedAt!.compareTo(a.finishedAt!));
  return ImportResult(
    state: LocalState(
      workouts: workouts,
      settings: current.settings,
      history: history,
    ),
    scope: incoming.scope,
    workoutsAdded: workoutsAdded,
    sessionsAdded: sessionsAdded,
    skipped: skipped,
    remapped: remapped,
  );
}

bool _sameJson(Object a, Object b) => jsonEncode(a) == jsonEncode(b);

ProgramExercise _copyExercise(
  ProgramExercise source, {
  required String id,
  String? superSetId,
}) => ProgramExercise(
  id: id,
  name: source.name,
  sets: source.sets,
  reps: source.reps,
  weight: source.weight,
  exerciseType: source.exerciseType,
  defaultDurationSeconds: source.defaultDurationSeconds,
  superSetId: superSetId,
  superSetName: source.superSetName,
  dropSetEnabled: source.dropSetEnabled,
  dropCount: source.dropCount,
  pyramidEnabled: source.pyramidEnabled,
  setTemplates: source.setTemplates,
);

WorkoutSession _copySession(
  WorkoutSession source, {
  required String id,
  required String workoutId,
  required Map<String, String> exerciseIdMap,
}) => WorkoutSession(
  id: id,
  workoutId: workoutId,
  workoutName: source.workoutName,
  startedAt: source.startedAt,
  followsRotation: source.followsRotation,
  exerciseIndex: source.exerciseIndex,
  finishedAt: source.finishedAt,
  exercises: source.exercises
      .map(
        (log) => ExerciseLog(
          exercise: _copyExercise(
            log.exercise,
            id: exerciseIdMap[log.exercise.id] ?? log.exercise.id,
            superSetId: log.exercise.superSetId,
          ),
          skipped: log.skipped,
          deferred: log.deferred,
          sets: log.sets,
        ),
      )
      .toList(growable: false),
);
