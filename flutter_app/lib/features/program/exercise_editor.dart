import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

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
    text: '${widget.initial?.weight ?? 0}',
  );
  late final duration = TextEditingController(
    text: _clock(widget.initial?.defaultDurationSeconds ?? 120),
  );
  late final drops = TextEditingController(
    text:
        '${(widget.initial?.dropCount ?? 0) == 0 ? 1 : widget.initial!.dropCount}',
  );
  late bool dropSet = widget.initial?.dropSetEnabled ?? false;
  late bool pyramid = widget.initial?.pyramidEnabled ?? false;
  late bool superset = widget.initial?.supersetGroupId != null;
  late ExerciseType exerciseType =
      widget.initial?.exerciseType ?? ExerciseType.standard;
  late String group = widget.initial?.supersetGroupId ?? '__new__';
  final newGroupId = newId();
  final formKey = GlobalKey<FormState>();
  final nameFocus = FocusNode();
  final setsFocus = FocusNode();
  final repsFocus = FocusNode();
  final weightFocus = FocusNode();
  final durationFocus = FocusNode();
  final stageFields =
      <String, ({TextEditingController weight, TextEditingController reps})>{};
  bool localizedInitialValues = false;
  int get setCount => (NumberFormatter.parseInt(sets.text) ?? 1).clamp(1, 30);
  int get stageCount => dropSet
      ? (NumberFormatter.parseInt(drops.text) ?? 1).clamp(1, 10) + 1
      : 1;

  static String _clock(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  int? parseDuration(String value) {
    final parts = NumberFormatter.normalize(value).trim().split(':');
    if (parts.length != 2) return null;
    final minutes = int.tryParse(parts[0]);
    final seconds = int.tryParse(parts[1]);
    if (minutes == null ||
        seconds == null ||
        minutes < 0 ||
        minutes > 59 ||
        seconds < 0 ||
        seconds > 59) {
      return null;
    }
    final total = minutes * 60 + seconds;
    return total >= 1 ? total : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (localizedInitialValues) return;
    final numbers = context.numbers;
    sets.text = numbers.integer(widget.initial?.sets ?? 3);
    reps.text = numbers.integer(widget.initial?.reps ?? 10);
    weight.text = numbers.decimal(widget.initial?.weight ?? 0);
    duration.text = numbers.clock(
      widget.initial?.defaultDurationSeconds ?? 120,
    );
    drops.text = numbers.integer(
      (widget.initial?.dropCount ?? 0) == 0 ? 1 : widget.initial!.dropCount,
    );
    localizedInitialValues = true;
  }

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
              weight: NumberFormatter.parseDouble(weight.text) ?? 0,
              reps: NumberFormatter.parseInt(reps.text) ?? 10,
            );
      return (
        weight: TextEditingController(text: context.numbers.decimal(t.weight)),
        reps: TextEditingController(text: context.numbers.integer(t.reps)),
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
      duration,
      drops,
      ...stageFields.values.expand((v) => [v.weight, v.reps]),
    ]) {
      c.dispose();
    }
    for (final node in [
      nameFocus,
      setsFocus,
      repsFocus,
      weightFocus,
      durationFocus,
    ]) {
      node.dispose();
    }
    super.dispose();
  }

  InputDecoration editableDecoration(
    String label,
    FocusNode focusNode, {
    String? helperText,
  }) => InputDecoration(
    labelText: label,
    helperText: helperText,
    suffixIcon: IconButton(
      tooltip: context.l10n.editField(label),
      onPressed: focusNode.requestFocus,
      icon: const Icon(Icons.edit_outlined, size: 20),
    ),
  );

  String? integer(String? v, int min, int max) {
    final n = NumberFormatter.parseInt(v ?? '');
    return n == null || n < min || n > max
        ? context.l10n.integerRangeError(
            context.numbers.integer(min),
            context.numbers.integer(max),
          )
        : null;
  }

  String? validWeight(String? v) {
    final n = NumberFormatter.parseDouble(v ?? '');
    return n == null || !StageTemplate(weight: n, reps: 1).valid
        ? context.l10n.weightRangeError
        : null;
  }

  String? validDuration(String? value) => parseDuration(value ?? '') == null
      ? context.l10n.durationInputError
      : null;

  void save() {
    if (!formKey.currentState!.validate()) return;
    final templates = <SetTemplate>[];
    if (exerciseType == ExerciseType.standard && (pyramid || dropSet)) {
      for (var n = 1; n <= setCount; n++) {
        templates.add(
          SetTemplate(
            number: n,
            stages: [
              for (var stage = 1; stage <= stageCount; stage++)
                StageTemplate(
                  weight: NumberFormatter.parseDouble(
                    fields(pyramid ? n : 1, stage).weight.text,
                  )!,
                  reps: NumberFormatter.parseInt(
                    fields(pyramid ? n : 1, stage).reps.text,
                  )!,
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
        sets: exerciseType == ExerciseType.durationOnly ? 1 : setCount,
        reps: exerciseType == ExerciseType.standard
            ? NumberFormatter.parseInt(reps.text)!
            : 1,
        weight: exerciseType == ExerciseType.standard
            ? NumberFormatter.parseDouble(weight.text)!
            : 0,
        exerciseType: exerciseType,
        defaultDurationSeconds: exerciseType == ExerciseType.standard
            ? null
            : parseDuration(duration.text),
        supersetGroupId: superset
            ? (group == '__new__' ? newGroupId : group)
            : null,
        dropSetEnabled: exerciseType == ExerciseType.standard && dropSet,
        dropCount: exerciseType == ExerciseType.standard && dropSet
            ? NumberFormatter.parseInt(drops.text)!
            : 0,
        pyramidEnabled: exerciseType == ExerciseType.standard && pyramid,
        setTemplates: templates,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(
      widget.initial == null
          ? context.l10n.addExercise
          : context.l10n.editExercise,
    ),
    content: SizedBox(
      width: 360,
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExpansionTile(
              key: const Key('set-options'),
              tilePadding: EdgeInsets.zero,
              title: Text(context.l10n.setOptions),
              initiallyExpanded: superset || dropSet || pyramid,
              children: [
                SegmentedButton<ExerciseType>(
                  key: const Key('exercise-type-selector'),
                  direction: Axis.vertical,
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ExerciseType.standard,
                      label: Text(context.l10n.exerciseTypeStandard),
                    ),
                    ButtonSegment(
                      value: ExerciseType.setsAndDuration,
                      label: Text(context.l10n.exerciseTypeSetsAndDuration),
                    ),
                    ButtonSegment(
                      value: ExerciseType.durationOnly,
                      label: Text(context.l10n.exerciseTypeDurationOnly),
                    ),
                  ],
                  selected: {exerciseType},
                  onSelectionChanged: (selection) => setState(() {
                    exerciseType = selection.single;
                    if (exerciseType != ExerciseType.standard) {
                      dropSet = false;
                      pyramid = false;
                    }
                  }),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.addToSuperset),
                  value: superset,
                  onChanged: (v) => setState(() => superset = v),
                ),
                if (superset)
                  DropdownButtonFormField<String>(
                    key: const Key('superset-group'),
                    initialValue: group,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.supersetGroup,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '__new__',
                        child: Text(context.l10n.createNewSuperset),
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
                          child: Text(context.l10n.currentSuperset),
                        ),
                    ],
                    onChanged: (v) => setState(() => group = v!),
                  ),
                if (exerciseType == ExerciseType.standard) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.dropSet),
                    value: dropSet,
                    onChanged: (v) => setState(() => dropSet = v),
                  ),
                  if (dropSet)
                    TextFormField(
                      controller: drops,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.l10n.numberOfDrops,
                        helperText: context.l10n.dropCountHint,
                      ),
                      validator: (v) => integer(v, 1, 10),
                      onChanged: (_) => setState(() {}),
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.pyramidWeight),
                    subtitle: Text(context.l10n.pyramidHint),
                    value: pyramid,
                    onChanged: (v) => setState(() => pyramid = v),
                  ),
                  if (dropSet || pyramid) ...[
                    if (dropSet && !pyramid)
                      Text(
                        context.l10n.reusedStageDefaults,
                        style: const TextStyle(color: subdued),
                      ),
                    for (var n = 1; n <= (pyramid ? setCount : 1); n++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            pyramid
                                ? context.l10n.setDefaults(
                                    context.numbers.integer(n),
                                  )
                                : context.l10n.stageDefaults,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      for (var stage = 1; stage <= stageCount; stage++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (dropSet)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    bottom: 8,
                                  ),
                                  child: Text(
                                    stage == 1
                                        ? context.l10n.initialStage
                                        : context.l10n.dropNumber(
                                            context.numbers.integer(stage - 1),
                                          ),
                                    style: const TextStyle(color: subdued),
                                  ),
                                ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      key: ValueKey(
                                        'template-$n-$stage-weight',
                                      ),
                                      controller: fields(n, stage).weight,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: InputDecoration(
                                        labelText: context.l10n.weightKg,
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
                                      decoration: InputDecoration(
                                        labelText: context.l10n.reps,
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
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: name,
              focusNode: nameFocus,
              maxLength: 100,
              decoration: editableDecoration(
                context.l10n.exerciseName,
                nameFocus,
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? context.l10n.enterExerciseName
                  : null,
            ),
            const _FieldDivider(key: Key('exercise-name-divider')),
            if (exerciseType != ExerciseType.durationOnly) ...[
              TextFormField(
                controller: sets,
                focusNode: setsFocus,
                keyboardType: TextInputType.number,
                decoration: editableDecoration(
                  context.l10n.defaultSets,
                  setsFocus,
                ),
                validator: (v) => integer(v, 1, 30),
                onChanged: (_) => setState(() {}),
              ),
              const _FieldDivider(key: Key('default-sets-divider')),
            ],
            if (exerciseType == ExerciseType.standard) ...[
              TextFormField(
                controller: reps,
                focusNode: repsFocus,
                keyboardType: TextInputType.number,
                decoration: editableDecoration(
                  context.l10n.defaultReps,
                  repsFocus,
                ),
                validator: (v) => integer(v, 1, 100),
              ),
              const _FieldDivider(key: Key('default-reps-divider')),
              TextFormField(
                controller: weight,
                focusNode: weightFocus,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: editableDecoration(
                  context.l10n.defaultWeightKg,
                  weightFocus,
                  helperText: context.l10n.weightRangeHint,
                ),
                validator: validWeight,
              ),
            ] else
              TextFormField(
                key: const Key('default-duration'),
                controller: duration,
                focusNode: durationFocus,
                keyboardType: TextInputType.datetime,
                decoration: editableDecoration(
                  exerciseType == ExerciseType.durationOnly
                      ? context.l10n.totalDuration
                      : context.l10n.durationPerSet,
                  durationFocus,
                  helperText: context.l10n.durationInputHint,
                ),
                validator: validDuration,
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(onPressed: save, child: Text(context.l10n.saveExercise)),
    ],
  );
}

class _FieldDivider extends StatelessWidget {
  const _FieldDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Divider(
      height: 1,
      thickness: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    ),
  );
}
