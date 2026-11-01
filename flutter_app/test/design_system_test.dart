import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/design_system.dart';
import 'package:gimy/core/widgets.dart';

void main() {
  test('glass design tokens support matching light and dark themes', () {
    final light = gimyTheme(const Locale('fa'), Brightness.light);
    final dark = gimyTheme(const Locale('fa'), Brightness.dark);
    final lightTokens = light.extension<GimyTokens>()!;
    final darkTokens = dark.extension<GimyTokens>()!;

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(lightTokens.primary, isNot(darkTokens.primary));
    expect(light.scaffoldBackgroundColor, Colors.transparent);
    expect(dark.scaffoldBackgroundColor, Colors.transparent);
    expect(
      light.iconButtonTheme.style!.minimumSize!.resolve({}),
      const Size(48, 48),
    );
  });

  testWidgets('motion tokens respect the platform reduced-motion setting', (
    tester,
  ) async {
    late Duration duration;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: gimyTheme(const Locale('fa'), Brightness.light),
          home: Builder(
            builder: (context) {
              duration = gimyMotion(context, 260);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(duration, Duration.zero);
  });

  testWidgets('all standard interface motion uses the shared 50ms token', (
    tester,
  ) async {
    late Duration duration;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: MaterialApp(
          theme: gimyTheme(const Locale('fa'), Brightness.light),
          home: Builder(
            builder: (context) {
              duration = gimyMotion(context, 280);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(duration, gimyAnimationDuration);
    expect(duration, const Duration(milliseconds: 50));
  });
}
