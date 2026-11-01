import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/main.dart';

import 'support.dart';

WorkoutSession completedSession() {
  final started = DateTime(2026, 10, 20, 18);
  return WorkoutSession(
    id: 'session-1',
    workoutId: 'a',
    workoutName: 'Leg day',
    startedAt: started,
    finishedAt: started.add(const Duration(minutes: 42)),
    followsRotation: true,
    exerciseIndex: 1,
    exercises: [
      ExerciseLog(
        exercise: workout('a', sets: 1).exercises.single,
        sets: [
          SetLog(
            number: 1,
            weight: 60,
            reps: 10,
            skipped: false,
            completedAt: started.add(const Duration(minutes: 2)),
          ),
        ],
      ),
    ],
  );
}

Future<GimyController> pumpHistory(WidgetTester tester) async {
  final repository = MemoryRepository(
    LocalState(workouts: [workout('a')], history: [completedSession()]),
  );
  final controller = GimyController(repository);
  await controller.load();
  await tester.pumpWidget(GimyApp(controller: controller));
  await tester.pumpAndSettle();
  await tester.tap(find.text('History'));
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('history uses a clickable status card for each session', (
    tester,
  ) async {
    await pumpHistory(tester);

    expect(
      find.byKey(const ValueKey('history-card-session-1')),
      findsOneWidget,
    );
    expect(find.text('Completed'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline_rounded), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('history-card-session-1')));
    await tester.pumpAndSettle();
    expect(find.text('Leg day'), findsWidgets);
    expect(find.byKey(const Key('edit-history-session')), findsOneWidget);
  });

  testWidgets('history delete confirms and refreshes the list in place', (
    tester,
  ) async {
    final controller = await pumpHistory(tester);

    await tester.tap(find.byKey(const ValueKey('session-menu-session-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete session'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this session?'), findsOneWidget);
    expect(find.textContaining('Leg day'), findsWidgets);
    expect(find.textContaining('cannot be undone'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm-delete-session')));
    await tester.pumpAndSettle();

    expect(controller.state.history, isEmpty);
    expect(find.text('Leg day'), findsNothing);
    expect(find.text('Session deleted.'), findsOneWidget);
  });

  testWidgets('history edit save is visible only while values are dirty', (
    tester,
  ) async {
    final controller = await pumpHistory(tester);
    await tester.tap(find.text('Leg day'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-history-session')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('save-history-session')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('history-set-0-0-0')));
    await tester.pumpAndSettle();
    tester
        .widget<NumericWheel>(find.byKey(const Key('history-weight-wheel')))
        .onChanged(125);
    await tester.tap(find.byType(Switch));
    await tester.tap(find.byKey(const Key('apply-history-set-values')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('save-history-session')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('save-history-session')));
    await tester.pumpAndSettle();
    expect(
      controller.state.history.single.exercises.single.sets.single.weight,
      62.5,
    );
    expect(
      controller.state.history.single.exercises.single.sets.single.skipped,
      true,
    );
    expect(controller.state.history.single.exercises.single.skipped, true);
    expect(find.byKey(const Key('save-history-session')), findsNothing);
  });
}
