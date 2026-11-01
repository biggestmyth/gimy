import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/program/exercise_editor.dart';
import 'package:gimy/l10n/app_localizations.dart';

void main() {
  testWidgets('exercise fields use one aligned and focusable parameter grid', (
    tester,
  ) async {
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
              onPressed: () => showDialog<ProgramExercise>(
                context: context,
                builder: (_) => const ExerciseEditor(),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exercise-information')), findsOneWidget);
    expect(find.byKey(const Key('exercise-type-section')), findsOneWidget);
    expect(find.byKey(const Key('exercise-parameters')), findsOneWidget);
    expect(find.byKey(const Key('exercise-parameter-grid')), findsOneWidget);
    expect(find.byKey(const Key('default-sets')), findsOneWidget);
    expect(find.byKey(const Key('default-reps')), findsOneWidget);
    expect(find.byKey(const Key('default-weight')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('default-sets'))).dy,
      closeTo(tester.getTopLeft(find.byKey(const Key('default-reps'))).dy, 1),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('default-reps'))).dy,
      closeTo(tester.getTopLeft(find.byKey(const Key('default-weight'))).dy, 1),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('set-options'))).dy,
      greaterThan(tester.getTopLeft(find.byType(TextFormField).first).dy),
    );

    await tester.ensureVisible(find.byKey(const Key('default-reps')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('default-reps')));
    await tester.pump();
    final repsField = find.widgetWithText(TextFormField, 'Default reps');
    final reps = tester.widget<EditableText>(
      find.descendant(of: repsField, matching: find.byType(EditableText)),
    );
    expect(reps.focusNode.hasFocus, true);

    final focusedBorder =
        Theme.of(tester.element(find.byType(ExerciseEditor)))
                .inputDecorationTheme
                .focusedBorder!
            as OutlineInputBorder;
    expect(focusedBorder.borderSide.color, accent);
    expect(focusedBorder.borderSide.width, 2);
  });

  testWidgets('RTL sections stay stable while advanced options animate', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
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
              onPressed: () => showDialog<ProgramExercise>(
                context: context,
                builder: (_) => const ExerciseEditor(),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(ExerciseEditor))),
      TextDirection.rtl,
    );
    expect(find.text('نوع حرکت'), findsWidgets);
    expect(find.text('ست و تکرار و وزن'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('set-options')));
    await tester.pumpAndSettle();
    final typeTopBefore = tester
        .getTopLeft(find.byKey(const Key('exercise-type-section')))
        .dy;
    expect(find.text('گزینه‌های پیشرفته'), findsOneWidget);
    await tester.tap(find.text('گزینه‌های پیشرفته'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const Key('exercise-type-section'))).dy,
      closeTo(typeTopBefore, 1),
    );
    expect(find.byKey(const Key('advanced-options-open')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('exercise-type-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ست و تکرار و وزن'));
    await tester.pumpAndSettle();
    expect(find.text('بر حسب زمان'), findsOneWidget);
    expect(find.text('بر حسب زمان و ست'), findsOneWidget);
    await tester.tap(find.text('بر حسب زمان و ست').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('default-duration-minutes')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('default-duration-seconds')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('default-weight')), findsNothing);
  });

  testWidgets('pyramid hides default weight and keeps set weights editable', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
        theme: gimyTheme(const Locale('fa')),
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
              onPressed: () => showDialog<ProgramExercise>(
                context: context,
                builder: (_) => const ExerciseEditor(),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('default-weight')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('set-options')));
    await tester.tap(find.text('گزینه‌های پیشرفته'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('primary-pyramid')));
    await tester.tap(find.byKey(const Key('primary-pyramid')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('default-weight')), findsNothing);
    final first = find.byKey(const ValueKey('template-1-1-weight'));
    final second = find.byKey(const ValueKey('template-2-1-weight'));
    final third = find.byKey(const ValueKey('template-3-1-weight'));
    expect(first, findsOneWidget);
    expect(second, findsOneWidget);
    expect(third, findsOneWidget);

    await tester.enterText(first, '۴۰');
    await tester.pump();
    expect(
      tester.widget<TextFormField>(second).controller!.text,
      anyOf('۴۲٫۵', '42.5'),
    );
    expect(
      tester.widget<TextFormField>(third).controller!.text,
      anyOf('۴۵', '45'),
    );
    await tester.enterText(second, '۵۰');
    await tester.pump();
    expect(
      tester.widget<TextFormField>(second).controller!.text,
      anyOf('۵۰', '50'),
    );
  });
}
