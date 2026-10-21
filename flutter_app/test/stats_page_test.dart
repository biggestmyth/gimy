import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/stats/stats_page.dart';
import 'package:gimy/l10n/l10n.dart';

WorkoutSession completedSession() {
  final finished = DateTime(2026, 10, 20, 19);
  final exercise = ProgramExercise(
    id: 'squat',
    name: 'Squat',
    sets: 1,
    reps: 10,
    weight: 60,
  );
  return WorkoutSession(
    id: 'session',
    workoutId: 'legs',
    workoutName: 'Leg day',
    startedAt: finished.subtract(const Duration(minutes: 45)),
    finishedAt: finished,
    followsRotation: true,
    exerciseIndex: 1,
    exercises: [
      ExerciseLog(
        exercise: exercise,
        sets: [
          SetLog(
            number: 1,
            weight: 60,
            reps: 10,
            skipped: false,
            completedAt: finished,
          ),
        ],
      ),
    ],
  );
}

Widget app({required Locale locale, required List<WorkoutSession> sessions}) =>
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: gimyTheme(locale),
      home: Scaffold(
        body: StatsPage(sessions: sessions, now: DateTime(2026, 10, 21, 12)),
      ),
    );

void main() {
  testWidgets('shows the exact Stats empty state', (tester) async {
    await tester.pumpWidget(
      app(locale: const Locale('en'), sessions: const []),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stats'), findsOneWidget);
    expect(
      find.text('Complete your first workout to see your stats.'),
      findsOneWidget,
    );
  });

  testWidgets('renders calculated values with Persian digits and RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      app(locale: const Locale('fa'), sessions: [completedSession()]),
    );
    await tester.pumpAndSettle();

    expect(find.text('آمار'), findsOneWidget);
    expect(find.text('۶۰۰ کیلوگرم'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('آمار'))),
      TextDirection.rtl,
    );
    await tester.scrollUntilVisible(
      find.text('رکوردهای شخصی'),
      250,
      scrollable: find.byType(Scrollable),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(find.text('۶۰ کیلوگرم × ۱۰'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
