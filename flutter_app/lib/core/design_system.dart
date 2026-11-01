import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

@immutable
class GimyTokens extends ThemeExtension<GimyTokens> {
  const GimyTokens({
    required this.canvas,
    required this.canvasAlt,
    required this.glass,
    required this.glassStrong,
    required this.glassBorder,
    required this.foreground,
    required this.muted,
    required this.primary,
    required this.secondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.shadow,
  });

  final Color canvas;
  final Color canvasAlt;
  final Color glass;
  final Color glassStrong;
  final Color glassBorder;
  final Color foreground;
  final Color muted;
  final Color primary;
  final Color secondary;
  final Color success;
  final Color warning;
  final Color danger;
  final Color shadow;

  static const light = GimyTokens(
    canvas: Color(0xffF4F7FB),
    canvasAlt: Color(0xffE8F1FF),
    glass: Color(0xB8FFFFFF),
    glassStrong: Color(0xE8FFFFFF),
    glassBorder: Color(0xB8FFFFFF),
    foreground: Color(0xff111827),
    muted: Color(0xff526071),
    primary: Color(0xff0A84FF),
    secondary: Color(0xff5E5CE6),
    success: Color(0xff16834A),
    warning: Color(0xffA26000),
    danger: Color(0xffC93737),
    shadow: Color(0x1F344054),
  );

  static const dark = GimyTokens(
    canvas: Color(0xff080B12),
    canvasAlt: Color(0xff101827),
    glass: Color(0x1FFFFFFF),
    glassStrong: Color(0x2EFFFFFF),
    glassBorder: Color(0x38FFFFFF),
    foreground: Color(0xffF7F9FC),
    muted: Color(0xffAAB4C3),
    primary: Color(0xff64A8FF),
    secondary: Color(0xff8E8CFF),
    success: Color(0xff4CD47B),
    warning: Color(0xffFFD166),
    danger: Color(0xffFF7B7B),
    shadow: Color(0x66000000),
  );

  @override
  GimyTokens copyWith({
    Color? canvas,
    Color? canvasAlt,
    Color? glass,
    Color? glassStrong,
    Color? glassBorder,
    Color? foreground,
    Color? muted,
    Color? primary,
    Color? secondary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? shadow,
  }) => GimyTokens(
    canvas: canvas ?? this.canvas,
    canvasAlt: canvasAlt ?? this.canvasAlt,
    glass: glass ?? this.glass,
    glassStrong: glassStrong ?? this.glassStrong,
    glassBorder: glassBorder ?? this.glassBorder,
    foreground: foreground ?? this.foreground,
    muted: muted ?? this.muted,
    primary: primary ?? this.primary,
    secondary: secondary ?? this.secondary,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    shadow: shadow ?? this.shadow,
  );

