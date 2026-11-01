import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/backup.dart';
import 'package:gimy/core/csv_backup.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/session_logic.dart';
import 'package:gimy/features/program/duration_input.dart';

void main() {
  test('duration parts validate ranges and convert to total seconds', () {
    expect(durationFromParts('2', '30'), 150);
    expect(durationFromParts('۰', '۵۹'), 59);
    expect(durationFromParts('-1', '0'), isNull);
    expect(durationFromParts('1', '60'), isNull);
    expect(durationFromParts('0', '0'), isNull);
  });

  test(
    'pyramid derives each next weight from previous actual plus plan delta',
    () {
      const exercise = ProgramExercise(
        id: 'pyramid',
        name: 'Pyramid',
        sets: 3,
        reps: 10,
        weight: 40,
        pyramidEnabled: true,
        setTemplates: [
          SetTemplate(number: 1, stages: [StageTemplate(weight: 40, reps: 10)]),
          SetTemplate(number: 2, stages: [StageTemplate(weight: 50, reps: 8)]),
          SetTemplate(number: 3, stages: [StageTemplate(weight: 60, reps: 6)]),
        ],
      );
      var session = beginSession(
        const Workout(id: 'w', name: 'W', exercises: [exercise]),
        followsRotation: true,
        now: DateTime.utc(2026),
      );
      expect(session.initialWeight, 40);
      session = recordSet(
        session,
        weight: 45,
        reps: 10,
        skip: false,
        skipExercise: false,
        settings: const AppSettings(restEnabled: false),
        now: DateTime.utc(2026),
      );
      expect(session.initialWeight, 55);
      session = recordSet(
        session,
        weight: 57.5,
        reps: 8,
        skip: false,
        skipExercise: false,
        settings: const AppSettings(restEnabled: false),
        now: DateTime.utc(2026),
      );
      expect(session.initialWeight, 67.5);
    },
  );

  test('defer moves the current block one place and preserves progress', () {
    const a = ProgramExercise(id: 'a', name: 'A', sets: 2, reps: 8, weight: 20);
    const b = ProgramExercise(id: 'b', name: 'B', sets: 1, reps: 8, weight: 20);
    const c = ProgramExercise(id: 'c', name: 'C', sets: 1, reps: 8, weight: 20);
    var session = beginSession(
      const Workout(id: 'w', name: 'W', exercises: [a, b, c]),
      followsRotation: true,
      now: DateTime.utc(2026),
    );
    session = recordSet(
      session,
      weight: 22.5,
      reps: 8,
      skip: false,
      skipExercise: false,
      settings: const AppSettings(restEnabled: false),
      now: DateTime.utc(2026),
    );
    session = deferCurrentExerciseBlock(session);
    expect(session.exercises.map((log) => log.exercise.id), ['b', 'a', 'c']);
    expect(session.current.exercise.id, 'b');
    expect(session.exercises[1].deferred, true);
    expect(session.exercises[1].sets.single.weight, 22.5);

    session = recordSet(
      session,
      weight: session.initialWeight,
      reps: session.initialReps,
      skip: false,
      skipExercise: false,
      settings: const AppSettings(restEnabled: false),
      now: DateTime.utc(2026),
    );
    expect(session.current.exercise.id, 'a');
    expect(session.setNumber, 2);
  });

  test('postpone is unavailable for a one-item queue and the last item', () {
    const only = ProgramExercise(
      id: 'only',
      name: 'Only',
      sets: 1,
      reps: 8,
      weight: 20,
    );
    final single = beginSession(
      const Workout(id: 'single', name: 'Single', exercises: [only]),
      followsRotation: false,
      now: DateTime.utc(2026),
    );
    expect(canGoToNextExercise(single), false);
    expect(identical(deferCurrentExerciseBlock(single), single), true);

    const first = ProgramExercise(
      id: 'first',
      name: 'First',
      sets: 1,
      reps: 8,
      weight: 20,
    );
    var last = beginSession(
      const Workout(id: 'last', name: 'Last', exercises: [first, only]),
      followsRotation: false,
      now: DateTime.utc(2026),
    );
    last = recordSet(
      last,
      weight: 20,
      reps: 8,
      skip: false,
      skipExercise: false,
      settings: const AppSettings(restEnabled: false),
      now: DateTime.utc(2026, 1, 1, 0, 1),
    );
    expect(last.current.exercise.id, 'only');
    expect(canGoToNextExercise(last), false);
  });

  test('consecutive postpones swap adjacent items without losing any item', () {
    ProgramExercise exercise(String id) =>
        ProgramExercise(id: id, name: id, sets: 1, reps: 8, weight: 20);
    var session = beginSession(
      Workout(
        id: 'w',
        name: 'W',
        exercises: [exercise('a'), exercise('b'), exercise('c')],
      ),
      followsRotation: false,
      now: DateTime.utc(2026),
    );
    session = deferCurrentExerciseBlock(session);
    expect(session.exercises.map((e) => e.exercise.id), ['b', 'a', 'c']);
    expect(session.current.exercise.id, 'b');
    session = deferCurrentExerciseBlock(session);
    expect(session.exercises.map((e) => e.exercise.id), ['a', 'b', 'c']);
    expect(session.current.exercise.id, 'a');
    expect(session.exercises.map((e) => e.exercise.id).toSet().length, 3);
    expect(session.exercises.where((e) => e.deferred).length, 2);
  });

  test('postpone moves an entire superset exactly one block forward', () {
    ProgramExercise exercise(String id, {String? group}) => ProgramExercise(
      id: id,
      name: id,
      sets: 1,
      reps: 8,
      weight: 20,
      superSetId: group,
      superSetName: group == null ? null : 'سوپرست سینه',
    );
    final session = beginSession(
      Workout(
        id: 'w',
        name: 'W',
        exercises: [
          exercise('a', group: 'g'),
          exercise('b', group: 'g'),
          exercise('c'),
          exercise('d'),
        ],
      ),
      followsRotation: false,
      now: DateTime.utc(2026),
    );
    final deferred = deferCurrentExerciseBlock(session);
    expect(deferred.exercises.map((e) => e.exercise.id), ['c', 'a', 'b', 'd']);
    expect(deferred.current.exercise.id, 'c');
    expect(deferred.exercises[1].deferred, true);
    expect(deferred.exercises[2].deferred, true);
    expect(
      deferred.exercises.skip(1).take(2).map((e) => e.exercise.superSetId),
      everyElement('g'),
    );
  });

  test('plan and history CSV use BOM, escape text and round-trip', () {
    const exercise = ProgramExercise(
      id: 'e',
      name: 'پرس، سینه\nدمبل',
      sets: 1,
      reps: 10,
      weight: 20,
    );
    const workout = Workout(id: 'w', name: 'روز، اول', exercises: [exercise]);
    final started = DateTime.utc(2026, 10, 27, 12);
    final history = WorkoutSession(
      id: 's',
      workoutId: 'w',
      workoutName: workout.name,
      startedAt: started,
      finishedAt: started.add(const Duration(minutes: 1)),
      followsRotation: true,
      exerciseIndex: 1,
      exercises: [
        ExerciseLog(
          exercise: exercise,
          deferred: true,
          sets: [
            SetLog(
              number: 1,
              weight: 22.5,
              reps: 9,
              skipped: false,
              completedAt: started.add(const Duration(seconds: 20)),
            ),
          ],
        ),
      ],
    );
    final state = LocalState(workouts: const [workout], history: [history]);

    final planCsv = encodeCsvBackup(state, BackupScope.plan);
    expect(planCsv.startsWith('\uFEFF'), true);
    expect(planCsv, contains('"پرس، سینه\nدمبل"'));
    final plan = decodeCsvBackup(planCsv);
    expect(plan.scope, BackupScope.plan);
    expect(plan.workouts.single.exercises.single.name, exercise.name);

    final historyCsv = encodeCsvBackup(state, BackupScope.history);
    final decodedHistory = decodeCsvBackup(historyCsv);
    expect(decodedHistory.scope, BackupScope.history);
    expect(decodedHistory.history.single.exercises.single.deferred, true);
    expect(
      decodedHistory.history.single.exercises.single.sets.single.weight,
      22.5,
    );
  });

  test('CSV validation reports the invalid data row', () {
    final invalid =
        '${planCsvHeaders.join(',')}\n'
        '1,تمرین,1,حرکت,ست و تکرار و وزن,3,10,not-a-weight,,,,,,,,,';
    expect(
      () => decodeCsvBackup(invalid),
      throwsA(
        isA<BackupException>()
            .having((error) => error.code, 'code', 'csvValue')
            .having((error) => error.row, 'row', 2),
      ),
    );
  });
}
