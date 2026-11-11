import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_controller.dart';
import '../../core/backup.dart';
import '../../core/backup_transfer.dart';
import '../../core/design_system.dart';
import '../../core/localization.dart';
import '../../core/models.dart';
import '../../l10n/l10n.dart';
import '../workout_session/session_page.dart';
import 'program_page.dart';

class ProgramCatalogPage extends StatelessWidget {
  const ProgramCatalogPage({super.key, required this.controller});

  final GimyController controller;

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openActiveWorkout(BuildContext context) => Navigator.push(
    context,
    GimyPageRoute<void>(
      settings: const RouteSettings(name: activeSessionRouteName),
      builder: (_) => SessionPage(controller: controller),
    ),
  );

  Future<void> _editActiveProgram(BuildContext context) => Navigator.push(
    context,
    GimyPageRoute<void>(builder: (_) => ProgramPage(controller: controller)),
  );

  bool _hasCurrentNameConflict(TrainingProgram program) {
    final name = program.name.trim().toLowerCase();
    return controller.state.programs.any(
      (item) =>
          item.id != program.id &&
          !item.archived &&
          item.name.trim().toLowerCase() == name,
    );
  }

  Future<bool> _editName(
    BuildContext context, {
    TrainingProgram? program,
  }) async {
    if (controller.state.draft != null) {
      _message(context, context.l10n.activeSessionProgramGuard);
      return false;
    }
    final name = await showGimyBottomSheet<String>(
      context: context,
      builder: (_) => _ProgramNameSheet(
        initialName: program?.name,
        programs: controller.state.programs,
        editingId: program?.id,
      ),
    );
    if (name == null || !context.mounted) return false;
    final success = program == null
        ? await controller.createProgram(name)
        : await controller.renameProgram(program.id, name);
    if (!context.mounted) return success;
    _message(
      context,
      success
          ? program == null
                ? context.l10n.programCreated
                : context.l10n.programRenamed
          : context.l10n.programActionFailed,
    );
    return success;
  }

  Future<void> _activate(BuildContext context, TrainingProgram program) async {
    if (controller.state.draft != null) {
      _message(context, context.l10n.activeSessionProgramGuard);
      return;
    }
    final success = await controller.activateProgram(program.id);
    if (!context.mounted) return;
    _message(
      context,
      success
          ? context.l10n.programActivated
          : context.l10n.programActionFailed,
    );
  }

