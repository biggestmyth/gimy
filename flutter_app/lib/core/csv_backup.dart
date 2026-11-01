import 'dart:convert';

import 'backup.dart';
import 'localization.dart';
import 'models.dart';

const planCsvHeaders = <String>[
  'ترتیب',
  'نام تمرین',
  'ترتیب حرکت',
  'نام حرکت',
  'نوع حرکت',
  'تعداد ست',
  'تکرار',
  'وزن',
  'زمان',
  'وزن هرمی',
  'دراپ ست',
  'تعداد دراپ',
  'شناسه تمرین',
  'شناسه حرکت',
  'شناسه سوپرست',
  'نام سوپرست',
  'الگوی ست‌ها',
];

const historyCsvHeaders = <String>[
  'تاریخ',
  'نام تمرین',
  'نام حرکت',
  'نوع حرکت',
  'شماره ست',
  'تکرار',
  'وزن',
  'زمان',
  'وضعیت',
  'شناسه جلسه',
  'شناسه تمرین',
  'شناسه حرکت',
  'شروع',
  'پایان',
  'زمان ثبت',
  'ترتیب حرکت',
  'تعداد ست',
  'تکرار پیش‌فرض',
  'وزن پیش‌فرض',
  'زمان هدف',
  'مراحل',
];

String encodeCsvBackup(LocalState state, BackupScope scope) {
  if (scope == BackupScope.all) throw const BackupException('scope');
  final rows = <List<Object?>>[
    scope == BackupScope.plan ? planCsvHeaders : historyCsvHeaders,
  ];
  if (scope == BackupScope.plan) {
    for (
      var workoutIndex = 0;
      workoutIndex < state.workouts.length;
      workoutIndex++
    ) {
      final workout = state.workouts[workoutIndex];
      for (
        var exerciseIndex = 0;
        exerciseIndex < workout.exercises.length;
        exerciseIndex++
      ) {
        final exercise = workout.exercises[exerciseIndex];
        rows.add([
          workoutIndex + 1,
          workout.name,
          exerciseIndex + 1,
          exercise.name,
          _exerciseTypeLabel(exercise.exerciseType),
          exercise.sets,
          exercise.reps,
          _number(exercise.weight),
          exercise.defaultDurationSeconds ?? '',
          exercise.pyramidEnabled ? 'بله' : 'خیر',
          exercise.dropSetEnabled ? 'بله' : 'خیر',
          exercise.dropCount,
          workout.id,
          exercise.id,
          exercise.superSetId ?? '',
          exercise.superSetName ?? '',
          exercise.setTemplates.isEmpty
              ? ''
              : jsonEncode(
                  exercise.setTemplates.map((item) => item.toJson()).toList(),
                ),
        ]);
      }
    }
  } else {
    for (final session in state.history) {
      for (
        var exerciseIndex = 0;
        exerciseIndex < session.exercises.length;
        exerciseIndex++
      ) {
        final log = session.exercises[exerciseIndex];
        for (final set in log.sets) {
          final status = log.deferred
              ? set.skipped
                    ? 'معوق و ردشده'
                    : 'معوق'
              : set.skipped
              ? 'ردشده'
              : 'تکمیل‌شده';
          rows.add([
            session.startedAt.toIso8601String(),
            session.workoutName,
            log.exercise.name,
            _exerciseTypeLabel(log.exercise.exerciseType),
            set.number,
            set.reps,
            _number(set.weight),
            set.actualDurationSeconds ?? '',
            status,
            session.id,
            session.workoutId,
            log.exercise.id,
            session.startedAt.toIso8601String(),
            session.finishedAt?.toIso8601String() ?? '',
            set.completedAt.toIso8601String(),
            exerciseIndex + 1,
            log.exercise.sets,
            log.exercise.reps,
            _number(log.exercise.weight),
            set.targetDurationSeconds ??
                log.exercise.defaultDurationSeconds ??
                '',
            set.stages.isEmpty
                ? ''
                : jsonEncode(set.stages.map((item) => item.toJson()).toList()),
          ]);
        }
      }
    }
  }
  return '\uFEFF${rows.map(_encodeRow).join('\r\n')}\r\n';
}

