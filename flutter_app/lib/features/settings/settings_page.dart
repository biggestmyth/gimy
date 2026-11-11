import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../program/program_catalog_page.dart';
import 'rest_duration.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});
  final GimyController controller;
  Future<void> duration(BuildContext context) async {
    final value = await showGimyBottomSheet<int>(
      context: context,
      builder: (_) =>
          _RestDurationDialog(seconds: controller.state.settings.restSeconds),
    );
    if (value != null) {
      await controller.changeRest(controller.state.settings.restEnabled, value);
    }
  }

  Future<void> language(BuildContext context) async {
    final selected = controller.state.settings.languageCode;
    final code = await showGimyBottomSheet<String>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.language,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: Text(context.l10n.cancel),
          ),
        ],
        child: GimySegmentedControl<String>(
          value: selected,
          items: {'fa': context.l10n.persian, 'en': context.l10n.english},
          onChanged: (value) => Navigator.pop(sheetContext, value),
        ),
      ),
    );
    if (code != null &&
        code != controller.state.settings.languageCode &&
        context.mounted) {
      await controller.changeLanguage(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = controller.state.settings;
    final active = controller.state.draft != null;
    final availablePrograms = controller.state.programs
        .where((program) => !program.archived)
        .length;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 8),
        Eyebrow(context.l10n.makeItYours),
        const SizedBox(height: 12),
        Text(
          context.l10n.settings,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 36),
        Eyebrow(context.l10n.training),
        const SizedBox(height: 12),
        GlassSurface(
          strong: true,
          child: Column(
            children: [
              ListTile(
                title: Text(context.l10n.trainingProgram),
                subtitle: Text(
                  active
                      ? context.l10n.activeSessionProgramGuard
                      : context.l10n.programsSummary(
                          context.numbers.integer(availablePrograms),
                          controller.state.activeProgram.name,
                        ),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                enabled: !controller.busy,
                onTap: controller.busy
                    ? null
                    : () => Navigator.push(
                        context,
                        GimyPageRoute(
                          builder: (_) =>
                              ProgramCatalogPage(controller: controller),
                        ),
                      ),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(context.l10n.language),
                subtitle: Text(
                  settings.languageCode == 'fa'
                      ? context.l10n.persian
                      : context.l10n.english,
                ),
                trailing: const Icon(Icons.language_rounded),
                onTap: controller.busy ? null : () => language(context),
              ),
            ],
          ),
        ),
        const Divider(height: 40),
        Eyebrow(context.l10n.recovery),
        const SizedBox(height: 12),
        GlassSurface(
          strong: true,
          child: Column(
            children: [
              SwitchListTile(
                title: Text(context.l10n.restBetweenSets),
                subtitle: Text(context.l10n.restHint),
                value: settings.restEnabled,
                onChanged: controller.busy
                    ? null
                    : (value) =>
                          controller.changeRest(value, settings.restSeconds),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('rest-duration-settings'),
                title: Text(context.l10n.defaultRestDuration),
                subtitle: Text(context.numbers.clock(settings.restSeconds)),
                trailing: const Icon(Icons.tune_rounded),
                enabled: settings.restEnabled && !controller.busy,
                onTap: () => duration(context),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('replay-tutorial'),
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
            ],
          ),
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
  Widget build(BuildContext context) => GimyPopupScaffold(
    title: context.l10n.restDuration,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      AnimatedSwitcher(
        duration: interfaceMotion(context),
        child: canSave
            ? FilledButton(
                key: const Key('save-custom-rest'),
                onPressed: () => Navigator.pop(context, draftSeconds),
                child: Text(context.l10n.save),
              )
            : const SizedBox(key: Key('save-custom-rest-placeholder')),
      ),
    ],
    child: SingleChildScrollView(
      child: Column(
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
              duration: interfaceMotion(context),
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
    ),
  );
}
