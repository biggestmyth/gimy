import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support.dart';

void main() {
  sqfliteFfiInit();

  test(
    'schema 10 persists multiple programs and isolates active edits',
    () async {
      final temp = Directory.systemTemp.createTempSync('gimy-multi-program-');
      final path = '${temp.path}/multi.db';
      var repository = SqliteGimyRepository(
        path: path,
        factory: databaseFactoryFfi,
      );
      final created = DateTime.utc(2026, 11, 10, 8);
      final first = TrainingProgram(
        id: 'program-a',
        name: 'قدرت',
        workouts: [workout('a')],
        nextWorkoutIndex: 0,
        createdAt: created,
        updatedAt: created,
      );
      final second = TrainingProgram(
        id: 'program-b',
        name: 'هوازی',
        workouts: [workout('b'), workout('c')],
        nextWorkoutIndex: 1,
        source: ProgramSource.imported,
        createdAt: created.add(const Duration(minutes: 1)),
        updatedAt: created.add(const Duration(minutes: 1)),
      );
      await repository.replaceState(
        LocalState(
          programs: [first, second],
          settings: const AppSettings(activeProgramId: 'program-b'),
        ),
      );
      await repository.close();

      repository = SqliteGimyRepository(
        path: path,
        factory: databaseFactoryFfi,
      );
      var restored = await repository.load();
      expect(restored.programs.map((program) => program.id), [
        'program-a',
        'program-b',
      ]);
      expect(restored.activeProgramId, 'program-b');
      expect(restored.workouts.map((item) => item.id), ['b', 'c']);
      expect(restored.activeProgram.nextWorkoutIndex, 1);
      expect(restored.activeProgram.source, ProgramSource.imported);

      await repository.saveProgram([
        workout('replacement'),
      ], restored.settings.copyWith(nextWorkoutIndex: 0));
      restored = await repository.load();
      expect(
        restored.programs
            .singleWhere((program) => program.id == 'program-a')
            .workouts
            .single
            .id,
        'a',
      );
      expect(restored.activeProgram.workouts.single.id, 'replacement');
      expect(restored.activeProgram.revision, 2);

      final foreignKeyErrors = await (await repository.database).rawQuery(
        'PRAGMA foreign_key_check',
      );
      expect(foreignKeyErrors, isEmpty);
      await repository.close();
      temp.deleteSync(recursive: true);
    },
  );

  test('replaceState rejects an archived or missing active program', () async {
    final repository = SqliteGimyRepository(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    final archived = TrainingProgram(
      id: 'archived',
      name: 'قدیمی',
      archivedAt: DateTime.utc(2026, 11, 10),
    );
    await expectLater(
      repository.replaceState(
        LocalState(
          programs: [archived],
          settings: const AppSettings(activeProgramId: 'archived'),
        ),
      ),
      throwsArgumentError,
    );
    await repository.close();
  });

  test(
    'program catalog mutations preserve identity and enforce archive guards',
    () async {
      final repository = SqliteGimyRepository(
        path: inMemoryDatabasePath,
        factory: databaseFactoryFfi,
      );
      final now = DateTime.utc(2026, 11, 10, 9);
      await repository.createProgram(
        TrainingProgram(
          id: 'second',
          name: 'برنامه دوم',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.renameProgram(
        'second',
        '  برنامه تازه  ',
        now.add(const Duration(minutes: 1)),
      );
      await repository.activateProgram('second');
      await expectLater(
        repository.setProgramArchived(
          'second',
          now.add(const Duration(minutes: 2)),
          now.add(const Duration(minutes: 2)),
        ),
        throwsStateError,
      );
      await repository.setProgramArchived(
        'personal-program',
        now.add(const Duration(minutes: 3)),
        now.add(const Duration(minutes: 3)),
      );
      var restored = await repository.load();
      expect(restored.activeProgramId, 'second');
      expect(restored.activeProgram.name, 'برنامه تازه');
      expect(
        restored.programs
            .singleWhere((item) => item.id == 'personal-program')
            .archived,
        true,
      );

      await repository.setProgramArchived(
        'personal-program',
        null,
        now.add(const Duration(minutes: 4)),
      );
      restored = await repository.load();
      expect(
        restored.programs
            .singleWhere((item) => item.id == 'personal-program')
            .archived,
        false,
      );
      await repository.close();
    },
  );
}
