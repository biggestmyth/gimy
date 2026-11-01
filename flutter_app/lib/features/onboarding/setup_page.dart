import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/models.dart';
import '../../core/localization.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../program/workout_editor.dart';

class SetupPage extends StatefulWidget {
  const SetupPage({super.key, required this.controller});
  final GimyController controller;
  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  bool introComplete = false;
  int count = 4;
  int? index;
  String? pendingWorkoutName;
  final workouts = <Workout>[];

  Future<void> openWorkout(int nextIndex) async {
    final existingName = nextIndex < workouts.length
        ? workouts[nextIndex].name
        : '';
    final selectedName = await showWorkoutNamePopup(
      context: context,
      initialName: existingName,
    );
    if (!mounted || selectedName == null) return;
    setState(() {
      pendingWorkoutName = selectedName;
      index = nextIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final numbers = context.numbers;
    if (!introComplete) {
      return Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          l10n.brandName,
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -2,
                            color: accent,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          l10n.onboardingIntroTitle,
                          style: const TextStyle(
                            fontSize: 36,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.2,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.onboardingIntroBody,
                          style: const TextStyle(
                            color: subdued,
                            fontSize: 17,
                            height: 1.6,
                          ),
                        ),
                        const Spacer(),
                        FilledButton(
                          key: const Key('onboarding-get-started'),
                          onPressed: () => setState(() => introComplete = true),
                          child: Text(l10n.getStarted),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (index != null) {
      return WorkoutEditor(
        key: ValueKey(index),
        initial: index! < workouts.length ? workouts[index!] : null,
        initialName: pendingWorkoutName,
        title: l10n.workoutProgress(
          numbers.integer(index! + 1),
          numbers.integer(count),
        ),
        saveLabel: index! + 1 == count
            ? l10n.finishSetup
            : l10n.saveNextWorkout,
        onBack: () => setState(() {
          if (index == 0) {
            index = null;
          } else {
            index = index! - 1;
          }
        }),
        footer: ErrorBanner(widget.controller.error),
        onSave: (workout) async {
          if (index! < workouts.length) {
            workouts[index!] = workout;
          } else {
            workouts.add(workout);
          }
          if (index! + 1 < count) {
            final nextIndex = index! + 1;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) openWorkout(nextIndex);
            });
          } else {
            final success = await widget.controller.saveProgram(
              workouts.take(count).toList(),
            );
            if (!success && mounted) setState(() {});
          }
        },
      );
    }
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Text(
                      l10n.brandName,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 36),
                    Text(
                      l10n.workoutCountTitle,
                      style: const TextStyle(
                        fontSize: 32,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.workoutCountHelper,
                      style: const TextStyle(
                        color: subdued,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 210,
                      child: NumericWheel(
                        label: l10n.workoutsInRoutine,
                        initialIndex: count - 1,
                        count: 20,
                        valueLabel: (i) => numbers.integer(i + 1),
                        onChanged: (i) => count = i + 1,
                      ),
                    ),
                    const SizedBox(height: 36),
                    FilledButton(
                      onPressed: () => openWorkout(0),
                      child: Text(l10n.setupRoutine),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
