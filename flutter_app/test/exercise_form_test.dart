import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/program/exercise_editor.dart';
import 'package:gimy/l10n/app_localizations.dart';

void main() {
  testWidgets('exercise fields have dividers and focusable edit affordances', (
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

    expect(find.byKey(const Key('exercise-name-divider')), findsOneWidget);
    expect(find.byKey(const Key('default-sets-divider')), findsOneWidget);
    expect(find.byKey(const Key('default-reps-divider')), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(4));
    expect(
      tester.getTopLeft(find.byKey(const Key('set-options'))).dy,
      lessThan(tester.getTopLeft(find.byType(TextFormField).first).dy),
    );

    await tester.tap(find.byTooltip('Edit Default reps'));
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
    expect(focusedBorder.borderSide.width, 1.5);
  });

  testWidgets('set options precede exercise details in RTL', (tester) async {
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
    expect(
      tester.getTopLeft(find.byKey(const Key('set-options'))).dy,
      lessThan(tester.getTopLeft(find.byType(TextFormField).first).dy),
    );
  });
}
