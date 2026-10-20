import 'dart:convert';

enum BroPersonality { chill, funny, savage }

enum Readiness { ready, normal, recoveryNeeded }

enum ScheduleStatus { planned, skipped }

class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.goal,
    required this.personality,
    this.age = 27,
    this.gender = 'Prefer not to say',
    this.heightCm = 175,
    this.weightKg = 78.4,
    this.language = 'en',
  });

  final String name;
  final String email;
  final String goal;
  final BroPersonality personality;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final String language;

  Profile copyWith({
    String? name,
    String? email,
    String? goal,
    BroPersonality? personality,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
    String? language,
  }) => Profile(
    name: name ?? this.name,
    email: email ?? this.email,
    goal: goal ?? this.goal,
    personality: personality ?? this.personality,
    age: age ?? this.age,
    gender: gender ?? this.gender,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    language: language ?? this.language,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'goal': goal,
    'personality': personality.name,
    'age': age,
    'gender': gender,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'language': language,
  };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    name: json['name'] as String,
    email: json['email'] as String,
    goal: json['goal'] as String,
    personality: BroPersonality.values.byName(json['personality'] as String),
    age: json['age'] as int? ?? 27,
    gender: json['gender'] as String? ?? 'Prefer not to say',
    heightCm: (json['heightCm'] as num? ?? 175).toDouble(),
    weightKg: (json['weightKg'] as num).toDouble(),
    language: json['language'] as String? ?? 'en',
  );
}

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.instructions,
    required this.alternativeIds,
  });

  final String id;
  final String name;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final String instructions;
  final List<String> alternativeIds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'primaryMuscle': primaryMuscle,
    'secondaryMuscles': secondaryMuscles,
    'instructions': instructions,
    'alternativeIds': alternativeIds,
  };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    name: json['name'] as String,
    primaryMuscle: json['primaryMuscle'] as String,
    secondaryMuscles: List<String>.from(json['secondaryMuscles'] as List),
    instructions: json['instructions'] as String,
    alternativeIds: List<String>.from(json['alternativeIds'] as List),
  );
}

class PlannedExercise {
  const PlannedExercise({
    required this.exerciseId,
    required this.sets,
    required this.minReps,
    required this.maxReps,
    required this.targetWeightKg,
    required this.restSeconds,
  });

  final String exerciseId;
  final int sets;
  final int minReps;
  final int maxReps;
  final double targetWeightKg;
  final int restSeconds;

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'sets': sets,
    'minReps': minReps,
    'maxReps': maxReps,
    'targetWeightKg': targetWeightKg,
    'restSeconds': restSeconds,
  };

  factory PlannedExercise.fromJson(Map<String, dynamic> json) =>
      PlannedExercise(
        exerciseId: json['exerciseId'] as String,
        sets: json['sets'] as int,
        minReps: json['minReps'] as int,
        maxReps: json['maxReps'] as int,
        targetWeightKg: (json['targetWeightKg'] as num).toDouble(),
        restSeconds: json['restSeconds'] as int,
      );
}

class WorkoutPlan {
  const WorkoutPlan({
    required this.id,
    required this.name,
    required this.muscles,
    required this.weekday,
    required this.exercises,
    this.notes = '',
  });

  final String id;
  final String name;
  final List<String> muscles;
  final int weekday;
  final List<PlannedExercise> exercises;
  final String notes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'muscles': muscles,
    'weekday': weekday,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'notes': notes,
  };

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) => WorkoutPlan(
    id: json['id'] as String,
    name: json['name'] as String,
    muscles: List<String>.from(json['muscles'] as List),
    weekday: json['weekday'] as int,
    exercises: (json['exercises'] as List)
        .map(
          (e) => PlannedExercise.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
    notes: json['notes'] as String? ?? '',
  );
}

class CompletedSet {
  const CompletedSet({required this.weightKg, required this.reps});
  final double weightKg;
  final int reps;
  double get volume => weightKg * reps;
  Map<String, dynamic> toJson() => {'weightKg': weightKg, 'reps': reps};
  factory CompletedSet.fromJson(Map<String, dynamic> json) => CompletedSet(
    weightKg: (json['weightKg'] as num).toDouble(),
    reps: json['reps'] as int,
  );
}

