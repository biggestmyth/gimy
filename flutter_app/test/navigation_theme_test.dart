import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/design_system.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/main.dart';

import 'support.dart';

void main() {
  test('shared page route uses the iOS timing and snapshots', () {
    final route = GimyPageRoute<void>(builder: (_) => const SizedBox.shrink());
    expect(route.transitionDuration, const Duration(milliseconds: 50));
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 50));
    expect(route.allowSnapshotting, true);
  });

  test(
    'navigation theme uses brand primary only for selected destinations',
    () {
      final navigation = gimyTheme().navigationBarTheme;
      expect(
        navigation.iconTheme!.resolve({WidgetState.selected})!.color,
        accent,
      );
      expect(navigation.iconTheme!.resolve({})!.color, subdued);
      expect(
        navigation.labelTextStyle!.resolve({WidgetState.selected})!.color,
        accent,
      );
      expect(navigation.labelTextStyle!.resolve({})!.color, subdued);
    },
  );

  testWidgets('selected navigation state switches immediately with the tab', (
    tester,
  ) async {
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a')])),
    );
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsNothing);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.home_rounded), findsNothing);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
  });
}
