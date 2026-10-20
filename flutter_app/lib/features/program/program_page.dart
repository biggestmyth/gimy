import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/localization.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'workout_editor.dart';

class ProgramPage extends StatefulWidget {
  const ProgramPage({super.key, required this.controller});
  final GimyController controller;
  @override
  State<ProgramPage> createState() => _ProgramPageState();
}

class _ProgramPageState extends State<ProgramPage> {
  late final workouts = [...widget.controller.state.workouts];
  bool saving = false;
  Future<void> edit([int? index]) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (editorContext) => WorkoutEditor(
        initial: index == null ? null : workouts[index],
        title: index == null
            ? context.l10n.newWorkout
            : context.l10n.editWorkout,
        onSave: (workout) async {
          setState(() {
            if (index == null) {
              workouts.add(workout);
            } else {
              workouts[index] = workout;
            }
          });
          Navigator.pop(editorContext);
        },
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.trainingProgram)),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.programReorderHint,
              style: const TextStyle(color: subdued, height: 1.5),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: workouts.length,
              onReorderItem: (oldIndex, newIndex) => setState(
                () => workouts.insert(newIndex, workouts.removeAt(oldIndex)),
              ),
              itemBuilder: (_, index) {
                final workout = workouts[index];
                return ListTile(
                  key: ValueKey(workout.id),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  leading: ReorderableDragStartListener(
                    index: index,
                    child: const SizedBox(
                      width: 32,
                      height: 48,
                      child: Icon(Icons.drag_indicator),
                    ),
                  ),
                  title: Text(
                    context.l10n.orderedName(
                      context.numbers.integer(index + 1),
                      workout.name,
                    ),
                  ),
                  subtitle: Text(
                    context.l10n.exerciseCount(
                      context.numbers.integer(workout.exercises.length),
                    ),
                  ),
                  onTap: () => edit(index),
                  trailing: IconButton(
                    tooltip: context.l10n.deleteWorkout(workout.name),
                    onPressed: workouts.length <= 1
                        ? null
                        : () => setState(() => workouts.removeAt(index)),
                    icon: const Icon(Icons.remove_circle_outline),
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
                  label: Text(context.l10n.addWorkout),
                ),
                const SizedBox(height: 12),
                ErrorBanner(widget.controller.error),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setState(() => saving = true);
                          final success = await widget.controller.saveProgram(
                            workouts,
                          );
                          if (!context.mounted) return;
                          if (success) {
                            Navigator.pop(context);
                          } else {
                            setState(() => saving = false);
                          }
                        },
                  child: Text(
                    saving ? context.l10n.saving : context.l10n.saveProgram,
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
