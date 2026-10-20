import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadPreviewFonts() async {
  const path = String.fromEnvironment('GIMY_FONT_DIR');
  if (path.isEmpty) return;
  final loader = FontLoader('Roboto');
  for (final font in ['Regular', 'Light', 'Bold', 'Black']) {
    loader.addFont(
      Future.value(
        ByteData.sublistView(File('$path/Roboto-$font.ttf').readAsBytesSync()),
      ),
    );
  }
  await loader.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$path/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
}

Future<void> capturePreview(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/qa').createSync(recursive: true);
    await File('build/qa/$name.png').writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}
