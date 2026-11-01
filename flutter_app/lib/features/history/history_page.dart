import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/backup.dart';
import '../../core/backup_transfer.dart';
import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

enum _HistoryVisualStatus { completed, deferred, incomplete }

_HistoryVisualStatus _visualStatus(WorkoutSession session) {
  if (session.exercises.any((exercise) => exercise.deferred)) {
    return _HistoryVisualStatus.deferred;
  }
  if (session.finishedAt == null ||
      session.skippedExercises > 0 ||
      session.skippedSets > 0) {
    return _HistoryVisualStatus.incomplete;
  }
  return _HistoryVisualStatus.completed;
}

class _HistorySessionCard extends StatefulWidget {
  const _HistorySessionCard({
    required this.session,
    required this.busy,
    required this.onOpen,
    required this.onDelete,
  });

  final WorkoutSession session;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  State<_HistorySessionCard> createState() => _HistorySessionCardState();
}

class _HistorySessionCardState extends State<_HistorySessionCard> {
  bool highlighted = false;

  Future<void> _showActions() async {
    final delete = await showGimyBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.sessionActions,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: Text(context.l10n.cancel),
          ),
        ],
        child: ListTile(
          leading: Icon(
            Icons.delete_outline_rounded,
            color: sheetContext.tokens.danger,
          ),
          title: Text(context.l10n.deleteSession),
          onTap: () => Navigator.pop(sheetContext, true),
        ),
      ),
    );
    if (delete == true && mounted) widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final status = _visualStatus(session);
    final (:label, :icon, :color) = switch (status) {
      _HistoryVisualStatus.completed => (
        label: context.l10n.historyStatusCompleted,
        icon: Icons.check_circle_outline_rounded,
        color: context.tokens.success,
      ),
      _HistoryVisualStatus.deferred => (
        label: context.l10n.historyStatusDeferred,
        icon: Icons.schedule_rounded,
        color: context.tokens.warning,
      ),
      _HistoryVisualStatus.incomplete => (
        label: context.l10n.historyStatusIncomplete,
        icon: Icons.error_outline_rounded,
        color: context.tokens.danger,
      ),
    };
    final finishedAt = session.finishedAt ?? DateTime.now();
    return GlassSurface(
      margin: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 14),
      strong: highlighted,
      borderColor: highlighted
          ? context.tokens.primary
          : context.tokens.glassBorder,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('history-card-${session.id}'),
          onTap: widget.onOpen,
          onHover: (value) => setState(() => highlighted = value),
          onFocusChange: (value) => setState(() => highlighted = value),
          mouseCursor: SystemMouseCursors.click,
          focusColor: context.tokens.primary.withValues(alpha: .08),
          hoverColor: context.tokens.primary.withValues(alpha: .05),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 116),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.workoutName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              10,
                              5,
                              10,
                              5,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, color: color, size: 15),
                                const SizedBox(width: 5),
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.historySummary(
                            context.numbers.date(session.startedAt),
                            context.numbers.time(session.startedAt),
                            context.numbers.integer(
                              session.duration(finishedAt).inMinutes,
                            ),
                            context.numbers.integer(session.completedSets),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_left_rounded, color: context.tokens.muted),
                  IconButton(
                    key: ValueKey('session-menu-${session.id}'),
                    tooltip: context.l10n.sessionActions,
                    onPressed: widget.busy ? null : _showActions,
                    icon: const Icon(Icons.more_vert_rounded),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.controller});

  final GimyController controller;

  Future<void> _delete(BuildContext context, WorkoutSession session) async {
    final confirmed = await showGimyBottomSheet<bool>(
      context: context,
      builder: (dialogContext) => GimyPopupScaffold(
        title: context.l10n.deleteSessionTitle,
        subtitle: context.l10n.deleteSessionBody(
          session.workoutName,
          context.numbers.date(session.startedAt),
        ),
        maxContentHeight: 1,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirm-delete-session'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.deleteSession),
          ),
        ],
        child: const SizedBox.shrink(),
      ),
    );
    if (confirmed != true) return;
    final deleted = await controller.deleteHistorySession(session.id);
    if (deleted && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.sessionDeleted)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessions = controller.state.history;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 32, 24, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(context.l10n.yourTrainingLog),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.history,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ),
                    IconButton(
                      key: const Key('backup-menu'),
                      tooltip: context.l10n.backupActions,
                      onPressed: controller.busy
                          ? null
                          : () => BackupTransferFlow(
                              controller: controller,
                            ).showActions(context, scope: BackupScope.history),
                      icon: const Icon(Icons.more_vert),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (sessions.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.history_toggle_off_rounded,
              title: context.l10n.history,
              body: context.l10n.historyEmpty,
            ),
          ),
        SliverList.builder(
          itemCount: sessions.length,
          itemBuilder: (context, index) {
            final session = sessions[index];
            return _HistorySessionCard(
              session: session,
              busy: controller.busy,
              onDelete: () => _delete(context, session),
              onOpen: () => Navigator.push(
                context,
                GimyPageRoute(
                  builder: (_) =>
                      HistoryDetail(session: session, controller: controller),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class HistoryDetail extends StatefulWidget {
  const HistoryDetail({super.key, required this.session, this.controller});

  final WorkoutSession session;
  final GimyController? controller;

  @override
  State<HistoryDetail> createState() => _HistoryDetailState();
}

class _HistoryDetailState extends State<HistoryDetail> {
  late WorkoutSession original = widget.session;
  late WorkoutSession draft = widget.session;
  bool editing = false;
  bool allowPop = false;

  bool get dirty =>
      jsonEncode(draft.exercises.map((e) => e.toJson()).toList()) !=
      jsonEncode(original.exercises.map((e) => e.toJson()).toList());

  Future<bool> _confirmDiscard() async =>
      await showGimyBottomSheet<bool>(
        context: context,
        builder: (dialogContext) => GimyPopupScaffold(
          title: context.l10n.discardChangesTitle,
          subtitle: context.l10n.discardChangesBody,
          maxContentHeight: 1,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(context.l10n.keepEditing),
            ),
            FilledButton(
              key: const Key('discard-history-edits'),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(context.l10n.discard),
            ),
          ],
          child: const SizedBox.shrink(),
        ),
      ) ??
      false;

  Future<void> _leave() async {
    if (dirty && !await _confirmDiscard()) return;
    if (!mounted) return;
    setState(() => allowPop = true);
    Navigator.pop(context);
  }

  Future<void> _save() async {
    final controller = widget.controller;
    if (controller == null || !dirty) return;
    if (await controller.updateHistorySession(draft) && mounted) {
      setState(() {
        original = draft;
        editing = false;
      });
    }
  }

  Future<void> _editStage(
    int exerciseIndex,
    int setIndex,
    int stageIndex,
  ) async {
    final set = draft.exercises[exerciseIndex].sets[setIndex];
    if (set.targetDurationSeconds != null) {
      final value = await showGimyBottomSheet<({int seconds, bool skipped})>(
        context: context,
        builder: (_) => _DurationValueEditor(
          initialSeconds: set.actualDurationSeconds ?? 0,
          initialSkipped: set.skipped,
        ),
      );
      if (value == null || !mounted) return;
      final exercises = [...draft.exercises];
      final exercise = exercises[exerciseIndex];
      final sets = [...exercise.sets];
      sets[setIndex] = SetLog(
        number: set.number,
        weight: set.weight,
        reps: set.reps,
        skipped: value.skipped,
        completedAt: set.completedAt,
        stages: set.stages,
        targetDurationSeconds: set.targetDurationSeconds,
        actualDurationSeconds: value.seconds,
      );
      exercises[exerciseIndex] = ExerciseLog(
        exercise: exercise.exercise,
        skipped: sets.every((item) => item.skipped),
        deferred: exercise.deferred,
        sets: sets,
      );
      setState(() => draft = draft.copyWith(exercises: exercises));
      return;
    }
    final stage = set.effectiveStages[stageIndex];
    final value =
        await showGimyBottomSheet<({double weight, int reps, bool skipped})>(
          context: context,
          builder: (_) => _SetValueEditor(
            initialWeight: stage.weight,
            initialReps: stage.reps,
            initialSkipped: stage.skipped,
          ),
        );
    if (value == null || !mounted) return;
    final exercises = [...draft.exercises];
    final exercise = exercises[exerciseIndex];
    final sets = [...exercise.sets];
    if (set.stages.isEmpty) {
      sets[setIndex] = SetLog(
        number: set.number,
        weight: value.weight,
        reps: value.reps,
        skipped: value.skipped,
        completedAt: set.completedAt,
      );
    } else {
      final stages = [...set.stages];
      final old = stages[stageIndex];
      stages[stageIndex] = StageLog(
        number: old.number,
        weight: value.weight,
        reps: value.reps,
        skipped: value.skipped,
        completedAt: old.completedAt,
      );
      sets[setIndex] = SetLog(
        number: set.number,
        weight: stages.first.weight,
        reps: stages.first.reps,
        skipped: stages.every((item) => item.skipped),
        completedAt: set.completedAt,
        stages: stages,
      );
    }
    exercises[exerciseIndex] = ExerciseLog(
      exercise: exercise.exercise,
      skipped: sets.every((item) => item.skipped),
      deferred: exercise.deferred,
      sets: sets,
    );
    setState(() => draft = draft.copyWith(exercises: exercises));
  }

  List<List<int>> get exerciseBlocks {
    final blocks = <List<int>>[];
    for (var index = 0; index < draft.exercises.length; index++) {
      final group = draft.exercises[index].exercise.supersetGroupId;
      if (group != null &&
          blocks.isNotEmpty &&
          draft.exercises[blocks.last.first].exercise.supersetGroupId ==
              group) {
        blocks.last.add(index);
      } else {
        blocks.add([index]);
      }
    }
    return blocks;
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: allowPop || !dirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _leave),
        title: Text(context.l10n.sessionDetails),
        actions: [
          if (widget.controller != null && !editing)
            IconButton(
              key: const Key('edit-history-session'),
              tooltip: context.l10n.editSession,
              onPressed: () => setState(() => editing = true),
              icon: const Icon(Icons.edit_outlined),
            ),
          if (editing)
            IconButton(
              tooltip: context.l10n.cancel,
              onPressed: () => setState(() {
                draft = original;
                editing = false;
              }),
              icon: const Icon(Icons.close),
            ),
          if (editing && dirty)
            TextButton(
              key: const Key('save-history-session'),
              onPressed: widget.controller!.busy ? null : _save,
              child: Text(context.l10n.save),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Eyebrow(
            editing
                ? context.l10n.editingCompletedSession
                : context.l10n.completedReadOnly,
          ),
          const SizedBox(height: 16),
          Text(
            draft.workoutName,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.historyDetailSummary(
              context.numbers.date(draft.startedAt),
              context.numbers.time(draft.startedAt),
              context.numbers.integer(
                draft.duration(draft.finishedAt!).inMinutes,
              ),
              context.numbers.time(draft.finishedAt!),
            ),
            style: const TextStyle(color: subdued, height: 1.6),
          ),
          for (final block in exerciseBlocks)
            if (draft.exercises[block.first].exercise.supersetGroupId == null)
              ..._exerciseDetails(context, block.first)
            else
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: GlassSurface(
                  strong: true,
                  borderColor: context.tokens.primary.withValues(alpha: .55),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.link_rounded,
                            color: context.tokens.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              draft
                                      .exercises[block.first]
                                      .exercise
                                      .superSetName ??
                                  context.l10n.superset,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Text(
                            context.l10n.superSetMemberCount(
                              context.numbers.integer(block.length),
                            ),
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: context.tokens.muted),
                          ),
                        ],
                      ),
                      for (final index in block) ...[
                        if (index != block.first) const Divider(height: 24),
                        ..._exerciseDetails(context, index, compact: true),
                      ],
                    ],
                  ),
                ),
              ),
          ErrorBanner(widget.controller?.error),
        ],
      ),
    ),
  );

  List<Widget> _exerciseDetails(
    BuildContext context,
    int exerciseIndex, {
    bool compact = false,
  }) {
    final exercise = draft.exercises[exerciseIndex];
    return [
      SizedBox(height: compact ? 16 : 28),
      Text(
        exercise.exercise.name,
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
      ),
      if (exercise.skipped)
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 6),
          child: Text(
            context.l10n.remainingExerciseSkipped,
            style: const TextStyle(color: subdued),
          ),
        ),
      const SizedBox(height: 8),
      for (var setIndex = 0; setIndex < exercise.sets.length; setIndex++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (exercise.exercise.exerciseType ==
                  ExerciseType.setsAndDuration)
                const SizedBox.shrink()
              else
                Text(
                  exercise.exercise.exerciseType == ExerciseType.durationOnly
                      ? context.l10n.totalDuration
                      : context.l10n.setNumber(
                          context.numbers.integer(
                            exercise.sets[setIndex].number,
                          ),
                        ),
                  style: const TextStyle(color: subdued),
                ),
              if (exercise.sets[setIndex].targetDurationSeconds != null)
                InkWell(
                  key: ValueKey('history-set-$exerciseIndex-$setIndex-0'),
                  onTap: !editing
                      ? null
                      : () => _editStage(exerciseIndex, setIndex, 0),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      editing ? 10 : 0,
                      8,
                      editing ? 6 : 0,
                      8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          exercise.sets[setIndex].skipped
                              ? context.l10n.skipped
                              : exercise.exercise.exerciseType ==
                                    ExerciseType.setsAndDuration
                              ? context.l10n.timedSetHistoryLine(
                                  context.numbers.integer(
                                    exercise.sets[setIndex].number,
                                  ),
                                  context.numbers.clock(
                                    exercise
                                        .sets[setIndex]
                                        .actualDurationSeconds!,
                                  ),
                                  context.numbers.clock(
                                    exercise
                                        .sets[setIndex]
                                        .targetDurationSeconds!,
                                  ),
                                  exercise.exercise.exerciseType ==
                                              ExerciseType.setsAndDuration &&
                                          exercise
                                                  .sets[setIndex]
                                                  .actualDurationSeconds! <
                                              exercise
                                                  .sets[setIndex]
                                                  .targetDurationSeconds!
                                      ? context.l10n.earlySuffix
                                      : '',
                                )
                              : context.l10n.timedSetResult(
                                  context.numbers.clock(
                                    exercise
                                        .sets[setIndex]
                                        .actualDurationSeconds!,
                                  ),
                                  context.numbers.clock(
                                    exercise
                                        .sets[setIndex]
                                        .targetDurationSeconds!,
                                  ),
                                  '',
                                ),
                          style: TextStyle(
                            color: exercise.sets[setIndex].skipped
                                ? subdued
                                : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (editing) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.edit_outlined, size: 16),
                        ],
                      ],
                    ),
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (
                      var stageIndex = 0;
                      stageIndex <
                          exercise.sets[setIndex].effectiveStages.length;
                      stageIndex++
                    )
                      InkWell(
                        key: ValueKey(
                          'history-set-$exerciseIndex-$setIndex-$stageIndex',
                        ),
                        onTap: !editing
                            ? null
                            : () => _editStage(
                                exerciseIndex,
                                setIndex,
                                stageIndex,
                              ),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            editing ? 10 : 0,
                            stageIndex == 0 ? 4 : 8,
                            editing ? 6 : 0,
                            4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${stageIndex > 0 ? '↓ ' : ''}${exercise.sets[setIndex].effectiveStages[stageIndex].skipped ? context.l10n.skipped : context.l10n.stageResult(context.numbers.decimal(exercise.sets[setIndex].effectiveStages[stageIndex].weight), context.numbers.integer(exercise.sets[setIndex].effectiveStages[stageIndex].reps))}',
                                style: TextStyle(
                                  color:
                                      exercise
                                          .sets[setIndex]
                                          .effectiveStages[stageIndex]
                                          .skipped
                                      ? subdued
                                      : Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (editing) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.edit_outlined, size: 16),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
    ];
  }
}

