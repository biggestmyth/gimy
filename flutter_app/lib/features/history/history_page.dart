import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.sessions});
  final List<WorkoutSession> sessions;
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 32, 24, 24),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow(context.l10n.yourTrainingLog),
              const SizedBox(height: 12),
              Text(
                context.l10n.history,
                style: const TextStyle(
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
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(
                context.l10n.historyEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(color: subdued, height: 1.6),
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
              context.l10n.historySummary(
                context.numbers.date(session.startedAt),
                context.numbers.time(session.startedAt),
                context.numbers.integer(
                  session.duration(session.finishedAt!).inMinutes,
                ),
                context.numbers.integer(session.completedSets),
              ),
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
    appBar: AppBar(title: Text(context.l10n.sessionDetails)),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Eyebrow(context.l10n.completedReadOnly),
        const SizedBox(height: 16),
        Text(
          session.workoutName,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.historyDetailSummary(
            context.numbers.date(session.startedAt),
            context.numbers.time(session.startedAt),
            context.numbers.integer(
              session.duration(session.finishedAt!).inMinutes,
            ),
            context.numbers.time(session.finishedAt!),
          ),
          style: const TextStyle(color: subdued, height: 1.6),
        ),
        for (var index = 0; index < session.exercises.length; index++) ...[
          if (session.exercises[index].exercise.supersetGroupId != null &&
              (index == 0 ||
                  session.exercises[index - 1].exercise.supersetGroupId !=
                      session.exercises[index].exercise.supersetGroupId)) ...[
            const SizedBox(height: 28),
            const Divider(color: accent),
            Eyebrow(context.l10n.superset),
          ],
          ...exerciseDetails(context, session.exercises[index]),
          if (session.exercises[index].exercise.supersetGroupId != null &&
              (index == session.exercises.length - 1 ||
                  session.exercises[index + 1].exercise.supersetGroupId !=
                      session.exercises[index].exercise.supersetGroupId))
            const Divider(color: accent, height: 28),
        ],
      ],
    ),
  );

  List<Widget> exerciseDetails(BuildContext context, ExerciseLog exercise) => [
    const SizedBox(height: 28),
    Text(
      exercise.exercise.name,
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
    ),
    if (exercise.skipped)
      Padding(
        padding: const EdgeInsetsDirectional.only(top: 6),
        child: Text(
          context.l10n.remainingExerciseSkipped,
          style: const TextStyle(color: subdued),
        ),
      ),
    const SizedBox(height: 8),
    for (final set in exercise.sets)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.setNumber(context.numbers.integer(set.number)),
              style: const TextStyle(color: subdued),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < set.effectiveStages.length; i++)
                  Padding(
                    padding: EdgeInsetsDirectional.only(top: i == 0 ? 0 : 6),
                    child: Text(
                      '${i > 0 ? '↓ ' : ''}${set.effectiveStages[i].skipped ? context.l10n.skipped : context.l10n.stageResult(context.numbers.decimal(set.effectiveStages[i].weight), context.numbers.integer(set.effectiveStages[i].reps))}',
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
