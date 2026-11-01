import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/program/exercise_editor.dart';
import 'package:gimy/features/program/workout_editor.dart';
import 'package:gimy/features/workout_session/session_page.dart';
import 'package:gimy/features/history/history_page.dart';
import 'package:gimy/main.dart';
import 'package:gimy/l10n/app_localizations.dart';

import 'advanced_fixtures.dart' show advancedExercise, advancedSession, log;
import 'support.dart';
import 'qa_capture.dart';

void main() {
  testWidgets(
    'advanced editor saves inline super set members on compact screen',
    (tester) async {
      await loadPreviewFonts();
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Object? saved;
      await tester.pumpWidget(
        MaterialApp(
          theme: gimyTheme(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  saved = await showDialog<Object>(
                    context: context,
                    builder: (_) => const ExerciseEditor(),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Exercise name'),
        'Advanced move',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Default sets'),
        '2',
      );
      await tester.ensureVisible(find.text('Advanced Options'));
      await tester.tap(find.text('Advanced Options'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Super Set'));
      await tester.tap(find.text('Super Set'));
      await tester.pumpAndSettle();
      expect(find.text('How many exercises?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-super-set-size')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('super-set-name')),
        'Arms giant set',
      );
      await tester.ensureVisible(find.byKey(const Key('primary-drop-set')));
      await tester.tap(find.byKey(const Key('primary-drop-set')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('primary-pyramid')));
      await tester.tap(find.byKey(const Key('primary-pyramid')));
      await tester.pumpAndSettle();
      for (var n = 1; n <= 2; n++) {
        for (var stage = 1; stage <= 2; stage++) {
          final weight = find.byKey(ValueKey('template-$n-$stage-weight'));
          final reps = find.byKey(ValueKey('template-$n-$stage-reps'));
          await tester.ensureVisible(weight);
          await tester.enterText(weight, '${40 + n * 10 - stage * 5}');
          await tester.ensureVisible(reps);
          await tester.enterText(reps, '${12 - stage}');
        }
      }
      await tester.ensureVisible(
        find.byKey(const ValueKey('super-set-member-2-name')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('super-set-member-2-name')),
        'Extension',
      );
      await tester.tap(find.text('Save exercise'));
      await tester.pumpAndSettle();
      final group = (saved! as ExerciseGroupResult).exercises;
      expect(group, hasLength(2));
      expect(group.every((exercise) => exercise.valid), true);
      expect(
        group.map((exercise) => exercise.superSetId).toSet(),
        hasLength(1),
      );
      expect(
        group.every((exercise) => exercise.superSetName == 'Arms giant set'),
        true,
      );
      expect(group.first.setTemplates[1].stages[1].weight, 50);
      expect(group.first.setTemplates[1].stages[1].reps, 10);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('group member reorder and leaving group keep blocks contiguous', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Workout? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: gimyTheme(),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: WorkoutEditor(
          initial: Workout(
            id: 'w',
            name: 'Workout',
            exercises: [
              advancedExercise('A', group: 'g'),
              advancedExercise('B', group: 'g'),
              advancedExercise('C'),
            ],
          ),
          onSave: (w) async {
            saved = w;
          },
        ),
      ),
    );
    await tester.tap(find.byTooltip('Options for B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move up in superset'));
    await tester.pumpAndSettle();
    expect(find.text('1. B'), findsOneWidget);
    await tester.tap(find.text('1. B'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Super Set'));
    await tester.tap(find.text('Super Set'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();
    expect(saved!.valid, true);
    expect(saved!.exercises.first.supersetGroupId, isNull);
    expect(saved!.exercises[1].supersetGroupId, 'g');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'combined logger resets wheels for each stage and shows set/round context at small sizes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final size in [const Size(320, 568), const Size(412, 892)]) {
        tester.view.physicalSize = size;
        final c = GimyController(
          MemoryRepository(
            LocalState(
              workouts: [
                Workout(
                  id: 'w',
                  name: 'Superset workout',
                  exercises: [
                    advancedExercise(
                      'Curl',
                      group: 'g',
                      drop: true,
                      pyramid: true,
                    ),
                    advancedExercise('Extension', group: 'g'),
                  ],
                ),
              ],
            ),
          ),
        );
        await c.load();
        await c.start(c.suggested!, followsRotation: true);
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('capture'),
            child: GimyApp(controller: c),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Resume workout'));
        await tester.tap(find.text('Resume workout'));
        await tester.pumpAndSettle();
        expect(
          find.text('SUPER SET: Superset g · EXERCISE 1/2'),
          findsOneWidget,
        );
        expect(find.text('Stage 1 of 3'), findsOneWidget);
        await capturePreview(tester, 'advanced-logger-${size.width.toInt()}');
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(CupertinoPicker), findsNWidgets(2));
        await tester.tap(find.text('Complete Stage'));
        await tester.pumpAndSettle();
        expect(find.text('Stage 2 of 3'), findsOneWidget);
        final input = tester.widget<SetInput>(find.byType(SetInput));
        expect(input.initialWeight, 60);
        final wheel = tester
            .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
            .first;
        expect(wheel.scrollController!.selectedItem, 120);
        await tester.tap(find.text('Skip stage'));
        await tester.pumpAndSettle();
        expect(find.text('Stage 3 of 3'), findsOneWidget);
        await tester.tap(find.text('Complete Stage'));
        await tester.pumpAndSettle();
        expect(find.text('Extension'), findsOneWidget);
        expect(find.text('Skip rest'), findsNothing);
        await tester.tap(find.text('Complete set'));
        await tester.pumpAndSettle();
        expect(find.text('01:30'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        c.dispose();
      }
    },
  );
  testWidgets(
    'history displays individual skipped drop stages and actual values read only',
    (tester) async {
      var s = advancedSession([
        advancedExercise('Drop', sets: 1, group: 'g', drop: true),
      ]);
      s = log(s);
      s = log(s, skip: true);
      s = log(s);
      await tester.pumpWidget(
        MaterialApp(
          theme: gimyTheme(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HistoryDetail(session: s),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Superset g'), findsOneWidget);
      expect(find.text('70 kg × 8'), findsOneWidget);
      expect(find.text('↓ Skipped'), findsOneWidget);
      expect(find.text('↓ 50 kg × 12'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
