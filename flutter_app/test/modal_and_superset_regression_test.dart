import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/design_system.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/program/exercise_editor.dart';
import 'package:gimy/l10n/app_localizations.dart';

class _PushObserver extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushes++;
    super.didPush(route, previousRoute);
  }
}

Widget _app(Widget home, {List<NavigatorObserver> observers = const []}) =>
    MaterialApp(
      locale: const Locale('fa'),
      theme: gimyTheme(const Locale('fa')),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      navigatorObservers: observers,
      home: home,
    );

void main() {
  test('all shared route timings are exactly 50ms', () {
    final route = GimyPageRoute<void>(builder: (_) => const SizedBox.shrink());
    expect(route.transitionDuration, const Duration(milliseconds: 50));
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 50));
  });

  testWidgets('popup blur is behind the popup, never around its content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => showGimyBottomSheet<void>(
                context: context,
                builder: (_) => const SizedBox(
                  key: Key('sharp-popup-content'),
                  height: 120,
                ),
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('باز کردن'));
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const Key('sharp-popup-content')),
        matching: find.byType(BackdropFilter),
      ),
      findsNothing,
    );

    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sharp-popup-content')), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets(
    'superset count is an inline step and does not push a nested popup',
    (tester) async {
      final observer = _PushObserver();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: FilledButton(
                onPressed: () => showGimyBottomSheet<Object>(
                  context: context,
                  builder: (_) => const ExerciseEditor(),
                ),
                child: const Text('افزودن حرکت'),
              ),
            ),
          ),
          observers: [observer],
        ),
      );
      await tester.tap(find.text('افزودن حرکت'));
      await tester.pumpAndSettle();
      expect(observer.pushes, 2); // Initial page + exercise editor.

      await tester.ensureVisible(find.text('گزینه‌های پیشرفته'));
      await tester.tap(find.text('گزینه‌های پیشرفته'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('سوپرست'));
      await tester.tap(find.text('سوپرست'));
      await tester.pumpAndSettle();

      expect(find.text('چند حرکت؟'), findsOneWidget);
      expect(observer.pushes, 2);
    },
  );

  testWidgets(
    'superset count is limited to 2..5 and empty members block save',
    (tester) async {
      Object? saved;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: FilledButton(
                onPressed: () async {
                  saved = await showGimyBottomSheet<Object>(
                    context: context,
                    builder: (_) => const ExerciseEditor(),
                  );
                },
                child: const Text('افزودن حرکت'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('افزودن حرکت'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'نام حرکت'),
        'حرکت اول',
      );
      await tester.ensureVisible(find.text('گزینه‌های پیشرفته'));
      await tester.tap(find.text('گزینه‌های پیشرفته'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('سوپرست'));
      await tester.tap(find.text('سوپرست'));
      await tester.pumpAndSettle();

      final selector = tester.widget<GimySegmentedControl<int>>(
        find.byType(GimySegmentedControl<int>),
      );
      expect(selector.items.keys, [2, 3, 4, 5]);
      selector.onChanged(5);
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const Key('confirm-super-set-size')),
      );
      await tester.tap(find.byKey(const Key('confirm-super-set-size')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('super-set-member-5-name')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('super-set-member-6-name')),
        findsNothing,
      );

      await tester.ensureVisible(find.text('ذخیره حرکت'));
      await tester.tap(find.text('ذخیره حرکت'));
      await tester.pumpAndSettle();
      expect(saved, isNull);
      expect(find.byType(ExerciseEditor), findsOneWidget);
      expect(find.text('نام حرکت را وارد کن.'), findsNWidgets(4));
    },
  );
}
