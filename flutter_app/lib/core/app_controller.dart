import 'package:flutter/foundation.dart';

import 'backup.dart';
import 'csv_backup.dart';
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
  LocalState state = LocalState();
  bool loaded = false;
  bool busy = false;
  String? error;
  Workout? get suggested => state.activeProgram.suggested;
  Future<void> load() async {
    try {
      state = await repository.load();
      await _reconcileRestAlertOnLoad();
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
      state.activeProgram.nextWorkoutIndex,
    );
    await repository.saveProgram(
      workouts,
      state.settings.copyWith(nextWorkoutIndex: next),
    );
  });
  Future<bool> createProgram(String name) => _run(() async {
    _guardProgramMutation();
    final normalized = _validateProgramName(name);
    final timestamp = now().toUtc();
    await repository.createProgram(
      TrainingProgram(
        id: newId(),
        name: normalized,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );
  });
  Future<bool> renameProgram(String programId, String name) => _run(() async {
    _guardProgramMutation();
    _program(programId);
    final normalized = _validateProgramName(name, exceptId: programId);
    await repository.renameProgram(programId, normalized, now().toUtc());
  });
  Future<bool> activateProgram(String programId) => _run(() async {
    _guardProgramMutation();
    final program = _program(programId);
    if (program.archived) {
      throw StateError('An archived training program cannot be activated.');
    }
    await repository.activateProgram(programId);
  });
  Future<bool> archiveProgram(String programId) => _run(() async {
    _guardProgramMutation();
    final program = _program(programId);
    if (program.id == state.activeProgramId) {
      throw StateError('The active training program cannot be archived.');
    }
    if (program.archived) {
      throw StateError('The training program is already archived.');
    }
    if (state.programs.where((item) => !item.archived).length <= 1) {
      throw StateError('The only training program cannot be archived.');
    }
    final timestamp = now().toUtc();
    await repository.setProgramArchived(programId, timestamp, timestamp);
  });
  Future<bool> restoreProgram(String programId) => _run(() async {
    _guardProgramMutation();
    final program = _program(programId);
    if (!program.archived) {
      throw StateError('The training program is not archived.');
    }
    _validateProgramName(program.name, exceptId: programId);
    await repository.setProgramArchived(programId, null, now().toUtc());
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
  String createBackup(BackupScope scope, String appVersion) =>
      encodeBackup(state, scope: scope, appVersion: appVersion);
  String createCsv(BackupScope scope) => encodeCsvBackup(state, scope);
  Future<ImportResult> importBackup(
    String source,
    ImportMode mode, {
    BackupScope? expectedScope,
  }) async {
    if (busy) throw const BackupException('busy');
    if (state.draft != null) throw const BackupException('activeSession');
    busy = true;
    error = null;
    notifyListeners();
    try {
      final decoded = decodeImportData(source);
      final incoming = expectedScope == null
          ? decoded
          : narrowBackupScope(decoded, expectedScope);
      final latest = await repository.load();
      if (latest.draft != null) throw const BackupException('activeSession');
      final result = resolveImport(latest, incoming, mode);
      await repository.replaceState(
        result.state,
        replacePlan: incoming.scope.includesPlan,
        replaceHistory: incoming.scope.includesHistory,
      );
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
            (state.activeProgram.nextWorkoutIndex + 1) % state.workouts.length,
      ),
    );
  });
  Future<bool> start(Workout workout, {required bool followsRotation}) =>
      _run(() async {
        if (state.draft != null) {
          throw StateError('A workout is already running.');
        }
        await repository.saveDraft(
          beginSession(
            workout,
            followsRotation: followsRotation,
            now: now(),
            programId: state.activeProgram.id,
            programName: state.activeProgram.name,
          ),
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
  Future<bool> startTimedSet() => _run(() async {
    final draft = state.draft;
    if (draft == null || draft.remainingRest(now()) > 0) {
      throw StateError('No timed exercise is ready.');
    }
    await repository.saveDraft(startTimedUnit(draft, now()));
  });
  Future<bool> goToNextExercise() => _run(() async {
    final draft = state.draft;
    if (draft == null || !canGoToNextExercise(draft)) {
      throw StateError('No exercise is ready.');
    }
    await repository.saveDraft(deferCurrentExerciseBlock(draft));
    await _cancelRestAlert();
  });
  Future<bool> skipRest() => _run(() async {
    await repository.saveDraft(state.draft!.copyWith(clearRest: true));
    await _cancelRestAlert();
  });
  Future<bool> addRest() => _run(() async {
    final draft = state.draft!;
    final base = draft.restUntil != null && draft.restUntil!.isAfter(now())
        ? draft.restUntil!
        : now();
    final next = draft.copyWith(
      restUntil: base.add(const Duration(seconds: 30)),
      restId: draft.restId ?? newId(),
    );
    await repository.saveDraft(next);
    await _syncRestAlert(next);
  });
  Future<bool> finish() => _run(() async {
    final session = state.draft!;
    final settings = session.followsRotation
        ? state.settings.copyWith(
            nextWorkoutIndex:
                (state.activeProgram.nextWorkoutIndex + 1) %
                state.activeProgram.workouts.length,
          )
        : state.settings;
    await repository.finish(session, settings);
    await _cancelRestAlert();
  });

  void _guardProgramMutation() {
    if (state.draft != null) {
      throw StateError('Finish the active workout first.');
    }
  }

  TrainingProgram _program(String programId) => state.programs.firstWhere(
    (program) => program.id == programId,
    orElse: () => throw StateError('Training program no longer exists.'),
  );

  String _validateProgramName(String name, {String? exceptId}) {
    final normalized = name.trim();
    if (normalized.isEmpty || normalized.length > 60) {
      throw ArgumentError(
        'Training program name must contain 1-60 characters.',
      );
    }
    final duplicate = state.programs.any(
      (program) =>
          !program.archived &&
          program.id != exceptId &&
          program.name.trim().toLowerCase() == normalized.toLowerCase(),
    );
    if (duplicate) {
      throw ArgumentError('Training program names must be unique.');
    }
    return normalized;
  }

  void _validateLanguage(String code) {
    if (code != 'en' && code != 'fa') {
      throw ArgumentError.value(code, 'code', 'Unsupported language');
    }
  }

  Future<void> _syncRestAlert(WorkoutSession session) async {
    final deadline = session.restUntil;
    if (deadline == null || session.readyToFinish || session.restId == null) {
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
        restId: session.restId!,
        languageCode: state.settings.languageCode,
        workoutName: session.workoutName,
        nextExerciseName: session.current.exercise.name,
      );
    } catch (_) {
      // The visible in-app timer continues even when alerts are unavailable.
    }
  }

  Future<void> _cancelRestAlert() async {
    try {
      await restAlerts.cancel();
    } catch (_) {
      // Cancellation failures must not make the active session unusable.
    }
  }

  Future<void> _reconcileRestAlertOnLoad() async {
    var draft = state.draft;
    final deadline = draft?.restUntil;
    if (draft == null || deadline == null) return;
    if (!deadline.isAfter(now())) {
      await _cancelRestAlert();
      await repository.saveDraft(draft.copyWith(clearRest: true));
      state = await repository.load();
      return;
    }
    if (!state.settings.hasRequestedNotificationPermission) return;
    if (draft.restId == null) {
      draft = draft.copyWith(restId: newId());
      await repository.saveDraft(draft);
      state = await repository.load();
    }
    try {
      await restAlerts.schedule(
        at: deadline,
        restId: draft.restId!,
        languageCode: state.settings.languageCode,
        workoutName: draft.workoutName,
        nextExerciseName: draft.current.exercise.name,
      );
    } catch (_) {
      // Resume reconciliation must not block loading the offline app.
    }
  }

  Future<void> reconcileRestAlert() async {
    if (busy) return;
    try {
      await _reconcileRestAlertOnLoad();
    } catch (_) {
      // Resume reconciliation is best-effort and must not interrupt a session.
    }
  }
}
