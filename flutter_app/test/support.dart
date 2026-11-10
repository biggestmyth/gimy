import 'package:gimy/core/models.dart';
import 'package:gimy/core/storage.dart';

Workout workout(String id, {int sets = 2, int exercises = 1}) => Workout(
  id: id,
  name: 'Workout $id',
  exercises: List.generate(
    exercises,
    (i) => ProgramExercise(
      id: '$id-$i',
      name: 'Exercise $id-$i',
      sets: sets,
      reps: 10,
      weight: 60,
    ),
  ),
);

class MemoryRepository implements GimyRepository {
  MemoryRepository([
    LocalState? initial,
    bool showTours = false,
    bool showLanguagePicker = false,
  ]) : state = _prepareMemoryState(
         initial ?? LocalState(),
         showTours,
         showLanguagePicker,
       );
  LocalState state;
  bool fail = false;
  Future<void> check() async {
    if (fail) throw StateError('Simulated disk failure');
  }

  @override
  Future<LocalState> load() async {
    await check();
    return state;
  }

  @override
  Future<void> saveProgram(List<Workout> workouts, AppSettings settings) async {
    await check();
    final programs = [
      for (final program in state.programs)
        if (program.id == settings.activeProgramId)
          program.copyWith(
            workouts: workouts,
            nextWorkoutIndex: settings.nextWorkoutIndex,
            revision: program.revision + 1,
          )
        else
          program,
    ];
    state = LocalState(
      programs: programs,
      settings: settings,
      draft: state.draft,
      history: state.history,
    );
  }

  @override
  Future<void> createProgram(TrainingProgram program) async {
    await check();
    if (state.programs.any((item) => item.id == program.id)) {
      throw StateError('Training program already exists.');
    }
    state = LocalState(
      programs: [...state.programs, program],
      settings: state.settings,
      draft: state.draft,
      history: state.history,
    );
  }

  @override
  Future<void> renameProgram(
    String programId,
    String name,
    DateTime updatedAt,
  ) async {
    await check();
    state = _replaceMemoryProgram(
      state,
      programId,
      (program) => program.copyWith(
        name: name.trim(),
        revision: program.revision + 1,
        updatedAt: updatedAt,
      ),
    );
  }

  @override
  Future<void> activateProgram(String programId) async {
    await check();
    final program = state.programs.singleWhere(
      (item) => item.id == programId && !item.archived,
    );
    state = LocalState(
      programs: state.programs,
      settings: state.settings.copyWith(
        activeProgramId: programId,
        nextWorkoutIndex: program.normalizedNextWorkoutIndex,
      ),
      draft: state.draft,
      history: state.history,
    );
  }

  @override
  Future<void> setProgramArchived(
    String programId,
    DateTime? archivedAt,
    DateTime updatedAt,
  ) async {
    await check();
    if (archivedAt != null && state.activeProgramId == programId) {
      throw StateError('The active training program cannot be archived.');
    }
    state = _replaceMemoryProgram(
      state,
      programId,
      (program) => program.copyWith(
        archivedAt: archivedAt,
        clearArchivedAt: archivedAt == null,
        revision: program.revision + 1,
        updatedAt: updatedAt,
      ),
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await check();
    state = LocalState(
      programs: _withMemoryRotation(state.programs, settings),
      settings: settings,
      draft: state.draft,
      history: state.history,
    );
  }

  @override
  Future<void> saveDraft(WorkoutSession draft) async {
    await check();
    state = LocalState(
      programs: state.programs,
      settings: state.settings,
      draft: draft,
      history: state.history,
    );
  }

  @override
  Future<void> finish(WorkoutSession session, AppSettings settings) async {
    await check();
    state = LocalState(
      programs: _withMemoryRotation(state.programs, settings),
      settings: settings,
      history: [session, ...state.history],
    );
  }

  @override
  Future<void> updateHistorySession(WorkoutSession session) async {
    await check();
    final history = [...state.history];
    final index = history.indexWhere((item) => item.id == session.id);
    if (index < 0) throw StateError('Completed session no longer exists.');
    history[index] = session;
    state = LocalState(
      programs: state.programs,
      settings: state.settings,
      draft: state.draft,
      history: history,
    );
  }

  @override
  Future<void> deleteHistorySession(String sessionId) async {
    await check();
    state = LocalState(
      programs: state.programs,
      settings: state.settings,
      draft: state.draft,
      history: state.history.where((item) => item.id != sessionId).toList(),
    );
  }

  @override
  Future<void> replaceState(
    LocalState replacement, {
    bool replacePlan = true,
    bool replaceHistory = true,
  }) async {
    await check();
    state = LocalState(
      programs: replacePlan ? replacement.programs : state.programs,
      settings: replacePlan ? replacement.settings : state.settings,
      draft: state.draft,
      history: replaceHistory ? replacement.history : state.history,
    );
  }
}

List<TrainingProgram> _withMemoryRotation(
  List<TrainingProgram> programs,
  AppSettings settings,
) => [
  for (final program in programs)
    if (program.id == settings.activeProgramId)
      program.copyWith(nextWorkoutIndex: settings.nextWorkoutIndex)
    else
      program,
];

LocalState _prepareMemoryState(
  LocalState initial,
  bool showTours,
  bool showLanguagePicker,
) => LocalState(
  programs: initial.programs,
  settings: initial.settings.copyWith(
    hasChosenLanguage: showLanguagePicker
        ? initial.settings.hasChosenLanguage
        : true,
    hasSeenHomeTour: showTours ? initial.settings.hasSeenHomeTour : true,
    hasSeenWorkoutTour: showTours ? initial.settings.hasSeenWorkoutTour : true,
  ),
  draft: initial.draft,
  history: initial.history,
);

LocalState _replaceMemoryProgram(
  LocalState state,
  String programId,
  TrainingProgram Function(TrainingProgram) update,
) {
  var found = false;
  final programs = [
    for (final program in state.programs)
      if (program.id == programId) ...[update(program)] else ...[program],
  ];
  found = state.programs.any((program) => program.id == programId);
  if (!found) throw StateError('Training program no longer exists.');
  return LocalState(
    programs: programs,
    settings: state.settings,
    draft: state.draft,
    history: state.history,
  );
}
