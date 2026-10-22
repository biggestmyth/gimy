import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/session_logic.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/program/exercise_editor.dart';
import 'package:gimy/features/workout_session/session_page.dart';
import 'package:gimy/l10n/app_localizations.dart';
import 'package:gimy/main.dart';

import 'support.dart';

Widget localized(Widget child) => MaterialApp(
  theme: gimyTheme(),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: child),
);

ProgramExercise timedExercise(
  String id,
  ExerciseType type, {
  int sets = 1,
  int seconds = 120,
}) => ProgramExercise(
  id: id,
  name: id,
  sets: type == ExerciseType.durationOnly ? 1 : sets,
  reps: 1,
  weight: 0,
  exerciseType: type,
  defaultDurationSeconds: seconds,
);

void main() {
  test(
    'timed session stores early actuals, rests and duration-only totals',
    () {
      final workout = Workout(
        id: 'timed',
        name: 'Timed',
        exercises: [
          timedExercise('Plank', ExerciseType.setsAndDuration, sets: 2),
          timedExercise('Cycling', ExerciseType.durationOnly, seconds: 1200),
        ],
      );
      var now = DateTime(2026, 10, 22, 10);
      var session = beginSession(workout, followsRotation: true, now: now);

      session = recordTimedSet(
        session,
        actualDurationSeconds: 98,
        skip: false,
        skipExercise: false,
        settings: const AppSettings(restEnabled: false),
        now: now = now.add(const Duration(seconds: 98)),
      );
      expect(session.current.sets.single.targetDurationSeconds, 120);
      expect(session.current.sets.single.actualDurationSeconds, 98);
      expect(session.setNumber, 2);

      session = recordTimedSet(
        session,
        actualDurationSeconds: 120,
        skip: false,
        skipExercise: false,
        settings: const AppSettings(restEnabled: false),
        now: now = now.add(const Duration(seconds: 120)),
      );
      expect(session.current.exercise.name, 'Cycling');

      session = recordTimedSet(
        session,
        actualDurationSeconds: 617,
        skip: false,
        skipExercise: false,
        settings: const AppSettings(restEnabled: false),
        now: now.add(const Duration(seconds: 617)),
      );
      expect(session.readyToFinish, true);
      expect(session.exercises.last.sets.single.actualDurationSeconds, 617);
      expect(
        WorkoutSession.fromJson(session.toJson()).toJson(),
        session.toJson(),
      );
    },
  );

  testWidgets('timed countdown records early completion and auto-completes', (
    tester,
  ) async {
    var now = DateTime(2026, 10, 22, 10);
    int? actual;
    await tester.pumpWidget(
      localized(
        TimedSetInput(
          key: const Key('early-timer'),
          exerciseType: ExerciseType.setsAndDuration,
          targetSeconds: 120,
          enabled: true,
          now: () => now,
          onComplete: (seconds) async {
            actual = seconds;
            return true;
          },
          onSkip: (_, _) async {},
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('timed-primary-action')));
    now = now.add(const Duration(seconds: 38));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.byKey(const Key('timed-primary-action')));
    await tester.pump();
    expect(actual, 38);

    actual = null;
    now = DateTime(2026, 10, 22, 11);
    await tester.pumpWidget(
      localized(
        TimedSetInput(
          key: const Key('auto-timer'),
          exerciseType: ExerciseType.setsAndDuration,
          targetSeconds: 2,
          enabled: true,
          now: () => now,
          onComplete: (seconds) async {
            actual = seconds;
            return true;
          },
          onSkip: (_, _) async {},
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('timed-primary-action')));
    now = now.add(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 250));
    expect(actual, 2);

    actual = null;
    now = DateTime(2026, 10, 22, 12);
    await tester.pumpWidget(
      localized(
        TimedSetInput(
          key: const Key('duration-only-timer'),
          exerciseType: ExerciseType.durationOnly,
          targetSeconds: 1200,
          enabled: true,
          now: () => now,
          onComplete: (seconds) async {
            actual = seconds;
            return true;
          },
          onSkip: (_, _) async {},
        ),
      ),
    );
    now = now.add(const Duration(seconds: 7));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.byKey(const Key('timed-primary-action')));
    await tester.pump();
    expect(actual, 7);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'exercise editor switches timed field visibility and saves mm:ss',
    (tester) async {
      ProgramExercise? saved;
      await tester.pumpWidget(
        localized(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                saved = await showDialog<ProgramExercise>(
                  context: context,
                  builder: (_) => const ExerciseEditor(),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set Options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sets · duration'));
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(TextFormField, 'Default sets'),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextFormField, 'Default reps'), findsNothing);
      expect(
        find.widgetWithText(TextFormField, 'Default weight (kg)'),
        findsNothing,
      );
      expect(
        find.widgetWithText(TextFormField, 'Duration per set (mm:ss)'),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.widgetWithText(TextFormField, 'Exercise name'),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Exercise name'),
        'Plank',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Default sets'),
        '3',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Duration per set (mm:ss)'),
        '02:00',
      );
      await tester.tap(find.text('Save exercise'));
      await tester.pumpAndSettle();

      expect(saved!.exerciseType, ExerciseType.setsAndDuration);
      expect(saved!.sets, 3);
      expect(saved!.defaultDurationSeconds, 120);
      expect(saved!.reps, 1);
      expect(saved!.weight, 0);
    },
  );

  testWidgets('timed history shows target and edits actual duration', (
    tester,
  ) async {
    final exercise = timedExercise(
      'Plank',
      ExerciseType.setsAndDuration,
      seconds: 120,
    );
    final started = DateTime(2026, 10, 22, 10);
    final session = WorkoutSession(
      id: 'timed-history',
      workoutId: 'timed',
      workoutName: 'Timed workout',
      startedAt: started,
      finishedAt: started.add(const Duration(minutes: 10)),
      followsRotation: true,
      exerciseIndex: 1,
      exercises: [
        ExerciseLog(
          exercise: exercise,
          sets: [
            SetLog(
              number: 1,
              weight: 0,
              reps: 1,
              skipped: false,
              completedAt: started.add(const Duration(seconds: 98)),
              targetDurationSeconds: 120,
              actualDurationSeconds: 98,
            ),
          ],
        ),
      ],
    );
    final repository = MemoryRepository(
      LocalState(
        workouts: [
          Workout(id: 'timed', name: 'Timed workout', exercises: [exercise]),
        ],
        history: [session],
      ),
    );
    final controller = GimyController(repository);
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timed workout'));
    await tester.pumpAndSettle();

    expect(find.text('Set 1 — 01:38 / 02:00 · early'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-history-session')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('history-set-0-0-0')));
    await tester.pumpAndSettle();
    tester
        .widget<NumericWheel>(find.byKey(const Key('history-duration-seconds')))
        .onChanged(45);
    await tester.tap(find.byKey(const Key('apply-history-duration')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-history-session')));
    await tester.pumpAndSettle();

    expect(
      controller
          .state
          .history
          .single
          .exercises
          .single
          .sets
          .single
          .actualDurationSeconds,
      105,
    );
  });
}
