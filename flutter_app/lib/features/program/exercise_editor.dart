import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'duration_input.dart';
import 'exercise_parameter_grid.dart';
import 'exercise_type_dropdown.dart';

class ExerciseGroupResult {
  const ExerciseGroupResult(this.exercises);
  final List<ProgramExercise> exercises;
}

class _MemberDraft {
  _MemberDraft({
    required String sets,
    required String reps,
    required String weight,
    required int durationSeconds,
    String drops = '1',
    this.initial,
    this.exerciseType = ExerciseType.standard,
    this.dropSet = false,
    this.pyramid = false,
  }) : name = TextEditingController(),
       sets = TextEditingController(text: sets),
       reps = TextEditingController(text: reps),
       weight = TextEditingController(text: weight),
       durationMinutes = TextEditingController(
         text: durationParts(durationSeconds).minutes,
       ),
       durationSeconds = TextEditingController(
         text: durationParts(durationSeconds).seconds,
       ),
       drops = TextEditingController(text: drops);

  factory _MemberDraft.fromExercise(ProgramExercise exercise) => _MemberDraft(
    sets: '${exercise.sets}',
    reps: '${exercise.reps}',
    weight: '${exercise.weight}',
    durationSeconds: exercise.defaultDurationSeconds ?? 120,
    drops: '${exercise.dropCount == 0 ? 1 : exercise.dropCount}',
    initial: exercise,
    exerciseType: exercise.exerciseType,
    dropSet: exercise.dropSetEnabled,
    pyramid: exercise.pyramidEnabled,
  )..name.text = exercise.name;

  final TextEditingController name;
  final TextEditingController sets;
  final TextEditingController reps;
  final TextEditingController weight;
  final TextEditingController durationMinutes;
  final TextEditingController durationSeconds;
  final TextEditingController drops;
  final ProgramExercise? initial;
  final stageFields =
      <String, ({TextEditingController weight, TextEditingController reps})>{};
  final manuallyEditedPyramidWeights = <String>{};
  final nameFocus = FocusNode();
  final setsFocus = FocusNode();
  final repsFocus = FocusNode();
  final weightFocus = FocusNode();
  ExerciseType exerciseType;
  bool dropSet;
  bool pyramid;

  void dispose() {
    name.dispose();
    sets.dispose();
    reps.dispose();
    weight.dispose();
    durationMinutes.dispose();
    durationSeconds.dispose();
    drops.dispose();
    nameFocus.dispose();
    setsFocus.dispose();
    repsFocus.dispose();
    weightFocus.dispose();
    for (final value in stageFields.values) {
      value.weight.dispose();
      value.reps.dispose();
    }
  }
}

class ExerciseEditor extends StatefulWidget {
  const ExerciseEditor({
    super.key,
    this.initial,
    this.initialGroup = const [],
    this.groups = const {},
  });
  final ProgramExercise? initial;
  final List<ProgramExercise> initialGroup;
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
  late final durationMinutes = TextEditingController(
    text: durationParts(widget.initial?.defaultDurationSeconds ?? 120).minutes,
  );
  late final durationSeconds = TextEditingController(
    text: durationParts(widget.initial?.defaultDurationSeconds ?? 120).seconds,
  );
  late final drops = TextEditingController(
    text:
        '${(widget.initial?.dropCount ?? 0) == 0 ? 1 : widget.initial!.dropCount}',
  );
  late final superSetName = TextEditingController(
    text: widget.initial?.superSetName ?? '',
  );
  late bool dropSet = widget.initial?.dropSetEnabled ?? false;
  late bool pyramid = widget.initial?.pyramidEnabled ?? false;
  late bool superset = widget.initial?.supersetGroupId != null;
  late ExerciseType exerciseType =
      widget.initial?.exerciseType ?? ExerciseType.standard;
  final newGroupId = newId();
  late final additionalMembers = <_MemberDraft>[];
  final formKey = GlobalKey<FormState>();
  final nameFocus = FocusNode();
  final setsFocus = FocusNode();
  final repsFocus = FocusNode();
  final weightFocus = FocusNode();
  final stageFields =
      <String, ({TextEditingController weight, TextEditingController reps})>{};
  final manuallyEditedPyramidWeights = <String>{};
  bool localizedInitialValues = false;
  late bool advancedExpanded;
  late bool superSetCountConfirmed;
  int pendingSuperSetSize = 2;
  int get setCount => (NumberFormatter.parseInt(sets.text) ?? 1).clamp(1, 30);
  int get stageCount => dropSet
      ? (NumberFormatter.parseInt(drops.text) ?? 1).clamp(1, 10) + 1
      : 1;
  int get groupSize => 1 + additionalMembers.length;

