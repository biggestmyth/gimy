import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/widgets.dart';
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
        const Eyebrow('MAKE IT YOURS'),
        const SizedBox(height: 12),
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 36),
        const Eyebrow('TRAINING'),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Training program'),
          subtitle: Text(
            active
                ? 'Finish your active workout to edit.'
                : '${controller.state.workouts.length} workouts · edit names, order & sets',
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
          title: const Text('Language'),
          subtitle: Text(settings.languageCode == 'fa' ? 'فارسی' : 'English'),
          trailing: const Icon(Icons.language),
          onTap: controller.busy
              ? null
              : () async {
                  final code = await showDialog<String>(
                    context: context,
                    builder: (_) => SimpleDialog(
                      title: const Text('Language'),
                      children: [
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(context, 'en'),
                          child: const Text('English'),
                        ),
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(context, 'fa'),
                          child: const Text('فارسی'),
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
        const Eyebrow('RECOVERY'),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Rest between sets'),
          subtitle: const Text('A moment to reset after each set.'),
          value: settings.restEnabled,
          onChanged: controller.busy
              ? null
              : (value) => controller.changeRest(value, settings.restSeconds),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Default rest duration'),
          subtitle: Text(clockText(settings.restSeconds)),
          trailing: const Icon(Icons.tune),
          enabled: settings.restEnabled && !controller.busy,
          onTap: () => duration(context),
        ),
        ErrorBanner(controller.error),
        const SizedBox(height: 60),
        const Text(
          'gimy',
          style: TextStyle(
            fontSize: 24,
            color: subdued,
            letterSpacing: -1.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your program and sessions stay on this device.\nVersion 2.1.0 · Offline demo',
          style: TextStyle(color: subdued, height: 1.6, fontSize: 12),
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
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Rest duration'),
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
                    label: Text(clockText(seconds)),
                    onPressed: () => Navigator.pop(context, seconds),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: text,
            decoration: const InputDecoration(
              labelText: 'Custom duration (seconds)',
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              final n = int.tryParse(value ?? '');
              return n == null || n < 5 || n > 3600
                  ? 'Enter 5–3600 seconds.'
                  : null;
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (formKey.currentState!.validate()) {
            Navigator.pop(context, int.parse(text.text));
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
