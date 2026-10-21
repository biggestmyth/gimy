import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'domain/stats_calculator.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key, required this.sessions, this.now});

  final List<WorkoutSession> sessions;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final stats = calculateStats(
      sessions,
      now: now ?? DateTime.now(),
      weekStart: context.numbers.isPersian
          ? StatsWeekStart.saturday
          : StatsWeekStart.monday,
    );
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 32, 24, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(context.l10n.statsOverview),
                const SizedBox(height: 12),
                Text(
                  context.l10n.stats,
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
        if (stats.totalWorkouts == 0)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  context.l10n.statsEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: subdued, height: 1.6),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 56),
            sliver: SliverList.list(
              children: [
                _headlineMetrics(context, stats),
                const SizedBox(height: 28),
                _details(context, stats),
                const SizedBox(height: 36),
                Eyebrow(context.l10n.weeklyActivity),
                const SizedBox(height: 16),
                _WeeklyBars(stats.weeklyWorkouts),
                const SizedBox(height: 36),
                Eyebrow(context.l10n.personalBests),
                const SizedBox(height: 8),
                if (stats.personalBests.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      context.l10n.noPersonalBests,
                      style: const TextStyle(color: subdued, height: 1.5),
                    ),
                  )
                else
                  for (final best in stats.personalBests)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        best.nameSnapshot,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        context.numbers.date(best.achievedAt),
                        style: const TextStyle(color: subdued),
                      ),
                      trailing: Text(
                        context.l10n.personalBestValue(
                          context.numbers.decimal(best.weight),
                          context.numbers.integer(best.reps),
                        ),
                        style: const TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _headlineMetrics(BuildContext context, TrainingStats stats) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Metric(
                width: width,
                value: context.numbers.integer(stats.totalWorkouts),
                label: context.l10n.totalWorkoutsCompleted,
              ),
              _Metric(
                width: width,
                value: context.numbers.integer(stats.workoutsThisWeek),
                label: context.l10n.thisWeek,
              ),
              _Metric(
                width: width,
                value: context.numbers.integer(stats.workoutsThisMonth),
                label: context.l10n.thisMonth,
              ),
              _Metric(
                width: width,
                value: context.numbers.integer(stats.weeklyStreak),
                label: context.l10n.weeklyStreak,
              ),
            ],
          );
        },
      );

  Widget _details(BuildContext context, TrainingStats stats) => Column(
    children: [
      _Detail(
        label: context.l10n.totalTrainingTime,
        value: _duration(context, stats.totalDuration),
      ),
      _Detail(
        label: context.l10n.averageWorkoutDuration,
        value: _duration(context, stats.averageDuration),
      ),
      _Detail(
        label: context.l10n.totalVolumeLifted,
        value: context.l10n.volumeValue(
          context.numbers.decimal(stats.totalVolume),
        ),
      ),
      _Detail(
        label: context.l10n.completionRate,
        value: context.l10n.percentValue(
          context.numbers.integer((stats.completionRate * 100).round()),
        ),
      ),
      _Detail(
        label: context.l10n.plannedSets,
        value: context.l10n.fraction(
          context.numbers.integer(stats.completedSets),
          context.numbers.integer(stats.totalSets),
        ),
      ),
      _Detail(
        label: context.l10n.skippedSets,
        value: context.numbers.integer(stats.skippedSets),
      ),
      _Detail(
        label: context.l10n.skippedExercises,
        value: context.numbers.integer(stats.skippedExercises),
      ),
    ],
  );

  String _duration(BuildContext context, Duration duration) =>
      context.l10n.hoursMinutes(
        context.numbers.integer(duration.inHours),
        context.numbers.integer(duration.inMinutes.remainder(60)),
      );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.width,
    required this.value,
    required this.label,
  });

  final double width;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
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
            color: accent,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: subdued)),
      ],
    ),
  );
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 15),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: subdued)),
        ),
        const SizedBox(width: 16),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars(this.weeks);

  final List<WeeklyWorkoutCount> weeks;

  @override
  Widget build(BuildContext context) {
    final maximum = weeks.fold<int>(
      1,
      (max, week) => week.count > max ? week.count : max,
    );
    return SizedBox(
      height: 112,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final week in weeks)
            Expanded(
              child: Semantics(
                label: context.l10n.weekActivitySummary(
                  context.numbers.date(week.weekStart),
                  context.numbers.integer(week.count),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        context.numbers.integer(week.count),
                        style: const TextStyle(color: subdued, fontSize: 11),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: week.count == 0 ? 3 : 72 * week.count / maximum,
                        decoration: BoxDecoration(
                          color: week.count == 0
                              ? subdued.withValues(alpha: .25)
                              : accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
