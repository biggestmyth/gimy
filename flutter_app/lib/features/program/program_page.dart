import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/localization.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'program_comparison.dart';
import 'workout_editor.dart';

class ProgramPage extends StatefulWidget {
  const ProgramPage({super.key, required this.controller});
  final GimyController controller;
  @override
  State<ProgramPage> createState() => _ProgramPageState();
}

class _ProgramPageState extends State<ProgramPage> {
  late final initialWorkouts = immutableProgramSnapshot(
    widget.controller.state.workouts,
  );
  late final workouts = [...initialWorkouts];
  bool saving = false;
  bool allowPop = false;

  bool get dirty => !programsEqual(initialWorkouts, workouts);

  Future<bool> confirmDiscard() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.discardChangesTitle),
          content: Text(context.l10n.discardChangesBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.keepEditing),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.discard),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> handleBlockedPop() async {
    if (saving || !dirty || !await confirmDiscard() || !mounted) return;
    setState(() => allowPop = true);
    Navigator.pop(context);
  }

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
  Widget build(BuildContext context) => PopScope<void>(
    canPop: allowPop || !dirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) handleBlockedPop();
    },
    child: Scaffold(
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
                  SizedBox(
                    height: 58,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .12),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: dirty
                          ? FilledButton(
                              key: const Key('save-program'),
                              onPressed: saving
                                  ? null
                                  : () async {
                                      setState(() => saving = true);
                                      final success = await widget.controller
                                          .saveProgram(workouts);
                                      if (!context.mounted) return;
                                      if (success) {
                                        setState(() => allowPop = true);
                                        Navigator.pop(context);
                                      } else {
                                        setState(() => saving = false);
                                      }
                                    },
                              child: Text(
                                saving
                                    ? context.l10n.saving
                                    : context.l10n.saveProgram,
                              ),
                            )
                          : const SizedBox(
                              key: Key('save-program-placeholder'),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
