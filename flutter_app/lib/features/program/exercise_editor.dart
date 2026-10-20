import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/widgets.dart';

class ExerciseEditor extends StatefulWidget {
  const ExerciseEditor({super.key, this.initial, this.groups = const {}});
  final ProgramExercise? initial;
  final Map<String, String> groups;
  @override
  State<ExerciseEditor> createState() => _ExerciseEditorState();
}

class _ExerciseEditorState extends State<ExerciseEditor> {
  late final name = TextEditingController(text: widget.initial?.name ?? '');
  late final sets = TextEditingController(text: '${widget.initial?.sets ?? 3}');
  late final reps = TextEditingController(
    text: '${widget.initial?.reps ?? 10}',
  );
  late final weight = TextEditingController(
    text: numberText(widget.initial?.weight ?? 0),
  );
  late final drops = TextEditingController(
    text:
        '${(widget.initial?.dropCount ?? 0) == 0 ? 1 : widget.initial!.dropCount}',
  );
  late bool dropSet = widget.initial?.dropSetEnabled ?? false;
  late bool pyramid = widget.initial?.pyramidEnabled ?? false;
  late bool superset = widget.initial?.supersetGroupId != null;
  late String group = widget.initial?.supersetGroupId ?? '__new__';
  final newGroupId = newId();
  final formKey = GlobalKey<FormState>();
  final stageFields =
      <String, ({TextEditingController weight, TextEditingController reps})>{};
  int get setCount => (int.tryParse(sets.text) ?? 1).clamp(1, 30);
  int get stageCount =>
      dropSet ? (int.tryParse(drops.text) ?? 1).clamp(1, 10) + 1 : 1;
  ({TextEditingController weight, TextEditingController reps}) fields(
    int set,
    int stage,
  ) {
    return stageFields.putIfAbsent('$set:$stage', () {
      final initial = widget.initial;
      final t =
          initial != null && (initial.dropSetEnabled || initial.pyramidEnabled)
          ? initial.templateFor(set, stage)
          : StageTemplate(
              weight: double.tryParse(weight.text.replaceAll(',', '.')) ?? 0,
              reps: int.tryParse(reps.text) ?? 10,
            );
      return (
        weight: TextEditingController(text: numberText(t.weight)),
        reps: TextEditingController(text: '${t.reps}'),
      );
    });
  }

  @override
  void dispose() {
    for (final c in [
      name,
      sets,
      reps,
      weight,
      drops,
      ...stageFields.values.expand((v) => [v.weight, v.reps]),
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? integer(String? v, int min, int max) {
    final n = int.tryParse(v ?? '');
    return n == null || n < min || n > max ? 'Enter $min–$max.' : null;
  }

  String? validWeight(String? v) {
    final n = double.tryParse((v ?? '').replaceAll(',', '.'));
    return n == null || !StageTemplate(weight: n, reps: 1).valid
        ? 'Use 0–500 kg, in 0.5 kg steps.'
        : null;
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    final templates = <SetTemplate>[];
    if (pyramid || dropSet) {
      for (var n = 1; n <= setCount; n++) {
        templates.add(
          SetTemplate(
            number: n,
            stages: [
              for (var stage = 1; stage <= stageCount; stage++)
                StageTemplate(
                  weight: double.parse(
                    fields(
                      pyramid ? n : 1,
                      stage,
                    ).weight.text.replaceAll(',', '.'),
                  ),
                  reps: int.parse(fields(pyramid ? n : 1, stage).reps.text),
                ),
            ],
          ),
        );
      }
    }
    Navigator.pop(
      context,
      ProgramExercise(
        id: widget.initial?.id ?? newId(),
        name: name.text.trim(),
        sets: setCount,
        reps: int.parse(reps.text),
        weight: double.parse(weight.text.replaceAll(',', '.')),
        supersetGroupId: superset
            ? (group == '__new__' ? newGroupId : group)
            : null,
        dropSetEnabled: dropSet,
        dropCount: dropSet ? int.parse(drops.text) : 0,
        pyramidEnabled: pyramid,
        setTemplates: templates,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.initial == null ? 'Add exercise' : 'Edit exercise'),
    content: SizedBox(
      width: 360,
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: name,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Exercise name'),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter an exercise name.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: sets,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Default sets'),
              validator: (v) => integer(v, 1, 30),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: reps,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Default reps'),
              validator: (v) => integer(v, 1, 100),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: weight,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Default weight (kg)',
                helperText: '0–500 kg, in 0.5 kg steps',
              ),
              validator: validWeight,
            ),
            const SizedBox(height: 12),
            ExpansionTile(
              key: const Key('set-options'),
              tilePadding: EdgeInsets.zero,
              title: const Text('Set Options'),
              initiallyExpanded: superset || dropSet || pyramid,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Add to Superset'),
                  value: superset,
                  onChanged: (v) => setState(() => superset = v),
                ),
                if (superset)
                  DropdownButtonFormField<String>(
                    key: const Key('superset-group'),
                    initialValue: group,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Superset group',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '__new__',
                        child: Text('Create new superset'),
                      ),
                      for (final entry in widget.groups.entries)
                        DropdownMenuItem(
                          value: entry.key,
                          child: Text(
                            entry.value,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if (group != '__new__' &&
                          !widget.groups.containsKey(group))
                        DropdownMenuItem(
                          value: group,
                          child: const Text('Current superset'),
                        ),
                    ],
                    onChanged: (v) => setState(() => group = v!),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Drop Set'),
                  value: dropSet,
                  onChanged: (v) => setState(() => dropSet = v),
                ),
                if (dropSet)
                  TextFormField(
                    controller: drops,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Number of drops',
                      helperText: '1 initial stage + drops (up to 10)',
                    ),
                    validator: (v) => integer(v, 1, 10),
                    onChanged: (_) => setState(() {}),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pyramid Weight'),
                  subtitle: const Text(
                    'Different weight and reps for each set',
                  ),
                  value: pyramid,
                  onChanged: (v) => setState(() => pyramid = v),
                ),
                if (dropSet || pyramid) ...[
                  if (dropSet && !pyramid)
                    const Text(
                      'These stage defaults are reused for every set.',
                      style: TextStyle(color: subdued),
                    ),
                  for (var n = 1; n <= (pyramid ? setCount : 1); n++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          pyramid ? 'Set $n defaults' : 'Stage defaults',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    for (var stage = 1; stage <= stageCount; stage++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (dropSet)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  stage == 1
                                      ? 'Initial stage'
                                      : 'Drop ${stage - 1}',
                                  style: const TextStyle(color: subdued),
                                ),
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    key: ValueKey('template-$n-$stage-weight'),
                                    controller: fields(n, stage).weight,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: const InputDecoration(
                                      labelText: 'Weight (kg)',
                                    ),
                                    validator: validWeight,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    key: ValueKey('template-$n-$stage-reps'),
                                    controller: fields(n, stage).reps,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Reps',
                                    ),
                                    validator: (v) => integer(v, 1, 100),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: save, child: const Text('Save exercise')),
    ],
  );
}
