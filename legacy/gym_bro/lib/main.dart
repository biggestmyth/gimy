import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import 'data/local_workout_repository.dart';
import 'domain/models.dart';
import 'domain/workout_logic.dart';
import 'features/messages/gym_bro_message_service.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/plans/plan_editor_page.dart';

const green = Color(0xffB7F746),
    surface = Color(0xff151817),
    muted = Color(0xff98A19C);
final repoProvider = Provider<WorkoutRepository>(
  (_) => LocalWorkoutRepository(),
);
final dataProvider = FutureProvider<({AppData data, bool initialized})>((
  ref,
) async {
  final repo = ref.read(repoProvider);
  return (data: await repo.load(), initialized: await repo.hasSavedData());
});
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: GymBroApp()));
}

class GymBroApp extends StatelessWidget {
  const GymBroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Gym Bro',
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xff090B0A),
      colorScheme: const ColorScheme.dark(primary: green, surface: surface),
      cardTheme: const CardThemeData(color: surface),
    ),
    home: const Bootstrap(),
  );
}

class Bootstrap extends ConsumerWidget {
  const Bootstrap({super.key});
  @override
  Widget build(BuildContext c, WidgetRef r) => r
      .watch(dataProvider)
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, stackTrace) => const Scaffold(
          body: Center(child: Text('Could not load local data.')),
        ),
        data: (result) => result.initialized
            ? Shell(result.data)
            : OnboardingPage(
                onComplete: (data) async {
                  await r.read(repoProvider).save(data);
                  r.invalidate(dataProvider);
                },
              ),
      );
}

class Shell extends StatefulWidget {
  const Shell(this.initial, {super.key});
  final AppData initial;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late AppData data;
  int tab = 0;
  @override
  void initState() {
    super.initState();
    data = widget.initial;
  }

  Future<void> save(AppData n) async {
    setState(() => data = n);
    await LocalWorkoutRepository().save(n);
  }

