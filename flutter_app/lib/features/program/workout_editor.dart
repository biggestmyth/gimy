import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'exercise_editor.dart';

class WorkoutEditor extends StatefulWidget {
  const WorkoutEditor({
    super.key,
    this.initial,
    required this.onSave,
    this.title,
    this.saveLabel,
    this.onBack,
    this.footer,
  });
  final Workout? initial;
  final Future<void> Function(Workout) onSave;
  final String? title;
  final String? saveLabel;
  final VoidCallback? onBack;
  final Widget? footer;
  @override
  State<WorkoutEditor> createState() => _WorkoutEditorState();
}

class _WorkoutEditorState extends State<WorkoutEditor> {
  late final id = widget.initial?.id ?? newId();
  late final name = TextEditingController(text: widget.initial?.name ?? '');
  late final exercises = <ProgramExercise>[...?widget.initial?.exercises];
  final formKey = GlobalKey<FormState>();
  bool saving = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> edit([int? index]) async {
    final result = await showDialog<Object>(
      context: context,
      builder: (_) =>
          ExerciseEditor(initial: index == null ? null : exercises[index]),
    );
    if (result != null && mounted) {
      setState(() {
        if (result is ExerciseGroupResult && index == null) {
          exercises.addAll(result.exercises);
        } else if (result is ProgramExercise) {
          if (index == null) {
            exercises.add(result);
          } else {
            final oldGroup = exercises[index].superSetId;
            exercises[index] = result;
            if (oldGroup != null && result.superSetId == oldGroup) {
              for (var member = 0; member < exercises.length; member++) {
                if (exercises[member].superSetId == oldGroup) {
                  exercises[member] = exercises[member].copyWith(
                    superSetName: result.superSetName,
                  );
                }
              }
            }
          }
        }
        // Collect every group at its first position after membership changes.
        final ordered = <ProgramExercise>[];
        final seen = <String>{};
        for (final e in exercises) {
          final group = e.supersetGroupId;
          if (group == null) {
            ordered.add(e);
          } else if (seen.add(group)) {
            ordered.addAll(exercises.where((x) => x.supersetGroupId == group));
          }
        }
        exercises
          ..clear()
          ..addAll(ordered);
        normalizeGroups();
        error = null;
      });
    }
  }

