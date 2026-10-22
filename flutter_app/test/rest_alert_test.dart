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

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return false;
  }

  @override
  Future<void> schedule({
    required DateTime at,
    required String languageCode,
    required String? nextExerciseName,
  }) async {
    schedules++;
    scheduledAt = at;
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
      final program = workout('rest-alert', sets: 3);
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
      expect(
        controller.state.settings.hasRequestedNotificationPermission,
        true,
      );

      expect(await controller.skipRest(), true);
      expect(alerts.cancellations, 1);
      expect(controller.state.draft!.restUntil, isNull);

      expect(await controller.logSet(40, 10), true);
      expect(alerts.permissionRequests, 1);
      expect(alerts.schedules, 2);
    },
  );
}
