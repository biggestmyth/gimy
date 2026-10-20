import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/session_logic.dart';

import 'advanced_fixtures.dart';

void main() {
  test('normal exercise retains actual values and completes all sets', () {
    var s = advancedSession([advancedExercise('Normal')]);
    expect(
      s.initialWeight,
      60,
    ); // stale advanced templates must not affect normal defaults
    s = recordSet(
      s,
      weight: 62.5,
      reps: 9,
      skip: false,
      skipExercise: false,
      settings: const AppSettings(),
      now: s.startedAt,
    );
    expect(s.setNumber, 2);
    expect(s.initialWeight, 62.5);
    expect(s.initialReps, 9);
    expect(s.restUntil, isNotNull);
    s = log(log(s));
    expect(s.readyToFinish, true);
    expect(s.completedSets, 3);
  });
  test(
    'pyramid uses configured defaults independently of previous actual values',
    () {
      var s = advancedSession([advancedExercise('Pyramid', pyramid: true)]);
      for (var n = 1; n <= 3; n++) {
        expect(s.initialWeight, 30 + n * 10);
        expect(s.initialReps, 14 - n * 2);
        s = recordSet(
          s,
          weight: 99.5,
          reps: 7,
          skip: false,
          skipExercise: false,
          settings: const AppSettings(),
          now: s.startedAt,
        );
      }
      expect(s.completedSets, 3);
      expect(s.readyToFinish, true);
    },
  );
  test('drop stages have no internal rest and count as a single set', () {
    var s = advancedSession([advancedExercise('Drop', drop: true)]);
    for (var n = 1; n <= 3; n++) {
      for (var stage = 1; stage <= 3; stage++) {
        expect(s.setNumber, n);
        expect(s.stageNumber, stage);
        expect(s.initialWeight, [70, 60, 50][stage - 1]);
        s = log(s);
        expect(s.completedSets, stage == 3 ? n : n - 1);
        expect(s.restUntil != null, stage == 3 && n < 3);
      }
    }
    expect(s.readyToFinish, true);
  });
  for (final counts in [
    [3, 3, 3],
    [4, 3, 4],
    [1, 4, 2],
  ]) {
    test('superset rounds with counts $counts rest only at round boundary', () {
      var s = advancedSession([
        for (var i = 0; i < counts.length; i++)
          advancedExercise('ABC'[i], sets: counts[i], group: 'g'),
      ]);
      final expected = [
        for (var n = 1; n <= counts.reduce((a, b) => a > b ? a : b); n++)
          for (var i = 0; i < counts.length; i++)
            if (n <= counts[i]) '${'ABC'[i]}$n',
      ];
      final actual = <String>[];
      while (!s.readyToFinish) {
        final round = s.setNumber;
        actual.add('${s.current.exercise.id}$round');
        s = log(s);
        expect(s.restUntil != null, !s.readyToFinish && s.setNumber != round);
      }
      expect(actual, expected);
    });
  }
  test(
    'combined superset/drop/pyramid resumes exact stage through JSON roundtrip',
    () {
      var s = advancedSession([
        advancedExercise('A', group: 'g'),
        advancedExercise('B', group: 'g', drop: true, pyramid: true),
        advancedExercise('C', sets: 1),
      ]);
      while (!s.readyToFinish) {
        final index = s.exerciseIndex,
            round = s.setNumber,
            stage = s.stageNumber;
        final before = s.toJson();
        s = WorkoutSession.fromJson(
          jsonDecode(jsonEncode(before)) as Map<String, dynamic>,
        );
        expect(s.exerciseIndex, index);
        expect(s.setNumber, round);
        expect(s.stageNumber, stage);
        expect(s.toJson(), before);
        s = log(s);
        if (!s.readyToFinish &&
            s.current.exercise.id == 'B' &&
            s.stageNumber > 1) {
          expect(s.restUntil, isNull);
        }
      }
      expect(s.completedSets, 7);
      expect(s.recordedStages, s.totalStages);
    },
  );
  test('tap skips one stage; hold preserves actuals and skips only current exercise', () {
    var s = advancedSession([
      advancedExercise('A', group: 'g', drop: true),
      advancedExercise('B', group: 'g'),
    ]);
    s = log(s);
    s = log(s, skip: true);
    expect(s.current.exercise.id, 'A');
    expect(s.stageNumber, 3);
    expect(s.restUntil, isNull);
    s = log(s, hold: true);
    expect(s.current.exercise.id, 'B');
    expect(s.setNumber, 1);
    expect(s.restUntil, isNull);
    expect(s.exercises.first.sets.first.effectiveStages.map((s) => s.skipped), [
      false,
      true,
      true,
    ]);
    expect(s.completedSets, 1);
    expect(s.skippedSets, 2);
    s = log(log(log(s)));
    expect(s.completedSets, 4);
    expect(s.skippedExercises, 1);
    expect(s.readyToFinish, true);
  });
  test('hold last member continues next round and does not skip group', () {
    var s = advancedSession([
      advancedExercise('A', group: 'g'),
      advancedExercise('B', group: 'g'),
    ]);
    s = log(s);
    s = log(s, hold: true);
    expect(s.current.exercise.id, 'A');
    expect(s.setNumber, 2);
    s = log(s);
    expect(s.current.exercise.id, 'A');
    expect(s.setNumber, 3);
    expect(s.restUntil, isNotNull);
    expect(log(s).readyToFinish, true);
  });
  test('model permits more than ten drops, rejects separated group and invalid templates', () {
    expect(
      advancedExercise('Many')
          .copyWith(dropSetEnabled: true, dropCount: 12, setTemplates: [])
          .valid,
      true,
    );
    expect(
      Workout(
        id: 'w',
        name: 'w',
        exercises: [
          advancedExercise('A', group: 'g'),
          advancedExercise('B'),
          advancedExercise('C', group: 'g'),
        ],
      ).valid,
      false,
    );
    expect(
      advancedExercise('A')
          .copyWith(setTemplates: [const SetTemplate(number: 1, stages: [])])
          .valid,
      false,
    );
  });
}
