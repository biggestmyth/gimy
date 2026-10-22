import '../../core/models.dart';

/// Returns a deeply immutable copy suitable for use as an edit-session baseline.
List<Workout> immutableProgramSnapshot(Iterable<Workout> workouts) =>
    List.unmodifiable(workouts.map(_copyWorkout));

Workout _copyWorkout(Workout workout) => Workout(
  id: workout.id,
  name: workout.name,
  exercises: List.unmodifiable(workout.exercises.map(_copyExercise)),
);

ProgramExercise _copyExercise(ProgramExercise exercise) => ProgramExercise(
  id: exercise.id,
  name: exercise.name,
  sets: exercise.sets,
  reps: exercise.reps,
  weight: exercise.weight,
  exerciseType: exercise.exerciseType,
  defaultDurationSeconds: exercise.defaultDurationSeconds,
  superSetId: exercise.superSetId,
  superSetName: exercise.superSetName,
  dropSetEnabled: exercise.dropSetEnabled,
  dropCount: exercise.dropCount,
  pyramidEnabled: exercise.pyramidEnabled,
  setTemplates: List.unmodifiable(
    exercise.setTemplates.map(
      (template) => SetTemplate(
        number: template.number,
        stages: List.unmodifiable(
          template.stages.map(
            (stage) => StageTemplate(weight: stage.weight, reps: stage.reps),
          ),
        ),
      ),
    ),
  ),
);

bool programsEqual(List<Workout> first, List<Workout> second) => _listEqual(
  first,
  second,
  (a, b) =>
      a.id == b.id &&
      a.name == b.name &&
      _listEqual(a.exercises, b.exercises, _exercisesEqual),
);

bool _exercisesEqual(ProgramExercise a, ProgramExercise b) =>
    a.id == b.id &&
    a.name == b.name &&
    a.sets == b.sets &&
    a.reps == b.reps &&
    a.weight == b.weight &&
    a.exerciseType == b.exerciseType &&
    a.defaultDurationSeconds == b.defaultDurationSeconds &&
    a.superSetId == b.superSetId &&
    a.superSetName == b.superSetName &&
    a.dropSetEnabled == b.dropSetEnabled &&
    a.dropCount == b.dropCount &&
    a.pyramidEnabled == b.pyramidEnabled &&
    _listEqual(
      a.setTemplates,
      b.setTemplates,
      (a, b) =>
          a.number == b.number &&
          _listEqual(
            a.stages,
            b.stages,
            (a, b) => a.weight == b.weight && a.reps == b.reps,
          ),
    );

bool _listEqual<T>(List<T> first, List<T> second, bool Function(T, T) equal) {
  if (identical(first, second)) return true;
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (!equal(first[index], second[index])) return false;
  }
  return true;
}
