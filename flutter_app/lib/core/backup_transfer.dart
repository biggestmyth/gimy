import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'app_controller.dart';
import 'backup.dart';
import 'backup_files.dart';
import 'csv_backup.dart';
import 'design_system.dart';
import 'localization.dart';
import 'models.dart';

class BackupTransferFlow {
  const BackupTransferFlow({
    required this.controller,
    this.files = const BackupFileService(),
  });

  final GimyController controller;
  final BackupFileService files;

  Future<void> showActions(
    BuildContext context, {
    required BackupScope scope,
    LocalState? exportState,
    VoidCallback? onImported,
  }) async {
    final action = await showGimyBottomSheet<_TransferAction>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.transferData,
        subtitle: context.l10n.transferDataHint,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: Text(context.l10n.cancel),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TransferActionTile(
              key: const Key('transfer-export'),
              icon: Icons.file_upload_outlined,
              title: scope == BackupScope.plan
                  ? context.l10n.exportData
                  : context.l10n.exportHistory,
              subtitle: scope == BackupScope.plan
                  ? context.l10n.exportPlan
                  : context.l10n.exportData,
              onTap: () => Navigator.pop(sheetContext, _TransferAction.export),
            ),
            const SizedBox(height: 10),
            _TransferActionTile(
              key: const Key('transfer-import'),
              icon: Icons.file_download_outlined,
              title: scope == BackupScope.plan
                  ? context.l10n.importData
                  : context.l10n.importHistory,
              subtitle: scope == BackupScope.plan
                  ? context.l10n.importPlan
                  : context.l10n.importData,
              onTap: () => Navigator.pop(sheetContext, _TransferAction.import),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    if (action == _TransferAction.export) {
      await export(context, scope: scope, state: exportState);
    } else {
      await import(context, scope: scope, onImported: onImported);
    }
  }

  Future<void> export(
    BuildContext context, {
    required BackupScope scope,
    LocalState? state,
  }) async {
    try {
      final date = DateTime.now().toIso8601String().split('T').first;
      final contents = state == null
          ? controller.createCsv(scope)
          : encodeCsvBackup(state, scope);
      final saved = await files.saveCsv(
        fileName: 'gimy-${scope.name}-$date.csv',
        contents: contents,
      );
      if (saved && context.mounted) {
        _message(context, context.l10n.backupExported);
      }
    } catch (error) {
      if (context.mounted) _message(context, backupError(context, error));
    }
  }

  Future<void> import(
    BuildContext context, {
    required BackupScope scope,
    VoidCallback? onImported,
  }) async {
    if (controller.state.draft != null) {
      _message(context, context.l10n.finishActiveToImport);
      return;
    }
    try {
      final source = await files.pickData();
      if (source == null || !context.mounted) return;
      final decoded = decodeImportData(source);
      final preview = narrowBackupScope(decoded, scope);
      if (preview.isEmpty) throw const BackupException('empty');
      final mode = await _preview(context, preview);
      if (mode == null || !context.mounted) return;
      if (mode == ImportMode.replace) {
        final confirmed = await _confirmReplace(context, scope);
        if (!confirmed || !context.mounted) return;
        await files.writeSafetyBackup(
          controller.createBackup(BackupScope.all, await files.appVersion()),
        );
      }
      final result = await controller.importBackup(
        source,
        mode,
        expectedScope: scope,
      );
      onImported?.call();
      if (context.mounted) {
        _message(
          context,
          context.l10n.backupImported(
            context.numbers.integer(result.workoutsAdded),
            context.numbers.integer(result.sessionsAdded),
            context.numbers.integer(result.skipped),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) _message(context, backupError(context, error));
    }
  }

  Future<ImportMode?> _preview(BuildContext context, BackupData preview) =>
      showGimyBottomSheet<ImportMode>(
        context: context,
        builder: (sheetContext) => GimyPopupScaffold(
          title: context.l10n.importBackupTitle,
          subtitle: context.l10n.importGuideBody,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: Text(context.l10n.cancel),
            ),
            OutlinedButton(
              key: const Key('merge-backup'),
              onPressed: () => Navigator.pop(sheetContext, ImportMode.merge),
              child: Text(context.l10n.addBackup),
            ),
            FilledButton(
              key: const Key('replace-backup'),
              onPressed: () => Navigator.pop(sheetContext, ImportMode.replace),
              child: Text(context.l10n.replaceBackup),
            ),
          ],
          child: Semantics(
            container: true,
            label: context.l10n.importBackupTitle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (preview.scope.includesPlan)
                  _PreviewRow(
                    label: context.l10n.backupProgramCountLabel,
                    value: context.numbers.integer(preview.programCount),
                  ),
                _PreviewRow(
                  label: context.l10n.backupWorkoutCountLabel,
                  value: context.numbers.integer(preview.workoutCount),
                ),
                _PreviewRow(
                  label: context.l10n.backupExerciseCountLabel,
                  value: context.numbers.integer(preview.exerciseCount),
                ),
                _PreviewRow(
                  label: context.l10n.backupSessionCountLabel,
                  value: context.numbers.integer(preview.history.length),
                ),
                _PreviewRow(
                  label: context.l10n.backupFileSizeLabel,
                  value: '${context.numbers.integer(preview.fileSizeBytes)} B',
                ),
              ],
            ),
          ),
        ),
      );

  Future<bool> _confirmReplace(BuildContext context, BackupScope scope) async =>
      await showGimyBottomSheet<bool>(
        context: context,
        builder: (sheetContext) => GimyPopupScaffold(
          title: context.l10n.replaceBackupTitle,
          subtitle: switch (scope) {
            BackupScope.plan => context.l10n.replacePlanBody,
            BackupScope.history => context.l10n.replaceHistoryBody,
            BackupScope.all => context.l10n.replaceAllBody,
          },
          maxContentHeight: 1,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(sheetContext, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              key: const Key('confirm-replace-backup'),
              onPressed: () => Navigator.pop(sheetContext, true),
              child: Text(context.l10n.replaceBackup),
            ),
          ],
          child: const SizedBox.shrink(),
        ),
      ) ??
      false;

  static String backupError(BuildContext context, Object error) {
    if (error is BackupException) {
      if (error.row != null) {
        final reason = error.code == 'csvHeaders'
            ? context.l10n.csvHeadersInvalid
            : context.l10n.csvValueInvalid;
        return context.l10n.csvRowInvalid(
          context.numbers.integer(error.row!),
          reason,
        );
      }
      return switch (error.code) {
        'newerVersion' => context.l10n.backupNewerVersion,
        'duplicates' => context.l10n.backupDuplicateIds,
        'tooLarge' => context.l10n.backupTooLarge,
        'empty' => context.l10n.backupEmpty,
        'scope' => context.l10n.backupScopeInvalid,
        'activeSession' => context.l10n.finishActiveToImport,
        _ => context.l10n.backupInvalid,
      };
    }
    return context.l10n.backupFileError;
  }

  static void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

enum _TransferAction { export, import }

class _TransferActionTile extends StatelessWidget {
  const _TransferActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      minTileHeight: 72,
      leading: Icon(icon, color: context.tokens.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: onTap,
    ),
  );
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );
}