class SessionExercise {
  const SessionExercise({
    required this.exerciseId,
    required this.exerciseName,
    required this.target,
    required this.sets,
    this.skipped = false,
  });
  final String exerciseId;
  final String exerciseName;
  final PlannedExercise target;
  final List<CompletedSet> sets;
  final bool skipped;
  double get volume => sets.fold(0, (sum, set) => sum + set.volume);
  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'exerciseName': exerciseName,
    'target': target.toJson(),
    'sets': sets.map((e) => e.toJson()).toList(),
    'skipped': skipped,
  };
  factory SessionExercise.fromJson(Map<String, dynamic> json) =>
      SessionExercise(
        exerciseId: json['exerciseId'] as String,
        exerciseName: json['exerciseName'] as String,
        target: PlannedExercise.fromJson(
          Map<String, dynamic>.from(json['target'] as Map),
        ),
        sets: (json['sets'] as List)
            .map(
              (e) => CompletedSet.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        skipped: json['skipped'] as bool? ?? false,
      );
}

class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.planId,
    required this.name,
    required this.muscles,
    required this.completedAt,
    required this.durationSeconds,
    required this.exercises,
    this.note = '',
  });
  final String id;
  final String planId;
  final String name;
  final List<String> muscles;
  final DateTime completedAt;
  final int durationSeconds;
  final List<SessionExercise> exercises;
  final String note;
  double get volume => exercises.fold(0, (sum, item) => sum + item.volume);
  int get totalSets => exercises.fold(0, (sum, item) => sum + item.sets.length);
  Map<String, dynamic> toJson() => {
    'id': id,
    'planId': planId,
    'name': name,
    'muscles': muscles,
    'completedAt': completedAt.toIso8601String(),
    'durationSeconds': durationSeconds,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'note': note,
  };
  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id'] as String,
    planId: json['planId'] as String,
    name: json['name'] as String,
    muscles: List<String>.from(json['muscles'] as List),
    completedAt: DateTime.parse(json['completedAt'] as String),
    durationSeconds: json['durationSeconds'] as int,
    exercises: (json['exercises'] as List)
        .map(
          (e) => SessionExercise.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
    note: json['note'] as String? ?? '',
  );
}

class WeightEntry {
  const WeightEntry({required this.recordedAt, required this.weightKg});
  final DateTime recordedAt;
  final double weightKg;
  Map<String, dynamic> toJson() => {
    'recordedAt': recordedAt.toIso8601String(),
    'weightKg': weightKg,
  };
  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
    recordedAt: DateTime.parse(json['recordedAt'] as String),
    weightKg: (json['weightKg'] as num).toDouble(),
  );
}

class ScheduleEntry {
  const ScheduleEntry({
    required this.date,
    required this.planId,
    this.status = ScheduleStatus.planned,
  });
  final DateTime date;
  final String planId;
  final ScheduleStatus status;
  String get dayKey =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  Map<String, dynamic> toJson() => {
    'date': dayKey,
    'planId': planId,
    'status': status.name,
  };
  factory ScheduleEntry.fromJson(Map<String, dynamic> json) => ScheduleEntry(
    date: DateTime.parse(json['date'] as String),
    planId: json['planId'] as String,
    status: ScheduleStatus.values.byName(
      json['status'] as String? ?? ScheduleStatus.planned.name,
    ),
  );
}

