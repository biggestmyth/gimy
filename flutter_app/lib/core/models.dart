import 'package:uuid/uuid.dart';

String newId() => const Uuid().v4();

enum ExerciseType { standard, setsAndDuration, durationOnly }

class StageTemplate {
  const StageTemplate({required this.weight, required this.reps});
  final double weight;
  final int reps;
  bool get valid =>
      weight.isFinite &&
      weight >= 0 &&
      weight <= 500 &&
      (weight * 2 - (weight * 2).round()).abs() < .001 &&
      reps >= 1 &&
      reps <= 100;
  Map<String, dynamic> toJson() => {'weight': weight, 'reps': reps};
  factory StageTemplate.fromJson(Map<String, dynamic> j) => StageTemplate(
    weight: (j['weight'] as num).toDouble(),
    reps: j['reps'] as int,
  );
}

class SetTemplate {
  const SetTemplate({required this.number, required this.stages});
  final int number;
  final List<StageTemplate> stages;
  bool get valid =>
      number >= 1 && stages.isNotEmpty && stages.every((s) => s.valid);
  Map<String, dynamic> toJson() => {
    'number': number,
    'stages': stages.map((s) => s.toJson()).toList(),
  };
  factory SetTemplate.fromJson(Map<String, dynamic> j) => SetTemplate(
    number: j['number'] as int,
    stages: (j['stages'] as List)
        .map((s) => StageTemplate.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList(),
  );
}

class ProgramExercise {
  const ProgramExercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
    this.exerciseType = ExerciseType.standard,
    this.defaultDurationSeconds,
    String? superSetId,
    String? supersetGroupId,
    this.superSetName,
    this.dropSetEnabled = false,
    this.dropCount = 0,
    this.pyramidEnabled = false,
    this.setTemplates = const [],
  }) : superSetId = superSetId ?? supersetGroupId;
  final String id;
  final String name;
  final int sets;
  final int reps;
  final double weight;
  final ExerciseType exerciseType;
  final int? defaultDurationSeconds;
  final String? superSetId;
  final String? superSetName;
  String? get supersetGroupId => superSetId;
  final bool dropSetEnabled;
  final int dropCount;
  final bool pyramidEnabled;
  final List<SetTemplate> setTemplates;
  List<SetTemplate> get normalizedTemplates => List.unmodifiable(
    List.generate(sets, (i) {
      final existing = setTemplates.where((s) => s.number == i + 1).firstOrNull;
      if (dropSetEnabled || pyramidEnabled) {
        final source = pyramidEnabled ? existing : setTemplates.firstOrNull;
        if (source != null && source.stages.isNotEmpty) {
          return SetTemplate(
            number: i + 1,
            stages: dropSetEnabled ? source.stages : [source.stages.first],
          );
        }
      }
      final stages = dropSetEnabled
          ? List.generate(
              dropCount + 1,
              (_) => StageTemplate(weight: weight, reps: reps),
            )
          : [StageTemplate(weight: weight, reps: reps)];
      return SetTemplate(number: i + 1, stages: stages);
    }),
  );
  int stageCountForSet(int number) =>
      normalizedTemplates[number.clamp(1, sets) - 1].stages.length;
  StageTemplate templateFor(int setNumber, int stageNumber) {
    final template = normalizedTemplates[setNumber.clamp(1, sets) - 1];
    return template.stages[stageNumber.clamp(1, template.stages.length) - 1];
  }

  bool get valid =>
      name.trim().isNotEmpty &&
      (exerciseType == ExerciseType.durationOnly
          ? sets == 1
          : sets >= 1 && sets <= 30) &&
      (exerciseType == ExerciseType.standard
          ? reps >= 1 &&
                reps <= 100 &&
                weight.isFinite &&
                weight >= 0 &&
                weight <= 500 &&
                (weight * 2 - (weight * 2).round()).abs() < .001
          : defaultDurationSeconds != null &&
                defaultDurationSeconds! >= 1 &&
                defaultDurationSeconds! <= 86400) &&
      (exerciseType == ExerciseType.standard ||
          (!dropSetEnabled && !pyramidEnabled && setTemplates.isEmpty)) &&
      dropCount >= 0 &&
      setTemplates.every((s) => s.valid && s.number <= sets) &&
      setTemplates.map((s) => s.number).toSet().length == setTemplates.length &&
      normalizedTemplates.every((s) => s.valid);
  ProgramExercise copyWith({
    String? name,
    int? sets,
    int? reps,
    double? weight,
    ExerciseType? exerciseType,
    int? defaultDurationSeconds,
    String? superSetId,
    String? supersetGroupId,
    String? superSetName,
    bool clearSuperset = false,
    bool? dropSetEnabled,
    int? dropCount,
    bool? pyramidEnabled,
    List<SetTemplate>? setTemplates,
  }) => ProgramExercise(
    id: id,
    name: name ?? this.name,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    weight: weight ?? this.weight,
    exerciseType: exerciseType ?? this.exerciseType,
    defaultDurationSeconds:
        defaultDurationSeconds ?? this.defaultDurationSeconds,
    superSetId: clearSuperset
        ? null
        : superSetId ?? supersetGroupId ?? this.superSetId,
    superSetName: clearSuperset ? null : superSetName ?? this.superSetName,
    dropSetEnabled: dropSetEnabled ?? this.dropSetEnabled,
    dropCount: dropCount ?? this.dropCount,
    pyramidEnabled: pyramidEnabled ?? this.pyramidEnabled,
    setTemplates: setTemplates ?? this.setTemplates,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sets': sets,
    'reps': reps,
    'weight': weight,
    'exerciseType': exerciseType.name,
    'defaultDurationSeconds': defaultDurationSeconds,
    'superSetId': superSetId,
    'superSetName': superSetName,
    'dropSetEnabled': dropSetEnabled,
    'dropCount': dropCount,
    'pyramidEnabled': pyramidEnabled,
    'setTemplates': setTemplates.map((s) => s.toJson()).toList(),
  };
  factory ProgramExercise.fromJson(Map<String, dynamic> j) => ProgramExercise(
    id: j['id'] as String,
    name: j['name'] as String,
    sets: j['sets'] as int,
    reps: j['reps'] as int,
    weight: (j['weight'] as num).toDouble(),
    exerciseType: ExerciseType.values.firstWhere(
      (value) => value.name == (j['exerciseType'] as String? ?? 'standard'),
      orElse: () => ExerciseType.standard,
    ),
    defaultDurationSeconds: j['defaultDurationSeconds'] as int?,
    superSetId: (j['superSetId'] ?? j['supersetGroupId']) as String?,
    superSetName: j['superSetName'] as String?,
    dropSetEnabled: j['dropSetEnabled'] as bool? ?? false,
    dropCount: j['dropCount'] as int? ?? 0,
    pyramidEnabled: j['pyramidEnabled'] as bool? ?? false,
    setTemplates: (j['setTemplates'] as List? ?? const [])
        .map((s) => SetTemplate.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList(),
  );
}

