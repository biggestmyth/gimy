import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/widgets.dart';
import 'exercise_editor.dart';

class WorkoutEditor extends StatefulWidget {
  const WorkoutEditor({
    super.key,
    this.initial,
    required this.onSave,
    this.title = 'Edit workout',
    this.saveLabel = 'Save workout',
    this.onBack,
    this.footer,
  });
  final Workout? initial;
  final Future<void> Function(Workout) onSave;
  final String title;
  final String saveLabel;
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
    final exercise = await showDialog<ProgramExercise>(
      context: context,
      builder: (_) => ExerciseEditor(
        initial: index == null ? null : exercises[index],
        groups: {
          for (final e in exercises)
            if (e.supersetGroupId != null)
              e.supersetGroupId!: exercises
                  .where((x) => x.supersetGroupId == e.supersetGroupId)
                  .map((x) => x.name)
                  .join(' + '),
        },
      ),
    );
    if (exercise != null && mounted) {
      setState(() {
        if (index == null) {
          exercises.add(exercise);
        } else {
          exercises[index] = exercise;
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
        error = null;
      });
    }
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    if (exercises.isEmpty) {
      setState(() => error = 'Add at least one exercise.');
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
    return ListTile(
      leading: grouped
          ? Text('${member + 1}', style: const TextStyle(color: accent))
          : ReorderableDragStartListener(
              index: blockIndex,
              child: const Icon(Icons.drag_indicator, color: subdued),
            ),
      title: Text('${index + 1}. ${e.name}'),
      subtitle: Text(
        '${e.sets} sets × ${e.reps} reps · ${numberText(e.weight)} kg${e.dropSetEnabled ? ' · Drop set' : ''}${e.pyramidEnabled ? ' · Pyramid' : ''}',
      ),
      onTap: () => edit(index),
      trailing: PopupMenuButton<String>(
        tooltip: 'Options for ${e.name}',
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
        }),
        itemBuilder: (_) => [
          if (grouped && member > 0)
            const PopupMenuItem(
              value: 'up',
              child: Text('Move up in superset'),
            ),
          if (grouped && member < blocks[blockIndex].length - 1)
            const PopupMenuItem(
              value: 'down',
              child: Text('Move down in superset'),
            ),
          const PopupMenuItem(value: 'delete', child: Text('Delete exercise')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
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
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              child: TextFormField(
                controller: name,
                maxLength: 80,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Workout name',
                  hintText: 'e.g. Leg day',
                ),
                validator: (text) => text == null || text.trim().isEmpty
                    ? 'Enter a workout name.'
                    : null,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Eyebrow('EXERCISES · DRAG TO REORDER'),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: exercises.isEmpty
                  ? const Center(
                      child: Text(
                        'Add your first exercise.',
                        style: TextStyle(color: subdued),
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
                        return Card(
                          key: ValueKey(
                            block.first.supersetGroupId ?? block.first.id,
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
                                    'Superset ${blocks.take(blockIndex + 1).where((b) => b.first.supersetGroupId != null).length}',
                                  ),
                                  subtitle: const Text(
                                    'Exercises run together each round',
                                  ),
                                ),
                              for (
                                var member = 0;
                                member < block.length;
                                member++
                              )
                                exerciseTile(
                                  block[member],
                                  blockIndex,
                                  member,
                                  grouped,
                                ),
                            ],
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
                    label: const Text('Add exercise'),
                  ),
                  ErrorBanner(error),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: saving ? null : save,
                    child: Text(saving ? 'Saving…' : widget.saveLabel),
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
