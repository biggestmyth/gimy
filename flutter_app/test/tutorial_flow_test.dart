import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/main.dart';

import 'support.dart';

void main() {
  testWidgets('Home tutorial persists and Settings can replay it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = MemoryRepository(
      LocalState(workouts: [workout('a')]),
      true,
    );
    final controller = GimyController(repository);
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Your next workout'), findsOneWidget);
    expect(find.text('1 of 7'), findsOneWidget);
    await tester.tap(find.text('Skip tutorial'));
    await tester.pumpAndSettle();
    expect(repository.state.settings.hasSeenHomeTour, true);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replay tutorial'));
    await tester.pumpAndSettle();
    expect(repository.state.settings.hasSeenHomeTour, false);
    expect(repository.state.settings.hasSeenWorkoutTour, false);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Your next workout'), findsOneWidget);
  });

  testWidgets('workout tutorial appears once and persists dismissal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = MemoryRepository(
      LocalState(
        workouts: [workout('a')],
        settings: const AppSettings(hasSeenHomeTour: true),
      ),
      true,
    );
    final controller = GimyController(repository);
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();

    expect(find.text('Set the weight'), findsOneWidget);
    expect(find.text('1 of 5'), findsOneWidget);
    await tester.tap(find.text('Skip tutorial'));
    await tester.pumpAndSettle();
    expect(repository.state.settings.hasSeenWorkoutTour, true);
    expect(find.text('Set the weight'), findsNothing);
  });
}