  void normalizeGroups() {
    final normalized = normalizeSuperSetMembership(exercises);
    exercises
      ..clear()
      ..addAll(normalized);
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    if (exercises.isEmpty) {
      setState(() => error = context.l10n.addAtLeastOneExercise);
      return;
    }
    if (saving) return;
    setState(() => saving = true);
    try {
      await widget.onSave(
        Workout(
          id: id,
          name: name.text.trim(),
          exercises: List.unmodifiable(exercises),
        ),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  List<List<ProgramExercise>> get blocks {
    final result = <List<ProgramExercise>>[];
    for (final e in exercises) {
      if (e.supersetGroupId != null &&
          result.isNotEmpty &&
          result.last.first.supersetGroupId == e.supersetGroupId) {
        result.last.add(e);
      } else {
        result.add([e]);
      }
    }
    return result;
  }

  Widget exerciseTile(
    ProgramExercise e,
    int blockIndex,
    int member,
    bool grouped,
  ) {
    final index = exercises.indexOf(e);
    final l10n = context.l10n;
    final numbers = context.numbers;
    final options =
        '${e.dropSetEnabled ? l10n.dropSetSuffix : ''}${e.pyramidEnabled ? l10n.pyramidSuffix : ''}';
    return ListTile(
      leading: grouped
          ? Text(
              numbers.integer(member + 1),
              style: const TextStyle(color: accent),
            )
          : ReorderableDragStartListener(
              index: blockIndex,
              child: const Icon(Icons.drag_indicator, color: subdued),
            ),
      title: Text(l10n.orderedName(numbers.integer(index + 1), e.name)),
      subtitle: Text(switch (e.exerciseType) {
        ExerciseType.standard => l10n.setsRepsWeight(
          numbers.integer(e.sets),
          numbers.integer(e.reps),
          numbers.decimal(e.weight),
          options,
        ),
        ExerciseType.setsAndDuration => l10n.setsDurationSummary(
          numbers.integer(e.sets),
          numbers.clock(e.defaultDurationSeconds!),
        ),
        ExerciseType.durationOnly => l10n.totalDurationSummary(
          numbers.clock(e.defaultDurationSeconds!),
        ),
      }),
      onTap: () => edit(index),
      trailing: PopupMenuButton<String>(
        tooltip: l10n.exerciseOptions(e.name),
        onSelected: (action) => setState(() {
          if (action == 'delete') {
            exercises.removeAt(index);
          }
          if (action == 'up') {
            exercises.insert(index - 1, exercises.removeAt(index));
          }
          if (action == 'down') {
            exercises.insert(index + 1, exercises.removeAt(index));
          }
          normalizeGroups();
        }),
        itemBuilder: (_) => [
          if (grouped && member > 0)
            PopupMenuItem(value: 'up', child: Text(l10n.moveUpSuperset)),
          if (grouped && member < blocks[blockIndex].length - 1)
            PopupMenuItem(value: 'down', child: Text(l10n.moveDownSuperset)),
          PopupMenuItem(value: 'delete', child: Text(l10n.deleteExercise)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title ?? context.l10n.editWorkout),
      leading: widget.onBack == null
          ? null
          : IconButton(
              onPressed: saving ? null : widget.onBack,
              icon: const Icon(Icons.arrow_back),
            ),
    ),
    body: SafeArea(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 20),
              child: TextFormField(
                controller: name,
                maxLength: 80,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: context.l10n.workoutName,
                  hintText: context.l10n.workoutNameHint,
                ),
                validator: (text) => text == null || text.trim().isEmpty
                    ? context.l10n.enterWorkoutName
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Eyebrow(context.l10n.exercisesDrag),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: exercises.isEmpty
                  ? Center(
                      child: Text(
                        context.l10n.addFirstExercise,
                        style: const TextStyle(color: subdued),
                      ),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: blocks.length,
                      onReorderItem: (oldIndex, newIndex) => setState(() {
                        final reordered = blocks;
                        reordered.insert(
                          newIndex,
                          reordered.removeAt(oldIndex),
                        );
                        exercises
                          ..clear()
                          ..addAll(reordered.expand((b) => b));
                      }),
                      itemBuilder: (_, blockIndex) {
                        final block = blocks[blockIndex];
                        final grouped = block.first.supersetGroupId != null;
                        return Padding(
                          key: ValueKey(
                            block.first.supersetGroupId ?? block.first.id,
                          ),
                          padding: const EdgeInsetsDirectional.only(bottom: 12),
                          child: Container(
                            margin: EdgeInsetsDirectional.only(
                              start: grouped ? 8 : 0,
                            ),
                            decoration: grouped
                                ? const BoxDecoration(
                                    border: BorderDirectional(
                                      start: BorderSide(
                                        color: accent,
                                        width: 3,
                                      ),
                                    ),
                                  )
                                : null,
                            child: Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outlineVariant,
                                ),
                              ),
                              child: Column(
                                children: [
                                  if (grouped)
                                    ListTile(
                                      leading: ReorderableDragStartListener(
                                        index: blockIndex,
                                        child: const Icon(Icons.drag_indicator),
                                      ),
                                      title: Text(
                                        block.first.superSetName ??
                                            context.l10n.supersetNumber(
                                              context.numbers.integer(
                                                blocks
                                                    .take(blockIndex + 1)
                                                    .where(
                                                      (b) =>
                                                          b.first.superSetId !=
                                                          null,
                                                    )
                                                    .length,
                                              ),
                                            ),
                                      ),
                                      subtitle: Text(
                                        context.l10n.superSetMemberCount(
                                          context.numbers.integer(block.length),
                                        ),
                                      ),
                                    ),
                                  for (
                                    var member = 0;
                                    member < block.length;
                                    member++
                                  ) ...[
                                    if (member > 0 || grouped)
                                      Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outlineVariant,
                                      ),
                                    exerciseTile(
                                      block[member],
                                      blockIndex,
                                      member,
                                      grouped,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: saving ? null : () => edit(),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.addExercise),
                  ),
                  ErrorBanner(error),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: saving ? null : save,
                    child: Text(
                      saving
                          ? context.l10n.saving
                          : widget.saveLabel ?? context.l10n.saveWorkout,
                    ),
                  ),
                  if (widget.footer != null) widget.footer!,
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
