import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';

const accent = Color(0xffDAFF73);
const canvas = Color(0xff101210);
const panel = Color(0xff1C201B);
const subdued = Color(0xffA5ADA0);

ThemeData gimyTheme([Locale locale = const Locale('en')]) => ThemeData(
  fontFamily: locale.languageCode == 'fa' ? 'Vazirmatn' : 'Roboto',
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: canvas,
  colorScheme: const ColorScheme.dark(
    primary: accent,
    onPrimary: canvas,
    surface: panel,
    secondary: accent,
    outlineVariant: Color(0xff3B4238),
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
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: accent, width: 1.5),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(58),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: canvas,
    indicatorColor: accent.withValues(alpha: .12),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected) ? accent : subdued,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        color: states.contains(WidgetState.selected) ? accent : subdued,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
      ),
    ),
  ),
);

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
          child: Text(switch (message) {
            'loadError' => context.l10n.loadError,
            'saveError' => context.l10n.saveError,
            _ => message!,
          }, style: const TextStyle(color: Color(0xffFFB4AB))),
        );
}
