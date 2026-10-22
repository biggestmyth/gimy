import 'package:gimy/core/models.dart';
import 'package:gimy/core/session_logic.dart';

ProgramExercise advancedExercise(
  String id, {
  int sets = 3,
  String? group,
  bool drop = false,
  bool pyramid = false,
}) => ProgramExercise(
  id: id,
  name: id,
  sets: sets,
  reps: 10,
  weight: 60,
  supersetGroupId: group,
  superSetName: group == null ? null : 'Superset $group',
  dropSetEnabled: drop,
  dropCount: drop ? 2 : 0,
  pyramidEnabled: pyramid,
  setTemplates: [
    for (var n = 1; n <= sets; n++)
      SetTemplate(
        number: n,
        stages: [
          StageTemplate(
            weight: pyramid ? 30 + n * 10.0 : 70,
            reps: pyramid ? 14 - n * 2 : 8,
          ),
          if (drop) ...[
            const StageTemplate(weight: 60, reps: 10),
            const StageTemplate(weight: 50, reps: 12),
          ],
        ],
      ),
  ],
);
WorkoutSession advancedSession(List<ProgramExercise> exercises) => beginSession(
  Workout(id: 'w', name: 'Advanced', exercises: exercises),
  followsRotation: true,
  now: DateTime(2026, 10, 20),
);
WorkoutSession log(WorkoutSession s, {bool skip = false, bool hold = false}) =>
    recordStage(
      s,
      weight: s.initialWeight,
      reps: s.initialReps,
      skip: skip,
      skipExercise: hold,
      settings: const AppSettings(),
      now: DateTime(2026, 10, 20),
    );
