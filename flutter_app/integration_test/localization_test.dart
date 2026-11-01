import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:gimy/core/app_controller.dart';
import 'package:gimy/core/localization.dart';
import 'package:gimy/core/storage.dart';
import 'package:gimy/main.dart';
import 'package:sqflite/sqflite.dart';

Finder input(String label) => find.widgetWithText(TextField, label);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Persian RTL end-to-end flow persists language and data', (
    tester,
  ) async {
    final path =
        '${await getDatabasesPath()}/gimy_fa_${DateTime.now().microsecondsSinceEpoch}.db';
    var repository = SqliteGimyRepository(path: path);
    var controller = GimyController(repository);
    await controller.load();
    await tester.pumpWidget(GimyApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('initial-language-en')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    final countPicker = tester.widget<CupertinoPicker>(
      find.byType(CupertinoPicker),
    );
    countPicker.scrollController!.jumpToItem(0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up my routine'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('workout-name-popup-field')),
      'تمرین ترکیبی',
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.enterText(input('Exercise name'), 'Squat');
    await tester.enterText(input('Default sets'), '۲');
    await tester.enterText(input('Default reps'), '۱۰');
    await tester.enterText(input('Default weight (kg)'), '۶۰٫۵');
    await tester.tap(find.text('Save exercise'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.enterText(input('Exercise name'), 'پرس سینه');
    await tester.enterText(input('Default sets'), '۲');
    await tester.tap(find.text('Save exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish setup'));
    await tester.pumpAndSettle();

    expect(find.text('Your next workout'), findsOneWidget);
    await tester.tap(find.text('Skip tutorial'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فارسی').last);
    await tester.pumpAndSettle();
    expect(controller.state.settings.languageCode, 'fa');
    expect(
      Directionality.of(tester.element(find.text('خانه'))),
      TextDirection.rtl,
    );
    expect(
      tester.getCenter(find.text('خانه')).dx,
      greaterThan(tester.getCenter(find.text('تنظیمات').last).dx),
    );

    await tester.tap(find.text('خانه'));
    await tester.pumpAndSettle();
    expect(find.text('۲ حرکت · ۴ ست'), findsOneWidget);
    await tester.tap(find.text('شروع تمرین'));
    await tester.pumpAndSettle();
    expect(find.text('وزن را تنظیم کن'), findsOneWidget);
    await tester.tap(find.text('رد کردن راهنما'));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.byKey(const Key('weight-wheel'))).dx,
      greaterThan(tester.getCenter(find.byKey(const Key('reps-wheel'))).dx),
    );
    expect(find.text('۶۰٫۵'), findsWidgets);

    await tester.tap(find.text('ثبت ست'));
    await tester.pumpAndSettle();
    expect(find.text('۰۱:۳۰'), findsOneWidget);
    await tester.tap(find.text('رد کردن استراحت'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skip-set')));
    await tester.pumpAndSettle();
    expect(find.text('پرس سینه'), findsOneWidget);

    final hold = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('skip-set'))),
    );
    await tester.pump(const Duration(milliseconds: 950));
    await tester.pumpAndSettle();
    await hold.up();
    await tester.pumpAndSettle();
    expect(find.text('تمرین\nتمام شد.'), findsOneWidget);
    await tester.tap(find.text('پایان و ذخیره'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تاریخچه'));
    await tester.pumpAndSettle();
    expect(find.text('تمرین ترکیبی'), findsOneWidget);
    final historyDate = NumberFormatter(
      tester.element(find.text('تمرین ترکیبی')),
    ).date(controller.state.history.single.startedAt);
    expect(find.textContaining(historyDate), findsOneWidget);
    await tester.tap(find.text('تمرین ترکیبی'));
    await tester.pumpAndSettle();
    expect(find.text('۶۰٫۵ کیلوگرم × ۱۰'), findsOneWidget);
    expect(find.text('رد شد'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('آمار'));
    await tester.pumpAndSettle();
    expect(find.text('۶۰۵ کیلوگرم'), findsOneWidget);
    expect(find.text('تداوم هفتگی'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await repository.close();
    controller.dispose();
    repository = SqliteGimyRepository(path: path);
    controller = GimyController(repository);
    await controller.load();
    expect(controller.state.settings.languageCode, 'fa');
    expect(controller.state.workouts.single.name, 'تمرین ترکیبی');
    expect(controller.state.history.single.workoutName, 'تمرین ترکیبی');
    expect(
      controller.state.history.single.exercises.first.sets.first.weight,
      60.5,
    );
    await repository.close();
    controller.dispose();
  });
}