BackupData decodeImportData(String source) {
  final withoutBom = source.startsWith('\uFEFF') ? source.substring(1) : source;
  if (withoutBom.trimLeft().startsWith('{')) return decodeBackup(withoutBom);
  return decodeCsvBackup(withoutBom);
}

BackupData decodeCsvBackup(String source) {
  if (utf8.encode(source).length > maxBackupBytes) {
    throw const BackupException('tooLarge');
  }
  final rows = _parseCsv(source);
  if (rows.isEmpty || rows.first.isEmpty) {
    throw const BackupException('csvHeaders', row: 1);
  }
  final headers = rows.first.map((value) => value.trim()).toList();
  if (headers.contains('شماره ست') && headers.contains('تاریخ')) {
    return _decodeHistory(rows, headers, source);
  }
  if (headers.contains('ترتیب') && headers.contains('تعداد ست')) {
    return _decodePlan(rows, headers, source);
  }
  throw const BackupException('csvHeaders', row: 1);
}

BackupData _decodePlan(
  List<List<String>> rows,
  List<String> headers,
  String source,
) {
  _requireHeaders(headers, planCsvHeaders.take(9), 1);
  final workouts = <int, _PlanDraft>{};
  for (var index = 1; index < rows.length; index++) {
    if (rows[index].every((cell) => cell.trim().isEmpty)) continue;
    final rowNumber = index + 1;
    final row = _CsvRow(headers, rows[index], rowNumber);
    try {
      final workoutOrder = row.integer('ترتیب', min: 1);
      final exerciseOrder = row.integer('ترتیب حرکت', min: 1);
      final workoutName = row.required('نام تمرین');
      final type = _parseExerciseType(row.required('نوع حرکت'));
      final sets = row.integer('تعداد ست', min: 1, max: 30);
      final reps = row.integer('تکرار', min: 1, max: 100);
      final weight = row.decimal('وزن', min: 0, max: 500);
      final duration = row.optionalInteger('زمان', min: 1, max: 86400);
      final templates = _templates(row.optional('الگوی ست‌ها'), rowNumber);
      final exercise = ProgramExercise(
        id: row.optional('شناسه حرکت').isEmpty
            ? newId()
            : row.optional('شناسه حرکت'),
        name: row.required('نام حرکت'),
        sets: type == ExerciseType.durationOnly ? 1 : sets,
        reps: type == ExerciseType.standard ? reps : 1,
        weight: type == ExerciseType.standard ? weight : 0,
        exerciseType: type,
        defaultDurationSeconds: type == ExerciseType.standard ? null : duration,
        superSetId: _nullIfEmpty(row.optional('شناسه سوپرست')),
        superSetName: _nullIfEmpty(row.optional('نام سوپرست')),
        dropSetEnabled: type == ExerciseType.standard && row.boolean('دراپ ست'),
        dropCount: type == ExerciseType.standard
            ? row.optionalInteger('تعداد دراپ', min: 0, max: 100) ?? 0
            : 0,
        pyramidEnabled:
            type == ExerciseType.standard && row.boolean('وزن هرمی'),
        setTemplates: type == ExerciseType.standard ? templates : const [],
      );
      if (!exercise.valid) throw const FormatException();
      final draft = workouts.putIfAbsent(
        workoutOrder,
        () => _PlanDraft(
          id: row.optional('شناسه تمرین').isEmpty
              ? newId()
              : row.optional('شناسه تمرین'),
          name: workoutName,
        ),
      );
      if (draft.name != workoutName ||
          draft.exercises.containsKey(exerciseOrder)) {
        throw const FormatException();
      }
      draft.exercises[exerciseOrder] = exercise;
    } on BackupException {
      rethrow;
    } catch (_) {
      throw BackupException('csvValue', row: rowNumber);
    }
  }
  final decoded = workouts.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  final result = <Workout>[
    for (final entry in decoded)
      Workout(
        id: entry.value.id,
        name: entry.value.name,
        exercises:
            (entry.value.exercises.entries.toList()
                  ..sort((a, b) => a.key.compareTo(b.key)))
                .map((item) => item.value)
                .toList(),
      ),
  ];
  _validateCsvResult(result.every((workout) => workout.valid), rows.length);
  return BackupData(
    scope: BackupScope.plan,
    workouts: result,
    history: const [],
    fileSizeBytes: utf8.encode(source).length,
  );
}

