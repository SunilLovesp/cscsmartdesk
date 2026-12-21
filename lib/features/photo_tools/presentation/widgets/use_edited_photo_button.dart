import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../widgets/app_messenger.dart';
import '../editor/photo_editor_controller.dart';

/// Pulls the photo currently open in the Photo editor, with all its edits,
/// into another tool. Disabled when the editor is empty.
class UseEditedPhotoButton extends ConsumerWidget {
  const UseEditedPhotoButton({super.key, required this.onPhoto, this.label = 'Use photo from editor'});

  final void Function(EditedPhoto photo) onPhoto;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editor = ref.watch(photoEditorProvider);
    final busy = editor.exporting;
    return Tooltip(
      message: editor.hasImage
          ? 'Uses ${editor.fileName} with your crop, rotation, background and adjustments, at full quality'
          : 'Open a photo in the Photo editor first',
      child: OutlinedButton.icon(
        onPressed: !editor.hasImage || busy
            ? null
            : () async {
                try {
                  final photo = await ref.read(photoEditorProvider.notifier).exportEdited();
                  if (photo != null) onPhoto(photo);
                } catch (e) {
                  showAppMessage('Could not prepare the edited photo: $e', error: true);
                }
              },
        icon: busy
            ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.auto_fix_high_outlined, size: 18),
        label: Text(label),
      ),
    );
  }
}
