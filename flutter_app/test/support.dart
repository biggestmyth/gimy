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
    LocalState initial = const LocalState(),
    bool showTours = false,
    bool showLanguagePicker = false,
  ]) : state = LocalState(
         workouts: initial.workouts,
         settings: initial.settings.copyWith(
           hasChosenLanguage: showLanguagePicker
               ? initial.settings.hasChosenLanguage
               : true,
           hasSeenHomeTour: showTours ? initial.settings.hasSeenHomeTour : true,
           hasSeenWorkoutTour: showTours
               ? initial.settings.hasSeenWorkoutTour
               : true,
         ),
         draft: initial.draft,
         history: initial.history,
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
    state = LocalState(
      workouts: workouts,
      settings: settings,
      draft: state.draft,
      history: state.history,
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await check();
    state = LocalState(
      workouts: state.workouts,
      settings: settings,
      draft: state.draft,
      history: state.history,
    );
  }

  @override
  Future<void> saveDraft(WorkoutSession draft) async {
    await check();
    state = LocalState(
      workouts: state.workouts,
      settings: state.settings,
      draft: draft,
      history: state.history,
    );
  }

  @override
  Future<void> finish(WorkoutSession session, AppSettings settings) async {
    await check();
    state = LocalState(
      workouts: state.workouts,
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
      workouts: state.workouts,
      settings: state.settings,
      draft: state.draft,
      history: history,
    );
  }

  @override
  Future<void> deleteHistorySession(String sessionId) async {
    await check();
    state = LocalState(
      workouts: state.workouts,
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
      workouts: replacePlan ? replacement.workouts : state.workouts,
      settings: replacePlan ? replacement.settings : state.settings,
      draft: state.draft,
      history: replaceHistory ? replacement.history : state.history,
    );
  }
}