BackupData _decodeHistory(
  List<List<String>> rows,
  List<String> headers,
  String source,
) {
  _requireHeaders(headers, historyCsvHeaders.take(9), 1);
  final sessions = <String, _HistorySessionDraft>{};
  for (var index = 1; index < rows.length; index++) {
    if (rows[index].every((cell) => cell.trim().isEmpty)) continue;
    final rowNumber = index + 1;
    final row = _CsvRow(headers, rows[index], rowNumber);
    try {
      final started = DateTime.tryParse(
        row.optional('شروع').isEmpty
            ? row.required('تاریخ')
            : row.optional('شروع'),
      );
      if (started == null) throw const FormatException();
      final workoutName = row.required('نام تمرین');
      final rawSessionId = row.optional('شناسه جلسه');
      final sessionKey = rawSessionId.isEmpty
          ? '${started.toIso8601String()}|$workoutName'
          : rawSessionId;
      final finished = DateTime.tryParse(row.optional('پایان'));
      final completedAt =
          DateTime.tryParse(row.optional('زمان ثبت')) ?? started;
      final session = sessions.putIfAbsent(
        sessionKey,
        () => _HistorySessionDraft(
          id: rawSessionId.isEmpty ? newId() : rawSessionId,
          workoutId: row.optional('شناسه تمرین').isEmpty
              ? newId()
              : row.optional('شناسه تمرین'),
          workoutName: workoutName,
          startedAt: started,
          finishedAt: finished ?? completedAt,
        ),
      );
      if (session.workoutName != workoutName || session.startedAt != started) {
        throw const FormatException();
      }
      if (finished != null && finished.isAfter(session.finishedAt)) {
        session.finishedAt = finished;
      }
      if (completedAt.isAfter(session.finishedAt)) {
        session.finishedAt = completedAt;
      }

      final exerciseName = row.required('نام حرکت');
      final type = _parseExerciseType(row.required('نوع حرکت'));
      final exerciseOrder =
          row.optionalInteger('ترتیب حرکت', min: 1) ??
          session.exerciseOrderFor(exerciseName);
      final exerciseId = row.optional('شناسه حرکت').isEmpty
          ? '$sessionKey:$exerciseOrder'
          : row.optional('شناسه حرکت');
      final exerciseDraft = session.exercises.putIfAbsent(
        exerciseOrder,
        () => _HistoryExerciseDraft(
          id: exerciseId,
          name: exerciseName,
          type: type,
          plannedSets: row.optionalInteger('تعداد ست', min: 1, max: 30) ?? 1,
          defaultReps:
              row.optionalInteger('تکرار پیش‌فرض', min: 1, max: 100) ?? 1,
          defaultWeight:
              row.optionalDecimal('وزن پیش‌فرض', min: 0, max: 500) ?? 0,
          targetDuration: row.optionalInteger('زمان هدف', min: 1, max: 86400),
        ),
      );
      if (exerciseDraft.name != exerciseName || exerciseDraft.type != type) {
        throw const FormatException();
      }
      final status = row.required('وضعیت');
      final skipped = status.contains('ردشده');
      final deferred = status.contains('معوق');
      if (!skipped && !deferred && status != 'تکمیل‌شده') {
        throw const FormatException();
      }
      exerciseDraft.deferred = exerciseDraft.deferred || deferred;
      final setNumber = row.integer('شماره ست', min: 1, max: 30);
      if (exerciseDraft.sets.containsKey(setNumber)) {
        throw const FormatException();
      }
      final target = row.optionalInteger('زمان هدف', min: 1, max: 86400);
      final actual = row.optionalInteger('زمان', min: 0, max: 86400);
      final stages = _stages(row.optional('مراحل'), rowNumber);
      exerciseDraft.sets[setNumber] = SetLog(
        number: setNumber,
        weight: row.decimal('وزن', min: 0, max: 500),
        reps: row.integer('تکرار', min: 1, max: 100),
        skipped: skipped,
        completedAt: completedAt,
        stages: stages,
        targetDurationSeconds: type == ExerciseType.standard
            ? null
            : target ?? exerciseDraft.targetDuration,
        actualDurationSeconds: type == ExerciseType.standard ? null : actual,
      );
    } on BackupException {
      rethrow;
    } catch (_) {
      throw BackupException('csvValue', row: rowNumber);
    }
  }

  final history = <WorkoutSession>[];
  for (final session in sessions.values) {
    final exerciseEntries = session.exercises.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final logs = <ExerciseLog>[];
    for (final entry in exerciseEntries) {
      final draft = entry.value;
      final setEntries = draft.sets.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      final sets = setEntries.map((item) => item.value).toList();
      final plannedSets = draft.type == ExerciseType.durationOnly
          ? 1
          : draft.plannedSets.clamp(sets.length, 30);
      final exercise = ProgramExercise(
        id: draft.id,
        name: draft.name,
        sets: plannedSets,
        reps: draft.type == ExerciseType.standard ? draft.defaultReps : 1,
        weight: draft.type == ExerciseType.standard ? draft.defaultWeight : 0,
        exerciseType: draft.type,
        defaultDurationSeconds: draft.type == ExerciseType.standard
            ? null
            : draft.targetDuration ?? sets.first.targetDurationSeconds,
      );
      if (!exercise.valid || sets.any((set) => set.number > exercise.sets)) {
        throw const BackupException('csvValue');
      }
      logs.add(
        ExerciseLog(
          exercise: exercise,
          skipped: sets.every((set) => set.skipped),
          deferred: draft.deferred,
          sets: sets,
        ),
      );
    }
    if (session.finishedAt.isBefore(session.startedAt)) {
      throw const BackupException('csvValue');
    }
    history.add(
      WorkoutSession(
        id: session.id,
        workoutId: session.workoutId,
        workoutName: session.workoutName,
        startedAt: session.startedAt,
        finishedAt: session.finishedAt,
        followsRotation: false,
        exercises: logs,
        exerciseIndex: logs.length,
      ),
    );
  }
  _validateCsvResult(history.isNotEmpty, rows.length);
  return BackupData(
    scope: BackupScope.history,
    workouts: const [],
    history: history,
    fileSizeBytes: utf8.encode(source).length,
  );
}

