import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/backup.dart';
import '../../core/backup_files.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.controller});

  final GimyController controller;
  static const _files = BackupFileService();

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _backupError(BuildContext context, Object error) {
    if (error is BackupException) {
      return switch (error.code) {
        'newerVersion' => context.l10n.backupNewerVersion,
        'duplicates' => context.l10n.backupDuplicateIds,
        'tooLarge' => context.l10n.backupTooLarge,
        'activeSession' => context.l10n.finishActiveToImport,
        _ => context.l10n.backupInvalid,
      };
    }
    return context.l10n.backupFileError;
  }

  Future<void> _export(BuildContext context) async {
    try {
      final date = DateTime.now().toIso8601String().split('T').first;
      final saved = await _files.saveJson(
        fileName: 'gimy-backup-$date.json',
        contents: controller.createBackup(),
      );
      if (saved && context.mounted) {
        _message(context, context.l10n.backupExported);
      }
    } catch (error) {
      if (context.mounted) _message(context, _backupError(context, error));
    }
  }

  Future<void> _import(BuildContext context) async {
    if (controller.state.draft != null) {
      _message(context, context.l10n.finishActiveToImport);
      return;
    }
    try {
      final source = await _files.pickJson();
      if (source == null || !context.mounted) return;
      final preview = decodeBackup(source);
      final mode = await showDialog<ImportMode>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(context.l10n.importBackupTitle),
          content: Text(
            context.l10n.importBackupPreview(
              context.numbers.integer(preview.workouts.length),
              context.numbers.integer(preview.history.length),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              key: const Key('merge-backup'),
              onPressed: () => Navigator.pop(dialogContext, ImportMode.merge),
              child: Text(context.l10n.mergeBackup),
            ),
            FilledButton(
              key: const Key('replace-backup'),
              onPressed: () => Navigator.pop(dialogContext, ImportMode.replace),
              child: Text(context.l10n.replaceBackup),
            ),
          ],
        ),
      );
      if (mode == null || !context.mounted) return;
      if (mode == ImportMode.replace) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(context.l10n.replaceBackupTitle),
            content: Text(context.l10n.replaceBackupBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                key: const Key('confirm-replace-backup'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(context.l10n.replaceBackup),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
        await _files.writeSafetyBackup(controller.createBackup());
      }
      final result = await controller.importBackup(source, mode);
      if (context.mounted) {
        _message(
          context,
          context.l10n.backupImported(
            context.numbers.integer(result.workoutsAdded),
            context.numbers.integer(result.sessionsAdded),
            context.numbers.integer(result.skipped),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) _message(context, _backupError(context, error));
    }
  }

  Future<void> _delete(BuildContext context, WorkoutSession session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteSessionTitle),
        content: Text(
          context.l10n.deleteSessionBody(
            session.workoutName,
            context.numbers.date(session.startedAt),
          ),
        ),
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
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.5,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      key: const Key('backup-menu'),
                      enabled: !controller.busy,
                      tooltip: context.l10n.backupActions,
                      onSelected: (value) {
                        if (value == 'export') _export(context);
                        if (value == 'import') _import(context);
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'export',
                          child: ListTile(
                            leading: const Icon(Icons.file_upload_outlined),
                            title: Text(context.l10n.exportBackup),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        PopupMenuItem(
                          value: 'import',
                          enabled: controller.state.draft == null,
                          child: ListTile(
                            leading: const Icon(Icons.file_download_outlined),
                            title: Text(context.l10n.importBackup),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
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
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  context.l10n.historyEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: subdued, height: 1.6),
                ),
              ),
            ),
          ),
        SliverList.builder(
          itemCount: sessions.length,
          itemBuilder: (context, index) {
            final session = sessions[index];
            return ListTile(
              contentPadding: const EdgeInsetsDirectional.fromSTEB(
                24,
                10,
                12,
                10,
              ),
              title: Text(
                session.workoutName,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 19,
                ),
              ),
              subtitle: Text(
                context.l10n.historySummary(
                  context.numbers.date(session.startedAt),
                  context.numbers.time(session.startedAt),
                  context.numbers.integer(
                    session.duration(session.finishedAt!).inMinutes,
                  ),
                  context.numbers.integer(session.completedSets),
                ),
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                key: ValueKey('session-menu-${session.id}'),
                enabled: !controller.busy,
                tooltip: context.l10n.sessionActions,
                onSelected: (value) {
                  if (value == 'delete') _delete(context, session);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete_outline),
                        const SizedBox(width: 12),
                        Text(context.l10n.deleteSession),
                      ],
                    ),
                  ),
                ],
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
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
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(context.l10n.discardChangesTitle),
          content: Text(context.l10n.discardChangesBody),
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
      final actual = await showModalBottomSheet<int>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _DurationValueEditor(
          initialSeconds: set.actualDurationSeconds ?? 0,
        ),
      );
      if (actual == null || !mounted) return;
      final exercises = [...draft.exercises];
      final exercise = exercises[exerciseIndex];
      final sets = [...exercise.sets];
      sets[setIndex] = SetLog(
        number: set.number,
        weight: set.weight,
        reps: set.reps,
        skipped: set.skipped,
        completedAt: set.completedAt,
        stages: set.stages,
        targetDurationSeconds: set.targetDurationSeconds,
        actualDurationSeconds: actual,
      );
      exercises[exerciseIndex] = ExerciseLog(
        exercise: exercise.exercise,
        skipped: exercise.skipped,
        sets: sets,
      );
      setState(() => draft = draft.copyWith(exercises: exercises));
      return;
    }
    final stage = set.effectiveStages[stageIndex];
    final value = await showModalBottomSheet<({double weight, int reps})>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) =>
          _SetValueEditor(initialWeight: stage.weight, initialReps: stage.reps),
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
        skipped: set.skipped,
        completedAt: set.completedAt,
      );
    } else {
      final stages = [...set.stages];
      final old = stages[stageIndex];
      stages[stageIndex] = StageLog(
        number: old.number,
        weight: value.weight,
        reps: value.reps,
        skipped: old.skipped,
        completedAt: old.completedAt,
      );
      sets[setIndex] = SetLog(
        number: set.number,
        weight: stages.first.weight,
        reps: stages.first.reps,
        skipped: set.skipped,
        completedAt: set.completedAt,
        stages: stages,
      );
    }
    exercises[exerciseIndex] = ExerciseLog(
      exercise: exercise.exercise,
      skipped: exercise.skipped,
      sets: sets,
    );
    setState(() => draft = draft.copyWith(exercises: exercises));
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
          for (var index = 0; index < draft.exercises.length; index++) ...[
            if (draft.exercises[index].exercise.supersetGroupId != null &&
                (index == 0 ||
                    draft.exercises[index - 1].exercise.supersetGroupId !=
                        draft.exercises[index].exercise.supersetGroupId)) ...[
              const SizedBox(height: 28),
              const Divider(color: accent),
              Eyebrow(
                draft.exercises[index].exercise.superSetName ??
                    context.l10n.superset,
              ),
            ],
            ..._exerciseDetails(context, index),
            if (draft.exercises[index].exercise.supersetGroupId != null &&
                (index == draft.exercises.length - 1 ||
                    draft.exercises[index + 1].exercise.supersetGroupId !=
                        draft.exercises[index].exercise.supersetGroupId))
              const Divider(color: accent, height: 28),
          ],
          ErrorBanner(widget.controller?.error),
        ],
      ),
    ),
  );

  List<Widget> _exerciseDetails(BuildContext context, int exerciseIndex) {
    final exercise = draft.exercises[exerciseIndex];
    return [
      const SizedBox(height: 28),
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
                  onTap: !editing || exercise.sets[setIndex].skipped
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
                        if (editing && !exercise.sets[setIndex].skipped) ...[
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
                        onTap:
                            !editing ||
                                exercise
                                    .sets[setIndex]
                                    .effectiveStages[stageIndex]
                                    .skipped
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
                              if (editing &&
                                  !exercise
                                      .sets[setIndex]
                                      .effectiveStages[stageIndex]
                                      .skipped) ...[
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
  });

  final double initialWeight;
  final int initialReps;

  @override
  State<_SetValueEditor> createState() => _SetValueEditorState();
}

class _SetValueEditorState extends State<_SetValueEditor> {
  late double weight = widget.initialWeight;
  late int reps = widget.initialReps;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: 480,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.editSetValues,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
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
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('apply-history-set-values'),
              onPressed: () =>
                  Navigator.pop(context, (weight: weight, reps: reps)),
              child: Text(context.l10n.done),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DurationValueEditor extends StatefulWidget {
  const _DurationValueEditor({required this.initialSeconds});

  final int initialSeconds;

  @override
  State<_DurationValueEditor> createState() => _DurationValueEditorState();
}

class _DurationValueEditorState extends State<_DurationValueEditor> {
  late int minutes = widget.initialSeconds ~/ 60;
  late int seconds = widget.initialSeconds % 60;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: 480,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.editActualDuration,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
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
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('apply-history-duration'),
              onPressed: () => Navigator.pop(context, minutes * 60 + seconds),
              child: Text(context.l10n.done),
            ),
          ],
        ),
      ),
    ),
  );
}
