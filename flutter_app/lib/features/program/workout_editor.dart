import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'exercise_editor.dart';

Future<String?> showWorkoutNamePopup({
  required BuildContext context,
  String initialName = '',
}) => showGimyBottomSheet<String>(
  context: context,
  builder: (_) => _WorkoutNamePopup(initialName: initialName),
);

class _WorkoutNamePopup extends StatefulWidget {
  const _WorkoutNamePopup({required this.initialName});

  final String initialName;

  @override
  State<_WorkoutNamePopup> createState() => _WorkoutNamePopupState();
}

class _WorkoutNamePopupState extends State<_WorkoutNamePopup> {
  late final controller = TextEditingController(text: widget.initialName);
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(context, controller.text.trim());
  }

  @override
  Widget build(BuildContext context) => GimyPopupScaffold(
    title: context.l10n.workoutName,
    subtitle: context.l10n.workoutNameHint,
    maxContentHeight: 150,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('confirm-workout-name'),
        onPressed: submit,
        child: Text(context.l10n.next),
      ),
    ],
    child: Form(
      key: formKey,
      child: TextFormField(
        key: const Key('workout-name-popup-field'),
        controller: controller,
        autofocus: true,
        maxLength: 80,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => submit(),
        decoration: InputDecoration(
          labelText: context.l10n.workoutName,
          hintText: context.l10n.workoutNameHint,
        ),
        validator: (value) => value == null || value.trim().isEmpty
            ? context.l10n.enterWorkoutName
            : null,
      ),
    ),
  );
}

