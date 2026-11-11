import 'dart:convert';

import 'models.dart';

const backupFormat = 'gimy_backup';
const backupFormatVersion = 2;
const backupDatabaseSchemaVersion = 10;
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
  BackupData({
    required this.scope,
    List<TrainingProgram>? programs,
    List<Workout>? workouts,
    String? activeProgramId,
    required this.history,
    this.appVersion = 'unknown',
    this.exportedAt,
    this.fileSizeBytes = 0,
    this.legacyEnvelope = false,
  }) : programs = programs ?? _legacyPrograms(scope, workouts ?? const []),
       activeProgramId =
           activeProgramId ??
           _defaultActiveProgramId(
             programs ?? _legacyPrograms(scope, workouts ?? const []),
           );

  final BackupScope scope;
  final List<TrainingProgram> programs;
  final String? activeProgramId;
  final List<WorkoutSession> history;
  final String appVersion;
  final DateTime? exportedAt;
  final int fileSizeBytes;
  final bool legacyEnvelope;
  List<Workout> get workouts =>
      programs.expand((program) => program.workouts).toList(growable: false);
  int get programCount => programs.length;
  int get workoutCount =>
      programs.fold(0, (count, program) => count + program.workouts.length);
  int get exerciseCount =>
      workouts.fold(0, (sum, workout) => sum + workout.exercises.length);
  bool get isEmpty =>
      (!scope.includesPlan || programs.isEmpty) &&
      (!scope.includesHistory || history.isEmpty);
}

List<TrainingProgram> _legacyPrograms(
  BackupScope scope,
  List<Workout> workouts,
) => scope.includesPlan && workouts.isNotEmpty
    ? [
        TrainingProgram(
          id: 'personal-program',
          name: 'برنامه اصلی',
          workouts: workouts,
        ),
      ]
    : const [];

String? _defaultActiveProgramId(List<TrainingProgram> programs) =>
    programs.where((program) => !program.archived).firstOrNull?.id;

BackupData narrowBackupScope(BackupData source, BackupScope scope) {
  if (scope == BackupScope.all) return source;
  if (scope == BackupScope.plan && !source.scope.includesPlan ||
      scope == BackupScope.history && !source.scope.includesHistory) {
    throw const BackupException('scope');
  }
  return BackupData(
    scope: scope,
    programs: scope == BackupScope.plan ? source.programs : const [],
    activeProgramId: scope == BackupScope.plan ? source.activeProgramId : null,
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
    this.programsAdded = 0,
  });

  final LocalState state;
  final BackupScope scope;
  final int workoutsAdded;
  final int sessionsAdded;
  final int skipped;
  final int remapped;
  final int programsAdded;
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
    if (scope.includesPlan) ...{
      'activeProgramId': state.activeProgramId,
      'programs': state.programs.map((item) => item.toJson()).toList(),
    },
    if (scope.includesHistory)
      'history': state.history.map((item) => item.toJson()).toList(),
  },
});

