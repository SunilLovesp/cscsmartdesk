import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../security/app_lock_controller.dart';
import '../../../../services/files/file_service.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/presets_repository.dart';
import '../../domain/image_preset.dart';
import '../../domain/output_settings.dart';
import '../editor/photo_editor_controller.dart';
import '../widgets/photo_widgets.dart';
import 'preset_admin.dart';
import 'preset_editor_dialog.dart';

/// Lists portal presets with their verification status, and lets an
/// administrator edit, verify, share and restore them.
class PresetsTab extends ConsumerStatefulWidget {
  const PresetsTab({super.key, required this.onUse});

  /// Switches to the editor after a preset is chosen.
  final VoidCallback onUse;

  @override
  ConsumerState<PresetsTab> createState() => _PresetsTabState();
}

class _PresetsTabState extends ConsumerState<PresetsTab> {
  String _filter = '';
  bool _unverifiedOnly = false;

  PresetsRepository get _repo => ref.read(presetsRepositoryProvider);

  Future<bool> _admin() => ref.read(presetAdminProvider.notifier).ensure(context);

  Future<void> _edit([ImagePreset? preset]) async {
    if (!await _admin() || !mounted) return;
    final saved = await showPresetEditor(context, preset: preset);
    if (saved == null) return;
    await _repo.save(saved);
    showAppMessage('Saved ${saved.displayName}');
  }

  Future<void> _duplicate(ImagePreset p) async {
    if (!await _admin()) return;
    await _repo.save(
      p.copyWith(
        id: '${p.id}-copy-${DateTime.now().millisecondsSinceEpoch}',
        name: '${p.name} (copy)',
        builtIn: false,
        lastVerified: null,
        verifiedBy: null,
      ),
    );
  }

  Future<void> _delete(ImagePreset p) async {
    if (!await _admin() || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete preset?'),
        content: Text(
          '${p.displayName} will be removed.${p.builtIn ? ' Built-in presets can be restored later.' : ''}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await _repo.delete(p.id);
  }

  Future<void> _export(List<ImagePreset> presets) async {
    final json = _repo.exportJson(presets);
    final saved = await ref
        .read(fileServiceProvider)
        .saveCopy(
          suggestedName: 'smartdesk-presets-${DateTime.now().toIso8601String().substring(0, 10)}.json',
          bytes: Uint8List.fromList(utf8.encode(json)),
          mimeType: 'application/json',
        );
    if (saved) showAppMessage('Exported ${presets.length} presets');
  }

  Future<void> _import() async {
    if (!await _admin()) return;
    final file = await FilePicker.pickFile(
      dialogTitle: 'Import presets',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    final path = file?.path;
    if (path == null) return;
    try {
      final result = await _repo.importJson(await File(path).readAsString());
      showAppMessage(
        'Imported ${result.imported} presets${result.skipped > 0 ? ' (${result.skipped} invalid entries skipped)' : ''}',
      );
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = ref.watch(presetsProvider).value ?? const <ImagePreset>[];
    final canEdit = ref.watch(presetAdminProvider) || !ref.watch(appLockProvider.select((s) => s.pinConfigured));
    final pinSet = ref.watch(appLockProvider.select((s) => s.pinConfigured));
    final q = _filter.toLowerCase();
    final shown = all
        .where((p) => q.isEmpty || p.displayName.toLowerCase().contains(q))
        .where((p) => !_unverifiedOnly || !p.isVerified || p.isStale(DateTime.now()))
        .toList();
    final byPortal = <String, List<ImagePreset>>{};
    for (final p in shown) {
      byPortal.putIfAbsent(p.portal, () => []).add(p);
    }
    final unverified = all.where((p) => !p.isVerified).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(color: context.appColors.warningContainer, borderRadius: AppRadius.mdAll),
          child: Row(
            children: [
              Icon(Icons.policy_outlined, color: context.appColors.warning),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Portal requirements change often. Presets are a starting point, not a guarantee: always confirm '
                  'against the portal\'s current instructions. $unverified of ${all.length} presets are unverified.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            SizedBox(
              width: 280,
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Filter presets',
                  prefixIcon: Icon(Icons.filter_list, size: 20),
                ),
                onChanged: (v) => setState(() => _filter = v),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            FilterChip(
              label: const Text('Needs verification'),
              selected: _unverifiedOnly,
              onSelected: (v) => setState(() => _unverifiedOnly = v),
            ),
            const Spacer(),
            if (pinSet)
              canEdit
                  ? TextButton.icon(
                      onPressed: ref.read(presetAdminProvider.notifier).lock,
                      icon: const Icon(Icons.lock_open, size: 18),
                      label: const Text('Editing unlocked'),
                    )
                  : TextButton.icon(
                      onPressed: _admin,
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: const Text('Unlock editing'),
                    ),
            PopupMenuButton<String>(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert),
              onSelected: (v) async {
                switch (v) {
                  case 'import':
                    await _import();
                  case 'export':
                    await _export(all);
                  case 'restore':
                    if (await _admin()) {
                      showAppMessage('Restored ${await _repo.restoreMissingBuiltIns()} built-in presets');
                    }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'import', child: Text('Import presets…')),
                PopupMenuItem(value: 'export', child: Text('Export all presets…')),
                PopupMenuItem(value: 'restore', child: Text('Restore deleted built-in presets')),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.icon(onPressed: _edit, icon: const Icon(Icons.add, size: 18), label: const Text('New preset')),
          ],
        ),
        if (!pinSet) ...[
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: () => context.go(AppRoutes.security),
            child: Text(
              'Anyone can edit presets. Set an app PIN in Security & Privacy to restrict editing to administrators.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              children: [
                for (final MapEntry(key: portal, value: presets) in byPortal.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.xs),
                    child: Text(portal.toUpperCase(), style: theme.textTheme.labelSmall),
                  ),
                  for (final p in presets)
                    _PresetRow(
                      preset: p,
                      onUse: () {
                        ref.read(photoEditorProvider.notifier).applyPreset(p);
                        widget.onUse();
                      },
                      onEdit: () => _edit(p),
                      onDuplicate: () => _duplicate(p),
                      onDelete: () => _delete(p),
                    ),
                ],
                if (shown.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: Center(child: Text('No presets match')),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PresetRow extends StatelessWidget {
  const _PresetRow({
    required this.preset,
    required this.onUse,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
  });

  final ImagePreset preset;
  final VoidCallback onUse;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = switch (preset.kind) {
      PresetKind.photo => Icons.portrait_outlined,
      PresetKind.signature => Icons.draw_outlined,
      PresetKind.thumbImpression => Icons.fingerprint,
      PresetKind.document => Icons.description_outlined,
    };
    return ListTile(
      leading: Icon(icon),
      title: Row(
        children: [
          Flexible(child: Text(preset.name, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: AppSpacing.sm),
          VerificationBadge(preset),
        ],
      ),
      subtitle: Text(
        [preset.summary, if (preset.source != null) 'Source: ${preset.source}'].join('\n'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: preset.source != null,
      onTap: onEdit,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.tonal(onPressed: preset.placeholder ? null : onUse, child: const Text('Use')),
          const SizedBox(width: AppSpacing.xs),
          TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit'),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) => v == 'dup' ? onDuplicate() : onDelete(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'dup', child: Text('Duplicate')),
              PopupMenuItem(value: 'del', child: Text('Delete')),
            ],
          ),
        ],
      ),
      subtitleTextStyle: theme.textTheme.bodySmall,
    );
  }
}
