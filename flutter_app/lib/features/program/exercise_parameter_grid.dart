import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

Widget accessibleFieldErrorBuilder(BuildContext context, String message) =>
    Semantics(
      key: const Key('accessible-field-error'),
      container: true,
      liveRegion: true,
      label: message,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );

class ExerciseParameterGrid extends StatelessWidget {
  const ExerciseParameterGrid({
    super.key,
    required this.sets,
    required this.reps,
    required this.setsValidator,
    required this.repsValidator,
    this.weight,
    this.weightValidator,
    this.setsFocus,
    this.repsFocus,
    this.weightFocus,
    this.setsKey,
    this.repsKey,
    this.weightKey,
    this.onChanged,
  });

  final TextEditingController sets;
  final TextEditingController reps;
  final TextEditingController? weight;
  final FormFieldValidator<String> setsValidator;
  final FormFieldValidator<String> repsValidator;
  final FormFieldValidator<String>? weightValidator;
  final FocusNode? setsFocus;
  final FocusNode? repsFocus;
  final FocusNode? weightFocus;
  final Key? setsKey;
  final Key? repsKey;
  final Key? weightKey;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final count = weight == null ? 2 : 3;
      const gap = 10.0;
      final oneRow = constraints.maxWidth >= (count == 3 ? 360 : 250);
      final width = oneRow
          ? (constraints.maxWidth - gap * (count - 1)) / count
          : constraints.maxWidth;
      return Wrap(
        key: const Key('exercise-parameter-grid'),
        spacing: gap,
        runSpacing: 12,
        children: [
          _field(
            context,
            width: width,
            key: setsKey,
            controller: sets,
            focusNode: setsFocus,
            label: context.l10n.defaultSets,
            hint: '۳',
            validator: setsValidator,
            inputAction: TextInputAction.next,
          ),
          _field(
            context,
            width: width,
            key: repsKey,
            controller: reps,
            focusNode: repsFocus,
            label: context.l10n.defaultReps,
            hint: '۱۰',
            validator: repsValidator,
            inputAction: weight == null
                ? TextInputAction.done
                : TextInputAction.next,
          ),
          if (weight != null)
            _field(
              context,
              width: width,
              key: weightKey,
              controller: weight!,
              focusNode: weightFocus,
              label: context.l10n.defaultWeightKg,
              hint: '۰',
              suffix: context.l10n.kilogramUnit,
              decimal: true,
              validator: weightValidator!,
              inputAction: TextInputAction.done,
            ),
        ],
      );
    },
  );

  Widget _field(
    BuildContext context, {
    required double width,
    required Key? key,
    required TextEditingController controller,
    required FocusNode? focusNode,
    required String label,
    required String hint,
    required FormFieldValidator<String> validator,
    required TextInputAction inputAction,
    bool decimal = false,
    String? suffix,
  }) => SizedBox(
    width: width,
    child: TextFormField(
      key: key,
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      textInputAction: inputAction,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      errorBuilder: accessibleFieldErrorBuilder,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        constraints: const BoxConstraints(minHeight: 56),
      ),
      validator: validator,
      onChanged: (_) => onChanged?.call(),
    ),
  );
}
