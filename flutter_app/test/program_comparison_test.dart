import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/features/program/program_comparison.dart';

ProgramExercise exercise(String id, {double weight = 60}) => ProgramExercise(
  id: id,
  name: 'Exercise $id',
  sets: 2,
  reps: 10,
  weight: weight,
  dropSetEnabled: true,
  dropCount: 1,
  setTemplates: const [
    SetTemplate(
      number: 1,
      stages: [
        StageTemplate(weight: 60, reps: 10),
        StageTemplate(weight: 50, reps: 12),
      ],
    ),
  ],
);

Workout workout(String id, List<ProgramExercise> exercises) =>
    Workout(id: id, name: 'Workout $id', exercises: exercises);

void main() {
  test('program comparison detects nested edits and ordering', () {
    final original = [
      workout('a', [exercise('1'), exercise('2')]),
      workout('b', [exercise('3')]),
    ];
    final snapshot = immutableProgramSnapshot(original);

    expect(programsEqual(original, snapshot), true);
    expect(programsEqual([original[1], original[0]], snapshot), false);
    expect(
      programsEqual([
        workout('a', [exercise('1', weight: 62.5), exercise('2')]),
        original[1],
      ], snapshot),
      false,
    );
    expect(programsEqual([...snapshot], snapshot), true);
  });

  test('snapshot does not share mutable nested lists', () {
    final exercises = [exercise('1')];
    final original = [workout('a', exercises)];
    final snapshot = immutableProgramSnapshot(original);

    exercises.add(exercise('2'));

    expect(snapshot.single.exercises, hasLength(1));
    expect(() => snapshot.add(original.single), throwsUnsupportedError);
    expect(
      () => snapshot.single.exercises.add(exercise('3')),
      throwsUnsupportedError,
    );
  });
}
