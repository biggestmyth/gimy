import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/localization.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../program/program_page.dart';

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
  late final text = TextEditingController(text: '${widget.seconds}');
  final formKey = GlobalKey<FormState>();
  bool localizedInitialValue = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (localizedInitialValue) return;
    text.text = context.numbers.integer(widget.seconds);
    localizedInitialValue = true;
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(context.l10n.restDuration),
    content: Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            children: [30, 60, 90, 120, 180]
                .map(
                  (seconds) => ActionChip(
                    label: Text(context.numbers.clock(seconds)),
                    onPressed: () => Navigator.pop(context, seconds),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: text,
            decoration: InputDecoration(
              labelText: context.l10n.customDurationSeconds,
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              final n = NumberFormatter.parseInt(value ?? '');
              return n == null || n < 5 || n > 3600
                  ? context.l10n.durationRangeError
                  : null;
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: () {
          if (formKey.currentState!.validate()) {
            Navigator.pop(context, NumberFormatter.parseInt(text.text));
          }
        },
        child: Text(context.l10n.save),
      ),
    ],
  );
}
