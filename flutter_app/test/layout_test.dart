import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/main.dart';

import 'support.dart';

void main() {
  testWidgets('compact and large Android layouts render with no overflow', (
    tester,
  ) async {
    const fontDirectory = String.fromEnvironment('GIMY_FONT_DIR');
    if (fontDirectory.isNotEmpty) {
      final loader = FontLoader('Roboto');
      for (final font in ['Regular', 'Light', 'Bold', 'Black']) {
        loader.addFont(
          Future.value(
            ByteData.sublistView(
              File('$fontDirectory/Roboto-$font.ttf').readAsBytesSync(),
            ),
          ),
        );
      }
      await loader.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              File('$fontDirectory/MaterialIcons-Regular.otf')
                  .readAsBytesSync(),
            ),
          ),
        );
      await icons.load();
    }
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in [const Size(320, 568), const Size(412, 892)]) {
      tester.view.physicalSize = size;
      final c = GimyController(MemoryRepository());
      await c.load();
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('capture'),
          child: GimyApp(controller: c),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (size.width == 412) await _capture(tester, 'onboarding');
      await c.saveProgram([
        const Workout(
          id: 'legs',
          name: 'Leg day',
          exercises: [
            ProgramExercise(
              id: 'squat',
              name: 'Barbell squat',
              sets: 4,
              reps: 10,
              weight: 60,
            ),
            ProgramExercise(
              id: 'press',
              name: 'Leg press',
              sets: 3,
              reps: 12,
              weight: 100,
            ),
          ],
        ),
      ]);
      await tester.pumpAndSettle();
      if (size.width == 412) await _capture(tester, 'home');
      await tester.ensureVisible(find.text('Start workout'));
      await tester.tap(find.text('Start workout'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _capture(
        tester,
        size.width == 412 ? 'set-input' : 'set-input-compact',
      );
      await tester.tap(find.text('Complete set'));
      await tester.pumpAndSettle();
      expect(find.text('01:30'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (size.width == 412) await _capture(tester, 'rest');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      c.dispose();
    }
  });
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory('build/qa')..createSync(recursive: true);
    await File('${directory.path}/$name.png')
        .writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}