  @override
  Widget build(BuildContext c) {
    final fa = data.profile.language == 'fa';
    final pages = [
      Home(data, save),
      CalendarPage(data, save),
      Progress(data, save),
      HistoryPage(data),
      ProfilePage(data, save),
    ];
    return Directionality(
      textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: SafeArea(child: pages[tab]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: fa ? 'خانه' : 'Home',
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              label: fa ? 'تقویم' : 'Calendar',
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              label: fa ? 'پیشرفت' : 'Progress',
            ),
            NavigationDestination(
              icon: const Icon(Icons.history),
              label: fa ? 'تاریخچه' : 'History',
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              label: fa ? 'پروفایل' : 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class Home extends StatelessWidget {
  const Home(this.data, this.save, {super.key});
  final AppData data;
  final Future<void> Function(AppData) save;
  @override
  Widget build(BuildContext c) {
    if (data.plans.isEmpty || data.exercises.isEmpty) {
      return const Page(
        child: Heading(
          'No workout plan',
          'Your local data is incomplete. Reinstall the app to start fresh.',
        ),
      );
    }
    final todayPlan = planForDate(data, DateTime.now()),
        draftPlan = data.activeDraft == null
            ? null
            : data.plans
                  .where((plan) => plan.id == data.activeDraft!.planId)
                  .firstOrNull,
        hasResumableDraft =
            data.activeDraft != null &&
            draftPlan != null &&
            data.activeDraft!.exercises.isNotEmpty &&
            data.activeDraft!.exercises.every(
              (planned) => data.exercises.any(
                (exercise) => exercise.id == planned.exerciseId,
              ),
            ),
        plan = todayPlan ?? draftPlan ?? data.plans.first,
        canStart =
            plan.exercises.isNotEmpty &&
            plan.exercises.every(
              (planned) => data.exercises.any(
                (exercise) => exercise.id == planned.exerciseId,
              ),
            ),
        pr = personalRecords(data.sessions)['bench'] ?? 0,
        msg = const GymBroMessageService().choose(
          category: 'chest',
          personality: data.profile.personality,
          recentlyDisplayed: data.recentMessageIds,
        );
    return Page(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Brand(),
              const Spacer(),
              CircleAvatar(
                backgroundColor: green,
                foregroundColor: Colors.black,
                child: Text(_profileInitial(data.profile.name)),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Box(
            decoration: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TODAY · COACH PLAN',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Good morning,\n${data.profile.name} 💪',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '“${msg.text}”',
                        style: const TextStyle(color: muted),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '🔥 ${plannedWorkoutStreak(data.sessions)}',
                      style: const TextStyle(
                        color: green,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'plan streak',
                      style: TextStyle(color: muted, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TitleText(
            hasResumableDraft ? 'Unfinished workout' : 'Today’s workout',
          ),
          Box(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasResumableDraft
                      ? '${plan.name} · resume'
                      : todayPlan == null
                      ? 'Rest day'
                      : plan.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (todayPlan != null || hasResumableDraft)
                  Text(
                    plan.muscles.join(' + '),
                    style: const TextStyle(color: muted),
                  ),
                const SizedBox(height: 12),
                if (todayPlan != null || hasResumableDraft)
                  Text(
                    '${plan.exercises.length} exercises · ${plan.exercises.fold(0, (n, e) => n + e.sets)} sets · 55 min',
                    style: const TextStyle(color: muted),
                  ),
                const SizedBox(height: 15),
                if (todayPlan != null || hasResumableDraft)
                  FilledButton.icon(
                    style: primary,
                    onPressed: canStart
                        ? () => hasResumableDraft
                              ? resume(c, plan, data.activeDraft!)
                              : start(c, plan)
                        : null,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      hasResumableDraft ? 'RESUME WORKOUT' : 'START WORKOUT',
                    ),
                  ),
                if (!canStart)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'This plan has missing exercises. Edit the plan before starting.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
              ],
            ),
          ),
          const TitleText('Your progress'),
          Row(
            children: [
              Expanded(
                child: Metric(
                  '${currentConsistency(data).toStringAsFixed(0)}%',
                  'Plan consistency',
                  Icons.check_circle_outline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Metric(
                  '${data.profile.weightKg} kg',
                  'Current weight',
                  Icons.monitor_weight_outlined,
                ),
              ),
            ],
          ),
          const TitleText('Latest PR'),
          Box(
            child: ListTile(
              leading: const Icon(Icons.emoji_events_outlined, color: green),
              title: const Text('Bench Press'),
              subtitle: const Text('Highest completed weight'),
              trailing: Text(
                '${pr.toStringAsFixed(1)} kg',
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> start(BuildContext c, WorkoutPlan plan) async {
    final ready = await showModalBottomSheet<Readiness>(
      context: c,
      isScrollControlled: true,
      backgroundColor: surface,
      showDragHandle: true,
      builder: (_) => const ReadinessSheet(),
    );
    if (ready != null && c.mounted) {
      await Navigator.push(
        c,
        MaterialPageRoute(
          builder: (_) => ActiveWorkout(
            data: data,
            plan: plan,
            readiness: ready,
            save: save,
          ),
        ),
      );
    }
  }

  Future<void> resume(
    BuildContext context,
    WorkoutPlan plan,
    WorkoutDraft draft,
  ) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ActiveWorkout(
        data: data,
        plan: plan,
        readiness: draft.readiness,
        save: save,
        draft: draft,
      ),
    ),
  );
}

class ReadinessSheet extends StatefulWidget {
  const ReadinessSheet({super.key});
  @override
  State<ReadinessSheet> createState() => _ReadinessSheetState();
}

class _ReadinessSheetState extends State<ReadinessSheet> {
  int energy = 2, condition = 2, sleep = 2, soreness = 0;
  @override
  Widget build(BuildContext c) {
    final r = calculateReadiness(
      energy: energy,
      condition: condition,
      sleep: sleep,
      soreness: soreness,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick readiness check',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text(
              'The coach plan remains unchanged.',
              style: TextStyle(color: muted),
            ),
            choice('Energy', energy, [
              'Low',
              'Normal',
              'High',
            ], (v) => setState(() => energy = v)),
            choice('Condition', condition, [
              'Tired',
              'Normal',
              'Good',
            ], (v) => setState(() => condition = v)),
            choice('Sleep', sleep, [
              'Poor',
              'Normal',
              'Good',
            ], (v) => setState(() => sleep = v)),
            choice('Soreness', soreness, [
              'None',
              'Mild',
              'High',
            ], (v) => setState(() => soreness = v)),
            const SizedBox(height: 12),
            Text(
              r == Readiness.recoveryNeeded
                  ? 'RECOVERY NEEDED — consider reducing an accessory set.'
                  : r == Readiness.ready
                  ? 'READY — let’s work.'
                  : 'NORMAL — train with intent.',
              style: TextStyle(
                color: r == Readiness.recoveryNeeded ? Colors.orange : green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: primary,
              onPressed: () => Navigator.pop(c, r),
              child: const Text('CONTINUE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget choice(String n, int v, List<String> labels, ValueChanged<int> f) =>
      Padding(
        padding: const EdgeInsets.only(top: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n, style: const TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 7,
              children: List.generate(
                3,
                (i) => ChoiceChip(
                  label: Text(labels[i]),
                  selected: v == i,
                  onSelected: (_) => f(i),
                ),
              ),
            ),
          ],
        ),
      );
}

class ActiveWorkout extends StatefulWidget {
  const ActiveWorkout({
    super.key,
    required this.data,
    required this.plan,
    required this.readiness,
    required this.save,
    this.draft,
  });
  final AppData data;
  final WorkoutPlan plan;
  final Readiness readiness;
  final Future<void> Function(AppData) save;
  final WorkoutDraft? draft;
  @override
  State<ActiveWorkout> createState() => _ActiveWorkoutState();
}

class _ActiveWorkoutState extends State<ActiveWorkout> {
  late List<PlannedExercise> list;
  final actual = <String, List<CompletedSet>>{};
  int i = 0, rest = 0;
  bool finishing = false;
  Timer? timer;
  late DateTime began;
  @override
  void initState() {
    super.initState();
    list = widget.draft == null
        ? exercisesForReadiness(widget.plan.exercises, widget.readiness)
        : List.of(widget.draft!.exercises);
    if (widget.draft != null) {
      actual.addAll(
        widget.draft!.actualSets.map(
          (key, value) => MapEntry(key, List.of(value)),
        ),
      );
    }
    i = widget.draft?.currentExercise.clamp(0, list.length - 1) ?? 0;
    began = widget.draft?.startedAt ?? DateTime.now();
    if (widget.draft == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) saveDraft();
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  PlannedExercise get target => list[i];
  Exercise get exercise =>
      widget.data.exercises.firstWhere((e) => e.id == target.exerciseId);
  List<CompletedSet> get sets =>
      actual.putIfAbsent(target.exerciseId, () => []);
  Future<void> saveDraft() => widget.save(
    widget.data.copyWith(
      activeDraft: WorkoutDraft(
        planId: widget.plan.id,
        startedAt: began,
        readiness: widget.readiness,
        exercises: List.unmodifiable(list),
        actualSets: actual.map(
          (key, value) => MapEntry(key, List.unmodifiable(value)),
        ),
        currentExercise: i,
      ),
    ),
  );
  Future<void> done() async {
    final prev = sets.isEmpty ? null : sets.last;
    final logged = await showSetLogger(
      context,
      setNumber: sets.length + 1,
      exerciseName: exercise.name,
      weight: prev?.weightKg ?? target.targetWeightKg,
      reps: prev?.reps ?? target.minReps,
    );
    if (logged == null || !mounted) return;
    setState(() {
      sets.add(logged);
      rest = target.restSeconds;
    });
    await saveDraft();
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (rest <= 1) {
        timer?.cancel();
        if (mounted) {
          setState(() => rest = 0);
        }
      } else if (mounted) {
        setState(() => rest--);
      }
    });
  }

  Future<void> finish() async {
    if (finishing) return;
    setState(() => finishing = true);
    final completedPlan = WorkoutPlan(
      id: widget.plan.id,
      name: widget.plan.name,
      muscles: widget.plan.muscles,
      weekday: widget.plan.weekday,
      exercises: List.unmodifiable(list),
      notes: widget.plan.notes,
    );
    final s = sessionFromPlan(
      id: const Uuid().v4(),
      plan: completedPlan,
      library: widget.data.exercises,
      completedAt: DateTime.now(),
      durationSeconds: DateTime.now().difference(began).inSeconds,
      actualSets: actual,
    );
    try {
      await widget.save(
        widget.data.copyWith(
          sessions: [...widget.data.sessions, s],
          clearActiveDraft: true,
        ),
      );
      if (!mounted) return;
      await showModalBottomSheet(
        context: context,
        backgroundColor: surface,
        builder: (_) => Summary(s),
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => finishing = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: Text(widget.plan.name),
      actions: [
        TextButton(
          onPressed: finishing ? null : finish,
          child: Text(
            finishing ? 'Saving…' : 'Finish',
            style: const TextStyle(color: green),
          ),
        ),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${exercise.primaryMuscle.toUpperCase()} · ${i + 1}/${list.length}',
            style: const TextStyle(color: green, fontWeight: FontWeight.bold),
          ),
          Text(
            exercise.name,
            style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
          ),
          Text(
            'Target · ${target.sets} × ${target.minReps}–${target.maxReps} · ${target.targetWeightKg} kg',
            style: const TextStyle(color: muted),
          ),
          const SizedBox(height: 14),
          previous(widget.data.sessions, target.exerciseId),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                for (var n = 0; n < target.sets; n++) setRow(n),
                if (sets.length < target.sets)
                  FilledButton.icon(
                    style: primary,
                    onPressed: done,
                    icon: const Icon(Icons.check),
                    label: const Text('COMPLETE SET'),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: sets.isEmpty ? replace : null,
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(
                    sets.isEmpty
                        ? 'Replace exercise for this session'
                        : 'Remove logged sets before replacing',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    setState(() {
                      if (i < list.length - 1) {
                        final x = list.removeAt(i);
                        list.insert(i + 1, x);
                      }
                    });
                    await saveDraft();
                  },
                  icon: const Icon(Icons.reorder),
                  label: const Text('Move exercise down'),
                ),
              ],
            ),
          ),
          if (rest > 0)
            Box(
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, color: green),
                  const SizedBox(width: 10),
                  Text(
                    'REST  ${clock(rest)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      timer?.cancel();
                      setState(() => rest = 0);
                    },
                    child: const Text('SKIP'),
                  ),
                ],
              ),
            ),
          if (sets.length >= target.sets)
            FilledButton(
              style: primary,
              onPressed: finishing
                  ? null
                  : i == list.length - 1
                  ? finish
                  : () async {
                      setState(() => i++);
                      await saveDraft();
                    },
              child: Text(
                i == list.length - 1 ? 'COMPLETE WORKOUT' : 'NEXT EXERCISE',
              ),
            ),
        ],
      ),
    ),
  );
  Widget setRow(int n) {
    final s = n < sets.length ? sets[n] : null;
    return InkWell(
      onTap: s == null ? null : () => editSet(n, s),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: s == null ? surface : const Color(0xff263516),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Text(
              'SET ${n + 1}',
              style: const TextStyle(color: muted, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              s == null
                  ? '${target.targetWeightKg} kg × ${target.minReps}'
                  : '${s.weightKg} kg × ${s.reps}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 10),
            Icon(
              s == null ? Icons.radio_button_unchecked : Icons.check_circle,
              color: s == null ? muted : green,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> editSet(int index, CompletedSet current) async {
    final updated = await showSetLogger(
      context,
      setNumber: index + 1,
      exerciseName: exercise.name,
      weight: current.weightKg,
      reps: current.reps,
    );
    if (updated == null || !mounted) return;
    setState(() => sets[index] = updated);
    await saveDraft();
  }

  Widget previous(List<WorkoutSession> ss, String id) {
    for (final s in ss.reversed) {
      for (final e in s.exercises) {
        if (e.exerciseId == id) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xff202522),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Previous · ${e.sets.map((x) => '${x.weightKg}×${x.reps}').join('  ')}',
              style: const TextStyle(color: muted),
            ),
          );
        }
      }
    }
    return const SizedBox();
  }

  Future<void> replace() async {
    final alternatives = exercise.alternativeIds
        .map((id) => widget.data.exercises.where((e) => e.id == id).firstOrNull)
        .whereType<Exercise>()
        .toList();
    if (alternatives.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No replacement is available.')),
        );
      }
      return;
    }
    final selected = await showModalBottomSheet<Exercise>(
      context: context,
      backgroundColor: surface,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(title: Text('Replace for this session')),
          for (final e in alternatives)
            ListTile(
              title: Text(e.name),
              subtitle: Text(e.primaryMuscle),
              onTap: () => Navigator.pop(context, e),
            ),
        ],
      ),
    );
    if (selected != null) {
      setState(
        () => list[i] = PlannedExercise(
          exerciseId: selected.id,
          sets: target.sets,
          minReps: target.minReps,
          maxReps: target.maxReps,
          targetWeightKg: target.targetWeightKg,
          restSeconds: target.restSeconds,
        ),
      );
      await saveDraft();
    }
  }
}