class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.exercises,
  });
  final String id;
  final String name;
  final List<ProgramExercise> exercises;
  bool get groupsContiguous {
    final closed = <String>{};
    String? previous;
    for (final e in exercises) {
      final group = e.supersetGroupId;
      if (group != previous) {
        if (previous != null) closed.add(previous);
        if (group != null && closed.contains(group)) return false;
      }
      previous = group;
    }
    return true;
  }

  bool get valid =>
      groupsContiguous &&
      name.trim().isNotEmpty &&
      exercises.isNotEmpty &&
      exercises.every((e) => e.valid) &&
      exercises.map((e) => e.id).toSet().length == exercises.length;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };
  factory Workout.fromJson(Map<String, dynamic> j) => Workout(
    id: j['id'] as String,
    name: j['name'] as String,
    exercises: (j['exercises'] as List)
        .map(
          (e) => ProgramExercise.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
  );
}

enum ProgramSource { user, imported, coach }

class TrainingProgram {
  TrainingProgram({
    required this.id,
    required this.name,
    this.ownerId = 'local-user',
    this.workouts = const [],
    this.nextWorkoutIndex = 0,
    this.archivedAt,
    this.source = ProgramSource.user,
    this.revision = 1,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt =
           createdAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
       updatedAt =
           updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

  final String id;
  final String ownerId;
  final String name;
  final List<Workout> workouts;
  final int nextWorkoutIndex;
  final DateTime? archivedAt;
  final ProgramSource source;
  final int revision;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get archived => archivedAt != null;
  int get normalizedNextWorkoutIndex =>
      workouts.isEmpty ? 0 : nextWorkoutIndex % workouts.length;
  Workout? get suggested =>
      workouts.isEmpty ? null : workouts[normalizedNextWorkoutIndex];
  bool get valid =>
      id.trim().isNotEmpty &&
      ownerId.trim().isNotEmpty &&
      name.trim().isNotEmpty &&
      name.trim().length <= 60 &&
      revision >= 1 &&
      nextWorkoutIndex >= 0 &&
      workouts.every((workout) => workout.valid);

  TrainingProgram copyWith({
    String? name,
    List<Workout>? workouts,
    int? nextWorkoutIndex,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
    ProgramSource? source,
    int? revision,
    DateTime? updatedAt,
  }) => TrainingProgram(
    id: id,
    ownerId: ownerId,
    name: name ?? this.name,
    workouts: workouts ?? this.workouts,
    nextWorkoutIndex: nextWorkoutIndex ?? this.nextWorkoutIndex,
    archivedAt: clearArchivedAt ? null : archivedAt ?? this.archivedAt,
    source: source ?? this.source,
    revision: revision ?? this.revision,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerId': ownerId,
    'name': name,
    'workouts': workouts.map((workout) => workout.toJson()).toList(),
    'nextWorkoutIndex': nextWorkoutIndex,
    'archivedAt': archivedAt?.toIso8601String(),
    'source': source.name,
    'revision': revision,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory TrainingProgram.fromJson(Map<String, dynamic> json) =>
      TrainingProgram(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String? ?? 'local-user',
        name: json['name'] as String,
        workouts: (json['workouts'] as List? ?? const [])
            .map(
              (workout) =>
                  Workout.fromJson(Map<String, dynamic>.from(workout as Map)),
            )
            .toList(),
        nextWorkoutIndex: json['nextWorkoutIndex'] as int? ?? 0,
        archivedAt: json['archivedAt'] == null
            ? null
            : DateTime.parse(json['archivedAt'] as String),
        source: ProgramSource.values.firstWhere(
          (source) => source.name == (json['source'] as String? ?? 'user'),
          orElse: () => ProgramSource.imported,
        ),
        revision: json['revision'] as int? ?? 1,
        createdAt: json['createdAt'] == null
            ? null
            : DateTime.parse(json['createdAt'] as String),
        updatedAt: json['updatedAt'] == null
            ? null
            : DateTime.parse(json['updatedAt'] as String),
      );
}

/// Keeps Superset metadata stable, including explicitly supported one-member groups.
List<ProgramExercise> normalizeSuperSetMembership(
  Iterable<ProgramExercise> source,
) => List.unmodifiable(source);

class AppSettings {
  const AppSettings({
    this.restEnabled = true,
    this.restSeconds = 90,
    this.nextWorkoutIndex = 0,
    this.activeProgramId = 'personal-program',
    this.languageCode = 'en',
    this.hasChosenLanguage = false,
    this.seenTips = const {},
    this.hasSeenHomeTour = false,
    this.hasSeenWorkoutTour = false,
    this.hasRequestedNotificationPermission = false,
  });
  final bool restEnabled;
  final int restSeconds;
  final int nextWorkoutIndex;
  final String activeProgramId;
  final String languageCode;
  final bool hasChosenLanguage;
  final Set<String> seenTips;
  final bool hasSeenHomeTour;
  final bool hasSeenWorkoutTour;
  final bool hasRequestedNotificationPermission;
  Map<String, dynamic> toJson() => {
    'languageCode': languageCode,
    'hasChosenLanguage': hasChosenLanguage,
    'seenTips': seenTips.toList(),
    'hasSeenHomeTour': hasSeenHomeTour,
    'hasSeenWorkoutTour': hasSeenWorkoutTour,
    'hasRequestedNotificationPermission': hasRequestedNotificationPermission,
    'activeProgramId': activeProgramId,
  };
  AppSettings copyWith({
    bool? restEnabled,
    int? restSeconds,
    int? nextWorkoutIndex,
    String? activeProgramId,
    String? languageCode,
    bool? hasChosenLanguage,
    Set<String>? seenTips,
    bool? hasSeenHomeTour,
    bool? hasSeenWorkoutTour,
    bool? hasRequestedNotificationPermission,
  }) => AppSettings(
    restEnabled: restEnabled ?? this.restEnabled,
    restSeconds: restSeconds ?? this.restSeconds,
    nextWorkoutIndex: nextWorkoutIndex ?? this.nextWorkoutIndex,
    activeProgramId: activeProgramId ?? this.activeProgramId,
    languageCode: languageCode ?? this.languageCode,
    hasChosenLanguage: hasChosenLanguage ?? this.hasChosenLanguage,
    seenTips: seenTips ?? this.seenTips,
    hasSeenHomeTour: hasSeenHomeTour ?? this.hasSeenHomeTour,
    hasSeenWorkoutTour: hasSeenWorkoutTour ?? this.hasSeenWorkoutTour,
    hasRequestedNotificationPermission:
        hasRequestedNotificationPermission ??
        this.hasRequestedNotificationPermission,
  );
}

class StageLog {
  const StageLog({
    required this.number,
    required this.weight,
    required this.reps,
    required this.skipped,
    required this.completedAt,
  });
  final int number;
  final double weight;
  final int reps;
  final bool skipped;
  final DateTime completedAt;
  Map<String, dynamic> toJson() => {
    'number': number,
    'weight': weight,
    'reps': reps,
    'skipped': skipped,
    'completedAt': completedAt.toIso8601String(),
  };
  factory StageLog.fromJson(Map<String, dynamic> j) => StageLog(
    number: j['number'] as int,
    weight: (j['weight'] as num).toDouble(),
    reps: j['reps'] as int,
    skipped: j['skipped'] as bool,
    completedAt: DateTime.parse(j['completedAt'] as String),
  );
}

class SetLog {
  const SetLog({
    required this.number,
    required this.weight,
    required this.reps,
    required this.skipped,
    required this.completedAt,
    this.stages = const [],
    this.targetDurationSeconds,
    this.actualDurationSeconds,
  });
  final int number;
  final double weight;
  final int reps;
  final bool skipped;
  final DateTime completedAt;
  final List<StageLog> stages;
  final int? targetDurationSeconds;
  final int? actualDurationSeconds;
  List<StageLog> get effectiveStages => stages.isEmpty
      ? [
          StageLog(
            number: 1,
            weight: weight,
            reps: reps,
            skipped: skipped,
            completedAt: completedAt,
          ),
        ]
      : stages;
  Map<String, dynamic> toJson() => {
    'number': number,
    'weight': weight,
    'reps': reps,
    'skipped': skipped,
    'completedAt': completedAt.toIso8601String(),
    'stages': stages.map((s) => s.toJson()).toList(),
    'targetDurationSeconds': targetDurationSeconds,
    'actualDurationSeconds': actualDurationSeconds,
  };
  factory SetLog.fromJson(Map<String, dynamic> j) => SetLog(
    number: j['number'] as int,
    weight: (j['weight'] as num).toDouble(),
    reps: j['reps'] as int,
    skipped: j['skipped'] as bool,
    completedAt: DateTime.parse(j['completedAt'] as String),
    stages: (j['stages'] as List? ?? const [])
        .map((s) => StageLog.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList(),
    targetDurationSeconds: j['targetDurationSeconds'] as int?,
    actualDurationSeconds: j['actualDurationSeconds'] as int?,
  );
}

class ExerciseLog {
  const ExerciseLog({
    required this.exercise,
    this.skipped = false,
    this.deferred = false,
    this.sets = const [],
  });
  final ProgramExercise exercise;
  final bool skipped;
  final bool deferred;
  final List<SetLog> sets;
  Map<String, dynamic> toJson() => {
    'exercise': exercise.toJson(),
    'skipped': skipped,
    'deferred': deferred,
    'sets': sets.map((s) => s.toJson()).toList(),
  };
  factory ExerciseLog.fromJson(Map<String, dynamic> j) => ExerciseLog(
    exercise: ProgramExercise.fromJson(
      Map<String, dynamic>.from(j['exercise'] as Map),
    ),
    skipped: j['skipped'] as bool,
    deferred: j['deferred'] as bool? ?? false,
    sets: (j['sets'] as List)
        .map((s) => SetLog.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList(),
  );
}

class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    this.programId = 'personal-program',
    this.programName = 'برنامه اصلی',
    required this.startedAt,
    required this.followsRotation,
    required this.exercises,
    this.exerciseIndex = 0,
    this.restUntil,
    this.restId,
    this.timedStartedAt,
    this.finishedAt,
  });
  final String id;
  final String workoutId;
  final String workoutName;
  final String programId;
  final String programName;
  final DateTime startedAt;
  final bool followsRotation;
  final List<ExerciseLog> exercises;
  final int exerciseIndex;
  final DateTime? restUntil;
  final String? restId;
  final DateTime? timedStartedAt;
  final DateTime? finishedAt;
  bool get readyToFinish => exerciseIndex >= exercises.length;
  ExerciseLog get current => exercises[exerciseIndex];
  int get setNumber {
    if (current.sets.isEmpty) return 1;
    final last = current.sets.last;
    return last.effectiveStages.length <
            current.exercise.stageCountForSet(last.number)
        ? last.number
        : last.number + 1;
  }

  int get stageNumber {
    if (current.sets.isEmpty) return 1;
    final last = current.sets.last;
    final expected = current.exercise.stageCountForSet(last.number);
    return last.effectiveStages.length < expected
        ? last.effectiveStages.length + 1
        : 1;
  }

  int get stageCount => current.exercise.stageCountForSet(setNumber);
  bool get inSuperset => current.exercise.supersetGroupId != null;
  String? get supersetGroupId => current.exercise.supersetGroupId;
  String? get superSetName => current.exercise.superSetName;
  int get superSetMemberCount => exercises
      .where((log) => log.exercise.superSetId == current.exercise.superSetId)
      .length;
  int get superSetMemberNumber =>
      exercises
          .where(
            (log) => log.exercise.superSetId == current.exercise.superSetId,
          )
          .toList()
          .indexOf(current) +
      1;
  int get completedSets => exercises.fold(
    0,
    (n, e) =>
        n +
        e.sets
            .where(
              (s) =>
                  s.effectiveStages.length >=
                      e.exercise.stageCountForSet(s.number) &&
                  !s.skipped,
            )
            .length,
  );
  int get skippedSets =>
      exercises.fold(0, (n, e) => n + e.sets.where((s) => s.skipped).length);
  int get skippedExercises => exercises.where((e) => e.skipped).length;
  int get completedExercises => exercises
      .where((e) => !e.skipped && e.sets.any((s) => !s.skipped))
      .length;
  Duration duration(DateTime now) => (finishedAt ?? now).difference(startedAt);
  int remainingRest(DateTime now) => restUntil == null
      ? 0
      : ((restUntil!.difference(now).inMilliseconds / 1000).ceil()).clamp(
          0,
          86400,
        );
  SetLog? get _previousActual =>
      current.sets.where((s) => !s.skipped).lastOrNull;
  bool get _usesTemplates =>
      current.exercise.pyramidEnabled || current.exercise.dropSetEnabled;
  double get initialWeight {
    final template = current.exercise.templateFor(setNumber, stageNumber);
    if (!_usesTemplates && _previousActual != null) {
      return _previousActual!.weight;
    }
    if (!current.exercise.pyramidEnabled || setNumber <= 1) {
      return template.weight;
    }
    final previousSet = current.sets
        .where((set) => set.number == setNumber - 1 && !set.skipped)
        .firstOrNull;
    if (previousSet == null) return template.weight;
    final previousStages = previousSet.effectiveStages;
    final previousActual =
        previousStages[(stageNumber - 1).clamp(0, previousStages.length - 1)];
    final previousTemplate = current.exercise.templateFor(
      setNumber - 1,
      stageNumber,
    );
    // Preserve the programmed pyramid delta while letting every actual entry
    // become the base for the next set.
    return (previousActual.weight + template.weight - previousTemplate.weight)
        .clamp(0, 500)
        .toDouble();
  }

  int get initialReps => !_usesTemplates && _previousActual != null
      ? _previousActual!.reps
      : current.exercise.templateFor(setNumber, stageNumber).reps;
  int get totalStages => exercises.fold(
    0,
    (n, e) =>
        n +
        e.exercise.normalizedTemplates.fold(0, (m, t) => m + t.stages.length),
  );
  int get recordedStages => exercises.fold(
    0,
    (n, e) => n + e.sets.fold(0, (m, s) => m + s.effectiveStages.length),
  );
  int get supersetNumber {
    final ids = exercises
        .map((e) => e.exercise.supersetGroupId)
        .whereType<String>()
        .toSet()
        .toList();
    return ids.indexOf(supersetGroupId ?? '') + 1;
  }

  WorkoutSession copyWith({
    List<ExerciseLog>? exercises,
    int? exerciseIndex,
    DateTime? restUntil,
    bool clearRest = false,
    String? restId,
    DateTime? timedStartedAt,
    bool clearTimedStart = false,
    DateTime? finishedAt,
  }) => WorkoutSession(
    id: id,
    workoutId: workoutId,
    workoutName: workoutName,
    programId: programId,
    programName: programName,
    startedAt: startedAt,
    followsRotation: followsRotation,
    exercises: exercises ?? this.exercises,
    exerciseIndex: exerciseIndex ?? this.exerciseIndex,
    restUntil: clearRest ? null : restUntil ?? this.restUntil,
    restId: clearRest ? null : restId ?? this.restId,
    timedStartedAt: clearTimedStart
        ? null
        : timedStartedAt ?? this.timedStartedAt,
    finishedAt: finishedAt ?? this.finishedAt,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'workoutId': workoutId,
    'workoutName': workoutName,
    'programId': programId,
    'programName': programName,
    'startedAt': startedAt.toIso8601String(),
    'followsRotation': followsRotation,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'exerciseIndex': exerciseIndex,
    'restUntil': restUntil?.toIso8601String(),
    'restId': restId,
    'timedStartedAt': timedStartedAt?.toIso8601String(),
    'finishedAt': finishedAt?.toIso8601String(),
  };
  factory WorkoutSession.fromJson(Map<String, dynamic> j) => WorkoutSession(
    id: j['id'] as String,
    workoutId: j['workoutId'] as String,
    workoutName: j['workoutName'] as String,
    programId: j['programId'] as String? ?? 'personal-program',
    programName: j['programName'] as String? ?? 'برنامه اصلی',
    startedAt: DateTime.parse(j['startedAt'] as String),
    followsRotation: j['followsRotation'] as bool,
    exercises: (j['exercises'] as List)
        .map((e) => ExerciseLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    exerciseIndex: j['exerciseIndex'] as int,
    restUntil: j['restUntil'] == null
        ? null
        : DateTime.parse(j['restUntil'] as String),
    restId: j['restId'] as String?,
    timedStartedAt: j['timedStartedAt'] == null
        ? null
        : DateTime.parse(j['timedStartedAt'] as String),
    finishedAt: j['finishedAt'] == null
        ? null
        : DateTime.parse(j['finishedAt'] as String),
  );
}

class LocalState {
  LocalState({
    List<TrainingProgram>? programs,
    List<Workout>? workouts,
    this.settings = const AppSettings(),
    this.draft,
    this.history = const [],
  }) : programs =
           programs ??
           [
             TrainingProgram(
               id: settings.activeProgramId,
               name: 'برنامه اصلی',
               workouts: workouts ?? const [],
               nextWorkoutIndex: settings.nextWorkoutIndex,
             ),
           ];
  final List<TrainingProgram> programs;
  final AppSettings settings;
  final WorkoutSession? draft;
  final List<WorkoutSession> history;

  String get activeProgramId => settings.activeProgramId;
  TrainingProgram get activeProgram => programs.firstWhere(
    (program) => program.id == activeProgramId && !program.archived,
    orElse: () => programs.firstWhere(
      (program) => !program.archived,
      orElse: () => programs.first,
    ),
  );
  List<Workout> get workouts => activeProgram.workouts;
}
