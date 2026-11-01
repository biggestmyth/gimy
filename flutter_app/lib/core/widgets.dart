import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design_system.dart';
import '../l10n/l10n.dart';

// Backward-compatible aliases for older feature widgets. New code should use
// `context.tokens` so it adapts to light and dark appearance.
const accent = Color(0xff64A8FF);
const canvas = Color(0xff080B12);
const panel = Color(0xff171C26);
const panelRaised = Color(0xff202735);
const subdued = Color(0xffAAB4C3);
const success = Color(0xff4CD47B);
const warning = Color(0xffFFD166);
const danger = Color(0xffFF7B7B);

Duration interfaceMotion(BuildContext context, [int milliseconds = 200]) =>
    gimyMotion(context, milliseconds);

ThemeData gimyTheme([
  Locale locale = const Locale('fa'),
  Brightness brightness = Brightness.dark,
]) {
  final dark = brightness == Brightness.dark;
  final tokens = dark ? GimyTokens.dark : GimyTokens.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: tokens.primary,
        brightness: brightness,
        primary: tokens.primary,
        secondary: tokens.secondary,
        surface: tokens.glassStrong,
        error: tokens.danger,
      ).copyWith(
        onPrimary: Colors.white,
        onSurface: tokens.foreground,
        outline: tokens.muted,
        outlineVariant: tokens.glassBorder,
        surfaceContainer: tokens.glass,
        surfaceContainerHigh: tokens.glassStrong,
      );
  final base = ThemeData(
    fontFamily: locale.languageCode == 'fa' ? 'Vazirmatn' : 'Roboto',
    brightness: brightness,
    useMaterial3: true,
    extensions: [tokens],
    scaffoldBackgroundColor: Colors.transparent,
    colorScheme: scheme,
    splashFactory: InkSparkle.splashFactory,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      elevation: 0,
      foregroundColor: tokens.foreground,
      titleTextStyle: TextStyle(
        color: tokens.foreground,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        fontFamily: locale.languageCode == 'fa' ? 'Vazirmatn' : 'Roboto',
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.glassStrong,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GimyRadius.control),
        borderSide: BorderSide(color: tokens.glassBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GimyRadius.control),
        borderSide: BorderSide(color: tokens.glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GimyRadius.control),
        borderSide: BorderSide(color: tokens.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GimyRadius.control),
        borderSide: BorderSide(color: tokens.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GimyRadius.control),
        borderSide: BorderSide(color: tokens.danger, width: 2),
      ),
      labelStyle: TextStyle(color: tokens.muted),
      hintStyle: TextStyle(color: tokens.muted.withValues(alpha: .82)),
      helperStyle: TextStyle(color: tokens.muted, height: 1.45),
      errorStyle: const TextStyle(height: 1.35),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: tokens.foreground,
        focusColor: tokens.primary.withValues(alpha: .16),
        hoverColor: tokens.primary.withValues(alpha: .1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GimyRadius.control),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(58),
        backgroundColor: tokens.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: tokens.muted.withValues(alpha: .22),
        disabledForegroundColor: tokens.muted,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: const StadiumBorder(),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: tokens.primary,
        side: BorderSide(color: tokens.primary.withValues(alpha: .5)),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: tokens.primary,
        shape: const StadiumBorder(),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: tokens.primary,
      foregroundColor: Colors.white,
      elevation: 8,
      focusElevation: 10,
      hoverElevation: 10,
      shape: const StadiumBorder(),
    ),
    cardTheme: CardThemeData(
      color: tokens.glass,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GimyRadius.card),
        side: BorderSide(color: tokens.glassBorder),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: tokens.muted,
      textColor: tokens.foreground,
      minTileHeight: 56,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GimyRadius.control),
      ),
    ),
    dividerTheme: DividerThemeData(color: tokens.glassBorder, thickness: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.glassStrong,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GimyRadius.modal),
        side: BorderSide(color: tokens.glassBorder),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tokens.glassStrong,
      modalBackgroundColor: tokens.glassStrong,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: tokens.muted.withValues(alpha: .55),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(GimyRadius.modal),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: tokens.glassStrong,
      contentTextStyle: TextStyle(color: tokens.foreground),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GimyRadius.control),
        side: BorderSide(color: tokens.glassBorder),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: tokens.primary.withValues(alpha: .16),
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? tokens.primary
              : tokens.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? tokens.primary
              : tokens.muted,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    textTheme: TextTheme(
      displaySmall: TextStyle(
        color: tokens.foreground,
        fontSize: 34,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: TextStyle(
        color: tokens.foreground,
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: tokens.foreground,
        fontSize: 17,
        height: 1.4,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(color: tokens.foreground, fontSize: 16, height: 1.5),
      bodyMedium: TextStyle(
        color: tokens.foreground,
        fontSize: 14,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        color: tokens.muted,
        fontSize: 12,
        height: 1.5,
        fontWeight: FontWeight.w500,
      ),
      labelLarge: TextStyle(
        color: tokens.foreground,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
  return base;
}

class FormSectionCard extends StatelessWidget {
  const FormSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.description,
    this.icon,
    this.trailing,
    this.onHeaderTap,
    this.padding = const EdgeInsets.all(16),
  });

  final String title;
  final String? description;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onHeaderTap;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.tokens.primary.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: context.tokens.primary, size: 22),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (description != null) ...[
                const SizedBox(height: 4),
                Text(
                  description!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.tokens.muted, height: 1.5),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
    return GlassSurface(
      strong: true,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onHeaderTap == null)
            header
          else
            Semantics(
              button: true,
              child: GimyPressable(
                borderRadius: BorderRadius.circular(14),
                onTap: onHeaderTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: header,
                ),
              ),
            ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: context.tokens.primary.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: context.tokens.primary, size: 30),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: subdued, height: 1.6),
            ),
          ],
        ),
      ),
    ),
  );
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      letterSpacing: Directionality.of(context) == TextDirection.rtl ? 0 : 1.6,
      color: context.tokens.muted,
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
        child: GlassSurface(
          strong: true,
          radius: GimyRadius.modal,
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
                color: context.tokens.primary.withValues(alpha: .09),
                border: Border.symmetric(
                  horizontal: BorderSide(
                    color: context.tokens.primary.withValues(alpha: .7),
                  ),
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
                style: TextStyle(
                  color: context.tokens.foreground,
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
      Text(
        widget.suffix,
        style: TextStyle(color: context.tokens.muted, fontSize: 13),
      ),
    ],
  );
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});
  final String? message;
  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : GlassSurface(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          borderColor: context.tokens.danger.withValues(alpha: .45),
          child: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: context.tokens.danger),
              const SizedBox(width: 8),
              Expanded(
                child: Text(switch (message) {
                  'loadError' => context.l10n.loadError,
                  'saveError' => context.l10n.saveError,
                  _ => message!,
                }, style: TextStyle(color: context.tokens.danger)),
              ),
            ],
          ),
        );
}
