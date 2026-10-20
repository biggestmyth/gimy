import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/core/localization.dart';
import 'package:gimy/l10n/app_localizations.dart';

void main() {
  test('normalizes Persian, Arabic and Latin numeric input', () {
    expect(NumberFormatter.normalize('۱۲۳٫۵'), '123.5');
    expect(NumberFormatter.normalize('١٢٣٫٥'), '123.5');
    expect(NumberFormatter.normalize('1,5'), '1.5');
    expect(NumberFormatter.parseInt('۴۲'), 42);
    expect(NumberFormatter.parseDouble('۶۰٫۵'), 60.5);
    expect(NumberFormatter.parseDouble('60.5'), 60.5);
  });

  testWidgets('formats Persian digits, decimal, timer and Jalali date', (
    tester,
  ) async {
    late NumberFormatter formatter;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            formatter = NumberFormatter(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(formatter.integer(204), '۲۰۴');
    expect(formatter.decimal(60.5), '۶۰٫۵');
    expect(formatter.clock(90), '۰۱:۳۰');
    expect(formatter.date(DateTime(2026, 10, 19)), '۲۷ مهر ۱۴۰۵');
    expect(formatter.time(DateTime(2026, 10, 19, 18, 42)), '۱۸:۴۲');
  });
}
