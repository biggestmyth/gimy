import 'dart:ui';

import 'package:flutter/material.dart';

import 'design_system.dart';
import 'widgets.dart';

class CoachMarkStep {
  const CoachMarkStep({
    required this.targetKey,
    required this.title,
    required this.body,
  });

  final GlobalKey targetKey;
  final String title;
  final String body;
}

class CoachMarkTour extends StatefulWidget {
  const CoachMarkTour({
    super.key,
    required this.enabled,
    required this.steps,
    required this.nextLabel,
    required this.backLabel,
    required this.skipLabel,
    required this.doneLabel,
    required this.stepLabel,
    required this.onFinished,
    required this.child,
  });

  final bool enabled;
  final List<CoachMarkStep> steps;
  final String nextLabel;
  final String backLabel;
  final String skipLabel;
  final String doneLabel;
  final String Function(int current, int total) stepLabel;
  final Future<void> Function() onFinished;
  final Widget child;

  @override
  State<CoachMarkTour> createState() => _CoachMarkTourState();
}

class _CoachMarkTourState extends State<CoachMarkTour> {
  OverlayEntry? entry;
  late ThemeData overlayTheme;
  late TextDirection overlayTextDirection;
  int index = 0;
  bool dismissed = false;
  bool moving = false;

  @override
  void initState() {
    super.initState();
    _scheduleShow();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    overlayTheme = Theme.of(context);
    overlayTextDirection = Directionality.of(context);
    _scheduleOverlayRebuild();
  }

  @override
  void didUpdateWidget(covariant CoachMarkTour oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _remove();
    } else if (!oldWidget.enabled) {
      dismissed = false;
      index = 0;
      _scheduleShow();
    } else if (entry == null && !dismissed) {
      _scheduleShow();
    } else {
      _scheduleOverlayRebuild();
    }
  }

  void _scheduleOverlayRebuild() {
    final currentEntry = entry;
    if (currentEntry == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(entry, currentEntry)) {
        currentEntry.markNeedsBuild();
      }
    });
  }

  void _scheduleShow() {
    if (!widget.enabled || widget.steps.isEmpty || dismissed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !widget.enabled || entry != null || dismissed) return;
      await _revealTarget();
      if (!mounted || !widget.enabled || entry != null || dismissed) return;
      entry = OverlayEntry(builder: _buildOverlay);
      Overlay.of(context, rootOverlay: true).insert(entry!);
    });
  }

  Future<void> _revealTarget() async {
    final targetContext = widget.steps[index].targetKey.currentContext;
    if (targetContext != null) {
      await Scrollable.ensureVisible(
        targetContext,
        duration: gimyMotion(context),
        curve: Curves.easeOut,
        alignment: .5,
      );
    }
    await WidgetsBinding.instance.endOfFrame;
  }

  Rect _targetRect() {
    final render = widget.steps[index].targetKey.currentContext
        ?.findRenderObject();
    if (render is! RenderBox || !render.attached || !render.hasSize) {
      return Rect.zero;
    }
    return (render.localToGlobal(Offset.zero) & render.size).inflate(8);
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final step = widget.steps[index];
    return Directionality(
      textDirection: overlayTextDirection,
      child: Theme(
        data: overlayTheme,
        child: Material(
          color: Colors.transparent,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              final target = _targetRect();
              final placeBelow =
                  target == Rect.zero || target.center.dy < size.height * .45;
              final belowTop = target == Rect.zero
                  ? size.height * .3
                  : (target.bottom + 18).clamp(24, size.height - 280);
              final aboveBottom = target == Rect.zero
                  ? 40.0
                  : (size.height - target.top + 18).clamp(
                      24,
                      size.height - 280,
                    );
              return Stack(
                children: [
                  Positioned.fill(
                    child: ClipPath(
                      clipper: _InverseSpotlightClipper(target),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(painter: _SpotlightPainter(target)),
                  ),
                  const Positioned.fill(
                    child: ModalBarrier(
                      dismissible: false,
                      color: Colors.transparent,
                    ),
                  ),
                  PositionedDirectional(
                    start: 24,
                    end: 24,
                    top: placeBelow ? belowTop.toDouble() : null,
                    bottom: placeBelow ? null : aboveBottom.toDouble(),
                    child: _tooltip(step),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _tooltip(CoachMarkStep step) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: accent.withValues(alpha: .55)),
      boxShadow: const [
        BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 12)),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.stepLabel(index + 1, widget.steps.length),
          style: const TextStyle(
            color: accent,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          step.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(step.body, style: const TextStyle(color: subdued, height: 1.45)),
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton(onPressed: _finish, child: Text(widget.skipLabel)),
            const Spacer(),
            if (index > 0)
              TextButton(
                onPressed: moving ? null : () => _move(index - 1),
                child: Text(widget.backLabel),
              ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(84, 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: moving
                  ? null
                  : index == widget.steps.length - 1
                  ? _finish
                  : () => _move(index + 1),
              child: Text(
                index == widget.steps.length - 1
                    ? widget.doneLabel
                    : widget.nextLabel,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Future<void> _move(int next) async {
    if (moving || next < 0 || next >= widget.steps.length) return;
    moving = true;
    index = next;
    entry?.markNeedsBuild();
    await _revealTarget();
    moving = false;
    entry?.markNeedsBuild();
  }

  Future<void> _finish() async {
    if (dismissed) return;
    dismissed = true;
    _remove();
    await widget.onFinished();
  }

  void _remove() {
    entry?.remove();
    entry = null;
  }

  @override
  void dispose() {
    _remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _InverseSpotlightClipper extends CustomClipper<Path> {
  const _InverseSpotlightClipper(this.target);
  final Rect target;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(RRect.fromRectAndRadius(target, const Radius.circular(18)));

  @override
  bool shouldReclip(covariant _InverseSpotlightClipper oldClipper) =>
      oldClipper.target != target;
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter(this.target);
  final Rect target;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(target, const Radius.circular(18)));
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: .68));
    if (target != Rect.zero) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(target, const Radius.circular(18)),
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.target != target;
}
