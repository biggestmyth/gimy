import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key, required this.sessions});
  final List<WorkoutSession> sessions;
  @override
  Widget build(BuildContext context) {
    final completed = sessions.where((s) => s.finishedAt != null).toList();
    final now = DateTime.now();
    final week = completed
        .where((s) => now.difference(s.finishedAt!).inDays < 7)
        .length;
    final sets = completed.fold<int>(0, (n, s) => n + s.completedSets);
    final duration = completed.fold<Duration>(
      Duration.zero,
      (d, s) => d + s.duration(now),
    );
    if (completed.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(context.l10n.progressEmpty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Eyebrow(context.l10n.performance),
        const SizedBox(height: 12),
        Text(
          context.l10n.insights,
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            _metric(
              context,
              context.l10n.workouts,
              context.numbers.integer(completed.length),
            ),
            _metric(
              context,
              context.l10n.thisWeek,
              context.numbers.integer(week),
            ),
          ],
        ),
        Row(
          children: [
            _metric(
              context,
              context.l10n.totalSets,
              context.numbers.integer(sets),
            ),
            _metric(
              context,
              context.l10n.trainingTime,
              context.l10n.hoursMinutes(
                context.numbers.integer(duration.inHours),
                context.numbers.integer(duration.inMinutes.remainder(60)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.recentWorkouts,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        ...completed
            .take(5)
            .map(
              (s) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.workoutName),
                subtitle: Text(
                  context.l10n.recentWorkoutSummary(
                    context.numbers.integer(s.completedSets),
                    context.numbers.date(s.finishedAt!),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Widget _metric(BuildContext context, String label, String value) => Expanded(
    child: Container(
      margin: const EdgeInsetsDirectional.only(end: 10, bottom: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              color: accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: subdued)),
        ],
      ),
    ),
  );
}