class _PlanDraft {
  _PlanDraft({required this.id, required this.name});
  final String id;
  final String name;
  final exercises = <int, ProgramExercise>{};
}

class _HistorySessionDraft {
  _HistorySessionDraft({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.startedAt,
    required this.finishedAt,
  });
  final String id;
  final String workoutId;
  final String workoutName;
  final DateTime startedAt;
  DateTime finishedAt;
  final exercises = <int, _HistoryExerciseDraft>{};

  int exerciseOrderFor(String name) {
    final existing = exercises.entries
        .where((entry) => entry.value.name == name)
        .firstOrNull;
    return existing?.key ?? exercises.length + 1;
  }
}

class _HistoryExerciseDraft {
  _HistoryExerciseDraft({
    required this.id,
    required this.name,
    required this.type,
    required this.plannedSets,
    required this.defaultReps,
    required this.defaultWeight,
    required this.targetDuration,
  });
  final String id;
  final String name;
  final ExerciseType type;
  final int plannedSets;
  final int defaultReps;
  final double defaultWeight;
  final int? targetDuration;
  bool deferred = false;
  final sets = <int, SetLog>{};
}

class _CsvRow {
  _CsvRow(this.headers, List<String> values, this.rowNumber)
    : values = [
        ...values,
        for (var i = values.length; i < headers.length; i++) '',
      ];
  final List<String> headers;
  final List<String> values;
  final int rowNumber;

  String optional(String header) {
    final index = headers.indexOf(header);
    return index < 0 || index >= values.length ? '' : values[index].trim();
  }

  String required(String header) {
    final value = optional(header);
    if (value.isEmpty) throw BackupException('csvValue', row: rowNumber);
    return value;
  }

  int integer(String header, {int? min, int? max}) {
    final value = NumberFormatter.parseInt(required(header));
    if (value == null ||
        min != null && value < min ||
        max != null && value > max) {
      throw BackupException('csvValue', row: rowNumber);
    }
    return value;
  }

