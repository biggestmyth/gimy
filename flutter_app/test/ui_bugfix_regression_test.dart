import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/design_system.dart';
import 'package:gimy/core/models.dart';
import 'package:gimy/core/widgets.dart';
import 'package:gimy/features/onboarding/setup_page.dart';
import 'package:gimy/features/program/exercise_editor.dart';
import 'package:gimy/features/program/exercise_type_dropdown.dart';
import 'package:gimy/features/program/workout_editor.dart';
import 'package:gimy/l10n/app_localizations.dart';

import 'support.dart';

Widget app(Widget home, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      locale: const Locale('fa'),
      theme: gimyTheme(const Locale('fa'), brightness),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    );

ProgramExercise exercise(
  String id, {
  String? group,
  String name = 'پرس سینه',
}) => ProgramExercise(
  id: id,
  name: name,
  sets: 3,
  reps: 10,
  weight: 40,
  superSetId: group,
  superSetName: group == null ? null : 'سوپرست سینه',
);

double contrastRatio(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = identical(lighter, foreground) ? background : foreground;
  return (lighter.computeLuminance() + .05) / (darker.computeLuminance() + .05);
}

void main() {
  testWidgets('workout name keeps focus above keyboard and Enter saves', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    Workout? saved;
    await tester.pumpWidget(
      app(
        WorkoutEditor(
          initial: Workout(
            id: 'w',
            name: 'روز سینه',
            exercises: [exercise('a')],
          ),
          onSave: (value) async => saved = value,
        ),
      ),
    );

    final field = find.byKey(const Key('workout-name-field'));
    expect(field, findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-workout-name')));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    final editable = tester.widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    expect(editable.focusNode.hasFocus, isTrue);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(field).bottom, lessThanOrEqualTo(440));

    await tester.enterText(field, 'نام ویرایش‌شده');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(saved?.name, 'نام ویرایش‌شده');
    expect(tester.takeException(), isNull);
  });

  testWidgets('converting an existing exercise to superset asks for 2..5', (
    tester,
  ) async {
    Object? saved;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () async {
                saved = await showGimyBottomSheet<Object>(
                  context: context,
                  builder: (_) => ExerciseEditor(initial: exercise('a')),
                );
              },
              child: const Text('ویرایش'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ویرایش'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('گزینه‌های پیشرفته'));
    await tester.tap(find.text('گزینه‌های پیشرفته'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('سوپرست'));
    await tester.tap(find.text('سوپرست'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('super-set-count-step')), findsOneWidget);
    final selector = tester.widget<GimySegmentedControl<int>>(
      find.byType(GimySegmentedControl<int>),
    );
    expect(selector.items.keys, [2, 3, 4, 5]);
    await tester.ensureVisible(find.byKey(const Key('confirm-super-set-size')));
    await tester.tap(find.byKey(const Key('confirm-super-set-size')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('super-set-member-2-name')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('super-set-member-2-name')),
      'بالاسینه',
    );
    await tester.ensureVisible(find.text('ذخیره حرکت'));
    await tester.tap(find.text('ذخیره حرکت'));
    await tester.pumpAndSettle();
    final group = (saved! as ExerciseGroupResult).exercises;
    expect(group, hasLength(2));
    expect(group.first.id, 'a');
    expect(
      group.every((item) => item.superSetId == group.first.superSetId),
      true,
    );
  });

  testWidgets('editing an existing superset preserves members and ids', (
    tester,
  ) async {
    Workout? saved;
    final original = Workout(
      id: 'w',
      name: 'روز سینه',
      exercises: [
        exercise('a', group: 'g', name: 'پرس'),
        exercise('b', group: 'g', name: 'بالاسینه'),
      ],
    );
    await tester.pumpWidget(
      app(
        WorkoutEditor(
          initial: original,
          onSave: (value) async => saved = value,
        ),
      ),
    );
    await tester.tap(find.textContaining('پرس').last);
    await tester.pumpAndSettle();
    final member = find.byKey(const ValueKey('super-set-member-2-name'));
    await tester.ensureVisible(member);
    expect(tester.widget<TextFormField>(member).controller!.text, 'بالاسینه');
    await tester.enterText(member, 'بالاسینه دستگاه');
    await tester.ensureVisible(find.text('ذخیره حرکت'));
    await tester.tap(find.text('ذخیره حرکت'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره تمرین'));
    await tester.pumpAndSettle();

    expect(saved!.exercises.map((item) => item.id), ['a', 'b']);
    expect(saved!.exercises.last.name, 'بالاسینه دستگاه');
    expect(saved!.exercises.every((item) => item.superSetId == 'g'), true);
  });

  testWidgets('turning a superset back to normal keeps every old exercise', (
    tester,
  ) async {
    Workout? saved;
    final original = Workout(
      id: 'w',
      name: 'روز سینه',
      exercises: [
        exercise('a', group: 'g', name: 'پرس'),
        exercise('b', group: 'g', name: 'بالاسینه'),
      ],
    );
    await tester.pumpWidget(
      app(
        WorkoutEditor(
          initial: original,
          onSave: (value) async => saved = value,
        ),
      ),
    );
    await tester.tap(find.textContaining('پرس').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('سوپرست'));
    await tester.tap(find.text('سوپرست'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ذخیره حرکت'));
    await tester.tap(find.text('ذخیره حرکت'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره تمرین'));
    await tester.pumpAndSettle();

    expect(saved!.exercises.map((item) => item.id), ['a', 'b']);
    expect(saved!.exercises.map((item) => item.name), ['پرس', 'بالاسینه']);
    expect(saved!.exercises.first.superSetId, isNull);
    expect(saved!.exercises.last.superSetId, 'g');
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'selected exercise type title and description meet AA in ${brightness.name}',
      (tester) async {
        await tester.pumpWidget(
          app(
            const Scaffold(
              body: ExerciseTypeDropdown(
                value: ExerciseType.standard,
                onChanged: _ignoreExerciseType,
              ),
            ),
            brightness: brightness,
          ),
        );
        final card = find.byKey(const ValueKey('exercise-type-standard'));
        final container = tester
            .widgetList<AnimatedContainer>(
              find.descendant(
                of: card,
                matching: find.byType(AnimatedContainer),
              ),
            )
            .last;
        final background = (container.decoration! as BoxDecoration).color!;
        final canvas = brightness == Brightness.light
            ? GimyTokens.light.canvas
            : GimyTokens.dark.canvas;
        final composed = Color.alphaBlend(background, canvas);
        for (final label in const [
          'ست و تکرار و وزن',
          'برای حرکت‌های قدرتی؛ تعداد ست، تکرار و وزن هر ست ثبت می‌شود.',
        ]) {
          final text = tester.widget<Text>(
            find.descendant(of: card, matching: find.text(label)),
          );
          expect(
            contrastRatio(text.style!.color!, composed),
            greaterThanOrEqualTo(4.5),
            reason: '$label باید روی کارت انتخاب‌شده خوانا باشد.',
          );
        }
      },
    );
  }

  testWidgets('shared popup overlay covers the whole viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => showGimyBottomSheet<void>(
                context: context,
                builder: (_) => const SizedBox(height: 48),
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('باز کردن'));
    await tester.pumpAndSettle();

    final overlay = find.byKey(const Key('gimy-popup-overlay'));
    expect(overlay, findsOneWidget);
    expect(tester.getSize(overlay), const Size(390, 740));
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('initial workout name is collected by the shared popup', (
    tester,
  ) async {
    final controller = GimyController(MemoryRepository(const LocalState()));
    await controller.load();
    await tester.pumpWidget(app(SetupPage(controller: controller)));
    await tester.tap(find.text('شروع'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تنظیم برنامه تمرینی'));
    await tester.pumpAndSettle();

    expect(find.byType(GimyPopupSurface), findsOneWidget);
    expect(find.text('نام تمرین'), findsWidgets);
  });

  testWidgets('workout name popup rejects empty and limits long input', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () async {
                result = await showWorkoutNamePopup(context: context);
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('باز کردن'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-workout-name')));
    await tester.pumpAndSettle();
    expect(find.text('نام تمرین را وارد کن.'), findsOneWidget);

    final field = find.byKey(const Key('workout-name-popup-field'));
    await tester.enterText(field, List.filled(90, 'آ').join());
    expect(tester.widget<TextFormField>(field).controller!.text.length, 80);
    await tester.enterText(field, 'روز پا');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(result, 'روز پا');
  });
}

void _ignoreExerciseType(ExerciseType _) {}