class _SetValueEditor extends StatefulWidget {
  const _SetValueEditor({
    required this.initialWeight,
    required this.initialReps,
    required this.initialSkipped,
  });

  final double initialWeight;
  final int initialReps;
  final bool initialSkipped;

  @override
  State<_SetValueEditor> createState() => _SetValueEditorState();
}

class _SetValueEditorState extends State<_SetValueEditor> {
  late double weight = widget.initialWeight;
  late int reps = widget.initialReps;
  late bool skipped = widget.initialSkipped;

  @override
  Widget build(BuildContext context) => GimyPopupScaffold(
    title: context.l10n.editSetValues,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('apply-history-set-values'),
        onPressed: () => Navigator.pop(context, (
          weight: weight,
          reps: reps,
          skipped: skipped,
        )),
        child: Text(context.l10n.done),
      ),
    ],
    child: SizedBox(
      height: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.skipped),
            value: skipped,
            onChanged: (value) => setState(() => skipped = value),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: NumericWheel(
                    key: const Key('history-weight-wheel'),
                    label: context.l10n.weight,
                    suffix: context.l10n.kilogramsShort,
                    initialIndex: (widget.initialWeight * 2).round(),
                    count: 1001,
                    valueLabel: (index) =>
                        context.numbers.decimal(index / 2, fixedOne: true),
                    onChanged: (index) => weight = index / 2,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: NumericWheel(
                    key: const Key('history-reps-wheel'),
                    label: context.l10n.repsLabel,
                    suffix: context.l10n.repetitions,
                    initialIndex: widget.initialReps - 1,
                    count: 100,
                    valueLabel: (index) => context.numbers.integer(index + 1),
                    onChanged: (index) => reps = index + 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _DurationValueEditor extends StatefulWidget {
  const _DurationValueEditor({
    required this.initialSeconds,
    required this.initialSkipped,
  });

  final int initialSeconds;
  final bool initialSkipped;

  @override
  State<_DurationValueEditor> createState() => _DurationValueEditorState();
}

class _DurationValueEditorState extends State<_DurationValueEditor> {
  late int minutes = widget.initialSeconds ~/ 60;
  late int seconds = widget.initialSeconds % 60;
  late bool skipped = widget.initialSkipped;

  @override
  Widget build(BuildContext context) => GimyPopupScaffold(
    title: context.l10n.editActualDuration,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('apply-history-duration'),
        onPressed: () => Navigator.pop(context, (
          seconds: (minutes * 60 + seconds).clamp(0, 86400),
          skipped: skipped,
        )),
        child: Text(context.l10n.done),
      ),
    ],
    child: SizedBox(
      height: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.skipped),
            value: skipped,
            onChanged: (value) => setState(() => skipped = value),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: NumericWheel(
                    key: const Key('history-duration-minutes'),
                    label: context.l10n.minutes,
                    initialIndex: minutes.clamp(0, 1440),
                    count: 1441,
                    valueLabel: context.numbers.integer,
                    onChanged: (value) => minutes = value,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: NumericWheel(
                    key: const Key('history-duration-seconds'),
                    label: context.l10n.seconds,
                    initialIndex: seconds,
                    count: 60,
                    valueLabel: context.numbers.twoDigits,
                    onChanged: (value) => seconds = value,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