  int? optionalInteger(String header, {int? min, int? max}) {
    if (optional(header).isEmpty) return null;
    return integer(header, min: min, max: max);
  }

  double decimal(String header, {double? min, double? max}) {
    final value = NumberFormatter.parseDouble(required(header));
    if (value == null ||
        !value.isFinite ||
        min != null && value < min ||
        max != null && value > max) {
      throw BackupException('csvValue', row: rowNumber);
    }
    return value;
  }

  double? optionalDecimal(String header, {double? min, double? max}) {
    if (optional(header).isEmpty) return null;
    return decimal(header, min: min, max: max);
  }

  bool boolean(String header) {
    final value = optional(header);
    if (value.isEmpty || value == 'خیر' || value.toLowerCase() == 'false') {
      return false;
    }
    if (value == 'بله' || value.toLowerCase() == 'true') return true;
    throw BackupException('csvValue', row: rowNumber);
  }
}

void _requireHeaders(
  Iterable<String> actual,
  Iterable<String> required,
  int row,
) {
  if (required.any((header) => !actual.contains(header))) {
    throw BackupException('csvHeaders', row: row);
  }
}

void _validateCsvResult(bool valid, int row) {
  if (!valid) throw BackupException('csvValue', row: row);
}

List<SetTemplate> _templates(String source, int row) {
  if (source.isEmpty) return const [];
  try {
    return (jsonDecode(source) as List)
        .map(
          (item) =>
              SetTemplate.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  } catch (_) {
    throw BackupException('csvValue', row: row);
  }
}

List<StageLog> _stages(String source, int row) {
  if (source.isEmpty) return const [];
  try {
    return (jsonDecode(source) as List)
        .map(
          (item) => StageLog.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  } catch (_) {
    throw BackupException('csvValue', row: row);
  }
}

ExerciseType _parseExerciseType(String value) => switch (value.trim()) {
  'بر حسب زمان' || 'durationOnly' || 'Time based' => ExerciseType.durationOnly,
  'بر حسب زمان و ست' ||
  'setsAndDuration' ||
  'Time and sets' => ExerciseType.setsAndDuration,
  'ست و تکرار و وزن' ||
  'standard' ||
  'Sets, reps and weight' => ExerciseType.standard,
  _ => throw const FormatException(),
};

String _exerciseTypeLabel(ExerciseType value) => switch (value) {
  ExerciseType.durationOnly => 'بر حسب زمان',
  ExerciseType.setsAndDuration => 'بر حسب زمان و ست',
  ExerciseType.standard => 'ست و تکرار و وزن',
};

String _number(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();

String? _nullIfEmpty(String value) => value.isEmpty ? null : value;

String _encodeRow(List<Object?> row) => row
    .map((value) {
      final text = value?.toString() ?? '';
      if (!text.contains(',') &&
          !text.contains('"') &&
          !text.contains('\n') &&
          !text.contains('\r')) {
        return text;
      }
      return '"${text.replaceAll('"', '""')}"';
    })
    .join(',');

List<List<String>> _parseCsv(String source) {
  final rows = <List<String>>[];
  var row = <String>[];
  var field = StringBuffer();
  var quoted = false;
  for (var index = 0; index < source.length; index++) {
    final character = source[index];
    if (quoted) {
      if (character == '"') {
        if (index + 1 < source.length && source[index + 1] == '"') {
          field.write('"');
          index++;
        } else {
          quoted = false;
        }
      } else {
        field.write(character);
      }
      continue;
    }
    if (character == '"' && field.isEmpty) {
      quoted = true;
    } else if (character == ',') {
      row.add(field.toString());
      field = StringBuffer();
    } else if (character == '\n' || character == '\r') {
      if (character == '\r' &&
          index + 1 < source.length &&
          source[index + 1] == '\n') {
        index++;
      }
      row.add(field.toString());
      field = StringBuffer();
      if (row.any((cell) => cell.isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      field.write(character);
    }
  }
  if (quoted) throw const BackupException('csvValue');
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    if (row.any((cell) => cell.isNotEmpty)) rows.add(row);
  }
  return rows;
}
