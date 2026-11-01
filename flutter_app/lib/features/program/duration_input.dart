import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../l10n/l10n.dart';
import 'exercise_parameter_grid.dart';

const maxExerciseDurationSeconds = 24 * 60 * 60;

int? durationFromParts(String minutes, String seconds) {
  final parsedMinutes = NumberFormatter.parseInt(minutes);
  final parsedSeconds = NumberFormatter.parseInt(seconds);
  if (parsedMinutes == null ||
      parsedSeconds == null ||
      parsedMinutes < 0 ||
      parsedSeconds < 0 ||
      parsedSeconds > 59) {
    return null;
  }
  final total = parsedMinutes * 60 + parsedSeconds;
  return total >= 1 && total <= maxExerciseDurationSeconds ? total : null;
}

({String minutes, String seconds}) durationParts(int totalSeconds) =>
    (minutes: '${totalSeconds ~/ 60}', seconds: '${totalSeconds % 60}');

class DurationInputFields extends StatelessWidget {
  const DurationInputFields({
    super.key,
    required this.minutes,
    required this.seconds,
    required this.label,
    required this.keyPrefix,
    this.onChanged,
  });

  final TextEditingController minutes;
  final TextEditingController seconds;
  final String label;
  final String keyPrefix;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: ValueKey('$keyPrefix-minutes'),
              controller: minutes,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: context.l10n.minutes),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              errorBuilder: accessibleFieldErrorBuilder,
              validator: (value) {
                final parsed = NumberFormatter.parseInt(value ?? '');
                if (parsed == null || parsed < 0 || parsed > 1440) {
                  return context.l10n.minutesInputError;
                }
                if (durationFromParts(value ?? '', seconds.text) == null) {
                  return context.l10n.durationPartsInputError;
                }
                return null;
              },
              onChanged: (_) => onChanged?.call(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              key: ValueKey('$keyPrefix-seconds'),
              controller: seconds,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: context.l10n.seconds),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              errorBuilder: accessibleFieldErrorBuilder,
              validator: (value) {
                final parsed = NumberFormatter.parseInt(value ?? '');
                if (parsed == null || parsed < 0 || parsed > 59) {
                  return context.l10n.secondsInputError;
                }
                return null;
              },
              onChanged: (_) => onChanged?.call(),
            ),
          ),
        ],
      ),
    ],
  );
}
