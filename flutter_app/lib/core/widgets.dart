import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const accent = Color(0xffDAFF73);
const canvas = Color(0xff101210);
const panel = Color(0xff1C201B);
const subdued = Color(0xffA5ADA0);

ThemeData gimyTheme() => ThemeData(
  fontFamily: 'Roboto',
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: canvas,
  colorScheme: const ColorScheme.dark(
    primary: accent,
    onPrimary: canvas,
    surface: panel,
    secondary: accent,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: canvas,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: panel,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(58),
      textStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  ),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: canvas,
    indicatorColor: panel,
  ),
);

String clockText(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
String numberText(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);
String dateText(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][date.month - 1]} ${date.year}';
String timeText(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      letterSpacing: 2,
      color: subdued,
      fontWeight: FontWeight.w700,
    ),
  );
}

class NumericWheel extends StatefulWidget {
  const NumericWheel({
    super.key,
    required this.label,
    required this.initialIndex,
    required this.count,
    required this.valueLabel,
    required this.onChanged,
    this.suffix = '',
  });
  final String label;
  final int initialIndex;
  final int count;
  final String suffix;
  final String Function(int) valueLabel;
  final ValueChanged<int> onChanged;
  @override
  State<NumericWheel> createState() => _NumericWheelState();
}

class _NumericWheelState extends State<NumericWheel> {
  late final controller = FixedExtentScrollController(
    initialItem: widget.initialIndex.clamp(0, widget.count - 1),
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Eyebrow(widget.label),
      const SizedBox(height: 14),
      Expanded(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(24),
          ),
          child: CupertinoPicker.builder(
            scrollController: controller,
            itemExtent: 64,
            diameterRatio: 1.55,
            squeeze: 1.12,
            useMagnifier: true,
            magnification: 1.08,
            backgroundColor: Colors.transparent,
            childCount: widget.count,
            selectionOverlay: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .09),
                border: Border.symmetric(
                  horizontal: BorderSide(color: accent.withValues(alpha: .7)),
                ),
              ),
            ),
            onSelectedItemChanged: (index) {
              HapticFeedback.selectionClick();
              widget.onChanged(index);
            },
            itemBuilder: (_, index) => Center(
              child: Text(
                widget.valueLabel(index),
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(widget.suffix, style: const TextStyle(color: subdued, fontSize: 13)),
    ],
  );
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});
  final String? message;
  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            message!,
            style: const TextStyle(color: Color(0xffFFB4AB)),
          ),
        );
}
