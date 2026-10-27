import 'package:flutter/foundation.dart';

import 'backup.dart';
import 'models.dart';
import 'rest_alerts.dart';
import 'session_logic.dart';
import 'storage.dart';
import '../features/settings/rest_duration.dart';

class GimyController extends ChangeNotifier {
  GimyController(
    this.repository, {
    DateTime Function()? now,
    RestAlertService? restAlerts,
  }) : now = now ?? DateTime.now,
       restAlerts = restAlerts ?? const NoopRestAlertService();
  final GimyRepository repository;
  final DateTime Function() now;
  final RestAlertService restAlerts;
  LocalState state = const LocalState();
  bool loaded = false;
  bool busy = false;
  String? error;
  Workout? get suggested => state.workouts.isEmpty
      ? null
      : state.workouts[state.settings.nextWorkoutIndex % state.workouts.length];
  Future<void> load() async {
    try {
      state = await repository.load();
      loaded = true;
      error = null;
    } catch (_) {
      error = 'loadError';
    }
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      state = await repository.load();
      return true;
    } catch (_) {
      error = 'saveError';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> saveProgram(List<Workout> workouts) => _run(() async {
    if (state.draft != null) {
      throw StateError('Finish the active workout first.');
    }
    final next = reconcileRotation(
      state.workouts,
      workouts,
      state.settings.nextWorkoutIndex,
    );
    await repository.saveProgram(
      workouts,
      state.settings.copyWith(nextWorkoutIndex: next),
    );
  });
  Future<bool> changeRest(bool enabled, int seconds) => _run(() async {
    if (!isValidRestDuration(seconds)) {
      throw ArgumentError('Invalid duration.');
    }
    await repository.saveSettings(
      state.settings.copyWith(restEnabled: enabled, restSeconds: seconds),
    );
  });
  Future<bool> changeLanguage(String code) => _run(() async {
    _validateLanguage(code);
    await repository.saveSettings(
      state.settings.copyWith(languageCode: code, hasChosenLanguage: true),
    );
  });
  Future<bool> chooseInitialLanguage(String code) => _run(() async {
    _validateLanguage(code);
    await repository.saveSettings(
      state.settings.copyWith(languageCode: code, hasChosenLanguage: true),
    );
  });
  Future<bool> markTipSeen(String tip) => _run(() async {
    await repository.saveSettings(
      state.settings.copyWith(seenTips: {...state.settings.seenTips, tip}),
    );
  });
  Future<bool> completeHomeTour() => _run(
    () =>
        repository.saveSettings(state.settings.copyWith(hasSeenHomeTour: true)),
  );
  Future<bool> completeWorkoutTour() => _run(
    () => repository.saveSettings(
      state.settings.copyWith(hasSeenWorkoutTour: true),
    ),
  );
  Future<bool> replayTours() => _run(
    () => repository.saveSettings(
      state.settings.copyWith(
        hasSeenHomeTour: false,
        hasSeenWorkoutTour: false,
      ),
    ),
  );
  Future<bool> updateHistorySession(WorkoutSession session) =>
      _run(() => repository.updateHistorySession(session));
  Future<bool> deleteHistorySession(String sessionId) =>
      _run(() => repository.deleteHistorySession(sessionId));
  String createBackup() => encodeBackup(state);
  Future<ImportResult> importBackup(String source, ImportMode mode) async {
    if (busy) throw const BackupException('busy');
    if (state.draft != null) throw const BackupException('activeSession');
    busy = true;
    error = null;
    notifyListeners();
    try {
      final incoming = decodeBackup(source);
      final result = resolveImport(state, incoming, mode);
      await repository.replaceState(result.state);
      state = await repository.load();
      return result;
    } on BackupException {
      rethrow;
    } catch (_) {
      error = 'saveError';
      throw const BackupException('storage');
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> skipSuggested() => _run(() async {
    if (state.draft != null || state.workouts.isEmpty) {
      throw StateError('No workout to skip.');
    }
    await repository.saveSettings(
      state.settings.copyWith(
        nextWorkoutIndex:
            (state.settings.nextWorkoutIndex + 1) % state.workouts.length,
      ),
    );
  });
  Future<bool> start(Workout workout, {required bool followsRotation}) =>
      _run(() async {
        if (state.draft != null) {
          throw StateError('A workout is already running.');
        }
        await repository.saveDraft(
          beginSession(workout, followsRotation: followsRotation, now: now()),
        );
      });
  Future<bool> logSet(
    double weight,
    int reps, {
    bool skip = false,
    bool skipExercise = false,
  }) => _run(() async {
    final draft = state.draft;
    if (draft == null || draft.remainingRest(now()) > 0) {
      throw StateError('Workout is resting.');
    }
    final next = recordSet(
      draft,
      weight: weight,
      reps: reps,
      skip: skip,
      skipExercise: skipExercise,
      settings: state.settings,
      now: now(),
    );
    await repository.saveDraft(next);
    await _syncRestAlert(next);
  });
  Future<bool> logTimedSet(
    int actualDurationSeconds, {
    bool skip = false,
    bool skipExercise = false,
  }) => _run(() async {
    final draft = state.draft;
    if (draft == null || draft.remainingRest(now()) > 0) {
      throw StateError('Workout is resting.');
    }
    final next = recordTimedSet(
      draft,
      actualDurationSeconds: actualDurationSeconds,
      skip: skip,
      skipExercise: skipExercise,
      settings: state.settings,
      now: now(),
    );
    await repository.saveDraft(next);
    await _syncRestAlert(next);
  });
  Future<bool> sendItNext() => _run(() async {
    final draft = state.draft;
    if (draft == null || !canDeferCurrentExercise(draft)) {
      throw StateError('No exercise to defer.');
    }
    await repository.saveDraft(deferCurrentExercise(draft));
  });
  Future<bool> skipRest() => _run(() async {
    await _cancelRestAlert();
    await repository.saveDraft(state.draft!.copyWith(clearRest: true));
  });
  Future<bool> addRest() => _run(() async {
    final draft = state.draft!;
    final base = draft.restUntil != null && draft.restUntil!.isAfter(now())
        ? draft.restUntil!
        : now();
    final next = draft.copyWith(
      restUntil: base.add(const Duration(seconds: 30)),
    );
    await repository.saveDraft(next);
    await _syncRestAlert(next);
  });
  Future<bool> finish() => _run(() async {
    final session = state.draft!;
    final settings = session.followsRotation
        ? state.settings.copyWith(
            nextWorkoutIndex:
                (state.settings.nextWorkoutIndex + 1) % state.workouts.length,
          )
        : state.settings;
    await repository.finish(session, settings);
  });

  void _validateLanguage(String code) {
    if (code != 'en' && code != 'fa') {
      throw ArgumentError.value(code, 'code', 'Unsupported language');
    }
  }

  Future<void> _syncRestAlert(WorkoutSession session) async {
    final deadline = session.restUntil;
    if (deadline == null || session.readyToFinish) {
      await _cancelRestAlert();
      return;
    }
    if (!state.settings.hasRequestedNotificationPermission) {
      try {
        await restAlerts.requestPermission();
      } catch (_) {
        // Notification denial or platform failures must never block logging.
      }
      await repository.saveSettings(
        state.settings.copyWith(hasRequestedNotificationPermission: true),
      );
    }
    try {
      await restAlerts.schedule(
        at: deadline,
        languageCode: state.settings.languageCode,
        nextExerciseName: session.current.exercise.name,
      );
    } catch (_) {
      // The in-app timer and haptics continue even when alerts are unavailable.
    }
  }

  Future<void> _cancelRestAlert() async {
    try {
      await restAlerts.cancel();
    } catch (_) {
      // Cancellation failures must not make the active session unusable.
    }
  }
}
