import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/localization.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../program/program_page.dart';
import 'rest_duration.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});
  final GimyController controller;
  Future<void> duration(BuildContext context) async {
    final value = await showDialog<int>(
      context: context,
      builder: (_) =>
          _RestDurationDialog(seconds: controller.state.settings.restSeconds),
    );
    if (value != null) {
      await controller.changeRest(controller.state.settings.restEnabled, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = controller.state.settings;
    final active = controller.state.draft != null;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 8),
        Eyebrow(context.l10n.makeItYours),
        const SizedBox(height: 12),
        Text(
          context.l10n.settings,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 36),
        Eyebrow(context.l10n.training),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.trainingProgram),
          subtitle: Text(
            active
                ? context.l10n.finishActiveToEdit
                : context.l10n.programSummary(
                    context.numbers.integer(controller.state.workouts.length),
                  ),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          enabled: !active && !controller.busy,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProgramPage(controller: controller),
            ),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.language),
          subtitle: Text(
            settings.languageCode == 'fa'
                ? context.l10n.persian
                : context.l10n.english,
          ),
          trailing: const Icon(Icons.language),
          onTap: controller.busy
              ? null
              : () async {
                  final code = await showDialog<String>(
                    context: context,
                    builder: (_) => SimpleDialog(
                      title: Text(context.l10n.language),
                      children: [
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(context, 'en'),
                          child: Text(context.l10n.english),
                        ),
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(context, 'fa'),
                          child: Text(context.l10n.persian),
                        ),
                      ],
                    ),
                  );
                  if (code != null && code != settings.languageCode) {
                    await controller.changeLanguage(code);
                  }
                },
        ),
        const Divider(height: 40),
        Eyebrow(context.l10n.recovery),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.restBetweenSets),
          subtitle: Text(context.l10n.restHint),
          value: settings.restEnabled,
          onChanged: controller.busy
              ? null
              : (value) => controller.changeRest(value, settings.restSeconds),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.defaultRestDuration),
          subtitle: Text(context.numbers.clock(settings.restSeconds)),
          trailing: const Icon(Icons.tune),
          enabled: settings.restEnabled && !controller.busy,
          onTap: () => duration(context),
        ),
        ListTile(
          key: const Key('replay-tutorial'),
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.replayTutorial),
          subtitle: Text(context.l10n.replayTutorialHint),
          trailing: const Icon(Icons.replay_rounded),
          enabled: !controller.busy,
          onTap: controller.busy
              ? null
              : () async {
                  final success = await controller.replayTours();
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.l10n.tutorialReset)),
                    );
                  }
                },
        ),
        ErrorBanner(controller.error),
        const SizedBox(height: 60),
        Text(
          context.l10n.brandName,
          style: const TextStyle(
            fontSize: 24,
            color: subdued,
            letterSpacing: -1.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.offlineDescription,
          style: const TextStyle(color: subdued, height: 1.6, fontSize: 12),
        ),
      ],
    );
  }
}

class _RestDurationDialog extends StatefulWidget {
  const _RestDurationDialog({required this.seconds});
  final int seconds;
  @override
  State<_RestDurationDialog> createState() => _RestDurationDialogState();
}

class _RestDurationDialogState extends State<_RestDurationDialog> {
  late int minutes = (widget.seconds ~/ 60).clamp(0, 10);
  late int seconds = widget.seconds.remainder(60).clamp(0, 59);

  int get draftSeconds => minutes * 60 + seconds;
  bool get valid => isValidRestDuration(draftSeconds);
  bool get canSave =>
      shouldSaveCustomRest(saved: widget.seconds, draft: draftSeconds);

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(context.l10n.restDuration),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [30, 60, 90, 120]
              .map(
                (preset) => ChoiceChip(
                  label: Text(context.numbers.clock(preset)),
                  selected: widget.seconds == preset,
                  onSelected: (_) => Navigator.pop(context, preset),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Eyebrow(context.l10n.customDuration),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: Row(
            children: [
              Expanded(
                child: NumericWheel(
                  key: const Key('rest-minutes-wheel'),
                  label: context.l10n.minutes,
                  initialIndex: minutes,
                  count: 11,
                  valueLabel: (index) => context.numbers.twoDigits(index),
                  onChanged: (value) => setState(() => minutes = value),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
                child: Text(
                  context.l10n.timeSeparator,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
              Expanded(
                child: NumericWheel(
                  key: const Key('rest-seconds-wheel'),
                  label: context.l10n.seconds,
                  initialIndex: seconds,
                  count: 60,
                  valueLabel: (index) => context.numbers.twoDigits(index),
                  onChanged: (value) => setState(() => seconds = value),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: valid
                ? const SizedBox(key: Key('rest-duration-valid'))
                : Text(
                    context.l10n.durationRangeError,
                    key: const Key('rest-duration-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        child: canSave
            ? FilledButton(
                key: const Key('save-custom-rest'),
                onPressed: () => Navigator.pop(context, draftSeconds),
                child: Text(context.l10n.save),
              )
            : const SizedBox(key: Key('save-custom-rest-placeholder')),
      ),
    ],
  );
}
