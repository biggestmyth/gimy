import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/rest_alerts.dart';

import 'support.dart';

class FakeRestAlerts extends RestAlertService {
  int permissionRequests = 0;
  int schedules = 0;
  int cancellations = 0;
  DateTime? scheduledAt;
  String? scheduledExercise;
  String? scheduledRestId;
  String? scheduledWorkout;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return false;
  }

  @override
  Future<void> schedule({
    required DateTime at,
    required String restId,
    required String languageCode,
    required String workoutName,
    required String? nextExerciseName,
  }) async {
    schedules++;
    scheduledAt = at;
    scheduledRestId = restId;
    scheduledWorkout = workoutName;
    scheduledExercise = nextExerciseName;
  }

  @override
  Future<void> cancel() async {
    cancellations++;
  }
}

void main() {
  test(
    'Skip Rest cancels its alert and permission is requested only once',
    () async {
      final now = DateTime(2026, 10, 22, 18);
      final alerts = FakeRestAlerts();
      final program = workout('rest-alert', sets: 3, exercises: 2);
      final repository = MemoryRepository(
        LocalState(
          workouts: [program],
          settings: const AppSettings(restEnabled: true, restSeconds: 90),
        ),
      );
      final controller = GimyController(
        repository,
        now: () => now,
        restAlerts: alerts,
      );
      await controller.load();
      await controller.start(program, followsRotation: true);

      expect(await controller.logSet(40, 10), true);
      expect(alerts.permissionRequests, 1);
      expect(alerts.schedules, 1);
      expect(alerts.scheduledAt, now.add(const Duration(seconds: 90)));
      expect(alerts.scheduledExercise, 'Exercise rest-alert-0');
      expect(alerts.scheduledRestId, isNotEmpty);
      expect(alerts.scheduledWorkout, 'Workout rest-alert');
      expect(
        controller.state.settings.hasRequestedNotificationPermission,
        true,
      );

      final restId = controller.state.draft!.restId;
      expect(await controller.addRest(), true);
      expect(controller.state.draft!.restId, restId);
      expect(alerts.schedules, 2);
      expect(alerts.scheduledAt, now.add(const Duration(seconds: 120)));

      expect(await controller.skipRest(), true);
      expect(alerts.cancellations, 1);
      expect(controller.state.draft!.restUntil, isNull);

      expect(await controller.logSet(40, 10), true);
      expect(alerts.permissionRequests, 1);
      expect(alerts.schedules, 3);
      expect(await controller.goToNextExercise(), true);
      expect(alerts.cancellations, 2);
      expect(controller.state.draft!.current.exercise.id, 'rest-alert-1');
      expect(controller.state.draft!.exercises.last.deferred, true);
    },
  );

  test('load reconciles future rests and clears expired rests', () async {
    final started = DateTime(2026, 10, 22, 18);
    final program = workout('reconcile', sets: 2);
    final futureAlerts = FakeRestAlerts();
    final futureDraft = WorkoutSession(
      id: 'session',
      workoutId: program.id,
      workoutName: program.name,
      startedAt: started,
      followsRotation: true,
      exercises: [ExerciseLog(exercise: program.exercises.single)],
      restUntil: started.add(const Duration(minutes: 2)),
      restId: 'stable-rest',
    );
    final futureRepository = MemoryRepository(
      LocalState(
        workouts: [program],
        draft: futureDraft,
        settings: const AppSettings(hasRequestedNotificationPermission: true),
      ),
    );
    final futureController = GimyController(
      futureRepository,
      now: () => started,
      restAlerts: futureAlerts,
    );
    await futureController.load();
    expect(futureAlerts.schedules, 1);
    expect(futureAlerts.scheduledRestId, 'stable-rest');

    final expiredAlerts = FakeRestAlerts();
    final expiredRepository = MemoryRepository(
      LocalState(
        workouts: [program],
        draft: futureDraft,
        settings: const AppSettings(hasRequestedNotificationPermission: true),
      ),
    );
    final expiredController = GimyController(
      expiredRepository,
      now: () => started.add(const Duration(minutes: 3)),
      restAlerts: expiredAlerts,
    );
    await expiredController.load();
    expect(expiredAlerts.cancellations, 1);
    expect(expiredController.state.draft!.restUntil, isNull);
    expect(expiredController.state.draft!.restId, isNull);
  });
}
