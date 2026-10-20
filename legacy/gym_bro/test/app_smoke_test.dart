import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bro/data/local_workout_repository.dart';
import 'package:gym_bro/domain/models.dart' as models;
import 'package:gym_bro/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cold start and sample-data onboarding reach the dashboard', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: GymBroApp()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to\nGym Bro'), findsOneWidget);
    await tester.tap(find.text('START WITH SAMPLE DATA'));
    await tester.pumpAndSettle();

    expect(find.text('Today’s workout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('progress renders safely with a single weight entry', (
    tester,
  ) async {
    final data = freshData(
      const models.Profile(
        name: 'Sam',
        email: 'sam@example.com',
        goal: 'General Fitness',
        personality: models.BroPersonality.chill,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(body: Progress(data, (_) async {})),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Body weight trend'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'corrupted local data is discarded instead of blocking startup',
    () async {
      SharedPreferences.setMockInitialValues({'gym_bro_v1': '{broken json'});
      final repository = LocalWorkoutRepository();

      final data = await repository.load();

      expect(data.plans, isNotEmpty);
      expect(await repository.hasSavedData(), isFalse);
    },
  );

  test('saved databases receive newly bundled exercises', () async {
    final oldData = demoData();
    SharedPreferences.setMockInitialValues({
      'gym_bro_v1': oldData
          .copyWith(exercises: [oldData.exercises.first])
          .encode(),
    });

    final migrated = await LocalWorkoutRepository().load();

    expect(migrated.exercises.length, greaterThanOrEqualTo(80));
    expect(
      migrated.exercises.map((item) => item.id).toSet().length,
      migrated.exercises.length,
    );
  });

  testWidgets('set logger uses wheel counters and saves their values', (
    tester,
  ) async {
    models.CompletedSet? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  result = await showSetLogger(
                    context,
                    setNumber: 2,
                    exerciseName: 'Bench Press',
                    weight: 60,
                    reps: 8,
                  );
                },
                child: const Text('Open logger'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open logger'));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('SET 2'), findsOneWidget);
    expect(find.text('WEIGHT'), findsOneWidget);
    expect(find.text('REPS'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase reps'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE & COMPLETE SET'));
    await tester.pumpAndSettle();

    expect(result?.weightKg, 60);
    expect(result?.reps, 9);
    expect(tester.takeException(), isNull);
  });
}
