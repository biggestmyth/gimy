import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/main.dart';

import 'support.dart';

void main() {
  testWidgets('program save appears only while draft differs from snapshot', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a'), workout('b')])),
    );
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Training program'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('program-card-personal-program')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-workout-fab')), findsOneWidget);
    expect(find.byKey(const Key('save-program')), findsNothing);
    var list = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    list.onReorderItem!(0, 1);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save-program')), findsOneWidget);

    list = tester.widget<ReorderableListView>(find.byType(ReorderableListView));
    list.onReorderItem!(1, 0);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save-program')), findsNothing);
  });

  testWidgets('back asks before discarding a dirty program', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a'), workout('b')])),
    );
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Training program'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('program-card-personal-program')));
    await tester.pumpAndSettle();
    final list = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    list.onReorderItem!(0, 1);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Training program'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('program-catalog-page')), findsOneWidget);
    expect(controller.state.workouts.first.id, 'a');
  });
}