  _MemberDraft _newMemberDraft() =>
      _MemberDraft(sets: '3', reps: '10', weight: '0', durationSeconds: 120);

  @override
  void initState() {
    super.initState();
    final existingGroup = widget.initialGroup.isNotEmpty
        ? widget.initialGroup
        : widget.initial == null
        ? const <ProgramExercise>[]
        : <ProgramExercise>[widget.initial!];
    if (superset && existingGroup.length > 1) {
      additionalMembers.addAll(
        existingGroup.skip(1).map(_MemberDraft.fromExercise),
      );
    }
    advancedExpanded = superset || dropSet || pyramid;
    superSetCountConfirmed = superset && existingGroup.length >= 2;
    pendingSuperSetSize = existingGroup.length.clamp(2, 5);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (localizedInitialValues) return;
    final numbers = context.numbers;
    sets.text = numbers.integer(widget.initial?.sets ?? 3);
    reps.text = numbers.integer(widget.initial?.reps ?? 10);
    weight.text = numbers.decimal(widget.initial?.weight ?? 0);
    final parts = durationParts(widget.initial?.defaultDurationSeconds ?? 120);
    durationMinutes.text = numbers.integer(int.parse(parts.minutes));
    durationSeconds.text = numbers.integer(int.parse(parts.seconds));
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
          : set > 1 && pyramid
          ? StageTemplate(
              weight:
                  (NumberFormatter.parseDouble(
                        fields(set - 1, stage).weight.text,
                      ) ??
                      0) +
                  2.5,
              reps:
                  NumberFormatter.parseInt(fields(set - 1, stage).reps.text) ??
                  10,
            )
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
      durationMinutes,
      durationSeconds,
      drops,
      superSetName,
      ...stageFields.values.expand((v) => [v.weight, v.reps]),
    ]) {
      c.dispose();
    }
    for (final member in additionalMembers) {
      member.dispose();
    }
    for (final node in [nameFocus, setsFocus, repsFocus, weightFocus]) {
      node.dispose();
    }
    super.dispose();
  }

  InputDecoration editableDecoration(
    String label,
    FocusNode focusNode, {
    String? helperText,
    String? hintText,
  }) => InputDecoration(
    labelText: label,
    helperText: helperText,
    hintText: hintText,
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

  String? requiredText(String? value, String error) =>
      value == null || value.trim().isEmpty ? error : null;

  Future<bool> confirmAdvancedLoss() async =>
      await showGimyBottomSheet<bool>(
        context: context,
        builder: (dialogContext) => GimyPopupScaffold(
          title: context.l10n.discardChangesTitle,
          subtitle: context.l10n.discardChangesBody,
          maxContentHeight: 1,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(context.l10n.keepEditing),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(context.l10n.discard),
            ),
          ],
          child: const SizedBox.shrink(),
        ),
      ) ??
      false;

  Future<void> setGroupSize(int value) async {
    final size = value.clamp(2, 5);
    if (size < groupSize) {
      final removed = additionalMembers.skip(size - 1);
      final hasEnteredData = removed.any(
        (member) =>
            member.name.text.trim().isNotEmpty ||
            member.exerciseType != ExerciseType.standard ||
            member.sets.text != '3' ||
            member.reps.text != '10' ||
            member.weight.text != '0' ||
            durationFromParts(
                  member.durationMinutes.text,
                  member.durationSeconds.text,
                ) !=
                120 ||
            member.dropSet ||
            member.pyramid,
      );
      if (hasEnteredData) {
        final confirmed = await showGimyBottomSheet<bool>(
          context: context,
          builder: (dialogContext) => GimyPopupScaffold(
            title: context.l10n.reduceSuperSetTitle,
            subtitle: context.l10n.reduceSuperSetBody,
            maxContentHeight: 1,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                key: const Key('confirm-reduce-super-set'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(context.l10n.discard),
              ),
            ],
            child: const SizedBox.shrink(),
          ),
        );
        if (confirmed != true || !mounted) return;
      }
    }
    setState(() {
      while (additionalMembers.length < size - 1) {
        additionalMembers.add(_newMemberDraft());
      }
      while (additionalMembers.length > size - 1) {
        additionalMembers.removeLast().dispose();
      }
    });
  }

  void _toggleSuperset(bool value) {
    setState(() {
      superset = value;
      if (!value) {
        superSetCountConfirmed = false;
      } else if (additionalMembers.isNotEmpty) {
        superSetCountConfirmed = true;
      } else {
        pendingSuperSetSize = groupSize.clamp(2, 5);
        superSetCountConfirmed = false;
      }
    });
  }

  Future<void> _confirmSuperSetSize() async {
    await setGroupSize(pendingSuperSetSize);
    if (mounted) setState(() => superSetCountConfirmed = true);
  }

  Future<void> _removeMember(int index) async {
    if (groupSize <= 2) return;
    final confirmed = await showGimyBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.deleteExercise,
        subtitle: context.l10n.reduceSuperSetBody,
        maxContentHeight: 1,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(sheetContext, true),
            child: Text(context.l10n.deleteExercise),
          ),
        ],
        child: const SizedBox.shrink(),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => additionalMembers.removeAt(index).dispose());
  }

  void _moveMember(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= additionalMembers.length) return;
    setState(() {
      final member = additionalMembers.removeAt(index);
      additionalMembers.insert(target, member);
    });
  }

  ProgramExercise exerciseFromMember(
    _MemberDraft member,
    String groupId,
    String groupName,
  ) {
    final sets = member.exerciseType == ExerciseType.durationOnly
        ? 1
        : memberSetCount(member);
    final templates = <SetTemplate>[];
    if (member.exerciseType == ExerciseType.standard &&
        (member.dropSet || member.pyramid)) {
      for (var set = 1; set <= sets; set++) {
        templates.add(
          SetTemplate(
            number: set,
            stages: [
              for (var stage = 1; stage <= memberStageCount(member); stage++)
                StageTemplate(
                  weight: NumberFormatter.parseDouble(
                    memberFields(
                      member,
                      member.pyramid ? set : 1,
                      stage,
                    ).weight.text,
                  )!,
                  reps: NumberFormatter.parseInt(
                    memberFields(
                      member,
                      member.pyramid ? set : 1,
                      stage,
                    ).reps.text,
                  )!,
                ),
            ],
          ),
        );
      }
    }
    return ProgramExercise(
      id: member.initial?.id ?? newId(),
      name: member.name.text.trim(),
      sets: sets,
      reps: member.exerciseType == ExerciseType.standard
          ? NumberFormatter.parseInt(member.reps.text)!
          : 1,
      weight: member.exerciseType == ExerciseType.standard
          ? NumberFormatter.parseDouble(
              member.pyramid || member.dropSet
                  ? memberFields(member, 1, 1).weight.text
                  : member.weight.text,
            )!
          : 0,
      exerciseType: member.exerciseType,
      defaultDurationSeconds: member.exerciseType == ExerciseType.standard
          ? null
          : durationFromParts(
              member.durationMinutes.text,
              member.durationSeconds.text,
            ),
      superSetId: groupId,
      superSetName: groupName,
      dropSetEnabled:
          member.exerciseType == ExerciseType.standard && member.dropSet,
      dropCount: member.exerciseType == ExerciseType.standard && member.dropSet
          ? NumberFormatter.parseInt(member.drops.text)!
          : 0,
      pyramidEnabled:
          member.exerciseType == ExerciseType.standard && member.pyramid,
      setTemplates: templates,
    );
  }

  int memberSetCount(_MemberDraft member) =>
      (NumberFormatter.parseInt(member.sets.text) ?? 1).clamp(1, 30);

  int memberStageCount(_MemberDraft member) => member.dropSet
      ? (NumberFormatter.parseInt(member.drops.text) ?? 1).clamp(1, 10) + 1
      : 1;

  ({TextEditingController weight, TextEditingController reps}) memberFields(
    _MemberDraft member,
    int set,
    int stage,
  ) => member.stageFields.putIfAbsent('$set:$stage', () {
    final initial = member.initial;
    final fromInitial =
        initial != null && (initial.dropSetEnabled || initial.pyramidEnabled);
    final previous = set > 1 && member.pyramid && !fromInitial
        ? memberFields(member, set - 1, stage)
        : null;
    final template = fromInitial
        ? initial.templateFor(set, stage)
        : StageTemplate(
            weight:
                NumberFormatter.parseDouble(
                  previous?.weight.text ?? member.weight.text,
                ) ??
                0,
            reps:
                NumberFormatter.parseInt(
                  previous?.reps.text ?? member.reps.text,
                ) ??
                10,
          );
    return (
      weight: TextEditingController(
        text: context.numbers.decimal(
          template.weight + (previous == null ? 0 : 2.5),
        ),
      ),
      reps: TextEditingController(text: context.numbers.integer(template.reps)),
    );
  });

  void _propagatePyramidWeight({
    required int fromSet,
    required int stage,
    _MemberDraft? member,
  }) {
    final isMember = member != null;
    final count = isMember ? memberSetCount(member) : setCount;
    final manual = isMember
        ? member.manuallyEditedPyramidWeights
        : manuallyEditedPyramidWeights;
    final parsed = NumberFormatter.parseDouble(
      isMember
          ? memberFields(member, fromSet, stage).weight.text
          : fields(fromSet, stage).weight.text,
    );
    if (parsed == null) return;
    var previous = parsed;
    for (var next = fromSet + 1; next <= count; next++) {
      final key = '$next:$stage';
      if (manual.contains(key)) break;
      previous += 2.5;
      final controller = isMember
          ? memberFields(member, next, stage).weight
          : fields(next, stage).weight;
      controller.text = context.numbers.decimal(previous);
    }
  }

  void _editPyramidWeight({
    required int set,
    required int stage,
    _MemberDraft? member,
  }) {
    (member?.manuallyEditedPyramidWeights ?? manuallyEditedPyramidWeights).add(
      '$set:$stage',
    );
    _propagatePyramidWeight(fromSet: set, stage: stage, member: member);
  }

  FocusNode? _editableFocus(BuildContext fieldContext) {
    FocusNode? result;
    void visit(Element element) {
      if (result != null) return;
      final widget = element.widget;
      if (widget is EditableText) {
        result = widget.focusNode;
        return;
      }
      element.visitChildElements(visit);
    }

    (fieldContext as Element).visitChildElements(visit);
    return result;
  }

  Future<void> _focusFirstInvalid(
    Set<FormFieldState<Object?>> invalidFields,
  ) async {
    if (invalidFields.isEmpty) return;
    final ordered = invalidFields.toList()
      ..sort((a, b) {
        final aBox = a.context.findRenderObject() as RenderBox?;
        final bBox = b.context.findRenderObject() as RenderBox?;
        final aY = aBox?.localToGlobal(Offset.zero).dy ?? double.infinity;
        final bY = bBox?.localToGlobal(Offset.zero).dy ?? double.infinity;
        return aY.compareTo(bY);
      });
    final first = ordered.first;
    await Scrollable.ensureVisible(
      first.context,
      duration: interfaceMotion(context, 200),
      curve: Curves.easeOutCubic,
      alignment: .16,
    );
    if (!mounted) return;
    _editableFocus(first.context)?.requestFocus();
  }

  Future<void> save() async {
    if (superset &&
        (!superSetCountConfirmed || groupSize < 2 || groupSize > 5)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.superSetCountHint)));
      return;
    }
    final invalidFields = formKey.currentState!.validateGranularly();
    if (invalidFields.isNotEmpty) {
      await _focusFirstInvalid(invalidFields);
      return;
    }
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
    final groupId = widget.initial?.superSetId ?? newGroupId;
    final groupName = superSetName.text.trim().isEmpty
        ? context.l10n.defaultSuperSetName
        : superSetName.text.trim();
    final exercise = ProgramExercise(
      id: widget.initial?.id ?? newId(),
      name: name.text.trim(),
      sets: exerciseType == ExerciseType.durationOnly ? 1 : setCount,
      reps: exerciseType == ExerciseType.standard
          ? NumberFormatter.parseInt(reps.text)!
          : 1,
      weight: exerciseType == ExerciseType.standard
          ? NumberFormatter.parseDouble(
              pyramid || dropSet ? fields(1, 1).weight.text : weight.text,
            )!
          : 0,
      exerciseType: exerciseType,
      defaultDurationSeconds: exerciseType == ExerciseType.standard
          ? null
          : durationFromParts(durationMinutes.text, durationSeconds.text),
      superSetId: superset ? groupId : null,
      superSetName: superset ? groupName : null,
      dropSetEnabled: exerciseType == ExerciseType.standard && dropSet,
      dropCount: exerciseType == ExerciseType.standard && dropSet
          ? NumberFormatter.parseInt(drops.text)!
          : 0,
      pyramidEnabled: exerciseType == ExerciseType.standard && pyramid,
      setTemplates: templates,
    );
    if (superset) {
      Navigator.pop(
        context,
        ExerciseGroupResult(
          List.unmodifiable([
            exercise,
            for (final member in additionalMembers)
              exerciseFromMember(member, groupId, groupName),
          ]),
        ),
      );
      return;
    }
    if (widget.initialGroup.length > 1) {
      Navigator.pop(
        context,
        ExerciseGroupResult(
          List.unmodifiable([
            exercise,
            for (final member in additionalMembers)
              if (member.initial != null) member.initial!,
          ]),
        ),
      );
      return;
    }
    if (widget.initial != null || !superset) {
      Navigator.pop(context, exercise);
      return;
    }
  }

  String memberPreview(_MemberDraft member) {
    final memberName = member.name.text.trim();
    if (memberName.isEmpty) return context.l10n.exerciseNamePending;
    final summary = switch (member.exerciseType) {
      ExerciseType.standard => context.l10n.setsRepsWeight(
        member.sets.text,
        member.reps.text,
        member.pyramid || member.dropSet
            ? memberFields(member, 1, 1).weight.text
            : member.weight.text,
        '',
      ),
      ExerciseType.setsAndDuration => context.l10n.setsDurationSummary(
        member.sets.text,
        context.numbers.clock(
          durationFromParts(
                member.durationMinutes.text,
                member.durationSeconds.text,
              ) ??
              0,
        ),
      ),
      ExerciseType.durationOnly => context.l10n.totalDurationSummary(
        context.numbers.clock(
          durationFromParts(
                member.durationMinutes.text,
                member.durationSeconds.text,
              ) ??
              0,
        ),
      ),
    };
    return '$memberName · $summary';
  }

  Widget memberCard(_MemberDraft member, int index) => Card(
    margin: const EdgeInsetsDirectional.only(top: 16),
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      key: ValueKey('super-set-member-${index + 2}'),
      initiallyExpanded: true,
      title: Text(
        context.l10n.exerciseOfGroup(
          context.numbers.integer(index + 2),
          context.numbers.integer(groupSize),
        ),
      ),
      subtitle: Text(
        memberPreview(member),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      childrenPadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              tooltip: context.l10n.moveUpSuperset,
              onPressed: index > 0 ? () => _moveMember(index, -1) : null,
              icon: const Icon(Icons.arrow_upward_rounded),
            ),
            IconButton(
              tooltip: context.l10n.moveDownSuperset,
              onPressed: index < additionalMembers.length - 1
                  ? () => _moveMember(index, 1)
                  : null,
              icon: const Icon(Icons.arrow_downward_rounded),
            ),
            IconButton(
              tooltip: context.l10n.deleteExercise,
              onPressed: groupSize > 2 ? () => _removeMember(index) : null,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        ExerciseTypeDropdown(
          key: ValueKey('super-set-member-${index + 2}-exercise-type'),
          value: member.exerciseType,
          onChanged: (next) async {
            if (next != ExerciseType.standard &&
                (member.dropSet || member.pyramid) &&
                !await confirmAdvancedLoss()) {
              return;
            }
            if (!mounted) return;
            setState(() {
              member.exerciseType = next;
              if (next != ExerciseType.standard) {
                member.dropSet = false;
                member.pyramid = false;
              }
            });
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: ValueKey('super-set-member-${index + 2}-name'),
          controller: member.name,
          focusNode: member.nameFocus,
          maxLength: 100,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.exerciseName),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          errorBuilder: accessibleFieldErrorBuilder,
          validator: (value) =>
              requiredText(value, context.l10n.enterExerciseName),
          onChanged: (_) => setState(() {}),
        ),
        if (member.exerciseType == ExerciseType.setsAndDuration)
          TextFormField(
            key: ValueKey('super-set-member-${index + 2}-sets'),
            controller: member.sets,
            focusNode: member.setsFocus,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: context.l10n.defaultSets),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            errorBuilder: accessibleFieldErrorBuilder,
            validator: (value) => integer(value, 1, 30),
            onChanged: (_) => setState(() {}),
          ),
        if (member.exerciseType == ExerciseType.standard) ...[
          ExerciseParameterGrid(
            key: ValueKey('super-set-member-${index + 2}-parameters'),
            sets: member.sets,
            reps: member.reps,
            weight: member.pyramid || member.dropSet ? null : member.weight,
            setsFocus: member.setsFocus,
            repsFocus: member.repsFocus,
            weightFocus: member.weightFocus,
            setsKey: ValueKey('super-set-member-${index + 2}-sets'),
            repsKey: ValueKey('super-set-member-${index + 2}-reps'),
            weightKey: ValueKey('super-set-member-${index + 2}-weight'),
            setsValidator: (value) => integer(value, 1, 30),
            repsValidator: (value) => integer(value, 1, 100),
            weightValidator: validWeight,
            onChanged: () => setState(() {}),
          ),
          SwitchListTile(
            key: ValueKey('super-set-member-${index + 2}-drop-set'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.dropSet),
            value: member.dropSet,
            onChanged: (value) => setState(() => member.dropSet = value),
          ),
          if (member.dropSet)
            TextFormField(
              key: ValueKey('super-set-member-${index + 2}-drops'),
              controller: member.drops,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.l10n.numberOfDrops,
                helperText: context.l10n.dropCountHint,
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              errorBuilder: accessibleFieldErrorBuilder,
              validator: (value) => integer(value, 1, 10),
              onChanged: (_) => setState(() {}),
            ),
          SwitchListTile(
            key: ValueKey('super-set-member-${index + 2}-pyramid'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.pyramidWeight),
            subtitle: Text(context.l10n.pyramidHint),
            value: member.pyramid,
            onChanged: (value) => setState(() {
              member.pyramid = value;
              if (value) {
                member.stageFields.clear();
                member.manuallyEditedPyramidWeights.clear();
              }
            }),
          ),
          if (member.dropSet || member.pyramid)
            if (member.pyramid)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 12),
                child: Text(
                  context.l10n.pyramidTemplatesHint,
                  style: const TextStyle(color: subdued, height: 1.5),
                ),
              ),
          if (member.dropSet || member.pyramid)
            for (
              var set = 1;
              set <= (member.pyramid ? memberSetCount(member) : 1);
              set++
            ) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  member.pyramid
                      ? context.l10n.setDefaults(context.numbers.integer(set))
                      : context.l10n.stageDefaults,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              for (var stage = 1; stage <= memberStageCount(member); stage++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: ValueKey(
                            'super-set-member-${index + 2}-$set-$stage-weight',
                          ),
                          controller: memberFields(member, set, stage).weight,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: context.l10n.weightKg,
                          ),
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          errorBuilder: accessibleFieldErrorBuilder,
                          validator: validWeight,
                          onChanged: (_) => _editPyramidWeight(
                            set: set,
                            stage: stage,
                            member: member,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          key: ValueKey(
                            'super-set-member-${index + 2}-$set-$stage-reps',
                          ),
                          controller: memberFields(member, set, stage).reps,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: context.l10n.reps,
                          ),
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          errorBuilder: accessibleFieldErrorBuilder,
                          validator: (value) => integer(value, 1, 100),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
        ] else
          DurationInputFields(
            keyPrefix: 'super-set-member-${index + 2}-duration',
            minutes: member.durationMinutes,
            seconds: member.durationSeconds,
            label: member.exerciseType == ExerciseType.durationOnly
                ? context.l10n.totalDuration
                : context.l10n.durationPerSet,
            onChanged: () => setState(() {}),
          ),
      ],
    ),
  );

  Future<void> _changeExerciseType(ExerciseType next) async {
    if (next != ExerciseType.standard &&
        (dropSet || pyramid) &&
        !await confirmAdvancedLoss()) {
      return;
    }
    if (!mounted) return;
    setState(() {
      exerciseType = next;
      if (exerciseType != ExerciseType.standard) {
        dropSet = false;
        pyramid = false;
      }
    });
  }

  Widget _advancedOptions() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(context.l10n.superSetToggle),
        value: superset,
        onChanged: _toggleSuperset,
      ),
      if (superset && !superSetCountConfirmed) ...[
        Container(
          key: const Key('super-set-count-step'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.tokens.primary.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(GimyRadius.control),
            border: Border.all(
              color: context.tokens.primary.withValues(alpha: .45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.howManyExercises,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.superSetCountHint,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.tokens.muted, height: 1.5),
              ),
              const SizedBox(height: 14),
              GimySegmentedControl<int>(
                value: pendingSuperSetSize,
                items: {
                  for (var count = 2; count <= 5; count++)
                    count: context.numbers.integer(count),
                },
                onChanged: (value) =>
                    setState(() => pendingSuperSetSize = value),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('confirm-super-set-size'),
                onPressed: _confirmSuperSetSize,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(context.l10n.next),
              ),
            ],
          ),
        ),
      ],
      if (superset && superSetCountConfirmed) ...[
        TextFormField(
          key: const Key('super-set-name'),
          controller: superSetName,
          maxLength: 80,
          decoration: InputDecoration(
            labelText: context.l10n.superSetName,
            hintText: context.l10n.superSetNameHint,
          ),
          validator: (_) => null,
        ),
        Row(
          children: [
            Expanded(child: Text(context.l10n.howManyExercises)),
            IconButton(
              key: const Key('decrease-super-set-size'),
              onPressed: groupSize > 2
                  ? () => setGroupSize(groupSize - 1)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Semantics(
              label: context.l10n.howManyExercises,
              child: Text(
                context.numbers.integer(groupSize),
                key: const Key('super-set-size'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              key: const Key('increase-super-set-size'),
              onPressed: groupSize < 5
                  ? () => setGroupSize(groupSize + 1)
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
      if ((!superset || superSetCountConfirmed) &&
          exerciseType == ExerciseType.standard) ...[
        SwitchListTile(
          key: const Key('primary-drop-set'),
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
            autovalidateMode: AutovalidateMode.onUserInteraction,
            errorBuilder: accessibleFieldErrorBuilder,
            validator: (v) => integer(v, 1, 10),
            onChanged: (_) => setState(() {}),
          ),
        SwitchListTile(
          key: const Key('primary-pyramid'),
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.pyramidWeight),
          subtitle: Text(context.l10n.pyramidHint),
          value: pyramid,
          onChanged: (v) => setState(() {
            pyramid = v;
            if (v) {
              for (final field in stageFields.values) {
                field.weight.dispose();
                field.reps.dispose();
              }
              stageFields.clear();
              manuallyEditedPyramidWeights.clear();
            }
          }),
        ),
        if (dropSet || pyramid) ...[
          Text(
            pyramid
                ? context.l10n.pyramidTemplatesHint
                : context.l10n.reusedStageDefaults,
            style: const TextStyle(color: subdued, height: 1.5),
          ),
          for (var n = 1; n <= (pyramid ? setCount : 1); n++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                pyramid
                    ? context.l10n.setDefaults(context.numbers.integer(n))
                    : context.l10n.stageDefaults,
                style: const TextStyle(fontWeight: FontWeight.w700),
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
                        padding: const EdgeInsetsDirectional.only(bottom: 8),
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
                            key: ValueKey('template-$n-$stage-weight'),
                            controller: fields(n, stage).weight,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: context.l10n.weightKg,
                            ),
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            errorBuilder: accessibleFieldErrorBuilder,
                            validator: validWeight,
                            onChanged: (_) =>
                                _editPyramidWeight(set: n, stage: stage),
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
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            errorBuilder: accessibleFieldErrorBuilder,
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
  );

  Widget _parameters() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (exerciseType == ExerciseType.setsAndDuration)
        TextFormField(
          controller: sets,
          focusNode: setsFocus,
          keyboardType: TextInputType.number,
          decoration: editableDecoration(
            context.l10n.defaultSets,
            setsFocus,
            helperText: context.l10n.defaultSetsHint,
          ),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          errorBuilder: accessibleFieldErrorBuilder,
          validator: (v) => integer(v, 1, 30),
          onChanged: (_) => setState(() {}),
        ),
      if (exerciseType == ExerciseType.standard)
        ExerciseParameterGrid(
          key: const Key('primary-exercise-parameters'),
          sets: sets,
          reps: reps,
          weight: pyramid || dropSet ? null : weight,
          setsFocus: setsFocus,
          repsFocus: repsFocus,
          weightFocus: weightFocus,
          setsKey: const Key('default-sets'),
          repsKey: const Key('default-reps'),
          weightKey: const Key('default-weight'),
          setsValidator: (value) => integer(value, 1, 30),
          repsValidator: (value) => integer(value, 1, 100),
          weightValidator: validWeight,
          onChanged: () => setState(() {}),
        )
      else if (exerciseType == ExerciseType.durationOnly)
        DurationInputFields(
          key: const Key('default-duration'),
          keyPrefix: 'default-duration',
          minutes: durationMinutes,
          seconds: durationSeconds,
          label: exerciseType == ExerciseType.durationOnly
              ? context.l10n.totalDuration
              : context.l10n.durationPerSet,
        )
      else
        DurationInputFields(
          key: const Key('default-duration'),
          keyPrefix: 'default-duration',
          minutes: durationMinutes,
          seconds: durationSeconds,
          label: context.l10n.durationPerSet,
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => GimyPopupScaffold(
    title: widget.initial == null
        ? context.l10n.addExercise
        : context.l10n.editExercise,
    maxContentHeight: (MediaQuery.sizeOf(context).height * .66)
        .clamp(320.0, 640.0)
        .toDouble(),
    actions: [
      TextButton.icon(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close_rounded),
        label: Text(context.l10n.cancel),
      ),
      FilledButton.icon(
        onPressed: save,
        icon: const Icon(Icons.check_rounded),
        label: Text(context.l10n.saveExercise),
      ),
    ],
    child: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FormSectionCard(
                key: const Key('exercise-information'),
                title: context.l10n.exerciseInformationTitle,
                description: context.l10n.exerciseInformationHint,
                icon: Icons.fitness_center_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (superset && superSetCountConfirmed) ...[
                      Eyebrow(
                        context.l10n.exerciseOfGroup(
                          context.numbers.integer(1),
                          context.numbers.integer(groupSize),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('exercise-name'),
                      controller: name,
                      focusNode: nameFocus,
                      maxLength: 100,
                      decoration: editableDecoration(
                        context.l10n.exerciseName,
                        nameFocus,
                        hintText: context.l10n.exerciseNameHint,
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      errorBuilder: accessibleFieldErrorBuilder,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? context.l10n.enterExerciseName
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FormSectionCard(
                key: const Key('exercise-type-section'),
                title: context.l10n.exerciseTypeLabel,
                icon: Icons.category_outlined,
                child: ExerciseTypeDropdown(
                  key: const Key('exercise-type-selector'),
                  value: exerciseType,
                  onChanged: _changeExerciseType,
                ),
              ),
              const SizedBox(height: 12),
              FormSectionCard(
                key: const Key('exercise-parameters'),
                title: context.l10n.exerciseParametersTitle,
                description: context.l10n.exerciseParametersHint,
                icon: Icons.straighten_rounded,
                child: AnimatedSwitcher(
                  duration: interfaceMotion(context, 180),
                  child: KeyedSubtree(
                    key: ValueKey(exerciseType),
                    child: _parameters(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FormSectionCard(
                key: const Key('set-options'),
                title: context.l10n.setOptions,
                description: context.l10n.advancedOptionsHint,
                icon: Icons.tune_rounded,
                onHeaderTap: () =>
                    setState(() => advancedExpanded = !advancedExpanded),
                trailing: AnimatedRotation(
                  turns: advancedExpanded ? .5 : 0,
                  duration: interfaceMotion(context),
                  child: const Icon(Icons.keyboard_arrow_down_rounded),
                ),
                child: AnimatedSwitcher(
                  duration: interfaceMotion(context),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SizeTransition(
                      sizeFactor: animation,
                      alignment: Alignment.topCenter,
                      child: child,
                    ),
                  ),
                  child: advancedExpanded
                      ? KeyedSubtree(
                          key: const Key('advanced-options-open'),
                          child: _advancedOptions(),
                        )
                      : const SizedBox(
                          key: Key('advanced-options-closed'),
                          height: 0,
                        ),
                ),
              ),
              if (superset && superSetCountConfirmed) ...[
                const SizedBox(height: 8),
                for (var index = 0; index < additionalMembers.length; index++)
                  memberCard(additionalMembers[index], index),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
