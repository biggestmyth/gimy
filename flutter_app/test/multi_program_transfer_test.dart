import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/backup.dart';
import 'package:gimy/core/csv_backup.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support.dart';

TrainingProgram program(
  String id,
  String name,
  List<Workout> workouts, {
  int nextWorkoutIndex = 0,
  bool archived = false,
}) => TrainingProgram(
  id: id,
  name: name,
  workouts: workouts,
  nextWorkoutIndex: nextWorkoutIndex,
  archivedAt: archived ? DateTime.utc(2026, 10, 1) : null,
  source: ProgramSource.imported,
  revision: 3,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 10, 20),
);

WorkoutSession sessionFor(TrainingProgram program) {
  final plan = program.workouts.first;
  final started = DateTime.utc(2026, 10, 20, 10);
  return WorkoutSession(
    id: 'session-${program.id}',
    programId: program.id,
    programName: program.name,
    workoutId: plan.id,
    workoutName: plan.name,
    startedAt: started,
    finishedAt: started.add(const Duration(minutes: 5)),
    followsRotation: true,
    exerciseIndex: plan.exercises.length,
    exercises: [
      for (final exercise in plan.exercises)
        ExerciseLog(
          exercise: exercise,
          sets: [
            SetLog(
              number: 1,
              weight: exercise.weight,
              reps: exercise.reps,
              skipped: false,
              completedAt: started.add(const Duration(minutes: 1)),
            ),
          ],
        ),
    ],
  );
}

LocalState multiProgramState() {
  final first = program('p1', 'قدرت', [workout('strength')]);
  final second = program('p2', 'حجم', [
    workout('volume-a'),
    workout('volume-b'),
  ], nextWorkoutIndex: 1);
  final archived = program('p3', 'قدیمی', const [], archived: true);
  return LocalState(
    programs: [first, second, archived],
    settings: const AppSettings(
      activeProgramId: 'p2',
      nextWorkoutIndex: 1,
      languageCode: 'fa',
      hasChosenLanguage: true,
    ),
    history: [sessionFor(second)],
  );
}

void main() {
  sqfliteFfiInit();

  test(
    'JSON v2 preserves all programs, active rotation and history snapshot',
    () {
      final state = multiProgramState();
      final source = encodeBackup(
        state,
        scope: BackupScope.all,
        appVersion: 'test',
        exportedAt: DateTime.utc(2026, 10, 20),
      );
      final decoded = decodeBackup(source);

      expect(jsonDecode(source)['formatVersion'], 2);
      expect(decoded.activeProgramId, 'p2');
      expect(
        decoded.programs.map((item) => item.toJson()),
        state.programs.map((item) => item.toJson()),
      );
      expect(decoded.history.single.programId, 'p2');
      expect(decoded.history.single.programName, 'حجم');
    },
  );

  test('plan CSV v2 round-trips multiple, archived and empty programs', () {
    final state = multiProgramState();
    final source = encodeCsvBackup(state, BackupScope.plan);
    final decoded = decodeCsvBackup(source);

    expect(source, startsWith('\uFEFF'));
    expect(source, contains('شناسه برنامه'));
    expect(decoded.activeProgramId, 'p2');
    expect(
      decoded.programs.map((item) => item.toJson()),
      state.programs.map((item) => item.toJson()),
    );
  });

  test('history CSV preserves program identity and snapshot name', () {
    final state = multiProgramState();
    final decoded = decodeCsvBackup(
      encodeCsvBackup(state, BackupScope.history),
    );

    expect(decoded.history.single.programId, 'p2');
    expect(decoded.history.single.programName, 'حجم');
  });

  test('merge remaps collisions, keeps current active and is idempotent', () {
    final current = LocalState(
      programs: [
        program('p1', 'قدرت', [workout('current')]),
      ],
      settings: const AppSettings(activeProgramId: 'p1'),
    );
    final incomingState = multiProgramState();
    final incoming = decodeBackup(
      encodeBackup(incomingState, scope: BackupScope.plan, appVersion: 'test'),
    );

    final first = resolveImport(current, incoming, ImportMode.merge);
    final second = resolveImport(first.state, incoming, ImportMode.merge);

    expect(first.state.activeProgramId, 'p1');
    expect(first.programsAdded, 3);
    expect(first.state.programs.map((item) => item.id).toSet().length, 4);
    expect(
      first.state.programs
          .where((item) => !item.archived)
          .map((item) => item.name),
      contains('قدرت — واردشده'),
    );
    expect(second.programsAdded, 0);
    expect(second.workoutsAdded, 0);
    expect(second.state.programs, hasLength(4));
  });

  test(
    'replace uses imported active program but preserves device preferences',
    () {
      final current = LocalState(
        workouts: [workout('current')],
        settings: const AppSettings(
          languageCode: 'en',
          restSeconds: 45,
          hasChosenLanguage: true,
        ),
      );
      final incomingState = multiProgramState();
      final incoming = decodeBackup(
        encodeBackup(
          incomingState,
          scope: BackupScope.plan,
          appVersion: 'test',
        ),
      );
      final result = resolveImport(current, incoming, ImportMode.replace);

      expect(result.state.activeProgramId, 'p2');
      expect(result.state.activeProgram.nextWorkoutIndex, 1);
      expect(result.state.settings.languageCode, 'en');
      expect(result.state.settings.restSeconds, 45);
    },
  );

  test('legacy JSON and CSV migrate into one default program', () {
    final legacyWorkout = workout('legacy');
    final legacyJson = jsonEncode({
      'format': backupFormat,
      'formatVersion': 1,
      'appVersion': '2.7.3+21',
      'databaseSchemaVersion': 9,
      'exportedAt': DateTime.utc(2026).toIso8601String(),
      'scope': 'plan',
      'data': {
        'workouts': [legacyWorkout.toJson()],
      },
    });
    final jsonBackup = decodeBackup(legacyJson);
    expect(jsonBackup.legacyEnvelope, isTrue);
    expect(jsonBackup.programs.single.id, 'personal-program');
    expect(jsonBackup.programs.single.workouts.single.id, 'legacy');

    const legacyCsv =
        '\uFEFFترتیب,نام تمرین,ترتیب حرکت,نام حرکت,نوع حرکت,تعداد ست,تکرار,وزن,زمان\r\n'
        '1,قدرت,1,پرس سینه,ست و تکرار و وزن,3,10,40,\r\n';
    final csvBackup = decodeCsvBackup(legacyCsv);
    expect(csvBackup.programs.single.id, 'personal-program');
    expect(csvBackup.programs.single.workouts.single.name, 'قدرت');
  });

  test('controller persists a multi-program replacement atomically', () async {
    final repository = SqliteGimyRepository(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    addTearDown(repository.close);
    final controller = GimyController(repository);
    await controller.load();
    final source = encodeBackup(
      multiProgramState(),
      scope: BackupScope.plan,
      appVersion: 'test',
    );

    final result = await controller.importBackup(
      source,
      ImportMode.replace,
      expectedScope: BackupScope.plan,
    );
    final reopened = await repository.load();

    expect(result.programsAdded, 3);
    expect(reopened.programs, hasLength(3));
    expect(reopened.activeProgramId, 'p2');
    expect(reopened.activeProgram.nextWorkoutIndex, 1);
    expect(
      reopened.programs.every((item) => item.ownerId == 'local-user'),
      isTrue,
    );
    expect(
      reopened.programs.every((item) => item.source == ProgramSource.imported),
      isTrue,
    );
  });
}
