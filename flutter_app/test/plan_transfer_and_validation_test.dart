import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/backup.dart';
import 'package:gimy/core/backup_files.dart';
import 'package:gimy/core/backup_transfer.dart';
import 'package:gimy/core/csv_backup.dart';
import 'package:gimy/core/design_system.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/history/history_page.dart';
import 'package:gimy/features/program/exercise_editor.dart';
import 'package:gimy/features/settings/settings_page.dart';
import 'package:gimy/l10n/app_localizations.dart';

import 'support.dart';

class FakeBackupFiles extends BackupFileService {
  FakeBackupFiles({this.picked});

  final String? picked;
  String? savedName;
  String? savedContents;

  @override
  Future<String?> pickData() async => picked;

  @override
  Future<bool> saveCsv({
    required String fileName,
    required String contents,
  }) async {
    savedName = fileName;
    savedContents = contents;
    return true;
  }

  @override
  Future<String> appVersion() async => 'test';

  @override
  Future<String> writeSafetyBackup(String contents) async => '/tmp/safety.json';
}

Widget localized(Widget child) => MaterialApp(
  locale: const Locale('fa'),
  theme: gimyTheme(const Locale('fa')),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: child),
);

Future<void> openExerciseEditor(WidgetTester tester) async {
  await tester.pumpWidget(
    localized(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showGimyBottomSheet<Object>(
            context: context,
            builder: (_) => const ExerciseEditor(),
          ),
          child: const Text('باز کردن'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('باز کردن'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('drop set hides default weight and restoring normal keeps it', (
    tester,
  ) async {
    await openExerciseEditor(tester);
    expect(find.byKey(const Key('default-weight')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('set-options')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('گزینه‌های پیشرفته'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('primary-drop-set')));
    await tester.tap(find.byKey(const Key('primary-drop-set')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('default-weight')), findsNothing);

    await tester.tap(find.byKey(const Key('primary-drop-set')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('default-weight')), findsOneWidget);
  });

  testWidgets('editing a drop set preserves its old weight when toggled', (
    tester,
  ) async {
    ProgramExercise? saved;
    const initial = ProgramExercise(
      id: 'drop',
      name: 'دراپ فارسی',
      sets: 3,
      reps: 8,
      weight: 55,
      dropSetEnabled: true,
      dropCount: 1,
      setTemplates: [
        SetTemplate(
          number: 1,
          stages: [
            StageTemplate(weight: 55, reps: 8),
            StageTemplate(weight: 45, reps: 10),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      localized(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              saved = await showGimyBottomSheet<ProgramExercise>(
                context: context,
                builder: (_) => const ExerciseEditor(initial: initial),
              );
            },
            child: const Text('ویرایش دراپ'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ویرایش دراپ'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('default-weight')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('primary-drop-set')));
    await tester.tap(find.byKey(const Key('primary-drop-set')));
    await tester.pumpAndSettle();
    final weight = tester.widget<TextFormField>(
      find.byKey(const Key('default-weight')),
    );
    expect(weight.controller!.text, anyOf('۵۵', '55'));

    await tester.tap(find.byKey(const Key('primary-drop-set')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ذخیره حرکت'));
    await tester.tap(find.text('ذخیره حرکت'));
    await tester.pumpAndSettle();
    expect(saved!.weight, 55);
    expect(saved!.dropSetEnabled, isTrue);
  });

  testWidgets('invalid save focuses and reveals the first invalid field', (
    tester,
  ) async {
    await openExerciseEditor(tester);
    await tester.ensureVisible(find.text('ذخیره حرکت'));
    await tester.tap(find.text('ذخیره حرکت'));
    await tester.pumpAndSettle();

    final nameField = find.byKey(const Key('exercise-name'));
    expect(nameField, findsOneWidget);
    final editable = tester.widget<EditableText>(
      find.descendant(of: nameField, matching: find.byType(EditableText)),
    );
    expect(editable.focusNode.hasFocus, isTrue);
    expect(find.byKey(const Key('accessible-field-error')), findsWidgets);
    expect(find.byIcon(Icons.error_outline_rounded), findsWidgets);
  });

  testWidgets('numeric boundaries show accessible errors and clear on edit', (
    tester,
  ) async {
    await openExerciseEditor(tester);
    await tester.enterText(find.byKey(const Key('exercise-name')), 'پرس سینه');
    await tester.enterText(find.byKey(const Key('default-sets')), '۰');
    await tester.enterText(find.byKey(const Key('default-reps')), '-۱');
    await tester.enterText(find.byKey(const Key('default-weight')), '۵۰۱');
    await tester.ensureVisible(find.text('ذخیره حرکت'));
    await tester.tap(find.text('ذخیره حرکت'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('accessible-field-error')), findsNWidgets(3));
    await tester.enterText(find.byKey(const Key('default-sets')), '۳');
    await tester.enterText(find.byKey(const Key('default-reps')), '۱۰');
    await tester.enterText(find.byKey(const Key('default-weight')), '۴۰');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('accessible-field-error')), findsNothing);
  });

  testWidgets('superset members share the grid and focus their first error', (
    tester,
  ) async {
    await openExerciseEditor(tester);
    await tester.enterText(find.byKey(const Key('exercise-name')), 'حرکت اول');
    await tester.ensureVisible(find.byKey(const Key('set-options')));
    await tester.tap(find.text('گزینه‌های پیشرفته'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('سوپرست'));
    await tester.tap(find.text('سوپرست'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('confirm-super-set-size')));
    await tester.tap(find.byKey(const Key('confirm-super-set-size')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('super-set-member-2-parameters')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('super-set-member-2-weight')),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('super-set-member-2-drop-set')),
    );
    await tester.tap(find.byKey(const ValueKey('super-set-member-2-drop-set')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('super-set-member-2-weight')),
      findsNothing,
    );

    await tester.ensureVisible(find.text('ذخیره حرکت'));
    await tester.tap(find.text('ذخیره حرکت'));
    await tester.pumpAndSettle();
    final memberName = find.byKey(const ValueKey('super-set-member-2-name'));
    final editable = tester.widget<EditableText>(
      find.descendant(of: memberName, matching: find.byType(EditableText)),
    );
    expect(editable.focusNode.hasFocus, isTrue);
  });

  testWidgets('program settings exposes shared transfer popup', (tester) async {
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a')])),
    );
    await controller.load();
    await tester.pumpWidget(localized(SettingsPage(controller: controller)));
    await tester.tap(find.text('برنامه تمرینی'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('program-card-personal-program')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('program-transfer')));
    await tester.pumpAndSettle();
    expect(find.byType(GimyPopupScaffold), findsOneWidget);
    expect(find.text('خروجی گرفتن'), findsOneWidget);
    expect(find.text('وارد کردن'), findsOneWidget);
  });

  testWidgets('rest duration uses the shared popup scaffold', (tester) async {
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a')])),
    );
    await controller.load();
    await tester.pumpWidget(localized(SettingsPage(controller: controller)));
    await tester.tap(find.byKey(const Key('rest-duration-settings')));
    await tester.pumpAndSettle();

    expect(find.byType(GimyPopupScaffold), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('history three-dot menu opens the shared transfer popup', (
    tester,
  ) async {
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('a')])),
    );
    await controller.load();
    await tester.pumpWidget(localized(HistoryPage(controller: controller)));
    await tester.tap(find.byKey(const Key('backup-menu')));
    await tester.pumpAndSettle();

    expect(find.byType(GimyPopupScaffold), findsOneWidget);
    expect(find.text('خروجی تاریخچه'), findsOneWidget);
    expect(find.text('وارد کردن تاریخچه'), findsOneWidget);
  });

  test('history CSV without ids is idempotent by date and exercise', () {
    const source =
        '\uFEFFتاریخ,نام تمرین,نام حرکت,نوع حرکت,شماره ست,تکرار,وزن,زمان,وضعیت\r\n'
        '2026-10-20T10:00:00Z,تمرین فارسی,پرس سینه,ست و تکرار و وزن,1,10,40,,تکمیل‌شده\r\n';
    final incoming = decodeImportData(source);
    final first = resolveImport(LocalState(), incoming, ImportMode.merge);
    final second = resolveImport(first.state, incoming, ImportMode.merge);

    expect(first.sessionsAdded, 1);
    expect(second.sessionsAdded, 0);
    expect(second.skipped, 1);
    expect(second.state.history, hasLength(1));
  });

  test(
    'legacy combined backup is narrowed without touching unrelated scope',
    () {
      final plan = workout('legacy');
      final started = DateTime.utc(2026, 10, 20);
      final session = WorkoutSession(
        id: 'history',
        workoutId: plan.id,
        workoutName: plan.name,
        startedAt: started,
        finishedAt: started.add(const Duration(minutes: 1)),
        followsRotation: false,
        exerciseIndex: 1,
        exercises: [
          ExerciseLog(
            exercise: plan.exercises.single,
            sets: [
              SetLog(
                number: 1,
                weight: 60,
                reps: 10,
                skipped: false,
                completedAt: started,
              ),
            ],
          ),
        ],
      );
      final combined = BackupData(
        scope: BackupScope.all,
        workouts: [plan],
        history: [session],
      );

      final planOnly = narrowBackupScope(combined, BackupScope.plan);
      final historyOnly = narrowBackupScope(combined, BackupScope.history);
      expect(planOnly.workouts, hasLength(1));
      expect(planOnly.history, isEmpty);
      expect(historyOnly.workouts, isEmpty);
      expect(historyOnly.history, hasLength(1));
    },
  );

  testWidgets('plan import previews data and does not mutate before approval', (
    tester,
  ) async {
    final current = workout('current');
    final incoming = workout('incoming');
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [current])),
    );
    await controller.load();
    final files = FakeBackupFiles(
      picked: encodeCsvBackup(
        LocalState(workouts: [incoming]),
        BackupScope.plan,
      ),
    );
    await tester.pumpWidget(
      localized(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () => BackupTransferFlow(
              controller: controller,
              files: files,
            ).import(context, scope: BackupScope.plan),
            child: const Text('ورود تست'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ورود تست'));
    await tester.pumpAndSettle();

    expect(controller.state.workouts.single.id, 'current');
    expect(find.text('۱', findRichText: true), findsWidgets);
    await tester.tap(find.byKey(const Key('merge-backup')));
    await tester.pumpAndSettle();
    expect(controller.state.programs, hasLength(2));
    expect(
      controller.state.programs.expand((program) => program.workouts).last.id,
      'incoming',
    );
  });

  testWidgets(
    'invalid and empty import files report an error without mutation',
    (tester) async {
      final controller = GimyController(
        MemoryRepository(LocalState(workouts: [workout('current')])),
      );
      await controller.load();
      final files = FakeBackupFiles(picked: '');
      await tester.pumpWidget(
        localized(
          Builder(
            builder: (context) => FilledButton(
              onPressed: () => BackupTransferFlow(
                controller: controller,
                files: files,
              ).import(context, scope: BackupScope.plan),
              child: const Text('ورود نامعتبر'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ورود نامعتبر'));
      await tester.pumpAndSettle();

      expect(find.textContaining('ردیف ۱'), findsOneWidget);
      expect(controller.state.workouts.single.id, 'current');
    },
  );

  testWidgets('plan export writes Persian CSV with UTF-8 BOM', (tester) async {
    final controller = GimyController(
      MemoryRepository(LocalState(workouts: [workout('فارسی')])),
    );
    await controller.load();
    final files = FakeBackupFiles();
    await tester.pumpWidget(
      localized(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () => BackupTransferFlow(
              controller: controller,
              files: files,
            ).export(context, scope: BackupScope.plan),
            child: const Text('خروجی تست'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('خروجی تست'));
    await tester.pumpAndSettle();

    expect(files.savedName, startsWith('gimy-plan-'));
    expect(files.savedContents, startsWith('\uFEFF'));
    expect(files.savedContents, contains(planCsvHeaders.join(',')));
    expect(files.savedContents, contains('Workout فارسی'));
  });

  test('large Persian history CSV round-trips 250 sessions', () {
    final history = List.generate(250, (index) {
      final started = DateTime.utc(2026, 1, 1).add(Duration(hours: index));
      const exercise = ProgramExercise(
        id: 'حرکت',
        name: 'پرس سینه',
        sets: 1,
        reps: 10,
        weight: 40,
      );
      return WorkoutSession(
        id: 'جلسه-$index',
        workoutId: 'تمرین-$index',
        workoutName: 'تمرین فارسی $index',
        startedAt: started,
        finishedAt: started.add(const Duration(minutes: 5)),
        followsRotation: false,
        exerciseIndex: 1,
        exercises: [
          ExerciseLog(
            exercise: exercise,
            sets: [
              SetLog(
                number: 1,
                weight: 40,
                reps: 10,
                skipped: false,
                completedAt: started.add(const Duration(minutes: 1)),
              ),
            ],
          ),
        ],
      );
    });
    final csv = encodeCsvBackup(
      LocalState(history: history),
      BackupScope.history,
    );
    final decoded = decodeCsvBackup(csv);

    expect(decoded.history, hasLength(250));
    expect(decoded.history.first.workoutName, 'تمرین فارسی 0');
  });
}
