import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../l10n/l10n.dart';

class NumberFormatter {
  NumberFormatter(this.context)
    : locale = Localizations.localeOf(context).languageCode,
      strings = context.l10n;

  final BuildContext context;
  final String locale;
  final AppLocalizations strings;

  bool get isPersian => locale == 'fa';

  static const _latin = '0123456789';
  static const _persian = '۰۱۲۳۴۵۶۷۸۹';
  static const _arabic = '٠١٢٣٤٥٦٧٨٩';

  static String normalize(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final character = String.fromCharCode(rune);
      final persianIndex = _persian.indexOf(character);
      final arabicIndex = _arabic.indexOf(character);
      if (persianIndex >= 0) {
        buffer.write(_latin[persianIndex]);
      } else if (arabicIndex >= 0) {
        buffer.write(_latin[arabicIndex]);
      } else if (character == '٫' || character == ',') {
        buffer.write('.');
      } else if (character != '٬') {
        buffer.write(character);
      }
    }
    return buffer.toString();
  }

  static int? parseInt(String value) => int.tryParse(normalize(value).trim());
  static double? parseDouble(String value) =>
      double.tryParse(normalize(value).trim());

  String digits(Object value) {
    final source = value.toString();
    if (!isPersian) return source;
    return source.split('').map((character) {
      final index = _latin.indexOf(character);
      if (index >= 0) return _persian[index];
      if (character == '.') return '٫';
      return character;
    }).join();
  }

  String integer(num value) => digits(value.toInt());

  String decimal(double value, {bool fixedOne = false}) {
    final latin = fixedOne
        ? value.toStringAsFixed(1)
        : value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    return digits(latin);
  }

  String twoDigits(int value) => digits(value.toString().padLeft(2, '0'));

  String clock(int seconds) {
    final safe = seconds.clamp(0, 86400);
    if (safe >= 3600) {
      return '${twoDigits(safe ~/ 3600)}:${twoDigits((safe ~/ 60) % 60)}:${twoDigits(safe % 60)}';
    }
    return '${twoDigits(safe ~/ 60)}:${twoDigits(safe % 60)}';
  }

  String time(DateTime value) =>
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}';

  String date(DateTime value) {
    if (!isPersian) return DateFormat('dd MMM yyyy', 'en').format(value);
    final jalali = Jalali.fromDateTime(value);
    return '${integer(jalali.day)} ${_jalaliMonth(jalali.month)} ${integer(jalali.year)}';
  }

  String dateTime(DateTime value) => '${date(value)} — ${time(value)}';

  String _jalaliMonth(int month) => switch (month) {
    1 => strings.jalaliMonth1,
    2 => strings.jalaliMonth2,
    3 => strings.jalaliMonth3,
    4 => strings.jalaliMonth4,
    5 => strings.jalaliMonth5,
    6 => strings.jalaliMonth6,
    7 => strings.jalaliMonth7,
    8 => strings.jalaliMonth8,
    9 => strings.jalaliMonth9,
    10 => strings.jalaliMonth10,
    11 => strings.jalaliMonth11,
    _ => strings.jalaliMonth12,
  };
}

extension NumberFormatterContext on BuildContext {
  NumberFormatter get numbers => NumberFormatter(this);
}
