import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/storage.dart';
import 'package:gimy/main.dart';
import 'package:sqflite/sqflite.dart';

import '../test/advanced_fixtures.dart';
import 'gimy_test.dart' as standard;

void main() {
  standard.main();
  testWidgets(
    'Android advanced: editor, stages, rounds, skips, restart and history snapshots',
    (tester) async {
      final path =
          '${await getDatabasesPath()}/advanced_acceptance_${DateTime.now().microsecondsSinceEpoch}.db';
      var repo = SqliteGimyRepository(path: path);
      var c = GimyController(repo);
      await c.load();
      final w = Workout(
        id: 'advanced',
        name: 'Advanced acceptance',
        exercises: [
          advancedExercise('Curl', sets: 2, group: 'g'),
          advancedExercise(
            'Extension',
            sets: 3,
            group: 'g',
            drop: true,
            pyramid: true,
          ),
          advancedExercise('Bench', sets: 2, pyramid: true),
        ],
      );
      expect(await c.saveProgram([w]), true);
      await repo.saveSettings(
        c.state.settings.copyWith(
          hasChosenLanguage: true,
          hasSeenHomeTour: true,
          hasSeenWorkoutTour: true,
        ),
      );
      await c.load();
      await tester.pumpWidget(GimyApp(controller: c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Training program'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1. Advanced acceptance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2. Extension'));
      await tester.pumpAndSettle();
      final template = find.byKey(
        const ValueKey('super-set-member-2-2-1-weight'),
      );
      await tester.ensureVisible(template);
      await tester.enterText(template, '82.5');
      await tester.tap(find.text('Save exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save program'));
      await tester.pumpAndSettle();
      expect(
        c.state.workouts.single.exercises[1].templateFor(2, 1).weight,
        82.5,
      );
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Start workout'));
      await tester.tap(find.text('Start workout'));
      await tester.pumpAndSettle();
      expect(find.text('SUPER SET: Superset g · EXERCISE 1/2'), findsOneWidget);
      await tester.tap(find.text('Complete set'));
      await tester.pumpAndSettle();
      expect(find.text('Extension'), findsOneWidget);
      expect(find.text('Stage 1 of 3'), findsOneWidget);
      expect(find.text('Skip rest'), findsNothing);
      final wheels = tester
          .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
          .toList();
      wheels.first.scrollController!.jumpToItem(
        145,
      ); // actual 72.5 kg instead of planned 40
      await tester.pumpAndSettle();
      await tester.tap(find.text('Complete Stage'));
      await tester.pumpAndSettle();
      expect(c.state.draft!.stageNumber, 2);
      await tester.tap(find.text('Skip stage'));
      await tester.pumpAndSettle();
      expect(c.state.draft!.stageNumber, 3);
      // Close SQLite and recreate controller, preserving the exact partial drop stage.
      await tester.pumpWidget(const SizedBox.shrink());
      await repo.close();
      c.dispose();
      repo = SqliteGimyRepository(path: path);
      c = GimyController(repo);
      await c.load();
      await tester.pumpWidget(GimyApp(controller: c));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Resume workout'));
      await tester.tap(find.text('Resume workout'));
      await tester.pumpAndSettle();
      expect(find.text('Stage 3 of 3'), findsOneWidget);
      expect(c.state.draft!.initialWeight, 50);
      expect(
        c.state.draft!.current.sets.first.effectiveStages.first.weight,
        72.5,
      );
      await tester.tap(find.text('Complete Stage'));
      await tester.pumpAndSettle();
      expect(find.text('01:30'), findsOneWidget);
      await tester.tap(find.text('Skip rest'));
      await tester.pumpAndSettle();
      expect(find.text('Curl'), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
      final hold = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('skip-set'))),
      );
      await tester.pump(const Duration(milliseconds: 950));
      await tester.pumpAndSettle();
      await hold.up();
      await tester.pumpAndSettle();
      expect(find.text('Extension'), findsOneWidget);
      expect(c.state.draft!.setNumber, 2);
      // 72.5 kg actual in set 1 + the configured 42.5 kg pyramid delta.
      expect(c.state.draft!.initialWeight, 115);
      while (!c.state.draft!.readyToFinish) {
        if (c.state.draft!.remainingRest(c.now()) > 0) {
          await tester.tap(find.text('Skip rest'));
        } else {
          final label = c.state.draft!.current.exercise.dropSetEnabled
              ? 'Complete Stage'
              : 'Complete set';
          await tester.tap(find.text(label));
        }
        await tester.pumpAndSettle();
      }
      expect(c.state.draft!.completedSets, 6);
      expect(c.state.draft!.skippedSets, 1);
      await tester.ensureVisible(find.text('Finish & save'));
      await tester.tap(find.text('Finish & save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Advanced acceptance'));
      await tester.pumpAndSettle();
      expect(find.text('Superset g'), findsOneWidget);
      expect(find.text('72.5 kg × 12'), findsOneWidget);
      expect(find.text('↓ Skipped'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await repo.close();
      c.dispose();
      repo = SqliteGimyRepository(path: path);
      final restored = await repo.load();
      expect(restored.history.single.completedSets, 6);
      expect(
        restored.history.single.exercises[1].exercise.templateFor(2, 1).weight,
        82.5,
      );
      await repo.close();
    },
  );
}
