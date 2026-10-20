import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/main.dart';

import 'support.dart';

void main() {
  testWidgets(
    'language changes instantly, persists, mirrors navigation and wheel order',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MemoryRepository(
        LocalState(workouts: [workout('a', sets: 2)]),
      );
      final controller = GimyController(repository);
      await controller.load();
      await tester.pumpWidget(GimyApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('فارسی').last);
      await tester.pumpAndSettle();

      expect(repository.state.settings.languageCode, 'fa');
      expect(find.text('تنظیمات'), findsWidgets);
      final persianContext = tester.element(find.text('تنظیمات').first);
      expect(Directionality.of(persianContext), TextDirection.rtl);
      expect(
        tester.getCenter(find.text('خانه')).dx,
        greaterThan(tester.getCenter(find.text('تنظیمات').last).dx),
      );

      final restored = GimyController(repository);
      await restored.load();
      expect(restored.state.settings.languageCode, 'fa');

      await tester.tap(find.text('خانه'));
      await tester.pumpAndSettle();
      expect(find.text('۱ حرکت · ۲ ست'), findsOneWidget);
      await tester.tap(find.text('شروع تمرین'));
      await tester.pumpAndSettle();

      expect(
        tester.getCenter(find.byKey(const Key('weight-wheel'))).dx,
        greaterThan(tester.getCenter(find.byKey(const Key('reps-wheel'))).dx),
      );
      expect(find.text('۶۰٫۰'), findsWidgets);
      expect(find.text('Exercise a-0'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      restored.dispose();
    },
  );
}