  @override
  GimyTokens lerp(covariant GimyTokens? other, double t) {
    if (other == null) return this;
    return GimyTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      canvasAlt: Color.lerp(canvasAlt, other.canvasAlt, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      glassStrong: Color.lerp(glassStrong, other.glassStrong, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension GimyThemeContext on BuildContext {
  GimyTokens get tokens =>
      Theme.of(this).extension<GimyTokens>() ?? GimyTokens.dark;
}

abstract final class GimySpace {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x5 = 20.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
  static const x10 = 40.0;
}

abstract final class GimyRadius {
  static const small = 12.0;
  static const control = 16.0;
  static const card = 20.0;
  static const modal = 24.0;
  static const pill = 999.0;
}

const gimyAnimationDuration = Duration(milliseconds: 50);

Duration gimyMotion(BuildContext context, [int milliseconds = 50]) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false
    ? Duration.zero
    : gimyAnimationDuration;

class GimyBackground extends StatelessWidget {
  const GimyBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [tokens.canvasAlt, tokens.canvas, tokens.canvas],
          stops: const [0, .52, 1],
        ),
      ),
      child: BackdropGroup(
        child: Stack(
          fit: StackFit.expand,
          children: [
            PositionedDirectional(
              top: -110,
              end: -80,
              child: _Glow(color: tokens.primary.withValues(alpha: .18)),
            ),
            PositionedDirectional(
              bottom: -150,
              start: -110,
              child: _Glow(color: tokens.secondary.withValues(alpha: .14)),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: 45, sigmaY: 45),
    child: Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    ),
  );
}

class GlassSurface extends StatefulWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.radius = GimyRadius.card,
    this.strong = false,
    this.blurSigma = 18,
    this.borderColor,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final bool strong;
  final double blurSigma;
  final Color? borderColor;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface> {
  Animation<double>? routeAnimation;
  Animation<double>? secondaryRouteAnimation;
  bool routeSettled = true;

  void _routeChanged() {
    final next =
        (routeAnimation == null ||
            routeAnimation?.status == AnimationStatus.completed) &&
        (secondaryRouteAnimation == null ||
            secondaryRouteAnimation?.status == AnimationStatus.dismissed);
    if (next != routeSettled && mounted) setState(() => routeSettled = next);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final next = route?.animation;
    final nextSecondary = route?.secondaryAnimation;
    if (identical(next, routeAnimation) &&
        identical(nextSecondary, secondaryRouteAnimation)) {
      return;
    }
    routeAnimation?.removeListener(_routeChanged);
    secondaryRouteAnimation?.removeListener(_routeChanged);
    routeAnimation = next;
    secondaryRouteAnimation = nextSecondary;
    routeAnimation?.addListener(_routeChanged);
    secondaryRouteAnimation?.addListener(_routeChanged);
    routeSettled =
        (next == null || next.status == AnimationStatus.completed) &&
        (nextSecondary == null ||
            nextSecondary.status == AnimationStatus.dismissed);
  }

  @override
  void dispose() {
    routeAnimation?.removeListener(_routeChanged);
    secondaryRouteAnimation?.removeListener(_routeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.strong ? tokens.glassStrong : tokens.glass,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(color: widget.borderColor ?? tokens.glassBorder),
        boxShadow: [
          BoxShadow(
            color: tokens.shadow,
            blurRadius: widget.strong ? 32 : 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: widget.padding ?? EdgeInsets.zero,
          child: widget.onTap == null
              ? widget.child
              : GimyPressable(
                  onTap: widget.onTap!,
                  semanticLabel: widget.semanticLabel,
                  borderRadius: BorderRadius.circular(widget.radius),
                  child: widget.child,
                ),
        ),
      ),
    );
    final content = ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: routeSettled && widget.blurSigma > 0
          ? BackdropFilter.grouped(
              filter: ImageFilter.blur(
                sigmaX: widget.blurSigma,
                sigmaY: widget.blurSigma,
              ),
              child: decorated,
            )
          : decorated,
    );
    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: RepaintBoundary(child: content),
    );
  }
}

class GimyPressable extends StatefulWidget {
  const GimyPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.semanticLabel,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final BorderRadius borderRadius;

  @override
  State<GimyPressable> createState() => _GimyPressableState();
}

class _GimyPressableState extends State<GimyPressable> {
  bool pressed = false;
  bool focused = false;
  bool hovered = false;

  void _pressed(bool value) {
    if (widget.onTap == null || pressed == value) return;
    setState(() => pressed = value);
    if (value) HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: pressed ? .97 : 1,
        duration: gimyMotion(context, pressed ? 90 : 180),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: gimyMotion(context, 180),
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            border: focused
                ? Border.all(color: tokens.primary, width: 2)
                : null,
            color: hovered ? tokens.primary.withValues(alpha: .05) : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onTapDown: (_) => _pressed(true),
              onTapUp: (_) => _pressed(false),
              onTapCancel: () => _pressed(false),
              onHover: (value) => setState(() => hovered = value),
              onFocusChange: (value) => setState(() => focused = value),
              mouseCursor: widget.onTap == null
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click,
              borderRadius: widget.borderRadius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GimySegmentedControl<T> extends StatelessWidget {
  const GimySegmentedControl({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GlassSurface(
      radius: GimyRadius.control,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: items.entries.map((entry) {
          final selected = entry.key == value;
          return Expanded(
            child: GimyPressable(
              semanticLabel: entry.value,
              onTap: () => onChanged(entry.key),
              borderRadius: BorderRadius.circular(13),
              child: AnimatedContainer(
                duration: gimyMotion(context, 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected ? tokens.glassStrong : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: selected
                      ? [BoxShadow(color: tokens.shadow, blurRadius: 10)]
                      : const [],
                ),
                child: Text(
                  entry.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? tokens.primary : tokens.muted,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class GimyPopupScaffold extends StatelessWidget {
  const GimyPopupScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions = const [],
    this.maxContentHeight,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;
  final double? maxContentHeight;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.start,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: context.tokens.foreground,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.tokens.muted, height: 1.5),
          ),
        ],
        const SizedBox(height: 16),
        Flexible(
          fit: FlexFit.loose,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight:
                  maxContentHeight ?? MediaQuery.sizeOf(context).height * .68,
            ),
            child: child,
          ),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              for (var index = 0; index < actions.length; index++) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(child: actions[index]),
              ],
            ],
          ),
        ],
      ],
    ),
  );
}

/// Opaque, sharp modal surface. Blur belongs exclusively to the route barrier
/// behind this widget, so text and controls are never filtered.
class GimyPopupSurface extends StatelessWidget {
  const GimyPopupSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final surface = Color.alphaBlend(tokens.glassStrong, tokens.canvas);
    return Material(
      color: surface,
      elevation: 24,
      shadowColor: tokens.shadow,
      borderRadius: BorderRadius.circular(GimyRadius.modal),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: tokens.glassBorder),
          borderRadius: BorderRadius.circular(GimyRadius.modal),
        ),
        child: child,
      ),
    );
  }
}

