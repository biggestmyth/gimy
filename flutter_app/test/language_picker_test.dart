import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/main.dart';

import 'support.dart';

void main() {
  testWidgets('first launch requires one language choice and applies it now', (
    tester,
  ) async {
    final repository = MemoryRepository(const LocalState(), false, true);
    var controller = GimyController(repository);
    await controller.load();

    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('initial-language-en')), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.byKey(const Key('initial-language-fa')), findsOneWidget);
    expect(find.text('فارسی'), findsOneWidget);
    expect(find.text('Enter your own program'), findsNothing);

    await tester.tap(find.byKey(const Key('initial-language-fa')));
    await tester.pumpAndSettle();

    expect(repository.state.settings.hasChosenLanguage, true);
    expect(repository.state.settings.languageCode, 'fa');
    expect(find.byKey(const Key('initial-language-fa')), findsNothing);
    expect(find.text('برنامه تمرینی خودت را وارد کن'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('شروع'))),
      TextDirection.rtl,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    controller = GimyController(repository);
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('initial-language-en')), findsNothing);
    expect(find.text('برنامه تمرینی خودت را وارد کن'), findsOneWidget);
    controller.dispose();
  });
}
