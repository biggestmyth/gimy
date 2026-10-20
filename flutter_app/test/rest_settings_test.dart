import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/main.dart';

import 'support.dart';

void main() {
  testWidgets('custom rest save appears only for a valid changed duration', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GimyController(
      MemoryRepository(
        LocalState(
          workouts: [workout('a')],
          settings: const AppSettings(restSeconds: 90),
        ),
      ),
    );
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default rest duration'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('save-custom-rest')), findsNothing);
    var wheels = tester
        .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
        .toList();
    wheels[0].scrollController!.jumpToItem(0);
    wheels[1].scrollController!.jumpToItem(0);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rest-duration-error')), findsOneWidget);
    expect(find.byKey(const Key('save-custom-rest')), findsNothing);

    wheels = tester
        .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
        .toList();
    wheels[1].scrollController!.jumpToItem(5);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save-custom-rest')), findsOneWidget);
    await tester.tap(find.byKey(const Key('save-custom-rest')));
    await tester.pumpAndSettle();
    expect(controller.state.settings.restSeconds, 5);
  });

  testWidgets('preset rest duration auto-saves without a save action', (
    tester,
  ) async {
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a')])),
    );
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default rest duration'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save-custom-rest')), findsNothing);

    await tester.tap(find.text('02:00'));
    await tester.pumpAndSettle();
    expect(controller.state.settings.restSeconds, 120);
    expect(find.text('Rest duration'), findsNothing);
  });
}
