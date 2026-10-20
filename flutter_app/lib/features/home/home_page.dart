import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../workout_session/session_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});
  final GimyController controller;
  Future<void> open(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => SessionPage(controller: controller)),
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
    final selected = await showModalBottomSheet<Workout>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose a workout',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'This session won’t change your rotation.',
                    style: TextStyle(color: subdued),
                  ),
                ],
              ),
            ),
            for (final workout in controller.state.workouts)
              ListTile(
                title: Text(workout.name),
                subtitle: Text('${workout.exercises.length} exercises'),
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
    final draft = controller.state.draft;
    final next = controller.suggested!;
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
                    const Text(
                      'gimy',
                      style: TextStyle(
                        color: accent,
                        fontSize: 36,
                        letterSpacing: -2,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${controller.state.history.length} sessions',
                      style: const TextStyle(color: subdued, fontSize: 12),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 44),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(
                        draft == null
                            ? 'NEXT WORKOUT'
                            : draft.readyToFinish
                            ? 'READY TO SAVE'
                            : 'WORKOUT IN PROGRESS',
                      ),
                      const SizedBox(height: 18),
                      Text(
                        draft?.workoutName ?? next.name,
                        style: const TextStyle(
                          fontSize: 46,
                          height: 1.06,
                          letterSpacing: -2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        draft == null
                            ? '${next.exercises.length} exercises · ${next.exercises.fold<int>(0, (n, e) => n + e.sets)} sets'
                            : '${draft.completedSets} sets recorded · saved on this device',
                        style: const TextStyle(color: subdued, fontSize: 15),
                      ),
                      const SizedBox(height: 36),
                      for (
                        var i = 0;
                        i <
                            (draft == null
                                ? next.exercises.length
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
                                  '${i + 1}'.padLeft(2, '0'),
                                  style: const TextStyle(
                                    color: subdued,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  draft == null
                                      ? next.exercises[i].name
                                      : draft.exercises[i].exercise.name,
                                  style: const TextStyle(fontSize: 16),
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
                    FilledButton(
                      key: const Key('start-workout'),
                      onPressed: controller.busy
                          ? null
                          : () => draft != null
                                ? open(context)
                                : start(context, next, true),
                      child: Text(
                        draft != null
                            ? draft.readyToFinish
                                  ? 'Review & save workout'
                                  : 'Resume workout'
                            : 'Start workout',
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (draft == null)
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: controller.busy
                                  ? null
                                  : controller.skipSuggested,
                              child: const Text('Skip workout'),
                            ),
                          ),
                          Expanded(
                            child: TextButton(
                              onPressed: controller.busy
                                  ? null
                                  : () => choose(context),
                              child: const Text('Choose another'),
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
