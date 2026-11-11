import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/main.dart';

import 'support.dart';

Finder input(String label) => find.widgetWithText(TextField, label);

void main() {
  testWidgets(
    'fresh install explains setup; user builds program and logs with wheels',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = GimyController(MemoryRepository());
      await c.load();
      await tester.pumpWidget(GimyApp(controller: c));
      await tester.pumpAndSettle();
      expect(find.text('Enter your own program'), findsOneWidget);
      expect(
        find.textContaining("Gimy doesn't create a plan for you."),
        findsOneWidget,
      );
      expect(find.byType(CupertinoPicker), findsNothing);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(
        find.text('How many different workouts are in your program?'),
        findsOneWidget,
      );
      expect(find.textContaining('Leg, Chest, Back, Shoulder'), findsOneWidget);
      // Count defaults to 4; select two ordered workouts.
      final picker = tester.widget<CupertinoPicker>(
        find.byType(CupertinoPicker),
      );
      picker.scrollController!.jumpToItem(1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set up my routine'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('workout-name-popup-field')),
        'Leg day',
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Workout 1 of 2'), findsOneWidget);
      await tester.tap(find.text('Add exercise'));
      await tester.pumpAndSettle();
      await tester.enterText(input('Exercise name'), 'Squat');
      await tester.enterText(input('Default sets'), '2');
      await tester.enterText(input('Default weight (kg)'), '60');
      await tester.tap(find.text('Save exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save & next workout'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('workout-name-popup-field')),
        'Chest day',
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Workout 2 of 2'), findsOneWidget);
      await tester.tap(find.text('Add exercise'));
      await tester.pumpAndSettle();
      await tester.enterText(input('Exercise name'), 'Bench press');
      await tester.tap(find.text('Save exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish setup'));
      await tester.pumpAndSettle();
      expect(find.text('NEXT WORKOUT'), findsOneWidget);
      await c.changeRest(false, 90);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start workout'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoPicker), findsNWidgets(2));
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Complete set'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('skip-set')));
      await tester.pumpAndSettle();
      expect(find.text('Workout\ncomplete.'), findsOneWidget);
      await tester.tap(find.text('Finish & save'));
      await tester.pumpAndSettle();
      expect(c.suggested!.name, 'Chest day');
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leg day'));
      await tester.pumpAndSettle();
      expect(find.text('COMPLETED · READ ONLY'), findsOneWidget);
      expect(find.text('60 kg × 10'), findsOneWidget);
      expect(find.text('Skipped'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('settings edit workout defaults and rest preferences', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a'), workout('b')])),
    );
    await c.load();
    await tester.pumpWidget(GimyApp(controller: c));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default rest duration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('02:00'));
    await tester.pumpAndSettle();
    expect(c.state.settings.restSeconds, 120);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.state.settings.restEnabled, false);
    await tester.tap(find.text('Training program'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('program-card-personal-program')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1. Workout a'));
    await tester.pumpAndSettle();
    await tester.enterText(input('Workout name'), 'Leg strength');
    await tester.tap(find.text('1. Exercise a-0'));
    await tester.pumpAndSettle();
    await tester.enterText(input('Default sets'), '4');
    await tester.enterText(input('Default reps'), '6');
    await tester.enterText(input('Default weight (kg)'), '40.5');
    await tester.tap(find.text('Save exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save program'));
    await tester.pumpAndSettle();
    expect(c.suggested!.name, 'Leg strength');
    expect(c.suggested!.exercises.single.sets, 4);
    expect(c.suggested!.exercises.single.reps, 6);
    expect(c.suggested!.exercises.single.weight, 40.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '900ms hold skips remaining exercise once and keeps next exercise ready',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = GimyController(
        MemoryRepository(
          LocalState(
            workouts: [workout('a', exercises: 2)],
            settings: const AppSettings(restEnabled: false),
          ),
        ),
      );
      await c.load();
      await tester.pumpWidget(GimyApp(controller: c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start workout'));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('skip-set'))),
      );
      await tester.pump(const Duration(milliseconds: 950));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(c.state.draft!.exerciseIndex, 1);
      expect(c.state.draft!.skippedExercises, 1);
      expect(c.state.draft!.current.sets, isEmpty);
      expect(tester.takeException(), isNull);
      // Remove the session page so its timer is disposed.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