/// The only background treatment used by app popups. It fills the route
/// overlay, while the popup surface is rendered in a separate overlay entry.
class GimyModalOverlay extends StatelessWidget {
  const GimyModalOverlay({super.key, required this.barrier});

  final Widget barrier;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    key: const Key('gimy-popup-overlay'),
    child: ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: barrier,
      ),
    ),
  );
}

Future<T?> showGimyBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) => Navigator.of(context).push<T>(
  _GimyBottomSheetRoute<T>(
    builder: builder,
    isScrollControlled: isScrollControlled,
  ),
);

class GimyPageRoute<T> extends CupertinoPageRoute<T> {
  GimyPageRoute({
    required super.builder,
    super.settings,
    super.fullscreenDialog,
  });

  @override
  Duration get transitionDuration => gimyAnimationDuration;

  @override
  Duration get reverseTransitionDuration => gimyAnimationDuration;

  @override
  bool get allowSnapshotting => true;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;
    final slide = super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
    return FadeTransition(
      opacity: Tween(
        begin: .92,
        end: 1.0,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: RepaintBoundary(child: slide),
    );
  }
}

class _GimyBottomSheetRoute<T> extends PopupRoute<T> {
  _GimyBottomSheetRoute({
    required this.builder,
    required this.isScrollControlled,
  });

  final WidgetBuilder builder;
  final bool isScrollControlled;

  @override
  Color? get barrierColor => Colors.black.withValues(alpha: .30);

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => 'بستن پنجره';

  @override
  Duration get transitionDuration => gimyAnimationDuration;

  @override
  Duration get reverseTransitionDuration => gimyAnimationDuration;

  @override
  bool get allowSnapshotting => true;

  @override
  Widget buildModalBarrier() =>
      GimyModalOverlay(barrier: super.buildModalBarrier());

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final media = MediaQuery.of(context);
    final keyboardInset = media.viewInsets.bottom;
    final availableHeight = media.size.height - keyboardInset;
    final maxHeight = availableHeight * (isScrollControlled ? .92 : .72);
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            10,
            24,
            10,
            keyboardInset + 8,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 680, maxHeight: maxHeight),
            child: _GimySwipeDismiss(
              child: GimyPopupSurface(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 4),
                      child: Container(
                        width: 38,
                        height: 5,
                        decoration: BoxDecoration(
                          color: context.tokens.muted.withValues(alpha: .45),
                          borderRadius: BorderRadius.circular(GimyRadius.pill),
                        ),
                      ),
                    ),
                    Flexible(fit: FlexFit.loose, child: builder(context)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduced) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, .08),
          end: Offset.zero,
        ).animate(curved),
        child: RepaintBoundary(child: child),
      ),
    );
  }
}

class _GimySwipeDismiss extends StatefulWidget {
  const _GimySwipeDismiss({required this.child});
  final Widget child;

  @override
  State<_GimySwipeDismiss> createState() => _GimySwipeDismissState();
}

class _GimySwipeDismissState extends State<_GimySwipeDismiss> {
  double offset = 0;
  bool dragging = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onVerticalDragStart: (_) => setState(() => dragging = true),
    onVerticalDragUpdate: (details) => setState(() {
      offset = (offset + details.delta.dy).clamp(0, 240);
    }),
    onVerticalDragEnd: (details) {
      if (offset > 72 || details.primaryVelocity! > 700) {
        Navigator.maybePop(context);
        return;
      }
      setState(() {
        dragging = false;
        offset = 0;
      });
    },
    child: AnimatedContainer(
      duration: dragging ? Duration.zero : gimyMotion(context, 180),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(0, offset, 0),
      child: widget.child,
    ),
  );
}
