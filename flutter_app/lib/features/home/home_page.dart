import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../program/program_page.dart';
import '../workout_session/session_page.dart';

class HomeTourTargets {
  HomeTourTargets()
    : nextWorkout = GlobalKey(),
      startWorkout = GlobalKey(),
      skipWorkout = GlobalKey(),
      chooseWorkout = GlobalKey();

  final GlobalKey nextWorkout;
  final GlobalKey startWorkout;
  final GlobalKey skipWorkout;
  final GlobalKey chooseWorkout;
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller, this.tourTargets});
  final GimyController controller;
  final HomeTourTargets? tourTargets;
  Future<void> open(BuildContext context) => Navigator.push(
    context,
    GimyPageRoute(
      settings: const RouteSettings(name: activeSessionRouteName),
      builder: (_) => SessionPage(controller: controller),
    ),
  );
  Future<void> start(
    BuildContext context,
    Workout workout,
    bool follows,
  ) async {
    if (await controller.start(workout, followsRotation: follows) &&
        context.mounted) {
      await open(context);
    }
  }

  Future<void> choose(BuildContext context) async {
    final l10n = context.l10n;
    final numbers = context.numbers;
    final selected = await showGimyBottomSheet<Workout>(
      context: context,
      builder: (sheet) => GimyPopupScaffold(
        title: l10n.chooseWorkout,
        subtitle: l10n.chooseWorkoutHint,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheet),
            child: Text(l10n.cancel),
          ),
        ],
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final workout in controller.state.workouts)
              ListTile(
                title: Text(workout.name),
                subtitle: Text(
                  l10n.exerciseCount(numbers.integer(workout.exercises.length)),
                ),
                onTap: () => Navigator.pop(sheet, workout),
              ),
          ],
        ),
      ),
    );
    if (selected != null && context.mounted) {
      await start(context, selected, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final numbers = context.numbers;
    final draft = controller.state.draft;
    final next = controller.suggested;
    if (draft == null && next == null) {
      return _EmptyActiveProgram(controller: controller);
    }
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.brandName,
                      style: TextStyle(
                        color: context.tokens.primary,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      l10n.sessionCount(
                        numbers.integer(controller.state.history.length),
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                GlassSurface(
                  key: tourTargets?.nextWorkout,
                  strong: true,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(
                        draft == null
                            ? l10n.nextWorkout
                            : draft.readyToFinish
                            ? l10n.readyToSave
                            : l10n.workoutInProgress,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        draft?.workoutName ?? next!.name,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontSize: 40, height: 1.06),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        draft == null
                            ? l10n.workoutExerciseSetCount(
                                numbers.integer(next!.exercises.length),
                                numbers.integer(
                                  next.exercises.fold<int>(
                                    0,
                                    (n, e) => n + e.sets,
                                  ),
                                ),
                              )
                            : l10n.setsRecorded(
                                numbers.integer(draft.completedSets),
                              ),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: context.tokens.muted),
                      ),
                      const SizedBox(height: 36),
                      for (
                        var i = 0;
                        i <
                            (draft == null
                                ? next!.exercises.length
                                : draft.exercises.length);
                        i++
                      )
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 30,
                                child: Text(
                                  numbers.twoDigits(i + 1),
                                  style: TextStyle(
                                    color: context.tokens.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  draft == null
                                      ? next!.exercises[i].name
                                      : draft.exercises[i].exercise.name,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    ErrorBanner(controller.error),
                    KeyedSubtree(
                      key: tourTargets?.startWorkout,
                      child: FilledButton(
                        key: const Key('start-workout'),
                        onPressed: controller.busy
                            ? null
                            : () => draft != null
                                  ? open(context)
                                  : start(context, next!, true),
                        child: Text(
                          draft != null
                              ? draft.readyToFinish
                                    ? l10n.reviewAndSaveWorkout
                                    : l10n.resumeWorkout
                              : l10n.startWorkout,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (draft == null)
                      Row(
                        children: [
                          Expanded(
                            child: KeyedSubtree(
                              key: tourTargets?.skipWorkout,
                              child: TextButton(
                                onPressed: controller.busy
                                    ? null
                                    : controller.skipSuggested,
                                child: Text(l10n.skipWorkout),
                              ),
                            ),
                          ),
                          Expanded(
                            child: KeyedSubtree(
                              key: tourTargets?.chooseWorkout,
                              child: TextButton(
                                onPressed: controller.busy
                                    ? null
                                    : () => choose(context),
                                child: Text(l10n.chooseAnother),
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        controller.state.workouts.length,
                        (index) => Container(
                          width:
                              index ==
                                  controller.state.settings.nextWorkoutIndex
                              ? 22
                              : 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color:
                                index ==
                                    controller.state.settings.nextWorkoutIndex
                                ? accent
                                : panel,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyActiveProgram extends StatelessWidget {
  const _EmptyActiveProgram({required this.controller});

  final GimyController controller;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GlassSurface(
                key: const Key('empty-active-program'),
                strong: true,
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(
                      Icons.fitness_center_rounded,
                      size: 48,
                      color: context.tokens.primary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      context.l10n.emptyActiveProgramTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.state.activeProgram.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: context.tokens.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.emptyActiveProgramBody,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.tokens.muted, height: 1.55),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: controller.busy
                          ? null
                          : () => Navigator.push(
                              context,
                              GimyPageRoute<void>(
                                builder: (_) =>
                                    ProgramPage(controller: controller),
                              ),
                            ),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(context.l10n.editActiveProgram),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
