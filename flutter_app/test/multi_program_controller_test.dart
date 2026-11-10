import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';

import 'support.dart';

void main() {
  final now = DateTime.utc(2026, 11, 10, 10);

  LocalState stateWithTwoPrograms() => LocalState(
    programs: [
      TrainingProgram(
        id: 'first',
        name: 'برنامه اول',
        workouts: [workout('a'), workout('b', sets: 1)],
        nextWorkoutIndex: 1,
        createdAt: now,
        updatedAt: now,
      ),
      TrainingProgram(
        id: 'second',
        name: 'برنامه دوم',
        workouts: [workout('c', sets: 1), workout('d', sets: 1)],
        createdAt: now,
        updatedAt: now,
      ),
    ],
    settings: const AppSettings(
      activeProgramId: 'first',
      nextWorkoutIndex: 1,
      restEnabled: false,
    ),
  );

  test(
    'active programs keep independent suggestions and completed rotation',
    () async {
      final controller = GimyController(
        MemoryRepository(stateWithTwoPrograms()),
        now: () => now,
      );
      await controller.load();
      expect(controller.suggested!.id, 'b');

      expect(await controller.activateProgram('second'), true);
      expect(controller.suggested!.id, 'c');
      expect(await controller.skipSuggested(), true);
      expect(controller.suggested!.id, 'd');

      expect(await controller.activateProgram('first'), true);
      expect(controller.suggested!.id, 'b');
      await controller.start(controller.suggested!, followsRotation: true);
      expect(controller.state.draft!.programId, 'first');
      expect(controller.state.draft!.programName, 'برنامه اول');
      await controller.logSet(60, 10);
      expect(await controller.finish(), true);
      expect(controller.suggested!.id, 'a');

      expect(await controller.activateProgram('second'), true);
      expect(controller.suggested!.id, 'd');
    },
  );

  test(
    'catalog validates names and supports create rename archive restore',
    () async {
      final controller = GimyController(
        MemoryRepository(stateWithTwoPrograms()),
        now: () => now,
      );
      await controller.load();

      expect(await controller.createProgram('  برنامه تازه  '), true);
      final created = controller.state.programs.singleWhere(
        (program) => program.name == 'برنامه تازه',
      );
      expect(created.workouts, isEmpty);
      expect(controller.state.activeProgramId, 'first');
      expect(await controller.createProgram('برنامه اول'), false);
      expect(await controller.renameProgram(created.id, 'نسخه جدید'), true);
      expect(await controller.archiveProgram(created.id), true);
      expect(
        controller.state.programs
            .singleWhere((program) => program.id == created.id)
            .archived,
        true,
      );
      expect(await controller.restoreProgram(created.id), true);
      expect(
        controller.state.programs
            .singleWhere((program) => program.id == created.id)
            .archived,
        false,
      );
      expect(
        await controller.archiveProgram(controller.state.activeProgramId),
        false,
      );
    },
  );

  test('active session blocks structural program mutations', () async {
    final controller = GimyController(
      MemoryRepository(stateWithTwoPrograms()),
      now: () => now,
    );
    await controller.load();
    await controller.start(controller.suggested!, followsRotation: true);

    expect(await controller.createProgram('مسدود'), false);
    expect(await controller.renameProgram('second', 'مسدود'), false);
    expect(await controller.activateProgram('second'), false);
    expect(await controller.archiveProgram('second'), false);
    expect(controller.state.activeProgramId, 'first');
    expect(controller.state.programs.length, 2);
  });
}
