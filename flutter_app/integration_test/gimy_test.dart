import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/storage.dart';
import 'package:gimy/main.dart';
import 'package:sqflite/sqflite.dart';

Finder input(String label) => find.widgetWithText(TextField, label);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android acceptance: setup, wheels, rest, skips, SQLite restart, history and settings',
    (tester) async {
      // Test data is isolated from the production gimy_v1.db database.
      final path =
          '${await getDatabasesPath()}/gimy_acceptance_${DateTime.now().microsecondsSinceEpoch}.db';
      var now = DateTime.now();
      var repo = SqliteGimyRepository(path: path);
      var controller = GimyController(repo, now: () => now);
      await controller.load();
      await tester.pumpWidget(GimyApp(controller: controller));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-language-en')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      final picker = tester.widget<CupertinoPicker>(
        find.byType(CupertinoPicker),
      );
      picker.scrollController!.jumpToItem(1);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Set up my routine'));
      await tester.tap(find.text('Set up my routine'));
      await tester.pumpAndSettle();
      for (var workout = 0; workout < 2; workout++) {
        await tester.enterText(
          find.byKey(const Key('workout-name-popup-field')),
          workout == 0 ? 'Leg day' : 'Chest day',
        );
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        for (var move = 0; move < 2; move++) {
          await tester.tap(find.text('Add exercise'));
          await tester.pumpAndSettle();
          await tester.enterText(
            input('Exercise name'),
            workout == 0
                ? move == 0
                      ? 'Squat'
                      : 'Leg press'
                : move == 0
                ? 'Bench press'
                : 'Cable fly',
          );
          await tester.enterText(input('Default sets'), '3');
          await tester.enterText(input('Default weight (kg)'), '60');
          await tester.ensureVisible(find.text('Save exercise'));
          await tester.tap(find.text('Save exercise'));
          await tester.pumpAndSettle();
        }
        final label = workout == 0 ? 'Save & next workout' : 'Finish setup';
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      expect(controller.state.workouts.map((w) => w.name), [
        'Leg day',
        'Chest day',
      ]);
      expect(find.text('Your next workout'), findsOneWidget);
      await tester.tap(find.text('Skip tutorial'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Start workout'));
      await tester.tap(find.text('Start workout'));
      await tester.pumpAndSettle();
      expect(find.text('Set the weight'), findsOneWidget);
      await tester.tap(find.text('Skip tutorial'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      final wheels = tester
          .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
          .toList();
      wheels[0].scrollController!.jumpToItem(125); // 62.5 kg
      wheels[1].scrollController!.jumpToItem(8); // 9 reps
      await tester.pumpAndSettle();
      await tester.tap(find.text('Complete set'));
      await tester.pumpAndSettle();
      expect(find.text('01:30'), findsOneWidget);
      await tester.tap(find.text('+30 sec'));
      await tester.pumpAndSettle();
      expect(find.text('02:00'), findsOneWidget);
      // Recreate repository and controller, exactly as a new process would.
      await tester.pumpWidget(const SizedBox.shrink());
      await repo.close();
      controller.dispose();
      now = now.add(const Duration(seconds: 150));
      repo = SqliteGimyRepository(path: path);
      controller = GimyController(repo, now: () => now);
      await controller.load();
      await tester.pumpWidget(GimyApp(controller: controller));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Resume workout'));
      await tester.tap(find.text('Resume workout'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
      expect(controller.state.draft!.initialWeight, 62.5);
      await tester.tap(find.byKey(const Key('skip-set')));
      await tester.pumpAndSettle();
      expect(find.text('3 / 3'), findsOneWidget);
      await tester.tap(find.text('Complete set'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip rest'));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('skip-set'))),
      );
      await tester.pump(const Duration(milliseconds: 950));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Workout\ncomplete.'), findsOneWidget);
      await tester.ensureVisible(find.text('Finish & save'));
      await tester.tap(find.text('Finish & save'));
      await tester.pumpAndSettle();
      expect(controller.suggested!.name, 'Chest day');
      expect(controller.state.draft, isNull);
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leg day'));
      await tester.pumpAndSettle();
      expect(find.text('62.5 kg × 9'), findsNWidgets(2));
      expect(find.byType(TextField), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.text('Total workouts'), findsOneWidget);
      expect(find.text('1125 kg'), findsOneWidget);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Default rest duration'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('02:00'));
      await tester.pumpAndSettle();
      expect(controller.state.settings.restSeconds, 120);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(controller.state.settings.restEnabled, false);
      await tester.tap(find.text('Training program'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1. Leg day'));
      await tester.pumpAndSettle();
      await tester.enterText(input('Workout name'), 'Lower body');
      await tester.tap(find.text('1. Squat'));
      await tester.pumpAndSettle();
      await tester.enterText(input('Default sets'), '4');
      await tester.enterText(input('Default reps'), '6');
      await tester.enterText(input('Default weight (kg)'), '40.5');
      await tester.ensureVisible(find.text('Save exercise'));
      await tester.tap(find.text('Save exercise'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save workout'));
      await tester.tap(find.text('Save workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save program'));
      await tester.pumpAndSettle();
      expect(controller.state.workouts.first.exercises.first.weight, 40.5);
      expect(controller.state.workouts.first.exercises.first.sets, 4);
      expect(controller.state.workouts.first.exercises.first.reps, 6);
      expect(controller.state.history.single.workoutName, 'Leg day');
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Skip workout'));
      await tester.tap(find.text('Skip workout'));
      await tester.pumpAndSettle();
      expect(controller.suggested!.name, 'Lower body');
      await tester.tap(find.text('Skip workout'));
      await tester.pumpAndSettle();
      expect(controller.suggested!.name, 'Chest day');
      now = now.add(const Duration(seconds: 1));
      await tester.tap(find.text('Choose another'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lower body'));
      await tester.pumpAndSettle();
      for (var exercise = 0; exercise < 2; exercise++) {
        final hold = await tester.startGesture(
          tester.getCenter(find.byKey(const Key('skip-set'))),
        );
        await tester.pump(const Duration(milliseconds: 950));
        await tester.pumpAndSettle();
        await hold.up();
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Finish & save'));
      await tester.tap(find.text('Finish & save'));
      await tester.pumpAndSettle();
      expect(controller.suggested!.name, 'Chest day');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await repo.close();
      controller.dispose();
      repo = SqliteGimyRepository(path: path);
      controller = GimyController(repo, now: () => now);
      await controller.load();
      expect(controller.state.history.length, 2);
      expect(controller.state.history.last.workoutName, 'Leg day');
      expect(controller.state.workouts.first.name, 'Lower body');
      expect(controller.state.settings.restSeconds, 120);
      expect(controller.state.settings.restEnabled, false);
      expect(controller.state.draft, isNull);
      expect(controller.suggested!.name, 'Chest day');
      await repo.close();
      controller.dispose();
    },
  );
}