  Future<void> _archive(BuildContext context, TrainingProgram program) async {
    if (program.id == controller.state.activeProgramId) {
      _message(context, context.l10n.activeProgramArchiveBlocked);
      return;
    }
    if (controller.state.draft != null) {
      _message(context, context.l10n.activeSessionProgramGuard);
      return;
    }
    final confirmed = await showGimyBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.archiveProgramTitle(program.name),
        subtitle: context.l10n.archiveProgramBody,
        maxContentHeight: 1,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirm-archive-program'),
            onPressed: () => Navigator.pop(sheetContext, true),
            child: Text(context.l10n.archiveProgram),
          ),
        ],
        child: const SizedBox.shrink(),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final success = await controller.archiveProgram(program.id);
    if (!context.mounted) return;
    _message(
      context,
      success ? context.l10n.programArchived : context.l10n.programActionFailed,
    );
  }

  Future<void> _restore(BuildContext context, TrainingProgram program) async {
    if (controller.state.draft != null) {
      _message(context, context.l10n.activeSessionProgramGuard);
      return;
    }
    if (_hasCurrentNameConflict(program)) {
      _message(context, context.l10n.restoreNameConflict);
      final renamed = await _editName(context, program: program);
      if (!renamed || !context.mounted) return;
    }
    final success = await controller.restoreProgram(program.id);
    if (!context.mounted) return;
    _message(
      context,
      success ? context.l10n.programRestored : context.l10n.programActionFailed,
    );
  }

  Future<void> _showActions(
    BuildContext context,
    TrainingProgram program,
  ) async {
    final active = program.id == controller.state.activeProgramId;
    await showGimyBottomSheet<void>(
      context: context,
      builder: (sheetContext) => GimyPopupScaffold(
        title: context.l10n.programOptions(program.name),
        child: ListView(
          shrinkWrap: true,
          children: [
            if (active)
              ListTile(
                key: Key('edit-program-${program.id}'),
                leading: const Icon(Icons.edit_note_rounded),
                title: Text(context.l10n.editActiveProgram),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _editActiveProgram(context);
                },
              ),
            if (!program.archived && !active)
              ListTile(
                key: Key('activate-program-${program.id}'),
                leading: const Icon(Icons.check_circle_outline_rounded),
                title: Text(context.l10n.activateProgram),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _activate(context, program);
                },
              ),
            ListTile(
              key: Key('rename-program-${program.id}'),
              leading: const Icon(Icons.drive_file_rename_outline_rounded),
              title: Text(context.l10n.renameProgram),
              onTap: () {
                Navigator.pop(sheetContext);
                _editName(context, program: program);
              },
            ),
            if (program.archived)
              ListTile(
                key: Key('restore-program-${program.id}'),
                leading: const Icon(Icons.unarchive_outlined),
                title: Text(context.l10n.restoreProgram),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _restore(context, program);
                },
              )
            else
              ListTile(
                key: Key('archive-program-${program.id}'),
                leading: const Icon(Icons.archive_outlined),
                title: Text(context.l10n.archiveProgram),
                subtitle: active
                    ? Text(context.l10n.activeProgramArchiveBlocked)
                    : null,
                enabled: !active,
                onTap: active
                    ? null
                    : () {
                        Navigator.pop(sheetContext);
                        _archive(context, program);
                      },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final activeId = controller.state.activeProgramId;
      final current =
          controller.state.programs
              .where((program) => !program.archived)
              .toList()
            ..sort((a, b) {
              if (a.id == activeId) return -1;
              if (b.id == activeId) return 1;
              return b.updatedAt.compareTo(a.updatedAt);
            });
      final archived =
          controller.state.programs
              .where((program) => program.archived)
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return Scaffold(
        key: const Key('program-catalog-page'),
        appBar: AppBar(
          title: Text(context.l10n.trainingPrograms),
          actions: [
            IconButton(
              key: const Key('program-catalog-transfer'),
              tooltip: context.l10n.transferData,
              onPressed: controller.busy
                  ? null
                  : () =>
                        BackupTransferFlow(controller: controller)
                            .showActions(context, scope: BackupScope.plan),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          key: const Key('new-program-fab'),
          onPressed: controller.busy ? null : () => _editName(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(context.l10n.newProgram),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 112),
            children: [
              Text(
                context.l10n.trainingProgramsHint,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.tokens.muted, height: 1.55),
              ),
              if (controller.state.draft != null) ...[
                const SizedBox(height: 16),
                _ActiveSessionGuard(onOpen: () => _openActiveWorkout(context)),
              ],
              if (controller.busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
              const SizedBox(height: 20),
              for (final program in current) ...[
                _ProgramCard(
                  program: program,
                  active: program.id == activeId,
                  onTap: program.id == activeId
                      ? () => _editActiveProgram(context)
                      : () => _showActions(context, program),
                  onMenu: () => _showActions(context, program),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 16),
              Text(
                context.l10n.archivedPrograms,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              if (archived.isEmpty)
                Text(
                  context.l10n.noArchivedPrograms,
                  style: TextStyle(color: context.tokens.muted),
                )
              else
                for (final program in archived) ...[
                  _ProgramCard(
                    program: program,
                    active: false,
                    onTap: () => _showActions(context, program),
                    onMenu: () => _showActions(context, program),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      );
    },
  );
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    required this.program,
    required this.active,
    required this.onTap,
    required this.onMenu,
  });

  final TrainingProgram program;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final status = program.archived
        ? context.l10n.archivedProgram
        : active
        ? context.l10n.activeProgram
        : '';
    final summary = program.workouts.isEmpty
        ? context.l10n.emptyProgramSummary
        : context.l10n.programWorkoutSummary(
            context.numbers.integer(program.workouts.length),
            program.suggested!.name,
          );
    return GlassSurface(
      key: Key('program-card-${program.id}'),
      strong: active,
      borderColor: active ? context.tokens.primary : null,
      onTap: onTap,
      semanticLabel: context.l10n.programCardSemantic(
        context.numbers.integer(program.workouts.length),
        program.name,
        status,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 8, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          program.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (status.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (active
                                        ? context.tokens.primary
                                        : context.tokens.muted)
                                    .withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                active
                                    ? Icons.check_circle_rounded
                                    : Icons.archive_rounded,
                                size: 16,
                                color: active
                                    ? context.tokens.primary
                                    : context.tokens.muted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                status,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: active
                                          ? context.tokens.primary
                                          : context.tokens.muted,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    summary,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: context.tokens.muted),
                  ),
                  if (program.updatedAt.millisecondsSinceEpoch > 0) ...[
                    const SizedBox(height: 5),
                    Text(
                      context.l10n.programUpdatedAt(
                        context.numbers.date(program.updatedAt.toLocal()),
                      ),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.tokens.muted),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              key: Key('program-menu-${program.id}'),
              tooltip: context.l10n.programOptions(program.name),
              onPressed: onMenu,
              icon: const Icon(Icons.more_vert_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveSessionGuard extends StatelessWidget {
  const _ActiveSessionGuard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => GlassSurface(
    key: const Key('active-session-program-guard'),
    borderColor: context.tokens.primary.withValues(alpha: .55),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.timer_outlined, color: context.tokens.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(context.l10n.activeSessionProgramGuard)),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onOpen,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(context.l10n.goToActiveWorkout),
        ),
      ],
    ),
  );
}

class _ProgramNameSheet extends StatefulWidget {
  const _ProgramNameSheet({
    required this.programs,
    this.initialName,
    this.editingId,
  });

  final List<TrainingProgram> programs;
  final String? initialName;
  final String? editingId;

  @override
  State<_ProgramNameSheet> createState() => _ProgramNameSheetState();
}

class _ProgramNameSheetState extends State<_ProgramNameSheet> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  String? validate(BuildContext context, String? source) {
    final value = source?.trim() ?? '';
    if (value.isEmpty) return context.l10n.enterProgramName;
    if (value.length > 60) return context.l10n.programNameTooLong;
    final normalized = value.toLowerCase();
    if (widget.programs.any(
      (program) =>
          !program.archived &&
          program.id != widget.editingId &&
          program.name.trim().toLowerCase() == normalized,
    )) {
      return context.l10n.duplicateProgramName;
    }
    return null;
  }

  void submit() {
    if (formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, nameController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) => GimyPopupScaffold(
    title: widget.editingId == null
        ? context.l10n.newProgram
        : context.l10n.renameProgram,
    subtitle: context.l10n.programNameHint,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('save-program-name'),
        onPressed: submit,
        child: Text(
          widget.editingId == null
              ? context.l10n.createProgram
              : context.l10n.save,
        ),
      ),
    ],
    child: Form(
      key: formKey,
      child: TextFormField(
        key: const Key('program-name-field'),
        controller: nameController,
        autofocus: true,
        maxLength: 60,
        maxLengthEnforcement: MaxLengthEnforcement.none,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: context.l10n.programName,
          hintText: context.l10n.programNameHint,
        ),
        validator: (value) => validate(context, value),
        onFieldSubmitted: (_) => submit(),
      ),
    ),
  );
}
