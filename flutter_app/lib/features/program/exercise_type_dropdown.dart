import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/models.dart';
import '../../l10n/l10n.dart';

class ExerciseTypeDropdown extends StatelessWidget {
  const ExerciseTypeDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ExerciseType value;
  final ValueChanged<ExerciseType> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <(ExerciseType, String, String, IconData)>[
      (
        ExerciseType.durationOnly,
        context.l10n.exerciseTypeDurationOnly,
        context.l10n.exerciseTypeDurationOnlyHint,
        Icons.timer_outlined,
      ),
      (
        ExerciseType.setsAndDuration,
        context.l10n.exerciseTypeSetsAndDuration,
        context.l10n.exerciseTypeSetsAndDurationHint,
        Icons.repeat_rounded,
      ),
      (
        ExerciseType.standard,
        context.l10n.exerciseTypeStandard,
        context.l10n.exerciseTypeStandardHint,
        Icons.fitness_center_rounded,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in options) ...[
          _ExerciseTypeCard(
            key: ValueKey('exercise-type-${option.$1.name}'),
            selected: option.$1 == value,
            title: option.$2,
            description: option.$3,
            icon: option.$4,
            onTap: () => onChanged(option.$1),
          ),
          if (option != options.last) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ExerciseTypeCard extends StatelessWidget {
  const _ExerciseTypeCard({
    super.key,
    required this.selected,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final selectedSurface = Color.alphaBlend(
      tokens.primary.withValues(
        alpha: Theme.of(context).brightness == Brightness.dark ? .22 : .14,
      ),
      tokens.canvas,
    );
    final selectedText = tokens.foreground;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title؛ $description',
      child: GimyPressable(
        onTap: onTap,
        semanticLabel: title,
        borderRadius: BorderRadius.circular(GimyRadius.control),
        child: AnimatedContainer(
          duration: gimyMotion(context, 200),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? selectedSurface : tokens.glass,
            borderRadius: BorderRadius.circular(GimyRadius.control),
            border: Border.all(
              color: selected ? tokens.primary : tokens.glassBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: selected ? tokens.primary : tokens.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected ? selectedText : tokens.foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: selected ? selectedText : tokens.muted,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedSwitcher(
                duration: gimyMotion(context, 180),
                child: selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        key: const Key('selected-check'),
                        color: tokens.primary,
                      )
                    : Icon(
                        Icons.circle_outlined,
                        key: const Key('unselected-check'),
                        color: tokens.muted,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
