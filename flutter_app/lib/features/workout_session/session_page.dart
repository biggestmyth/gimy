import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_controller.dart';
import '../../core/coach_mark_tour.dart';
import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/session_logic.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

const activeSessionRouteName = '/active-session';

class WorkoutTourTargets {
  WorkoutTourTargets()
    : weight = GlobalKey(),
      reps = GlobalKey(),
      complete = GlobalKey(),
      skip = GlobalKey(),
      progress = GlobalKey();

  final GlobalKey weight;
  final GlobalKey reps;
  final GlobalKey complete;
  final GlobalKey skip;
  final GlobalKey progress;
}

class SessionPage extends StatefulWidget {
  const SessionPage({super.key, required this.controller});
  final GimyController controller;
  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> with WidgetsBindingObserver {
  Timer? ticker;
  final tourTargets = WorkoutTourTargets();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      widget.controller.reconcileRestAlert();
      setState(() {});
    }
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
      final timed = exercise.exerciseType != ExerciseType.standard;
      final l10n = context.l10n;
      return CoachMarkTour(
        enabled:
            rest == 0 &&
            !timed &&
            !widget.controller.state.settings.hasSeenWorkoutTour,
        steps: [
          CoachMarkStep(
            targetKey: tourTargets.weight,
            title: l10n.workoutTourWeightTitle,
            body: l10n.workoutTourWeightBody,
          ),
          CoachMarkStep(
            targetKey: tourTargets.reps,
            title: l10n.workoutTourRepsTitle,
            body: l10n.workoutTourRepsBody,
          ),
          CoachMarkStep(
            targetKey: tourTargets.complete,
            title: l10n.workoutTourCompleteTitle,
            body: l10n.workoutTourCompleteBody,
          ),
          CoachMarkStep(
            targetKey: tourTargets.skip,
            title: l10n.workoutTourSkipTitle,
            body: l10n.workoutTourSkipBody,
          ),
          CoachMarkStep(
            targetKey: tourTargets.progress,
            title: l10n.workoutTourProgressTitle,
            body: l10n.workoutTourProgressBody,
          ),
        ],
        nextLabel: l10n.next,
        backLabel: l10n.back,
        skipLabel: l10n.skipTutorial,
        doneLabel: l10n.done,
        stepLabel: (current, total) => l10n.tutorialStep(
          context.numbers.integer(current),
          context.numbers.integer(total),
        ),
        onFinished: () async {
          await widget.controller.completeWorkoutTour();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: context.l10n.saveReturnHome,
              onPressed: controller.busy ? null : () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
            title: Text(
              session.workoutName,
              style: const TextStyle(fontSize: 14, color: subdued),
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 24),
                child: Center(
                  child: Text(
                    context.l10n.setProgress(
                      context.numbers.integer(
                        session.completedSets + session.skippedSets,
                      ),
                      context.numbers.integer(
                        session.exercises.fold(
                          0,
                          (n, e) => n + e.exercise.sets,
                        ),
                      ),
                    ),
                    style: const TextStyle(color: subdued, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (session.inSuperset)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 8),
                      child: Eyebrow(
                        context.l10n.superSetBanner(
                          session.superSetName ??
                              context.l10n.supersetNumber(
                                context.numbers.integer(session.supersetNumber),
                              ),
                          context.numbers.integer(session.superSetMemberNumber),
                          context.numbers.integer(session.superSetMemberCount),
                        ),
                      ),
                    ),
                  if (session.current.deferred)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        margin: const EdgeInsetsDirectional.only(bottom: 10),
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          10,
                          5,
                          10,
                          5,
                        ),
                        decoration: BoxDecoration(
                          color: context.tokens.warning.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(GimyRadius.pill),
                          border: Border.all(
                            color: context.tokens.warning.withValues(alpha: .4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              color: context.tokens.warning,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              context.l10n.historyStatusDeferred,
                              style: TextStyle(
                                color: context.tokens.warning,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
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
                      if (exercise.exerciseType != ExerciseType.durationOnly)
                        GlassSurface(
                          strong: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          radius: GimyRadius.small,
                          child: Column(
                            children: [
                              Eyebrow(context.l10n.set),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.fraction(
                                  context.numbers.integer(session.setNumber),
                                  context.numbers.integer(exercise.sets),
                                ),
                                key: const Key('current-set'),
                                style: TextStyle(
                                  color: context.tokens.primary,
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
                      padding: const EdgeInsetsDirectional.only(top: 8),
                      child: Text(
                        context.l10n.stageOf(
                          context.numbers.integer(session.stageNumber),
                          context.numbers.integer(session.stageCount),
                        ),
                        key: const Key('current-stage'),
                        style: const TextStyle(color: subdued),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: rest > 0
                        ? _rest(context, rest)
                        : timed
                        ? TimedSetInput(
                            key: ValueKey(
                              '${session.id}:${session.exerciseIndex}:${session.setNumber}',
                            ),
                            exerciseType: exercise.exerciseType,
                            targetSeconds: exercise.defaultDurationSeconds!,
                            enabled: !controller.busy,
                            now: controller.now,
                            startedAt: session.timedStartedAt,
                            onStart: controller.startTimedSet,
                            canSendNext: canGoToNextExercise(session),
                            onSendNext: () => _confirmGoToNext(context),
                            onComplete: controller.logTimedSet,
                            onSkip: (actual, wholeExercise) async {
                              final success = await controller.logTimedSet(
                                actual,
                                skip: true,
                                skipExercise: wholeExercise,
                              );
                              if (wholeExercise && success && context.mounted) {
                                final next = controller.state.draft;
                                if (next != null && !next.readyToFinish) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        context.l10n.exerciseSkipped,
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                }
                              }
                            },
                          )
                        : SetInput(
                            key: ValueKey(
                              '${session.id}:${session.exerciseIndex}:${session.setNumber}:${session.stageNumber}',
                            ),
                            tourTargets: tourTargets,
                            isDropStage: exercise.dropSetEnabled,
                            initialWeight: session.initialWeight,
                            initialReps: session.initialReps,
                            enabled: !controller.busy,
                            canSendNext: canGoToNextExercise(session),
                            onSendNext: () => _confirmGoToNext(context),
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
                                final next = controller.state.draft;
                                if (next != null && !next.readyToFinish) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        context.l10n.exerciseSkipped,
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                  ),
                  ErrorBanner(controller.error),
                  const SizedBox(height: 12),
                  _TourTarget(
                    targetKey: tourTargets.progress,
                    child: LinearProgressIndicator(
                      value: session.recordedStages / session.totalStages,
                      minHeight: 2,
                      backgroundColor: context.tokens.glassStrong,
                      color: context.tokens.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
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
                Eyebrow(context.l10n.takeABreath),
                const SizedBox(height: 22),
                Text(
                  context.numbers.clock(seconds),
                  key: const Key('rest-time'),
                  style: const TextStyle(
                    fontSize: 76,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -4,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _restPreviewLabel(context),
                  key: const Key('rest-preview'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: subdued, fontSize: 14),
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: widget.controller.busy
                      ? null
                      : widget.controller.addRest,
                  child: Text(context.l10n.addThirtySeconds),
                ),
                TextButton.icon(
                  key: const Key('rest-go-next-exercise'),
                  onPressed:
                      widget.controller.busy ||
                          !canGoToNextExercise(widget.controller.state.draft!)
                      ? null
                      : () => _confirmGoToNext(context),
                  icon: const Icon(Icons.swap_vert_rounded),
                  label: Text(context.l10n.goToNextExercise),
                ),
                if (!canGoToNextExercise(widget.controller.state.draft!))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      context.l10n.postponeUnavailableLast,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 16),
              child: FilledButton(
                onPressed: widget.controller.busy
                    ? null
                    : widget.controller.skipRest,
                child: Text(context.l10n.skipRest),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String _restPreviewLabel(BuildContext context) {
    final preview = restPreview(widget.controller.state.draft!);
    final numbers = context.numbers;
    final base = switch (preview.type) {
      RestPreviewType.nextSet => context.l10n.upNextSet(
        preview.exerciseName!,
        numbers.integer(preview.setNumber!),
        numbers.integer(preview.totalSets!),
      ),
      RestPreviewType.nextExercise => context.l10n.upNextExercise(
        preview.exerciseName!,
      ),
      RestPreviewType.nextSuperset => context.l10n.upNextSuperset(
        preview.superSetName ??
            context.l10n.supersetNumber(
              numbers.integer(preview.supersetNumber!),
            ),
        preview.exerciseName!,
      ),
      RestPreviewType.finished => context.l10n.lastExerciseAlmostDone,
    };
    if (preview.targetDurationSeconds == null) return base;
    return '$base · ${context.l10n.targetDuration(numbers.clock(preview.targetDurationSeconds!))}';
  }

  Future<void> _confirmGoToNext(BuildContext context) async {
    final session = widget.controller.state.draft;
    if (session == null || !canGoToNextExercise(session)) return;
    final confirmed = await showGimyBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.goToNextExercise,
        subtitle: session.inSuperset
            ? context.l10n.goNextSupersetWarning
            : context.l10n.goNextExerciseWarning,
        maxContentHeight: 1,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.icon(
            key: const Key('confirm-go-next-exercise'),
            onPressed: () => Navigator.pop(sheetContext, true),
            icon: const Icon(Icons.swap_vert_rounded),
            label: Text(context.l10n.goToNextExercise),
          ),
        ],
        child: const SizedBox.shrink(),
      ),
    );
    if (confirmed == true && context.mounted) {
      final success = await widget.controller.goToNextExercise();
      if (success && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.exercisePostponed)));
      }
    }
  }

  Widget _summary(BuildContext context, WorkoutSession session) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.sessionSummary),
      leading: IconButton(
        tooltip: context.l10n.returnHome,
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
                      Text(
                        context.l10n.workoutComplete,
                        style: const TextStyle(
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
                        context.l10n.duration,
                        context.numbers.clock(
                          session.duration(widget.controller.now()).inSeconds,
                        ),
                      ),
                      _stat(
                        context.l10n.completedExercises,
                        context.numbers.integer(session.completedExercises),
                      ),
                      _stat(
                        context.l10n.completedSets,
                        context.numbers.integer(session.completedSets),
                      ),
                      _stat(
                        context.l10n.skippedSets,
                        context.numbers.integer(session.skippedSets),
                      ),
                      _stat(
                        context.l10n.skippedExercises,
                        context.numbers.integer(session.skippedExercises),
                      ),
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
                          widget.controller.busy
                              ? context.l10n.saving
                              : context.l10n.finishAndSave,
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

class TimedSetInput extends StatefulWidget {
  const TimedSetInput({
    super.key,
    required this.exerciseType,
    required this.targetSeconds,
    required this.enabled,
    required this.now,
    required this.startedAt,
    required this.onStart,
    required this.onComplete,
    required this.onSkip,
    this.canSendNext = false,
    this.onSendNext,
  });

  final ExerciseType exerciseType;
  final int targetSeconds;
  final bool enabled;
  final DateTime Function() now;
  final DateTime? startedAt;
  final Future<bool> Function() onStart;
  final Future<bool> Function(int actualDurationSeconds) onComplete;
  final Future<void> Function(int actualDurationSeconds, bool wholeExercise)
  onSkip;
  final bool canSendNext;
  final VoidCallback? onSendNext;

  @override
  State<TimedSetInput> createState() => _TimedSetInputState();
}

class _TimedSetInputState extends State<TimedSetInput> {
  Timer? ticker;
  bool completing = false;

  int get elapsed => widget.startedAt == null
      ? 0
      : widget.now().difference(widget.startedAt!).inSeconds.clamp(0, 86400);

  @override
  void initState() {
    super.initState();
    if (widget.startedAt != null) _startTicker();
  }

  @override
  void didUpdateWidget(covariant TimedSetInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.startedAt == null && widget.startedAt != null) {
      _startTicker();
    }
  }

  void _startTicker() {
    ticker?.cancel();
    ticker = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
    if (mounted) setState(() {});
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _finish(int seconds) async {
    if (completing || !widget.enabled) return;
    completing = true;
    ticker?.cancel();
    final success = await widget.onComplete(seconds);
    if (!success && mounted) {
      setState(() => completing = false);
      if (widget.startedAt != null) {
        ticker = Timer.periodic(
          const Duration(milliseconds: 200),
          (_) => _tick(),
        );
      }
    }
  }

  int get measuredSeconds => elapsed;

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Eyebrow(context.l10n.elapsedTime),
              const SizedBox(height: 18),
              Text(
                context.numbers.clock(elapsed),
                key: const Key('exercise-timer'),
                style: const TextStyle(
                  fontSize: 76,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -4,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.targetDuration(
                  context.numbers.clock(widget.targetSeconds),
                ),
                style: const TextStyle(color: subdued),
              ),
            ],
          ),
        ),
      ),
      FilledButton(
        key: const Key('timed-primary-action'),
        onPressed: !widget.enabled || completing
            ? null
            : widget.startedAt == null
            ? () async {
                HapticFeedback.selectionClick();
                await widget.onStart();
              }
            : () {
                HapticFeedback.lightImpact();
                _finish(measuredSeconds);
              },
        child: Text(
          widget.startedAt == null
              ? context.l10n.startTimer
              : context.l10n.completeTimedExercise,
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: HoldSkip(
              label: context.l10n.skipSet,
              enabled: widget.enabled && !completing,
              onTap: () => widget.onSkip(measuredSeconds, false),
              onHold: () => widget.onSkip(measuredSeconds, true),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SendNextButton(
              available: widget.canSendNext,
              enabled: widget.enabled && !completing,
              onPressed: widget.onSendNext,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        widget.canSendNext
            ? context.l10n.skipHintSet
            : context.l10n.postponeUnavailableLast,
        style: const TextStyle(fontSize: 11, color: subdued),
      ),
    ],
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
    this.tourTargets,
    this.canSendNext = false,
    this.onSendNext,
  });
  final bool isDropStage;
  final double initialWeight;
  final int initialReps;
  final bool enabled;
  final Future<bool> Function(double, int) onComplete;
  final Future<void> Function(double, int, bool) onSkip;
  final WorkoutTourTargets? tourTargets;
  final bool canSendNext;
  final VoidCallback? onSendNext;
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
                  child: _TourTarget(
                    targetKey: widget.tourTargets?.weight,
                    child: NumericWheel(
                      key: const Key('weight-wheel'),
                      label: context.l10n.weight,
                      suffix: context.l10n.kilogramsShort,
                      initialIndex: (widget.initialWeight * 2).round(),
                      count: 1001,
                      valueLabel: (i) =>
                          context.numbers.decimal(i / 2, fixedOne: true),
                      onChanged: (i) => weight = i / 2,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _TourTarget(
                    targetKey: widget.tourTargets?.reps,
                    child: NumericWheel(
                      key: const Key('reps-wheel'),
                      label: context.l10n.repsLabel,
                      suffix: context.l10n.repetitions,
                      initialIndex: widget.initialReps - 1,
                      count: 100,
                      valueLabel: (i) => context.numbers.integer(i + 1),
                      onChanged: (i) => reps = i + 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      _TourTarget(
        targetKey: widget.tourTargets?.complete,
        child: FilledButton(
          key: const Key('complete-set'),
          onPressed: !widget.enabled
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  widget.onComplete(weight, reps);
                },
          child: Text(
            widget.isDropStage
                ? context.l10n.completeStage
                : context.l10n.completeSet,
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _TourTarget(
              targetKey: widget.tourTargets?.skip,
              child: HoldSkip(
                label: widget.isDropStage
                    ? context.l10n.skipStage
                    : context.l10n.skipSet,
                enabled: widget.enabled,
                onTap: () => widget.onSkip(weight, reps, false),
                onHold: () => widget.onSkip(weight, reps, true),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SendNextButton(
              available: widget.canSendNext,
              enabled: widget.enabled,
              onPressed: widget.onSendNext,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        !widget.canSendNext
            ? context.l10n.postponeUnavailableLast
            : widget.isDropStage
            ? context.l10n.skipHintStage
            : context.l10n.skipHintSet,
        style: const TextStyle(fontSize: 11, color: subdued),
      ),
    ],
  );
}

class _SendNextButton extends StatelessWidget {
  const _SendNextButton({
    required this.available,
    required this.enabled,
    required this.onPressed,
  });

  final bool available;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: OutlinedButton.icon(
      key: const Key('send-it-next'),
      onPressed: enabled && available ? onPressed : null,
      icon: const Icon(Icons.swap_vert_rounded),
      label: Text(context.l10n.sendItNext),
    ),
  );
}

class _TourTarget extends StatelessWidget {
  const _TourTarget({required this.targetKey, required this.child});

  final GlobalKey? targetKey;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      Positioned.fill(
        child: IgnorePointer(child: SizedBox.expand(key: targetKey)),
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
    required this.label,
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
    label: context.l10n.holdToSkipExercise(widget.label),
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
                  alignment: AlignmentDirectional.centerStart,
                  child: ColoredBox(color: accent.withValues(alpha: .25)),
                ),
                Center(
                  child: Text(
                    fired ? context.l10n.exerciseSkipped : widget.label,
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