class WorkoutDraft {
  const WorkoutDraft({
    required this.planId,
    required this.startedAt,
    required this.readiness,
    required this.exercises,
    required this.actualSets,
    this.currentExercise = 0,
  });
  final String planId;
  final DateTime startedAt;
  final Readiness readiness;
  final List<PlannedExercise> exercises;
  final Map<String, List<CompletedSet>> actualSets;
  final int currentExercise;
  Map<String, dynamic> toJson() => {
    'planId': planId,
    'startedAt': startedAt.toIso8601String(),
    'readiness': readiness.name,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'actualSets': actualSets.map(
      (key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()),
    ),
    'currentExercise': currentExercise,
  };
  factory WorkoutDraft.fromJson(Map<String, dynamic> json) => WorkoutDraft(
    planId: json['planId'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String),
    readiness: Readiness.values.byName(
      json['readiness'] as String? ?? Readiness.normal.name,
    ),
    exercises: (json['exercises'] as List)
        .map(
          (e) => PlannedExercise.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
    actualSets: Map<String, dynamic>.from(json['actualSets'] as Map).map(
      (key, value) => MapEntry(
        key,
        (value as List)
            .map(
              (e) => CompletedSet.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
      ),
    ),
    currentExercise: json['currentExercise'] as int? ?? 0,
  );
}

class AppData {
  const AppData({
    required this.profile,
    required this.exercises,
    required this.plans,
    required this.sessions,
    required this.weightHistory,
    required this.recentMessageIds,
    this.weightEntries = const [],
    this.schedule = const [],
    this.activeDraft,
  });

  final Profile profile;
  final List<Exercise> exercises;
  final List<WorkoutPlan> plans;
  final List<WorkoutSession> sessions;
  final List<double> weightHistory;
  final List<String> recentMessageIds;
  final List<WeightEntry> weightEntries;
  final List<ScheduleEntry> schedule;
  final WorkoutDraft? activeDraft;

  AppData copyWith({
    Profile? profile,
    List<Exercise>? exercises,
    List<WorkoutPlan>? plans,
    List<WorkoutSession>? sessions,
    List<double>? weightHistory,
    List<String>? recentMessageIds,
    List<WeightEntry>? weightEntries,
    List<ScheduleEntry>? schedule,
    WorkoutDraft? activeDraft,
    bool clearActiveDraft = false,
  }) => AppData(
    profile: profile ?? this.profile,
    exercises: exercises ?? this.exercises,
    plans: plans ?? this.plans,
    sessions: sessions ?? this.sessions,
    weightHistory: weightHistory ?? this.weightHistory,
    recentMessageIds: recentMessageIds ?? this.recentMessageIds,
    weightEntries: weightEntries ?? this.weightEntries,
    schedule: schedule ?? this.schedule,
    activeDraft: clearActiveDraft ? null : activeDraft ?? this.activeDraft,
  );

  Map<String, dynamic> toJson() => {
    'profile': profile.toJson(),
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'plans': plans.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'weightHistory': weightHistory,
    'recentMessageIds': recentMessageIds,
    'weightEntries': weightEntries.map((e) => e.toJson()).toList(),
    'schedule': schedule.map((e) => e.toJson()).toList(),
    'activeDraft': activeDraft?.toJson(),
  };

  factory AppData.fromJson(Map<String, dynamic> json) {
    final legacyWeights = (json['weightHistory'] as List? ?? const [])
        .map((e) => (e as num).toDouble())
        .toList();
    final parsedEntries = (json['weightEntries'] as List? ?? const [])
        .map((e) => WeightEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return AppData(
      profile: Profile.fromJson(
        Map<String, dynamic>.from(json['profile'] as Map),
      ),
      exercises: (json['exercises'] as List)
          .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      plans: (json['plans'] as List)
          .map((e) => WorkoutPlan.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      sessions: (json['sessions'] as List)
          .map(
            (e) => WorkoutSession.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      weightHistory: legacyWeights,
      recentMessageIds: List<String>.from(
        json['recentMessageIds'] as List? ?? [],
      ),
      weightEntries: parsedEntries.isNotEmpty
          ? parsedEntries
          : List.generate(
              legacyWeights.length,
              (i) => WeightEntry(
                recordedAt: DateTime.now().subtract(
                  Duration(days: legacyWeights.length - i - 1),
                ),
                weightKg: legacyWeights[i],
              ),
            ),
      schedule: (json['schedule'] as List? ?? const [])
          .map(
            (e) => ScheduleEntry.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      activeDraft: json['activeDraft'] == null
          ? null
          : WorkoutDraft.fromJson(
              Map<String, dynamic>.from(json['activeDraft'] as Map),
            ),
    );
  }

  String encode() => jsonEncode(toJson());
  static AppData decode(String source) =>
      AppData.fromJson(Map<String, dynamic>.from(jsonDecode(source) as Map));
}