String encodeEmptyBackupExample({
  required String appVersion,
  DateTime? exportedAt,
}) => encodeBackup(
  LocalState(programs: const []),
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
    final oldEnvelope = root['scope'] == null && root['generatedAt'] != null;
    final legacyEnvelope = version == 1 || oldEnvelope;
    final scope = oldEnvelope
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
    if (scope.includesPlan &&
        (version >= 2
            ? data['programs'] is! List
            : data['workouts'] is! List)) {
      throw const BackupException('scope');
    }
    if (scope.includesHistory && data['history'] is! List) {
      throw const BackupException('scope');
    }
    final programs = scope.includesPlan
        ? version >= 2
              ? (data['programs'] as List)
                    .map(
                      (item) => TrainingProgram.fromJson(
                        Map<String, dynamic>.from(item as Map),
                      ),
                    )
                    .toList(growable: false)
              : _legacyPrograms(
                  scope,
                  (data['workouts'] as List)
                      .map(
                        (item) => Workout.fromJson(
                          Map<String, dynamic>.from(item as Map),
                        ),
                      )
                      .toList(growable: false),
                )
        : const <TrainingProgram>[];
    final activeProgramId = scope.includesPlan
        ? version >= 2
              ? data['activeProgramId'] as String?
              : _defaultActiveProgramId(programs)
        : null;
    final history = scope.includesHistory
        ? (data['history'] as List)
              .map(
                (item) => WorkoutSession.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList(growable: false)
        : const <WorkoutSession>[];
    _validate(programs, history, scope, activeProgramId);
    return BackupData(
      scope: scope,
      programs: programs,
      activeProgramId: activeProgramId,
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
  List<TrainingProgram> programs,
  List<WorkoutSession> history,
  BackupScope scope,
  String? activeProgramId,
) {
  if (scope.includesPlan && programs.any((item) => !item.valid)) {
    throw const BackupException('invalid');
  }
  if (scope.includesPlan && programs.isNotEmpty) {
    final available = programs.where((program) => !program.archived).toList();
    final normalizedNames = available
        .map((program) => program.name.trim().toLowerCase())
        .toList();
    if (available.isEmpty ||
        available.where((program) => program.id == activeProgramId).length !=
            1 ||
        normalizedNames.toSet().length != normalizedNames.length) {
      throw const BackupException('invalid');
    }
  }
  final programIds = programs.map((item) => item.id).toList();
  final workouts = programs.expand((program) => program.workouts).toList();
  final workoutIds = workouts.map((item) => item.id).toList();
  final exerciseIds = workouts
      .expand((item) => item.exercises)
      .map((item) => item.id)
      .toList();
  final sessionIds = history.map((item) => item.id).toList();
  if (programIds.any((id) => id.trim().isEmpty) ||
      workoutIds.any((id) => id.trim().isEmpty) ||
      exerciseIds.any((id) => id.trim().isEmpty) ||
      sessionIds.any((id) => id.trim().isEmpty) ||
      programIds.toSet().length != programIds.length ||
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

void validateBackupData(BackupData data) =>
    _validate(data.programs, data.history, data.scope, data.activeProgramId);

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
    final programs = incoming.scope.includesPlan
        ? incoming.programs.map(_asImportedProgram).toList(growable: false)
        : current.programs;
    final history = incoming.scope.includesHistory
        ? incoming.history
        : current.history;
    var settings = current.settings;
    if (incoming.scope.includesPlan) {
      final activeId =
          incoming.activeProgramId ?? _defaultActiveProgramId(programs);
      if (activeId == null) throw const BackupException('invalid');
      final active = programs.firstWhere(
        (program) => program.id == activeId && !program.archived,
        orElse: () => throw const BackupException('invalid'),
      );
      settings = current.settings.copyWith(
        activeProgramId: active.id,
        nextWorkoutIndex: active.normalizedNextWorkoutIndex,
      );
    }
    return ImportResult(
      state: LocalState(
        programs: programs,
        settings: settings,
        history: history,
      ),
      scope: incoming.scope,
      programsAdded: incoming.scope.includesPlan ? incoming.programs.length : 0,
      workoutsAdded: incoming.scope.includesPlan ? incoming.workoutCount : 0,
      sessionsAdded: incoming.scope.includesHistory
          ? incoming.history.length
          : 0,
      skipped: 0,
      remapped: 0,
    );
  }

  final programs = [...current.programs];
  final history = [...current.history];
  final programById = {for (final item in programs) item.id: item};
  final workoutIds = programs
      .expand((program) => program.workouts)
      .map((workout) => workout.id)
      .toSet();
  final exerciseIds = programs
      .expand((program) => program.workouts)
      .expand((item) => item.exercises)
      .map((item) => item.id)
      .toSet();
  final availableNames = programs
      .where((program) => !program.archived)
      .map((program) => program.name.trim().toLowerCase())
      .toSet();
  final sessionById = {for (final item in history) item.id: item};
  final programIdMap = <String, String>{};
  final workoutIdMap = <String, String>{};
  final exerciseIdMap = <String, String>{};
  var programsAdded = 0;
  var workoutsAdded = 0;
  var sessionsAdded = 0;
  var skipped = 0;
  var remapped = 0;

  for (final originalProgram in incoming.programs) {
    final equivalent = programs
        .where((candidate) => _sameImportedProgram(candidate, originalProgram))
        .firstOrNull;
    if (equivalent != null) {
      programIdMap[originalProgram.id] = equivalent.id;
      skipped += originalProgram.workouts.length;
      continue;
    }
    var programId = originalProgram.id;
    if (programById.containsKey(programId)) {
      programId = newId();
      remapped++;
    }
    programIdMap[originalProgram.id] = programId;
    final programName = originalProgram.archived
        ? originalProgram.name.trim()
        : _uniqueProgramName(originalProgram.name, availableNames);
    if (!originalProgram.archived) {
      availableNames.add(programName.toLowerCase());
    }
    final importedWorkouts = <Workout>[];
    for (final originalWorkout in originalProgram.workouts) {
      var workoutId = originalWorkout.id;
      if (workoutIds.contains(workoutId)) {
        workoutId = newId();
        remapped++;
      }
      workoutIdMap[originalWorkout.id] = workoutId;
      workoutIds.add(workoutId);
      final importedExercises = <ProgramExercise>[];
      for (final exercise in originalWorkout.exercises) {
        var exerciseId = exercise.id;
        if (exerciseIds.contains(exerciseId)) {
          exerciseId = newId();
          remapped++;
        }
        exerciseIdMap[exercise.id] = exerciseId;
        exerciseIds.add(exerciseId);
        importedExercises.add(
          _copyExercise(
            exercise,
            id: exerciseId,
            superSetId: exercise.superSetId,
          ),
        );
      }
      importedWorkouts.add(
        Workout(
          id: workoutId,
          name: originalWorkout.name,
          exercises: importedExercises,
        ),
      );
      workoutsAdded++;
    }
    final imported = TrainingProgram(
      id: programId,
      ownerId: 'local-user',
      name: programName,
      workouts: importedWorkouts,
      nextWorkoutIndex: originalProgram.normalizedNextWorkoutIndex,
      archivedAt: originalProgram.archivedAt,
      source: ProgramSource.imported,
      revision: originalProgram.revision,
      createdAt: originalProgram.createdAt,
      updatedAt: originalProgram.updatedAt,
    );
    programs.add(imported);
    programById[programId] = imported;
    programsAdded++;
  }

  for (final original in incoming.history) {
    final mappedProgramId =
        programIdMap[original.programId] ?? original.programId;
    final mappedWorkoutId =
        workoutIdMap[original.workoutId] ?? original.workoutId;
    final candidate = _copySession(
      original,
      id: original.id,
      programId: mappedProgramId,
      workoutId: mappedWorkoutId,
      exerciseIdMap: exerciseIdMap,
    );
    final exact = sessionById[original.id];
    if (exact != null && _sameJson(exact.toJson(), candidate.toJson())) {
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
      programId: mappedProgramId,
      workoutId: mappedWorkoutId,
      exerciseIdMap: exerciseIdMap,
    );
    history.add(imported);
    sessionById[sessionId] = imported;
    sessionsAdded++;
  }
  history.sort((a, b) => b.finishedAt!.compareTo(a.finishedAt!));
  return ImportResult(
    state: LocalState(
      programs: programs,
      settings: current.settings,
      history: history,
    ),
    scope: incoming.scope,
    workoutsAdded: workoutsAdded,
    sessionsAdded: sessionsAdded,
    skipped: skipped,
    remapped: remapped,
    programsAdded: programsAdded,
  );
}

String _uniqueProgramName(String source, Set<String> usedNames) {
  final base = source.trim();
  if (!usedNames.contains(base.toLowerCase())) return base;
  var index = 1;
  while (true) {
    final suffix = index == 1 ? 'واردشده' : 'واردشده $index';
    final separator = ' — ';
    final maxBaseLength = 60 - separator.length - suffix.length;
    final candidate =
        '${base.substring(0, base.length.clamp(0, maxBaseLength))}$separator$suffix';
    if (!usedNames.contains(candidate.toLowerCase())) return candidate;
    index++;
  }
}

bool _sameJson(Object a, Object b) => jsonEncode(a) == jsonEncode(b);

bool _sameImportedProgram(
  TrainingProgram candidate,
  TrainingProgram incoming,
) =>
    candidate.ownerId == 'local-user' &&
    _importedNameMatches(candidate.name, incoming.name) &&
    candidate.nextWorkoutIndex == incoming.nextWorkoutIndex &&
    candidate.archivedAt == incoming.archivedAt &&
    (candidate.source == incoming.source ||
        candidate.source == ProgramSource.imported) &&
    candidate.revision == incoming.revision &&
    candidate.createdAt == incoming.createdAt &&
    candidate.updatedAt == incoming.updatedAt &&
    _sameJson(
      candidate.workouts.map(_workoutContent).toList(),
      incoming.workouts.map(_workoutContent).toList(),
    );

bool _importedNameMatches(String candidate, String incoming) {
  final expected = incoming.trim();
  final actual = candidate.trim();
  if (actual == expected) return true;
  return RegExp('^${RegExp.escape(expected)} — واردشده(?: \\d+)?\$')
      .hasMatch(actual);
}

Map<String, Object?> _workoutContent(Workout workout) => {
  'name': workout.name,
  'exercises': workout.exercises.map((exercise) {
    final json = Map<String, dynamic>.from(exercise.toJson());
    json.remove('id');
    return json;
  }).toList(),
};

TrainingProgram _asImportedProgram(TrainingProgram source) => TrainingProgram(
  id: source.id,
  ownerId: 'local-user',
  name: source.name,
  workouts: source.workouts,
  nextWorkoutIndex: source.nextWorkoutIndex,
  archivedAt: source.archivedAt,
  source: ProgramSource.imported,
  revision: source.revision,
  createdAt: source.createdAt,
  updatedAt: source.updatedAt,
);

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
  required String programId,
  required String workoutId,
  required Map<String, String> exerciseIdMap,
}) => WorkoutSession(
  id: id,
  programId: programId,
  programName: source.programName,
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
