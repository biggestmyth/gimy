import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/session_logic.dart';

import 'support.dart';

void main() {
  test(
    'suggested completion and skip rotate, temporary choice never rotates',
    () async {
      final repo = MemoryRepository();
      final c = GimyController(repo);
      await c.load();
      await c.saveProgram([
        workout('a', sets: 1),
        workout('b', sets: 1),
        workout('c', sets: 1),
      ]);
      await c.changeRest(false, 90);
      expect(c.suggested!.id, 'a');
      await c.start(c.state.workouts[2], followsRotation: false);
      await c.logSet(60, 10);
      await c.finish();
      expect(c.suggested!.id, 'a');
      await c.start(c.suggested!, followsRotation: true);
      await c.logSet(60, 10);
      await c.finish();
      expect(c.suggested!.id, 'b');
      await c.skipSuggested();
      expect(c.suggested!.id, 'c');
      await c.skipSuggested();
      expect(c.suggested!.id, 'a');
      expect(c.state.history.length, 2);
    },
  );

  test('reorder and delete preserve next surviving workout identity', () {
    final a = workout('a'), b = workout('b'), c = workout('c');
    expect(reconcileRotation([a, b, c], [c, a, b], 1), 2);
    expect(reconcileRotation([a, b, c], [a, c], 1), 1);
    expect(reconcileRotation([a, b, c], [b], 2), 0);
  });

  test(
    'skip set and exercise retain exact set numbers and prior completed sets',
    () {
      final now = DateTime(2026, 10, 19, 18);
      var s = beginSession(
        workout('a', sets: 3, exercises: 2),
        followsRotation: true,
        now: now,
      );
      const settings = AppSettings(restEnabled: false);
      s = recordSet(
        s,
        weight: 61.5,
        reps: 9,
        skip: false,
        skipExercise: false,
        settings: settings,
        now: now,
      );
      expect(s.initialWeight, 61.5);
      expect(s.initialReps, 9);
      s = recordSet(
        s,
        weight: 60,
        reps: 10,
        skip: true,
        skipExercise: true,
        settings: settings,
        now: now,
      );
      expect(s.current.exercise.id, 'a-1');
      expect(s.exercises.first.sets.map((s) => s.number), [1, 2, 3]);
      expect(s.completedSets, 1);
      expect(s.skippedSets, 2);
      expect(s.skippedExercises, 1);
      s = recordSet(
        s,
        weight: 0,
        reps: 1,
        skip: true,
        skipExercise: false,
        settings: settings,
        now: now,
      );
      expect(s.setNumber, 2);
      s = recordSet(
        s,
        weight: 0,
        reps: 1,
        skip: true,
        skipExercise: true,
        settings: settings,
        now: now,
      );
      expect(s.readyToFinish, true);
      expect(
        () => recordSet(
          s,
          weight: 60,
          reps: 10,
          skip: false,
          skipExercise: false,
          settings: settings,
          now: now,
        ),
        throwsStateError,
      );
    },
  );

  test(
    'double taps do not duplicate sets; failed write retains current set',
    () async {
      final repo = MemoryRepository(
        LocalState(
          workouts: [workout('a')],
          settings: const AppSettings(restEnabled: false),
        ),
      );
      final c = GimyController(repo);
      await c.load();
      await c.start(c.suggested!, followsRotation: true);
      final first = c.logSet(60, 10);
      final second = c.logSet(60, 10);
      expect(await first, true);
      expect(await second, false);
      expect(c.state.draft!.completedSets, 1);
      repo.fail = true;
      expect(await c.logSet(60, 9), false);
      expect(c.state.draft!.setNumber, 2);
      expect(c.error, isNotNull);
    },
  );

  test('rest deadline survives restart and elapsed background time', () async {
    var now = DateTime(2026, 10, 19, 18);
    final repo = MemoryRepository(LocalState(workouts: [workout('a')]));
    final c = GimyController(repo, now: () => now);
    await c.load();
    await c.start(c.suggested!, followsRotation: true);
    await c.logSet(60, 10);
    expect(c.state.draft!.remainingRest(now), 90);
    now = now.add(const Duration(seconds: 45));
    final restarted = GimyController(repo, now: () => now);
    await restarted.load();
    expect(restarted.state.draft!.remainingRest(now), 45);
    await restarted.addRest();
    expect(restarted.state.draft!.remainingRest(now), 75);
    now = now.add(const Duration(minutes: 2));
    expect(restarted.state.draft!.remainingRest(now), 0);
    expect(await restarted.logSet(60, 8), true);
    expect(restarted.state.draft!.readyToFinish, true);
  });
}
