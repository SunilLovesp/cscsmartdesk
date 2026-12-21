import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/presets_repository.dart';
import '../../domain/image_preset.dart';
import '../../domain/output_settings.dart';
import '../editor/photo_editor_controller.dart';
import 'preset_admin.dart';

/// "Save to preset" / "Save as new preset" buttons under the editor's
/// output settings, so operators can keep values they adjusted.
class SavePresetActions extends ConsumerWidget {
  const SavePresetActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(photoEditorProvider);
    final preset = s.preset;
    final changed = preset != null && preset.differsFrom(s.output, background: s.backgroundColor);
    if (s.output.validationError != null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (changed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                'You changed this preset\'s values for this photo.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.appColors.info),
              ),
            ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (changed)
                FilledButton.tonalIcon(
                  onPressed: () => _saveToPreset(context, ref),
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Save to preset'),
                ),
              OutlinedButton.icon(
                onPressed: () => _saveAsNew(context, ref),
                icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                label: Text(preset == null ? 'Save as preset…' : 'Save as new preset…'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> _saveToPreset(BuildContext context, WidgetRef ref) async {
    final s = ref.read(photoEditorProvider);
    final preset = s.preset!;
    if (!await ref.read(presetAdminProvider.notifier).ensure(context) || !context.mounted) return;
    if (preset.isVerified) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Update verified preset?'),
          content: Text(
            '${preset.displayName} was verified against the portal. Saving different values marks it '
            'Unverified until someone checks the new values.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save anyway')),
          ],
        ),
      );
      if (ok != true) return;
    }
    final updated = preset.withOutput(s.output, background: s.backgroundColor);
    await ref.read(presetsRepositoryProvider).save(updated);
    ref.read(photoEditorProvider.notifier).applyPreset(updated);
    showAppMessage('Saved changes to ${updated.displayName}');
  }

  static Future<void> _saveAsNew(BuildContext context, WidgetRef ref) async {
    final s = ref.read(photoEditorProvider);
    if (!await ref.read(presetAdminProvider.notifier).ensure(context) || !context.mounted) return;
    final names = await _askName(context, s.preset);
    if (names == null) return;
    final base = s.preset ?? const ImagePreset(id: '', portal: '', name: '');
    final created = base
        .copyWith(
          id: const Uuid().v4(),
          portal: names.$1,
          name: names.$2,
          kind: names.$3,
          builtIn: false,
          placeholder: false,
          lastVerified: null,
          verifiedBy: null,
          source: null,
          notes: 'Created from the photo editor.',
        )
        .withOutput(s.output, background: s.backgroundColor);
    await ref.read(presetsRepositoryProvider).save(created);
    ref.read(photoEditorProvider.notifier).applyPreset(created);
    showAppMessage('Saved new preset ${created.displayName}');
  }

  static Future<(String, String, PresetKind)?> _askName(BuildContext context, ImagePreset? from) {
    final portal = TextEditingController(text: from?.portal ?? '');
    final name = TextEditingController(text: from == null ? '' : '${from.name} (custom)');
    var kind = from?.kind ?? PresetKind.photo;
    return showDialog<(String, String, PresetKind)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final valid = portal.text.trim().isNotEmpty && name.text.trim().isNotEmpty;
          return AlertDialog(
            title: const Text('Save as new preset'),
            content: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: portal,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Portal', hintText: 'e.g. Haryana Saral'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Photo'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<PresetKind>(
                    initialValue: kind,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(value: PresetKind.photo, child: Text('Photo')),
                      DropdownMenuItem(value: PresetKind.signature, child: Text('Signature')),
                      DropdownMenuItem(value: PresetKind.thumbImpression, child: Text('Thumb impression')),
                      DropdownMenuItem(value: PresetKind.document, child: Text('Document scan')),
                    ],
                    onChanged: (v) => kind = v ?? kind,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'The new preset is saved as Unverified. Add its source and verify it from the Presets tab.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(
                onPressed: valid ? () => Navigator.pop(context, (portal.text.trim(), name.text.trim(), kind)) : null,
                child: const Text('Save preset'),
              ),
            ],
          );
        },
      ),
    );
  }
}
