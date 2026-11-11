import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/home/home_page.dart';
import 'package:gimy/features/program/program_catalog_page.dart';
import 'package:gimy/l10n/app_localizations.dart';

import 'support.dart';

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
  home: child,
);

LocalState programState() => LocalState(
  programs: [
    TrainingProgram(
      id: 'first',
      name: 'برنامه قدرت',
      workouts: [workout('قدرت')],
    ),
    TrainingProgram(
      id: 'second',
      name: 'برنامه حجم',
      workouts: [workout('حجم')],
    ),
    TrainingProgram(
      id: 'archived',
      name: 'برنامه قدیمی',
      archivedAt: DateTime.utc(2026, 1, 1),
    ),
  ],
  settings: const AppSettings(
    activeProgramId: 'first',
    languageCode: 'fa',
    hasChosenLanguage: true,
  ),
);

Future<GimyController> controllerFor(LocalState state) async {
  final controller = GimyController(MemoryRepository(state));
  await controller.load();
  return controller;
}

void setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('catalog groups active and archived programs', (tester) async {
    setPhoneSize(tester);
    final controller = await controllerFor(programState());
    await tester.pumpWidget(
      localized(ProgramCatalogPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('program-card-first')), findsOneWidget);
    expect(find.byKey(const Key('program-catalog-transfer')), findsOneWidget);
    expect(find.text('فعال'), findsOneWidget);
    expect(find.text('برنامه‌های آرشیوشده'), findsOneWidget);
    expect(find.byKey(const Key('program-card-archived')), findsOneWidget);
  });

  testWidgets('create validates empty and duplicate names', (tester) async {
    setPhoneSize(tester);
    final controller = await controllerFor(programState());
    await tester.pumpWidget(
      localized(ProgramCatalogPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('new-program-fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-program-name')));
    await tester.pumpAndSettle();
    expect(find.text('نام برنامه را وارد کن.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('program-name-field')),
      'برنامه قدرت',
    );
    await tester.tap(find.byKey(const Key('save-program-name')));
    await tester.pumpAndSettle();
    expect(find.text('برنامه‌ای با این نام وجود دارد.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('program-name-field')),
      List.filled(61, 'الف').join(),
    );
    await tester.tap(find.byKey(const Key('save-program-name')));
    await tester.pumpAndSettle();
    expect(
      find.text('نام برنامه باید حداکثر ۶۰ کاراکتر باشد.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('program-name-field')),
      'برنامه تازه',
    );
    await tester.tap(find.byKey(const Key('save-program-name')));
    await tester.pumpAndSettle();
    expect(
      controller.state.programs.any((program) => program.name == 'برنامه تازه'),
      isTrue,
    );
  });

  testWidgets('activate, archive and restore preserve the program', (
    tester,
  ) async {
    setPhoneSize(tester);
    final controller = await controllerFor(programState());
    await tester.pumpWidget(
      localized(ProgramCatalogPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('program-menu-second')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activate-program-second')));
    await tester.pumpAndSettle();
    expect(controller.state.activeProgramId, 'second');

    await tester.tap(find.byKey(const Key('program-menu-first')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('archive-program-first')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-archive-program')));
    await tester.pumpAndSettle();
    expect(
      controller.state.programs
          .singleWhere((item) => item.id == 'first')
          .archived,
      isTrue,
    );

    await tester.ensureVisible(find.byKey(const Key('program-menu-first')));
    await tester.tap(find.byKey(const Key('program-menu-first')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('restore-program-first')));
    await tester.pumpAndSettle();
    final restored = controller.state.programs.singleWhere(
      (item) => item.id == 'first',
    );
    expect(restored.archived, isFalse);
    expect(restored.workouts.single.id, 'قدرت');
  });

  testWidgets('active session is visible and blocks program creation', (
    tester,
  ) async {
    setPhoneSize(tester);
    final controller = await controllerFor(programState());
    await controller.start(controller.suggested!, followsRotation: true);
    final count = controller.state.programs.length;
    await tester.pumpWidget(
      localized(ProgramCatalogPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('active-session-program-guard')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('new-program-fab')));
    await tester.pumpAndSettle();
    expect(controller.state.programs.length, count);
    expect(
      find.text(
        'یک تمرین در حال اجراست. ابتدا آن را تمام یا لغو کن، سپس برنامه را تغییر بده.',
      ),
      findsWidgets,
    );
  });

  testWidgets('home handles an empty active program without crashing', (
    tester,
  ) async {
    setPhoneSize(tester);
    final state = LocalState(
      programs: [
        TrainingProgram(id: 'empty', name: 'برنامه خالی'),
        TrainingProgram(
          id: 'ready',
          name: 'برنامه آماده',
          workouts: [workout('آماده')],
        ),
      ],
      settings: const AppSettings(
        activeProgramId: 'empty',
        languageCode: 'fa',
        hasChosenLanguage: true,
      ),
    );
    final controller = await controllerFor(state);
    await tester.pumpWidget(localized(HomePage(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty-active-program')), findsOneWidget);
    expect(find.text('برنامه خالی'), findsOneWidget);
  });
}