Future<CompletedSet?> showSetLogger(
  BuildContext context, {
  required int setNumber,
  required String exerciseName,
  required double weight,
  required int reps,
}) async {
  final weightValues = List<double>.generate(601, (index) => index * .5);
  final repValues = List<int>.generate(60, (index) => index + 1);
  var weightIndex = (weight * 2).round().clamp(0, weightValues.length - 1);
  var repsIndex = (reps - 1).clamp(0, repValues.length - 1);
  final result = await showModalBottomSheet<CompletedSet>(
    context: context,
    isScrollControlled: true,
    backgroundColor: surface,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    exerciseName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Text(
                      'SET $setNumber',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _WheelCounter(
                    label: 'WEIGHT',
                    suffix: 'kg',
                    values: weightValues
                        .map(
                          (value) => value.toStringAsFixed(
                            value.truncateToDouble() == value ? 0 : 1,
                          ),
                        )
                        .toList(),
                    initialIndex: weightIndex,
                    onChanged: (index) => setState(() => weightIndex = index),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _WheelCounter(
                    label: 'REPS',
                    suffix: 'reps',
                    values: repValues.map((value) => '$value').toList(),
                    initialIndex: repsIndex,
                    onChanged: (index) => setState(() => repsIndex = index),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: primary,
              onPressed: () {
                Navigator.pop(
                  sheetContext,
                  CompletedSet(
                    weightKg: weightValues[weightIndex],
                    reps: repValues[repsIndex],
                  ),
                );
              },
              child: const Text('SAVE & COMPLETE SET'),
            ),
          ],
        ),
      ),
    ),
  );
  return result;
}

