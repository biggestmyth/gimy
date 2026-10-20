import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/widgets.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.sessions});
  final List<WorkoutSession> sessions;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const SliverPadding(
        padding: EdgeInsets.fromLTRB(24, 32, 24, 24),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow('YOUR TRAINING LOG'),
              SizedBox(height: 12),
              Text(
                'History',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.5,
                ),
              ),
            ],
          ),
        ),
      ),
      if (sessions.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'Your first session starts the story.\nCompleted workouts will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: subdued, height: 1.6),
              ),
            ),
          ),
        ),
      SliverList.builder(
        itemCount: sessions.length,
        itemBuilder: (context, index) {
          final session = sessions[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 10,
            ),
            title: Text(
              session.workoutName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
            ),
            subtitle: Text(
              '${dateText(session.startedAt)} · ${timeText(session.startedAt)}\n${session.duration(session.finishedAt!).inMinutes} min · ${session.completedSets} sets',
            ),
            isThreeLine: true,
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: subdued,
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HistoryDetail(session: session),
              ),
            ),
          );
        },
      ),
    ],
  );
}

class HistoryDetail extends StatelessWidget {
  const HistoryDetail({super.key, required this.session});
  final WorkoutSession session;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Session details')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Eyebrow('COMPLETED · READ ONLY'),
        const SizedBox(height: 16),
        Text(
          session.workoutName,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          '${dateText(session.startedAt)} · ${timeText(session.startedAt)}\n${session.duration(session.finishedAt!).inMinutes} min · finished ${timeText(session.finishedAt!)}',
          style: const TextStyle(color: subdued, height: 1.6),
        ),
        for (var index = 0; index < session.exercises.length; index++) ...[
          if (session.exercises[index].exercise.supersetGroupId != null &&
              (index == 0 ||
                  session.exercises[index - 1].exercise.supersetGroupId !=
                      session.exercises[index].exercise.supersetGroupId)) ...[
            const SizedBox(height: 28),
            const Divider(color: accent),
            const Eyebrow('SUPERSET'),
          ],
          ...exerciseDetails(session.exercises[index]),
          if (session.exercises[index].exercise.supersetGroupId != null &&
              (index == session.exercises.length - 1 ||
                  session.exercises[index + 1].exercise.supersetGroupId !=
                      session.exercises[index].exercise.supersetGroupId))
            const Divider(color: accent, height: 28),
        ],
      ],
    ),
  );

  List<Widget> exerciseDetails(ExerciseLog exercise) => [
    const SizedBox(height: 28),
    Text(
      exercise.exercise.name,
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
    ),
    if (exercise.skipped)
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(
          'Remaining exercise skipped',
          style: TextStyle(color: subdued),
        ),
      ),
    const SizedBox(height: 8),
    for (final set in exercise.sets)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Set ${set.number}', style: const TextStyle(color: subdued)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < set.effectiveStages.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                    child: Text(
                      '${i > 0 ? '↓ ' : ''}${set.effectiveStages[i].skipped ? 'Skipped' : '${numberText(set.effectiveStages[i].weight)} kg × ${set.effectiveStages[i].reps}'}',
                      style: TextStyle(
                        color: set.effectiveStages[i].skipped
                            ? subdued
                            : Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
  ];
}
