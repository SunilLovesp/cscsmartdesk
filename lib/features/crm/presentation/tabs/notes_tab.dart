import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../customers/data/customer_repository.dart';
import '../../../customers/domain/data_guards.dart';
import '../../domain/crm_models.dart';
import '../crm_providers.dart';

/// Timestamped notes about the customer. Pinned notes stay on top.
class NotesTab extends ConsumerStatefulWidget {
  const NotesTab({super.key, required this.customerId});
  final String customerId;

  @override
  ConsumerState<NotesTab> createState() => _NotesTabState();
}

String? noteProblem(String text) => freeTextProblem(text);

class _NotesTabState extends ConsumerState<NotesTab> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final problem = noteProblem(text);
    if (problem != null) return setState(() => _error = problem);
    final now = DateTime.now();
    try {
      await ref
          .read(crmRepositoryProvider)
          .saveNote(
            CustomerNote(
              id: ref.read(sealedStoreProvider).newId(),
              customerId: widget.customerId,
              text: text,
              createdAt: now,
              updatedAt: now,
            ),
            isNew: true,
          );
      _text.clear();
      setState(() => _error = null);
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  Future<void> _edit(CustomerNote note) async {
    final controller = TextEditingController(text: note.text);
    String? error;
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Edit note'),
          content: SizedBox(
            width: 480,
            child: TextField(
              controller: controller,
              autofocus: true,
              maxLines: 5,
              decoration: InputDecoration(errorText: error, errorMaxLines: 2),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final problem = noteProblem(controller.text);
                if (problem != null) return setLocal(() => error = problem);
                Navigator.pop(context, controller.text);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved == null || saved.trim().isEmpty) return;
    await ref.read(crmRepositoryProvider).saveNote(note.copyWith(text: saved));
  }

  Future<void> _delete(CustomerNote note) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this note?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(crmRepositoryProvider).deleteNote(note);
      showAppMessage('Note deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final notes = ref.watch(customerNotesProvider(widget.customerId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Add a note — preferences, what was promised, documents to bring…',
                    errorText: _error,
                    errorMaxLines: 2,
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add, size: 18), label: const Text('Add note')),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: notes.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (list) => list.isEmpty
                ? Center(child: Text('No notes yet', style: theme.textTheme.bodyMedium))
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final n = list[i];
                      return ListTile(
                        leading: Icon(
                          n.pinned ? Icons.push_pin : Icons.sticky_note_2_outlined,
                          color: n.pinned ? theme.colorScheme.primary : null,
                          size: 20,
                        ),
                        title: SelectableText(n.text),
                        subtitle: Text(
                          '${loc.formatMediumDate(n.createdAt)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(n.createdAt))}'
                          '${n.updatedAt.difference(n.createdAt).inMinutes > 1 ? ' · edited' : ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: n.pinned ? 'Unpin' : 'Pin to top',
                              onPressed: () => ref.read(crmRepositoryProvider).saveNote(n.copyWith(pinned: !n.pinned)),
                              icon: Icon(n.pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
                            ),
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: () => _edit(n),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () => _delete(n),
                              icon: const Icon(Icons.delete_outline, size: 18),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