class _WheelCounter extends StatefulWidget {
  const _WheelCounter({
    required this.label,
    required this.suffix,
    required this.values,
    required this.initialIndex,
    required this.onChanged,
  });
  final String label;
  final String suffix;
  final List<String> values;
  final int initialIndex;
  final ValueChanged<int> onChanged;
  @override
  State<_WheelCounter> createState() => _WheelCounterState();
}

class _WheelCounterState extends State<_WheelCounter> {
  late int selectedIndex;
  late final FixedExtentScrollController controller;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
    controller = FixedExtentScrollController(initialItem: selectedIndex);
  }

  void changeBy(int delta) {
    final next = (selectedIndex + delta).clamp(0, widget.values.length - 1);
    if (next == selectedIndex) return;
    HapticFeedback.selectionClick();
    setState(() => selectedIndex = next);
    widget.onChanged(next);
    controller.animateToItem(
      next,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 210,
    decoration: BoxDecoration(
      color: const Color(0xff202522),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        const SizedBox(height: 10),
        Text(
          widget.label,
          style: const TextStyle(
            color: muted,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        Expanded(
          child: CupertinoPicker.builder(
            itemExtent: 42,
            useMagnifier: true,
            magnification: 1.12,
            squeeze: 1.08,
            childCount: widget.values.length,
            scrollController: controller,
            onSelectedItemChanged: (index) {
              if (index == selectedIndex) return;
              HapticFeedback.selectionClick();
              setState(() => selectedIndex = index);
              widget.onChanged(index);
            },
            selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
              background: green.withValues(alpha: .16),
            ),
            itemBuilder: (_, index) => Center(
              child: Text(
                widget.values[index],
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Decrease ${widget.label.toLowerCase()}',
                onPressed: selectedIndex == 0 ? null : () => changeBy(-1),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(widget.suffix, style: const TextStyle(color: muted)),
              IconButton(
                tooltip: 'Increase ${widget.label.toLowerCase()}',
                onPressed: selectedIndex == widget.values.length - 1
                    ? null
                    : () => changeBy(1),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class Summary extends StatelessWidget {
  const Summary(this.s, {super.key});
  final WorkoutSession s;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.celebration, color: green, size: 48),
        const Text(
          'WORKOUT COMPLETE',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 7),
        const Text(
          'Your couch will be hearing about this.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 20),
        Text(
          '${s.totalSets} sets · ${s.volume.toStringAsFixed(0)} kg · ${(s.durationSeconds / 60).ceil()} min',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        if (s.exercises.isNotEmpty)
          Text(
            nextWeightSuggestion(s.exercises.first),
            textAlign: TextAlign.center,
            style: const TextStyle(color: green),
          ),
        const SizedBox(height: 14),
        FilledButton(
          style: primary,
          onPressed: () => Navigator.pop(c),
          child: const Text('VIEW DASHBOARD'),
        ),
      ],
    ),
  );
}

class CalendarPage extends StatelessWidget {
  const CalendarPage(this.data, this.save, {super.key});
  final AppData data;
  final Future<void> Function(AppData) save;
  @override
  Widget build(BuildContext c) => Page(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Heading('Calendar', 'Your real training schedule.'),
        const SizedBox(height: 12),
        for (var offset = 0; offset < 14; offset++)
          _dayCard(c, DateTime.now().add(Duration(days: offset))),
      ],
    ),
  );

  Widget _dayCard(BuildContext context, DateTime rawDate) {
    final date = DateTime(rawDate.year, rawDate.month, rawDate.day);
    final plan = planForDate(data, date);
    final completedSession = data.sessions
        .where((session) => dayKey(session.completedAt) == dayKey(date))
        .firstOrNull;
    final completed = completedSession != null;
    final skipped = data.schedule.any(
      (entry) =>
          entry.dayKey == dayKey(date) &&
          entry.status == ScheduleStatus.skipped,
    );
    final hasOverride = data.schedule.any(
      (entry) => entry.dayKey == dayKey(date),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Box(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: completed ? green : const Color(0xff202522),
            foregroundColor: completed ? Colors.black : Colors.white,
            child: Text('${date.day}'),
          ),
          title: Text(
            completedSession?.name ??
                plan?.name ??
                (skipped ? 'Skipped' : 'Rest day'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${_weekdayName(date.weekday)} · ${date.month}/${date.day}'
            '${completed
                ? ' · Completed'
                : skipped
                ? ' · Skipped'
                : ''}',
          ),
          trailing: completed
              ? const Icon(Icons.check_circle, color: green)
              : PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'choose') _choosePlan(context, date);
                    if (value == 'skip') _skip(date);
                    if (value == 'move' && plan != null) {
                      _move(context, date, plan);
                    }
                    if (value == 'reset') _reset(date);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'choose',
                      child: Text('Choose workout'),
                    ),
                    if (plan != null)
                      const PopupMenuItem(
                        value: 'move',
                        child: Text('Move to another day'),
                      ),
                    if (plan != null)
                      const PopupMenuItem(
                        value: 'skip',
                        child: Text('Skip this workout'),
                      ),
                    if (hasOverride)
                      const PopupMenuItem(
                        value: 'reset',
                        child: Text('Reset to weekly schedule'),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _choosePlan(BuildContext context, DateTime date) async {
    final selected = await showModalBottomSheet<WorkoutPlan>(
      context: context,
      backgroundColor: surface,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Choose workout')),
            for (final plan in data.plans)
              ListTile(
                title: Text(plan.name),
                subtitle: Text(plan.muscles.join(' + ')),
                onTap: () => Navigator.pop(sheetContext, plan),
              ),
          ],
        ),
      ),
    );
    if (selected != null) await _setSchedule(date, selected.id);
  }

  Future<void> _skip(DateTime date) async {
    final defaultPlan = planForDate(data, date) ?? data.plans.first;
    await _setSchedule(date, defaultPlan.id, status: ScheduleStatus.skipped);
  }

  Future<void> _move(
    BuildContext context,
    DateTime from,
    WorkoutPlan plan,
  ) async {
    final target = await showDatePicker(
      context: context,
      initialDate: from.add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (target == null) return;
    if (dayKey(target) == dayKey(from)) return;
    final targetIsCompleted = data.sessions.any(
      (session) => dayKey(session.completedAt) == dayKey(target),
    );
    if (targetIsCompleted) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('That day already has a completed workout.'),
          ),
        );
      }
      return;
    }
    final withoutDates = data.schedule
        .where(
          (entry) =>
              entry.dayKey != dayKey(from) && entry.dayKey != dayKey(target),
        )
        .toList();
    await save(
      data.copyWith(
        schedule: [
          ...withoutDates,
          ScheduleEntry(
            date: from,
            planId: plan.id,
            status: ScheduleStatus.skipped,
          ),
          ScheduleEntry(date: target, planId: plan.id),
        ],
      ),
    );
  }

  Future<void> _setSchedule(
    DateTime date,
    String planId, {
    ScheduleStatus status = ScheduleStatus.planned,
  }) => save(
    data.copyWith(
      schedule: [
        ...data.schedule.where((entry) => entry.dayKey != dayKey(date)),
        ScheduleEntry(date: date, planId: planId, status: status),
      ],
    ),
  );

  Future<void> _reset(DateTime date) => save(
    data.copyWith(
      schedule: data.schedule
          .where((entry) => entry.dayKey != dayKey(date))
          .toList(),
    ),
  );

  String _weekdayName(int day) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1];
}

