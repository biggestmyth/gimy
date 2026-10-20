import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_controller.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';

class SessionPage extends StatefulWidget {
  const SessionPage({super.key, required this.controller});
  final GimyController controller;
  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> with WidgetsBindingObserver {
  Timer? ticker;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final controller = widget.controller;
      final session = controller.state.draft;
      if (session == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (session.readyToFinish) return _summary(context, session);
      final rest = session.remainingRest(controller.now());
      final exercise = session.current.exercise;
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Save & return home',
            onPressed: controller.busy ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
          title: Text(
            session.workoutName,
            style: const TextStyle(fontSize: 14, color: subdued),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 24),
              child: Center(
                child: Text(
                  '${session.completedSets + session.skippedSets} / ${session.exercises.fold(0, (n, e) => n + e.exercise.sets)} sets',
                  style: const TextStyle(color: subdued, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (session.inSuperset)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Eyebrow(
                      'SUPERSET ${session.supersetNumber} · ROUND ${session.setNumber}',
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        exercise.name,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 30,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Eyebrow('SET'),
                          const SizedBox(height: 4),
                          Text(
                            '${session.setNumber} / ${exercise.sets}',
                            key: const Key('current-set'),
                            style: const TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (exercise.dropSetEnabled)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Stage ${session.stageNumber} of ${session.stageCount}',
                      key: const Key('current-stage'),
                      style: const TextStyle(color: subdued),
                    ),
                  ),
                const SizedBox(height: 12),
                Expanded(
                  child: rest > 0
                      ? _rest(context, rest)
                      : SetInput(
                          key: ValueKey(
                            '${session.id}:${session.exerciseIndex}:${session.setNumber}:${session.stageNumber}',
                          ),
                          isDropStage: exercise.dropSetEnabled,
                          initialWeight: session.initialWeight,
                          initialReps: session.initialReps,
                          enabled: !controller.busy,
                          onComplete: (weight, reps) =>
                              controller.logSet(weight, reps),
                          onSkip: (weight, reps, wholeExercise) async {
                            final success = await controller.logSet(
                              weight,
                              reps,
                              skip: true,
                              skipExercise: wholeExercise,
                            );
                            if (wholeExercise && success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Exercise skipped'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        ),
                ),
                ErrorBanner(controller.error),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: session.recordedStages / session.totalStages,
                  minHeight: 2,
                  backgroundColor: panel,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _rest(BuildContext context, int seconds) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                const Eyebrow('TAKE A BREATH'),
                const SizedBox(height: 22),
                Text(
                  clockText(seconds),
                  key: const Key('rest-time'),
                  style: const TextStyle(
                    fontSize: 76,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -4,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your next set is ready when you are.',
                  style: TextStyle(color: subdued),
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: widget.controller.busy
                      ? null
                      : widget.controller.addRest,
                  child: const Text('+30 sec'),
                ),
                const SizedBox(height: 12),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FilledButton(
                onPressed: widget.controller.busy
                    ? null
                    : widget.controller.skipRest,
                child: const Text('Skip rest'),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _summary(BuildContext context, WorkoutSession session) => Scaffold(
    appBar: AppBar(
      title: const Text('Session summary'),
      leading: IconButton(
        tooltip: 'Return home',
        onPressed: widget.controller.busy ? null : () => Navigator.pop(context),
        icon: const Icon(Icons.close),
      ),
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      const Icon(
                        Icons.check_circle_outline,
                        size: 56,
                        color: accent,
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Workout\ncomplete.',
                        style: TextStyle(
                          fontSize: 48,
                          height: 1.05,
                          letterSpacing: -2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        session.workoutName,
                        style: const TextStyle(color: subdued, fontSize: 22),
                      ),
                      const SizedBox(height: 36),
                      _stat(
                        'Duration',
                        clockText(
                          session.duration(widget.controller.now()).inSeconds,
                        ),
                      ),
                      _stat(
                        'Completed exercises',
                        '${session.completedExercises}',
                      ),
                      _stat('Completed sets', '${session.completedSets}'),
                      _stat('Skipped sets', '${session.skippedSets}'),
                      _stat('Skipped exercises', '${session.skippedExercises}'),
                    ],
                  ),
                  Column(
                    children: [
                      ErrorBanner(widget.controller.error),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: widget.controller.busy
                            ? null
                            : () async {
                                final success = await widget.controller
                                    .finish();
                                if (success && context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                        child: Text(
                          widget.controller.busy ? 'Saving…' : 'Finish & save',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _stat(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: subdued)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ],
    ),
  );
}

class SetInput extends StatefulWidget {
  const SetInput({
    super.key,
    required this.initialWeight,
    required this.initialReps,
    required this.enabled,
    required this.onComplete,
    required this.onSkip,
    this.isDropStage = false,
  });
  final bool isDropStage;
  final double initialWeight;
  final int initialReps;
  final bool enabled;
  final Future<bool> Function(double, int) onComplete;
  final Future<void> Function(double, int, bool) onSkip;
  @override
  State<SetInput> createState() => _SetInputState();
}

class _SetInputState extends State<SetInput> {
  late double weight = widget.initialWeight;
  late int reps = widget.initialReps;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 350),
            child: Row(
              children: [
                Expanded(
                  child: NumericWheel(
                    key: const Key('weight-wheel'),
                    label: 'WEIGHT',
                    suffix: 'kg',
                    initialIndex: (widget.initialWeight * 2).round(),
                    count: 1001,
                    valueLabel: (i) => (i / 2).toStringAsFixed(1),
                    onChanged: (i) => weight = i / 2,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: NumericWheel(
                    key: const Key('reps-wheel'),
                    label: 'REPS',
                    suffix: 'repetitions',
                    initialIndex: widget.initialReps - 1,
                    count: 100,
                    valueLabel: (i) => '${i + 1}',
                    onChanged: (i) => reps = i + 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        key: const Key('complete-set'),
        onPressed: !widget.enabled
            ? null
            : () {
                HapticFeedback.lightImpact();
                widget.onComplete(weight, reps);
              },
        child: Text(widget.isDropStage ? 'Complete Stage' : 'Complete set'),
      ),
      const SizedBox(height: 12),
      HoldSkip(
        label: widget.isDropStage ? 'Skip stage' : 'Skip set',
        enabled: widget.enabled,
        onTap: () => widget.onSkip(weight, reps, false),
        onHold: () => widget.onSkip(weight, reps, true),
      ),
      const SizedBox(height: 4),
      Text(
        'Tap to skip ${widget.isDropStage ? 'stage' : 'set'} · hold to skip exercise',
        style: const TextStyle(fontSize: 11, color: subdued),
      ),
    ],
  );
}

class HoldSkip extends StatefulWidget {
  const HoldSkip({
    super.key,
    required this.enabled,
    required this.onTap,
    required this.onHold,
    this.label = 'Skip set',
  });
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final String label;
  @override
  State<HoldSkip> createState() => _HoldSkipState();
}

class _HoldSkipState extends State<HoldSkip>
    with SingleTickerProviderStateMixin {
  late final animation =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            widget.enabled &&
            pointer != null) {
          fired = true;
          HapticFeedback.mediumImpact();
          widget.onHold();
        }
      });
  bool fired = false;
  int? pointer;
  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  void cancel() {
    pointer = null;
    if (mounted) animation.reset();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${widget.label}. Hold to skip exercise.',
    button: true,
    onTap: widget.enabled ? widget.onTap : null,
    child: Listener(
      key: const Key('skip-set'),
      onPointerDown: widget.enabled
          ? (event) {
              if (pointer != null) return;
              pointer = event.pointer;
              fired = false;
              animation.forward(from: 0);
            }
          : null,
      onPointerUp: (event) {
        if (!mounted) return;
        if (pointer != event.pointer) return;
        if (!fired && widget.enabled) widget.onTap();
        cancel();
      },
      onPointerCancel: (_) => cancel(),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AnimatedBuilder(
            animation: animation,
            builder: (_, _) => Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: panel)),
                FractionallySizedBox(
                  widthFactor: animation.value,
                  heightFactor: 1,
                  child: ColoredBox(color: accent.withValues(alpha: .25)),
                ),
                Center(
                  child: Text(
                    fired ? 'Exercise skipped' : widget.label,
                    style: TextStyle(
                      color: widget.enabled ? Colors.white : subdued,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
