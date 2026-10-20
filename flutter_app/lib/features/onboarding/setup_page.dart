import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../program/workout_editor.dart';

class SetupPage extends StatefulWidget {
  const SetupPage({super.key, required this.controller});
  final GimyController controller;
  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  int count = 4;
  int? index;
  final workouts = <Workout>[];
  @override
  Widget build(BuildContext context) {
    if (index != null) {
      return WorkoutEditor(
        key: ValueKey(index),
        initial: index! < workouts.length ? workouts[index!] : null,
        title: 'Workout ${index! + 1} of $count',
        saveLabel: index! + 1 == count ? 'Finish setup' : 'Save & next workout',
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
            setState(() => index = index! + 1);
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
                    const Text(
                      'gimy',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 36),
                    const Eyebrow('YOUR ROUTINE, YOUR PACE'),
                    const SizedBox(height: 16),
                    const Text(
                      'Bring your workout\nroutine into Gimy',
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 210,
                      child: NumericWheel(
                        label: 'WORKOUTS IN YOUR ROUTINE',
                        initialIndex: count - 1,
                        count: 20,
                        valueLabel: (i) => '${i + 1}',
                        onChanged: (i) => count = i + 1,
                      ),
                    ),
                    const SizedBox(height: 36),
                    FilledButton(
                      onPressed: () => setState(() => index = 0),
                      child: const Text('Set up my routine'),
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