class WorkoutEditor extends StatefulWidget {
  const WorkoutEditor({
    super.key,
    this.initial,
    this.initialName,
    required this.onSave,
    this.title,
    this.saveLabel,
    this.onBack,
    this.footer,
  });
  final Workout? initial;
  final String? initialName;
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
  late final name = TextEditingController(
    text: widget.initial?.name ?? widget.initialName ?? '',
  );
  late final exercises = <ProgramExercise>[...?widget.initial?.exercises];
  final formKey = GlobalKey<FormState>();
  final nameFocus = FocusNode();
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    nameFocus.addListener(_keepNameVisible);
  }

  void _keepNameVisible() {
    if (!nameFocus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fieldContext = nameFocus.context;
      if (!mounted || fieldContext == null) return;
      Scrollable.ensureVisible(
        fieldContext,
        alignment: .08,
        duration: gimyMotion(context),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    nameFocus.removeListener(_keepNameVisible);
    name.dispose();
    nameFocus.dispose();
    super.dispose();
  }

  Future<void> edit([int? index]) async {
    final editingGroup = index == null
        ? const <ProgramExercise>[]
        : exercises[index].supersetGroupId == null
        ? <ProgramExercise>[exercises[index]]
        : exercises
              .where(
                (exercise) =>
                    exercise.supersetGroupId ==
                    exercises[index].supersetGroupId,
              )
              .toList(growable: false);
    final result = await showGimyBottomSheet<Object>(
      context: context,
      builder: (_) => ExerciseEditor(
        initial: editingGroup.firstOrNull,
        initialGroup: editingGroup,
      ),
    );
    if (result != null && mounted) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        if (result is ExerciseGroupResult) {
          if (index == null) {
            exercises.addAll(result.exercises);
          } else {
            final ids = editingGroup.map((exercise) => exercise.id).toSet();
            final insertAt = exercises.indexWhere(
              (exercise) => ids.contains(exercise.id),
            );
            exercises.removeWhere((exercise) => ids.contains(exercise.id));
            exercises.insertAll(insertAt, result.exercises);
          }
        } else if (result is ProgramExercise) {
          if (index == null) {
            exercises.add(result);
          } else {
            exercises[index] = result;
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

  Future<void> exerciseAction({
    required ProgramExercise exercise,
    required int index,
    required int blockIndex,
    required int member,
    required List<List<ProgramExercise>> blocks,
  }) async {
    final grouped = exercise.supersetGroupId != null;
    final action = await showGimyBottomSheet<String>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.exerciseOptions(exercise.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: Text(context.l10n.cancel),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (grouped && member > 0)
              ListTile(
                leading: const Icon(Icons.arrow_upward_rounded),
                title: Text(context.l10n.moveUpSuperset),
                onTap: () => Navigator.pop(sheetContext, 'up'),
              ),
            if (grouped && member < blocks[blockIndex].length - 1)
              ListTile(
                leading: const Icon(Icons.arrow_downward_rounded),
                title: Text(context.l10n.moveDownSuperset),
                onTap: () => Navigator.pop(sheetContext, 'down'),
              ),
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: sheetContext.tokens.danger,
              ),
              title: Text(context.l10n.deleteExercise),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    setState(() {
      if (action == 'delete') exercises.removeAt(index);
      if (action == 'up') {
        exercises.insert(index - 1, exercises.removeAt(index));
      }
      if (action == 'down') {
        exercises.insert(index + 1, exercises.removeAt(index));
      }
      normalizeGroups();
    });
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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.editExercise,
            onPressed: () => edit(index),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.exerciseOptions(e.name),
            onPressed: () => exerciseAction(
              exercise: e,
              index: index,
              blockIndex: blockIndex,
              member: member,
              blocks: blocks,
            ),
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ],
      ),
    );
  }

  Widget _nameSection() => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 20),
    child: FormSectionCard(
      title: context.l10n.workoutName,
      icon: Icons.edit_note_rounded,
      child: TextFormField(
        key: const Key('workout-name-field'),
        controller: name,
        focusNode: nameFocus,
        autofocus: widget.initial == null,
        maxLength: 80,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => save(),
        decoration: InputDecoration(
          labelText: context.l10n.workoutName,
          hintText: context.l10n.workoutNameHint,
          suffixIcon: IconButton(
            key: const Key('edit-workout-name'),
            tooltip: context.l10n.editField(context.l10n.workoutName),
            onPressed: nameFocus.requestFocus,
            icon: const Icon(Icons.edit_outlined),
          ),
        ),
        validator: (text) => text == null || text.trim().isEmpty
            ? context.l10n.enterWorkoutName
            : null,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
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
              _nameSection(),
              if (keyboardOpen)
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            24,
                            0,
                            24,
                            24,
                          ),
                          child: OutlinedButton.icon(
                            onPressed: saving ? null : () => edit(),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(context.l10n.addExercise),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            24,
                            0,
                            24,
                            24,
                          ),
                          child: Column(
                            children: [
                              ErrorBanner(error),
                              FilledButton.icon(
                                onPressed: saving ? null : save,
                                icon: saving
                                    ? const SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.check_rounded),
                                label: Text(
                                  saving
                                      ? context.l10n.saving
                                      : widget.saveLabel ??
                                            context.l10n.saveWorkout,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (!keyboardOpen) ...[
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
                              padding: const EdgeInsetsDirectional.only(
                                bottom: 12,
                              ),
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
                                            child: const Icon(
                                              Icons.drag_indicator,
                                            ),
                                          ),
                                          title: Text(
                                            block.first.superSetName ??
                                                context.l10n.supersetNumber(
                                                  context.numbers.integer(
                                                    blocks
                                                        .take(blockIndex + 1)
                                                        .where(
                                                          (b) =>
                                                              b
                                                                  .first
                                                                  .superSetId !=
                                                              null,
                                                        )
                                                        .length,
                                                  ),
                                                ),
                                          ),
                                          subtitle: Text(
                                            context.l10n.superSetMemberCount(
                                              context.numbers.integer(
                                                block.length,
                                              ),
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
                        icon: const Icon(Icons.add_rounded),
                        label: Text(context.l10n.addExercise),
                      ),
                      ErrorBanner(error),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: saving
                                  ? null
                                  : (widget.onBack ??
                                        () => Navigator.maybePop(context)),
                              icon: const Icon(Icons.close_rounded),
                              label: Text(context.l10n.cancel),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: saving ? null : save,
                              icon: saving
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.check_rounded),
                              label: Text(
                                saving
                                    ? context.l10n.saving
                                    : widget.saveLabel ??
                                          context.l10n.saveWorkout,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (widget.footer != null) widget.footer!,
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
