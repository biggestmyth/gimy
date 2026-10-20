import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models.dart';

const _green = Color(0xffB7F746);
const _surface = Color(0xff151817);
const _muted = Color(0xff98A19C);

class PlanEditorPage extends StatefulWidget {
  const PlanEditorPage({
    super.key,
    required this.data,
    required this.onSave,
    this.planId,
  });

  final AppData data;
  final Future<void> Function(AppData data) onSave;
  final String? planId;

  @override
  State<PlanEditorPage> createState() => _PlanEditorPageState();
}

class _PlanEditorPageState extends State<PlanEditorPage> {
  late final TextEditingController _nameController;
  late List<Exercise> _library;
  late List<PlannedExercise> _exercises;
  late WorkoutPlan _workingPlan;
  late int _weekday;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _workingPlan = widget.planId == null
        ? WorkoutPlan(
            id: const Uuid().v4(),
            name: 'New workout',
            muscles: const [],
            weekday: DateTime.saturday,
            exercises: const [],
          )
        : widget.data.plans.firstWhere((plan) => plan.id == widget.planId);
    _weekday = _workingPlan.weekday;
    _nameController = TextEditingController(text: _workingPlan.name);
    _library = List.of(widget.data.exercises);
    _exercises = List.of(_workingPlan.exercises);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Exercise? _findExercise(String id) =>
      _library.where((exercise) => exercise.id == id).firstOrNull;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Edit workout plan'),
      actions: [
        TextButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save'),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Changes apply to future workouts only.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Workout name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: _weekday,
                  decoration: const InputDecoration(
                    labelText: 'Training day',
                    border: OutlineInputBorder(),
                  ),
                  items: List.generate(
                    7,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text(_weekdayName(index + 1)),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) setState(() => _weekday = value);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _exercises.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Add at least one exercise to this plan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted),
                      ),
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    itemCount: _exercises.length,
                    onReorderItem: (oldIndex, newIndex) {
                      setState(() {
                        final item = _exercises.removeAt(oldIndex);
                        _exercises.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final planned = _exercises[index];
                      final exercise = _findExercise(planned.exerciseId);
                      return Card(
                        key: ValueKey('${planned.exerciseId}-$index'),
                        color: _surface,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                          leading: ReorderableDragStartListener(
                            index: index,
                            child: const Padding(
                              padding: EdgeInsets.all(10),
                              child: Icon(Icons.drag_handle),
                            ),
                          ),
                          title: Text(
                            exercise?.name ?? 'Missing exercise',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${planned.sets} sets · ${planned.minReps}–${planned.maxReps} reps · ${planned.targetWeightKg} kg · ${planned.restSeconds}s rest',
                          ),
                          onTap: () => _editTarget(index),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') _editTarget(index);
                              if (value == 'delete') {
                                setState(() => _exercises.removeAt(index));
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Remove from plan'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              children: [
                OutlinedButton.icon(
                  onPressed: _addFromLibrary,
                  icon: const Icon(Icons.playlist_add),
                  label: const Text('ADD FROM LIBRARY'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _createExercise,
                  icon: const Icon(Icons.add),
                  label: const Text('CREATE NEW EXERCISE'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _editTarget(int index) async {
    final current = _exercises[index];
    final sets = TextEditingController(text: '${current.sets}');
    final minReps = TextEditingController(text: '${current.minReps}');
    final maxReps = TextEditingController(text: '${current.maxReps}');
    final weight = TextEditingController(text: '${current.targetWeightKg}');
    final rest = TextEditingController(text: '${current.restSeconds}');
    String? error;

    final updated = await showDialog<PlannedExercise>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: Text(_findExercise(current.exerciseId)?.name ?? 'Exercise'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _numberField(sets, 'Sets'),
              _numberField(minReps, 'Minimum reps'),
              _numberField(maxReps, 'Maximum reps'),
              _numberField(weight, 'Target weight (kg)', decimal: true),
              _numberField(rest, 'Rest (seconds)'),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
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
                final parsedSets = int.tryParse(sets.text.trim());
                final parsedMin = int.tryParse(minReps.text.trim());
                final parsedMax = int.tryParse(maxReps.text.trim());
                final parsedWeight = _parseDecimal(weight.text);
                final parsedRest = int.tryParse(rest.text.trim());
                final valid =
                    parsedSets != null &&
                    parsedSets >= 1 &&
                    parsedSets <= 20 &&
                    parsedMin != null &&
                    parsedMin >= 1 &&
                    parsedMax != null &&
                    parsedMax >= parsedMin &&
                    parsedMax <= 100 &&
                    parsedWeight != null &&
                    parsedWeight >= 0 &&
                    parsedWeight <= 1000 &&
                    parsedRest != null &&
                    parsedRest >= 0 &&
                    parsedRest <= 600;
                if (!valid) {
                  setDialogState(
                    () => error = 'Enter valid sets, reps, weight, and rest.',
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  PlannedExercise(
                    exerciseId: current.exerciseId,
                    sets: parsedSets,
                    minReps: parsedMin,
                    maxReps: parsedMax,
                    targetWeightKg: parsedWeight,
                    restSeconds: parsedRest,
                  ),
                );
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );

    if (updated != null && mounted) {
      setState(() => _exercises[index] = updated);
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    sets.dispose();
    minReps.dispose();
    maxReps.dispose();
    weight.dispose();
    rest.dispose();
  }

  Widget _numberField(
    TextEditingController controller,
    String label, {
    bool decimal = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      decoration: InputDecoration(labelText: label),
    ),
  );

  Future<void> _addFromLibrary() async {
    final used = _exercises.map((item) => item.exerciseId).toSet();
    final available = _library
        .where((exercise) => !used.contains(exercise.id))
        .toList();
    final selected = await showModalBottomSheet<Exercise>(
      context: context,
      backgroundColor: _surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: available.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(28),
                child: Text(
                  'Every library exercise is already in this plan.',
                  textAlign: TextAlign.center,
                ),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  const ListTile(
                    title: Text(
                      'Add from exercise library',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  for (final exercise in available)
                    ListTile(
                      leading: const Icon(Icons.fitness_center),
                      title: Text(exercise.name),
                      subtitle: Text(exercise.primaryMuscle),
                      onTap: () => Navigator.pop(sheetContext, exercise),
                    ),
                ],
              ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _exercises.add(_defaultTarget(selected.id)));
    }
  }

  Future<void> _createExercise() async {
    final name = TextEditingController();
    final muscle = TextEditingController();
    final secondary = TextEditingController();
    final instructions = TextEditingController();
    String? error;
    final created = await showDialog<Exercise>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: const Text('Create new exercise'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Exercise name'),
              ),
              TextField(
                controller: muscle,
                decoration: const InputDecoration(labelText: 'Primary muscle'),
              ),
              TextField(
                controller: secondary,
                decoration: const InputDecoration(
                  labelText: 'Secondary muscles (comma-separated)',
                ),
              ),
              TextField(
                controller: instructions,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Instructions'),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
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
                final cleanName = name.text.trim();
                final cleanMuscle = muscle.text.trim();
                if (cleanName.isEmpty || cleanMuscle.isEmpty) {
                  setDialogState(
                    () => error =
                        'Exercise name and primary muscle are required.',
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  Exercise(
                    id: const Uuid().v4(),
                    name: cleanName,
                    primaryMuscle: cleanMuscle,
                    secondaryMuscles: secondary.text
                        .split(',')
                        .map((item) => item.trim())
                        .where((item) => item.isNotEmpty)
                        .toList(),
                    instructions: instructions.text.trim().isEmpty
                        ? 'Perform each repetition with control.'
                        : instructions.text.trim(),
                    alternativeIds: const [],
                  ),
                );
              },
              child: const Text('Create & add'),
            ),
          ],
        ),
      ),
    );
    if (created != null && mounted) {
      setState(() {
        _library.add(created);
        _exercises.add(_defaultTarget(created.id));
      });
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    name.dispose();
    muscle.dispose();
    secondary.dispose();
    instructions.dispose();
  }

  PlannedExercise _defaultTarget(String exerciseId) => PlannedExercise(
    exerciseId: exerciseId,
    sets: 3,
    minReps: 8,
    maxReps: 12,
    targetWeightKg: 0,
    restSeconds: 90,
  );

  Future<void> _save() async {
    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one exercise.')),
      );
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    final muscles = _exercises
        .map((item) => _findExercise(item.exerciseId)?.primaryMuscle)
        .whereType<String>()
        .toSet()
        .toList();
    final updatedPlan = WorkoutPlan(
      id: _workingPlan.id,
      name: _nameController.text.trim().isEmpty
          ? _workingPlan.name
          : _nameController.text.trim(),
      muscles: muscles.isEmpty ? _workingPlan.muscles : muscles,
      weekday: _weekday,
      exercises: List.unmodifiable(_exercises),
      notes: _workingPlan.notes,
    );
    try {
      await widget.onSave(
        widget.data.copyWith(
          exercises: List.unmodifiable(_library),
          plans: widget.planId == null
              ? [...widget.data.plans, updatedPlan]
              : widget.data.plans
                    .map(
                      (plan) => plan.id == updatedPlan.id ? updatedPlan : plan,
                    )
                    .toList(),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  double? _parseDecimal(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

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
