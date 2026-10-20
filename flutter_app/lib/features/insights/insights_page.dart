import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/widgets.dart';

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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Your progress starts here\n\nComplete a few workouts and Gimy will show your training activity and progress.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Eyebrow('PERFORMANCE'),
        const SizedBox(height: 12),
        const Text(
          'Insights',
          style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            _metric('Workouts', '${completed.length}'),
            _metric('This week', '$week'),
          ],
        ),
        Row(
          children: [
            _metric('Total sets', '$sets'),
            _metric(
              'Training time',
              '${duration.inHours}h ${duration.inMinutes.remainder(60)}m',
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Recent workouts',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        ...completed
            .take(5)
            .map(
              (s) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.workoutName),
                subtitle: Text(
                  '${s.completedSets} sets · ${dateText(s.finishedAt!)}',
                ),
              ),
            ),
      ],
    );
  }

  Widget _metric(String label, String value) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 10, bottom: 10),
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