class HistoryPage extends StatelessWidget {
  const HistoryPage(this.data, {super.key});
  final AppData data;
  @override
  Widget build(BuildContext c) => Page(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Heading('History', 'Every completed session stays immutable.'),
        const SizedBox(height: 12),
        if (data.sessions.isEmpty)
          const Box(child: Text('No completed workouts yet.')),
        for (final s in data.sessions.reversed)
          Box(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xff202522),
                child: Text('${s.completedAt.day}'),
              ),
              title: Text(
                s.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${s.totalSets} sets · ${s.volume.toStringAsFixed(0)} kg',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showModalBottomSheet(
                context: c,
                backgroundColor: surface,
                builder: (_) => SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      for (final x in s.exercises)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${x.exerciseName}: ${x.sets.map((z) => '${z.weightKg}×${z.reps}').join(', ')}',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
      ],
    ),
  );
}

class Progress extends StatelessWidget {
  const Progress(this.data, this.save, {super.key});
  final AppData data;
  final Future<void> Function(AppData) save;
  @override
  Widget build(BuildContext c) {
    final total = data.sessions.fold<double>(0, (x, s) => x + s.volume);
    final weights = data.weightEntries.isNotEmpty
        ? data.weightEntries.map((entry) => entry.weightKg).toList()
        : data.weightHistory;
    return Page(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Heading('Progress', 'Simple proof of your work.'),
          Row(
            children: [
              Expanded(
                child: Metric(
                  '${data.sessions.length}',
                  'Workouts',
                  Icons.fitness_center,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Metric(
                  total.toStringAsFixed(0),
                  'Total kg',
                  Icons.stacked_line_chart,
                ),
              ),
            ],
          ),
          const TitleText('Body weight trend'),
          Box(
            child: SizedBox(
              height: 160,
              child: CustomPaint(
                painter: Trend(weights),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          if (data.weightEntries.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Last check-in: ${_shortDate(data.weightEntries.last.recordedAt)} · ${data.weightEntries.last.weightKg} kg',
                style: const TextStyle(color: muted),
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => addWeightEntry(c, data, save),
            icon: const Icon(Icons.add),
            label: const Text('ADD WEIGHT CHECK-IN'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const TitleText('Personal records'),
          Box(
            child: Column(
              children: personalRecords(data.sessions).entries
                  .map(
                    (e) => ListTile(
                      leading: const Icon(
                        Icons.emoji_events_outlined,
                        color: green,
                      ),
                      title: Text(e.key == 'bench' ? 'Bench Press' : e.key),
                      trailing: Text(
                        '${e.value} kg',
                        style: const TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const TitleText('Exercise progress'),
          Box(
            child: Column(
              children: [
                for (final record in personalRecords(data.sessions).entries)
                  ListTile(
                    leading: const Icon(Icons.trending_up, color: green),
                    title: Text(_exerciseName(data, record.key)),
                    subtitle: Text(_exerciseHistory(data, record.key)),
                    trailing: Text('${record.value} kg'),
                  ),
                if (personalRecords(data.sessions).isEmpty)
                  const Text('Complete a workout to see exercise trends.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _exerciseName(AppData data, String id) =>
      data.exercises
          .where((exercise) => exercise.id == id)
          .map((exercise) => exercise.name)
          .firstOrNull ??
      id;

  String _exerciseHistory(AppData data, String id) {
    final values = <double>[];
    for (final session in data.sessions) {
      for (final exercise in session.exercises.where(
        (e) => e.exerciseId == id,
      )) {
        if (exercise.sets.isNotEmpty) {
          values.add(
            exercise.sets
                .map((set) => set.weightKg)
                .reduce((a, b) => a > b ? a : b),
          );
        }
      }
    }
    return values.length < 2
        ? 'First recorded result'
        : '${values[values.length - 2]} → ${values.last} kg';
  }

  String _shortDate(DateTime date) =>
      '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
}

Future<void> addWeightEntry(
  BuildContext context,
  AppData data,
  Future<void> Function(AppData) save,
) async {
  final controller = TextEditingController(text: '${data.profile.weightKg}');
  final value = await showDialog<double>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Scale check, Bro'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Weight (kg)',
          helperText: 'Just data — no drama.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final parsed = double.tryParse(controller.text);
            if (parsed != null && parsed > 20 && parsed < 400) {
              Navigator.pop(dialogContext, parsed);
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 300));
  controller.dispose();
  if (value != null) {
    await save(
      data.copyWith(
        profile: data.profile.copyWith(weightKg: value),
        weightHistory: [...data.weightHistory, value],
        weightEntries: [
          ...data.weightEntries,
          WeightEntry(recordedAt: DateTime.now(), weightKg: value),
        ],
      ),
    );
  }
}

Future<void> showPlanEditor(
  BuildContext context,
  AppData data,
  Future<void> Function(AppData) save, {
  String? planId,
}) => Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => PlanEditorPage(data: data, onSave: save, planId: planId),
  ),
);

class PlansPage extends StatefulWidget {
  const PlansPage({super.key, required this.data, required this.onSave});
  final AppData data;
  final Future<void> Function(AppData) onSave;
  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  late AppData data = widget.data;

  Future<void> save(AppData updated) async {
    await widget.onSave(updated);
    if (mounted) setState(() => data = updated);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Workout plans')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        await showPlanEditor(context, data, save);
      },
      icon: const Icon(Icons.add),
      label: const Text('New plan'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final plan in data.plans)
          Card(
            child: ListTile(
              leading: const Icon(Icons.fitness_center, color: green),
              title: Text(plan.name),
              subtitle: Text(
                '${_weekdayName(plan.weekday)} · ${plan.exercises.length} exercises',
              ),
              onTap: () => showPlanEditor(context, data, save, planId: plan.id),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    await showPlanEditor(context, data, save, planId: plan.id);
                  }
                  if (value == 'delete' && data.plans.length > 1) {
                    final removesActiveDraft =
                        data.activeDraft?.planId == plan.id;
                    await save(
                      data.copyWith(
                        plans: data.plans
                            .where((p) => p.id != plan.id)
                            .toList(),
                        schedule: data.schedule
                            .where((entry) => entry.planId != plan.id)
                            .toList(),
                        clearActiveDraft: removesActiveDraft,
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(
                    value: 'delete',
                    enabled: data.plans.length > 1,
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 80),
      ],
    ),
  );

  String _weekdayName(int weekday) => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ][weekday - 1];
}

void showExerciseLibrary(BuildContext context, AppData data) {
  showModalBottomSheet(
    context: context,
    backgroundColor: surface,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .78,
      builder: (_, controller) =>
          _ExerciseLibrarySheet(data: data, controller: controller),
    ),
  );
}

class _ExerciseLibrarySheet extends StatefulWidget {
  const _ExerciseLibrarySheet({required this.data, required this.controller});
  final AppData data;
  final ScrollController controller;
  @override
  State<_ExerciseLibrarySheet> createState() => _ExerciseLibrarySheetState();
}

class _ExerciseLibrarySheetState extends State<_ExerciseLibrarySheet> {
  final query = TextEditingController();
  String muscle = 'All';
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final muscles = [
      'All',
      ...widget.data.exercises.map((e) => e.primaryMuscle).toSet(),
    ];
    final items = widget.data.exercises.where((exercise) {
      final matchesText =
          '${exercise.name} ${exercise.primaryMuscle} ${exercise.secondaryMuscles.join(' ')}'
              .toLowerCase()
              .contains(query.text.toLowerCase());
      return matchesText &&
          (muscle == 'All' || exercise.primaryMuscle == muscle);
    }).toList();
    return ListView(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: [
        const Text(
          'Exercise library',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: query,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search exercises',
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: muscles.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (_, index) => ChoiceChip(
              label: Text(muscles[index]),
              selected: muscle == muscles[index],
              onSelected: (_) => setState(() => muscle = muscles[index]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final exercise in items)
          Card(
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: green.withValues(alpha: .18),
                child: const Icon(Icons.fitness_center, color: green),
              ),
              title: Text(exercise.name),
              subtitle: Text(
                'Target: ${exercise.primaryMuscle} · Also: ${exercise.secondaryMuscles.join(', ')}',
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(exercise.instructions),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Movement ID: ${exercise.id}',
                    style: const TextStyle(color: muted),
                  ),
                ),
              ],
            ),
          ),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No exercises found.')),
          ),
      ],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage(this.data, this.save, {super.key});
  final AppData data;
  final Future<void> Function(AppData) save;
  @override
  Widget build(BuildContext c) => Page(
    child: Column(
      children: [
        CircleAvatar(
          radius: 38,
          backgroundColor: green,
          foregroundColor: Colors.black,
          child: Text(
            _profileInitial(data.profile.name),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          data.profile.name,
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        Text(data.profile.email, style: const TextStyle(color: muted)),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => editProfile(c, data, save),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('EDIT PROFILE'),
        ),
        const TitleText('Preferences'),
        Box(
          child: ListTile(
            leading: const Icon(Icons.sentiment_satisfied_alt),
            title: const Text('Gym Bro personality'),
            subtitle: Text(data.profile.personality.name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final p = await showModalBottomSheet<BroPersonality>(
                context: c,
                backgroundColor: surface,
                builder: (_) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final x in BroPersonality.values)
                      ListTile(
                        title: Text(x.name),
                        onTap: () => Navigator.pop(c, x),
                      ),
                  ],
                ),
              );
              if (p != null) {
                await save(
                  data.copyWith(profile: data.profile.copyWith(personality: p)),
                );
              }
            },
          ),
        ),
        const SizedBox(height: 10),
        Box(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.language),
            title: const Text('رابط فارسی'),
            subtitle: const Text('Persian layout and navigation'),
            value: data.profile.language == 'fa',
            onChanged: (enabled) => save(
              data.copyWith(
                profile: data.profile.copyWith(language: enabled ? 'fa' : 'en'),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Box(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_calendar_outlined),
                title: const Text('Manage workout plan'),
                subtitle: Text('${data.plans.length} coach plan'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  c,
                  MaterialPageRoute(
                    builder: (_) => PlansPage(data: data, onSave: save),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: const Text('Exercise library'),
                subtitle: Text('${data.exercises.length} exercises'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showExerciseLibrary(c, data),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Box(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.storage_outlined),
                title: Text('Offline data'),
                subtitle: Text('Stored on this device only'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.copy_all_outlined),
                title: const Text('Copy backup'),
                subtitle: const Text('Copy all app data as JSON'),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: data.encode()));
                  if (c.mounted) {
                    ScaffoldMessenger.of(c).showSnackBar(
                      const SnackBar(content: Text('Backup copied.')),
                    );
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restore_outlined),
                title: const Text('Restore backup'),
                subtitle: const Text('Paste a Gym Bro JSON backup'),
                onTap: () => restoreBackup(c, save),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Future<void> editProfile(
  BuildContext context,
  AppData data,
  Future<void> Function(AppData) save,
) async {
  final profile = data.profile;
  final name = TextEditingController(text: profile.name);
  final email = TextEditingController(text: profile.email);
  final age = TextEditingController(text: '${profile.age}');
  final height = TextEditingController(text: '${profile.heightCm}');
  String goal = profile.goal;
  final updated = await showDialog<Profile>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        scrollable: true,
        title: const Text('Edit profile'),
        content: Column(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: age,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Age'),
            ),
            TextField(
              controller: height,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Height (cm)'),
            ),
            DropdownButtonFormField<String>(
              initialValue: goal,
              decoration: const InputDecoration(labelText: 'Goal'),
              items:
                  const [
                        'Muscle Gain',
                        'Fat Loss',
                        'Strength',
                        'General Fitness',
                      ]
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) setDialogState(() => goal = value);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsedAge = int.tryParse(age.text.trim());
              final parsedHeight = double.tryParse(height.text.trim());
              if (name.text.trim().isEmpty ||
                  email.text.trim().isEmpty ||
                  parsedAge == null ||
                  parsedHeight == null) {
                return;
              }
              Navigator.pop(
                dialogContext,
                profile.copyWith(
                  name: name.text.trim(),
                  email: email.text.trim(),
                  age: parsedAge,
                  heightCm: parsedHeight,
                  goal: goal,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 300));
  name.dispose();
  email.dispose();
  age.dispose();
  height.dispose();
  if (updated != null) await save(data.copyWith(profile: updated));
}

Future<void> restoreBackup(
  BuildContext context,
  Future<void> Function(AppData) save,
) async {
  final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
  if (!context.mounted) return;
  final controller = TextEditingController(text: clipboard?.text ?? '');
  String? error;
  final restored = await showDialog<AppData>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        scrollable: true,
        title: const Text('Restore backup'),
        content: Column(
          children: [
            TextField(
              controller: controller,
              minLines: 5,
              maxLines: 10,
              decoration: const InputDecoration(labelText: 'Backup JSON'),
            ),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              try {
                Navigator.pop(dialogContext, AppData.decode(controller.text));
              } on Object {
                setDialogState(() => error = 'This backup is not valid.');
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 300));
  controller.dispose();
  if (restored != null) await save(restored);
}

class Page extends StatelessWidget {
  const Page({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext c) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    child: child,
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext c) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CircleAvatar(
        radius: 14,
        backgroundColor: green,
        foregroundColor: Colors.black,
        child: Icon(Icons.bolt, size: 17),
      ),
      SizedBox(width: 8),
      Text('GYM BRO', style: TextStyle(fontWeight: FontWeight.w900)),
    ],
  );
}

class Heading extends StatelessWidget {
  const Heading(this.a, this.b, {super.key});
  final String a, b;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        a,
        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
      ),
      Text(b, style: const TextStyle(color: muted)),
    ],
  );
}

class TitleText extends StatelessWidget {
  const TitleText(this.t, {super.key});
  final String t;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 12),
    child: Text(
      t,
      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
    ),
  );
}

class Box extends StatelessWidget {
  const Box({super.key, required this.child, this.decoration = false});
  final Widget child;
  final bool decoration;
  @override
  Widget build(BuildContext c) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: decoration ? const Color(0xff35432b) : const Color(0xff2b302d),
      ),
      gradient: decoration
          ? const LinearGradient(colors: [Color(0xff1a2119), Color(0xff101210)])
          : null,
    ),
    child: child,
  );
}

class Metric extends StatelessWidget {
  const Metric(this.value, this.label, this.icon, {super.key});
  final String value, label;
  final IconData icon;
  @override
  Widget build(BuildContext c) => Box(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: green),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    ),
  );
}

class Trend extends CustomPainter {
  Trend(this.v);
  final List<double> v;
  @override
  void paint(Canvas c, Size s) {
    if (v.isEmpty) return;
    final p = Paint()
      ..color = green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final low = v.reduce((a, b) => a < b ? a : b),
        high = v.reduce((a, b) => a > b ? a : b),
        path = Path();
    if (v.length == 1) {
      c.drawCircle(
        Offset(s.width / 2, s.height / 2),
        4,
        p..style = PaintingStyle.fill,
      );
      return;
    }
    for (var i = 0; i < v.length; i++) {
      final x = i * s.width / (v.length - 1),
          y =
              s.height -
              15 -
              ((v[i] - low) / ((high - low) == 0 ? 1 : high - low)) *
                  (s.height - 30);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant Trend o) => o.v != v;
}

final primary = FilledButton.styleFrom(
  backgroundColor: green,
  foregroundColor: Colors.black,
  minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(fontWeight: FontWeight.w900),
);
String clock(int x) =>
    '${(x ~/ 60).toString().padLeft(2, '0')}:${(x % 60).toString().padLeft(2, '0')}';

String _profileInitial(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
}
