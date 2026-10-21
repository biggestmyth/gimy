import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/coach_mark_tour.dart';
import 'package:gimy/core/widgets.dart';

void main() {
  testWidgets('coach mark supports next, back and skip', (tester) async {
    final first = GlobalKey();
    final second = GlobalKey();
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: gimyTheme(),
        home: CoachMarkTour(
          enabled: true,
          steps: [
            CoachMarkStep(
              targetKey: first,
              title: 'First target',
              body: 'First explanation',
            ),
            CoachMarkStep(
              targetKey: second,
              title: 'Second target',
              body: 'Second explanation',
            ),
          ],
          nextLabel: 'Next',
          backLabel: 'Back',
          skipLabel: 'Skip tutorial',
          doneLabel: 'Done',
          stepLabel: (current, total) => '$current of $total',
          onFinished: () async => finished = true,
          child: Scaffold(
            body: Column(
              children: [
                SizedBox(key: first, width: 80, height: 80),
                const Spacer(),
                SizedBox(key: second, width: 80, height: 80),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('First target'), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Second target'), findsOneWidget);
    expect(find.text('2 of 2'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('First target'), findsOneWidget);
    await tester.tap(find.text('Skip tutorial'));
    await tester.pumpAndSettle();
    expect(finished, true);
    expect(find.text('First target'), findsNothing);
  });
}
