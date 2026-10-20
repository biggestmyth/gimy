import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bro/data/local_workout_repository.dart';
import 'package:gym_bro/domain/models.dart';
import 'package:gym_bro/features/plans/plan_editor_page.dart';
import 'package:gym_bro/main.dart';

Finder fieldWithLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

void main() {
  testWidgets('plan editor changes targets and adds a library exercise', (
    tester,
  ) async {
    final original = demoData();
    AppData? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: PlanEditorPage(
          data: original,
          planId: original.plans.first.id,
          onSave: (data) async => saved = data,
        ),
      ),
    );

    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    await tester.enterText(fieldWithLabel('Sets'), '4');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ADD FROM LIBRARY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seated Cable Row'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.plans.first.exercises.first.sets, 4);
    expect(
      saved!.plans.first.exercises.any((item) => item.exerciseId == 'row'),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar can restore a skipped day', (tester) async {
    final original = demoData();
    final today = DateTime.now();
    final skipped = original.copyWith(
      schedule: [
        ScheduleEntry(
          date: today,
          planId: original.plans.first.id,
          status: ScheduleStatus.skipped,
        ),
      ],
    );
    AppData? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: CalendarPage(skipped, (data) async => saved = data),
        ),
      ),
    );

    expect(find.text('Skipped'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset to weekly schedule'));
    await tester.pumpAndSettle();

    expect(saved?.schedule, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
