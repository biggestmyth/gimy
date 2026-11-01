import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/backup.dart';
import '../../core/backup_transfer.dart';
import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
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
  late var initialWorkouts = immutableProgramSnapshot(
    widget.controller.state.workouts,
  );
  late final workouts = [...initialWorkouts];
  bool saving = false;
  bool allowPop = false;

  bool get dirty => !programsEqual(initialWorkouts, workouts);

  Future<bool> confirmDiscard() async =>
      await showGimyBottomSheet<bool>(
        context: context,
        builder: (sheetContext) => GimyPopupScaffold(
          title: context.l10n.discardChangesTitle,
          subtitle: context.l10n.discardChangesBody,
          maxContentHeight: 1,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(sheetContext, false),
              child: Text(context.l10n.keepEditing),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(sheetContext, true),
              child: Text(context.l10n.discard),
            ),
          ],
          child: const SizedBox.shrink(),
        ),
      ) ??
      false;

  Future<void> handleBlockedPop() async {
    if (saving || !dirty || !await confirmDiscard() || !mounted) return;
    setState(() => allowPop = true);
    Navigator.pop(context);
  }

  Future<void> edit([int? index]) async {
    var saved = false;
    await Navigator.push(
      context,
      GimyPageRoute(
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
            saved = true;
            Navigator.pop(editorContext);
          },
        ),
      ),
    );
    if (saved && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.workoutSaved)));
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: allowPop || !dirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) handleBlockedPop();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.trainingProgram),
        actions: [
          IconButton(
            key: const Key('program-transfer'),
            tooltip: context.l10n.transferData,
            onPressed: saving || dirty || widget.controller.busy
                ? null
                : () =>
                      BackupTransferFlow(controller: widget.controller)
                          .showActions(
                            context,
                            scope: BackupScope.plan,
                            exportState: LocalState(
                              workouts: workouts,
                              settings: widget.controller.state.settings,
                              history: widget.controller.state.history,
                            ),
                            onImported: () {
                              if (!mounted) return;
                              setState(() {
                                initialWorkouts = immutableProgramSnapshot(
                                  widget.controller.state.workouts,
                                );
                                workouts
                                  ..clear()
                                  ..addAll(initialWorkouts);
                              });
                            },
                          ),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-workout-fab'),
        onPressed: saving ? null : () => edit(),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.addWorkout),
      ),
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
              child: workouts.isEmpty
                  ? AppEmptyState(
                      icon: Icons.fitness_center_rounded,
                      title: context.l10n.programEmptyTitle,
                      body: context.l10n.programEmptyBody,
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.only(bottom: 112),
                      itemCount: workouts.length,
                      onReorderItem: (oldIndex, newIndex) => setState(
                        () => workouts.insert(
                          newIndex,
                          workouts.removeAt(oldIndex),
                        ),
                      ),
                      itemBuilder: (_, index) {
                        final workout = workouts[index];
                        return Padding(
                          key: ValueKey(workout.id),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            20,
                            0,
                            20,
                            12,
                          ),
                          child: GlassSurface(
                            strong: true,
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsetsDirectional.fromSTEB(
                                    12,
                                    8,
                                    8,
                                    8,
                                  ),
                              leading: ReorderableDragStartListener(
                                index: index,
                                child: const SizedBox(
                                  width: 32,
                                  height: 48,
                                  child: Icon(Icons.drag_indicator_rounded),
                                ),
                              ),
                              title: Text(
                                context.l10n.orderedName(
                                  context.numbers.integer(index + 1),
                                  workout.name,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                context.l10n.exerciseCount(
                                  context.numbers.integer(
                                    workout.exercises.length,
                                  ),
                                ),
                              ),
                              onTap: () => edit(index),
                              trailing: IconButton(
                                tooltip: context.l10n.deleteWorkout(
                                  workout.name,
                                ),
                                onPressed: workouts.length <= 1
                                    ? null
                                    : () => setState(
                                        () => workouts.removeAt(index),
                                      ),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AnimatedSwitcher(
        duration: interfaceMotion(context, 180),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
        child: dirty
            ? SafeArea(
                key: const Key('save-program-bar'),
                top: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
                  child: GlassSurface(
                    strong: true,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ErrorBanner(widget.controller.error),
                        FilledButton.icon(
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
                                : context.l10n.saveProgram,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : const SizedBox(key: Key('save-program-placeholder')),
      ),
    ),
  );
}
