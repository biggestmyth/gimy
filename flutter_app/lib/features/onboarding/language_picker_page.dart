import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

class LanguagePickerPage extends StatelessWidget {
  const LanguagePickerPage({super.key, required this.controller});

  final GimyController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(28, 24, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.brandName,
              style: const TextStyle(
                color: accent,
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: -2,
              ),
            ),
            const Spacer(),
            Text(
              context.l10n.chooseLanguage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 32,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 32),
            _LanguageButton(
              key: const Key('initial-language-en'),
              label: context.l10n.english,
              onPressed: controller.busy
                  ? null
                  : () => controller.chooseInitialLanguage('en'),
            ),
            const SizedBox(height: 16),
            _LanguageButton(
              key: const Key('initial-language-fa'),
              label: context.l10n.persian,
              onPressed: controller.busy
                  ? null
                  : () => controller.chooseInitialLanguage('fa'),
            ),
            ErrorBanner(controller.error),
            const Spacer(),
          ],
        ),
      ),
    ),
  );
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 72,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: accent),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    ),
  );
}
