import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/shortcuts/app_commands.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/ui_bits.dart';
import '../../documents/presentation/documents_controller.dart';

/// Global search: sections, actions and documents.
Future<void> showCommandPalette(BuildContext context, List<AppCommand> commands) => showDialog<void>(
  context: context,
  barrierColor: Colors.black.withValues(alpha: 0.35),
  builder: (_) => CommandPalette(commands: commands),
);

class _Result {
  const _Result({required this.title, required this.icon, required this.run, this.subtitle, this.keys = const []});
  final String title;
  final String? subtitle;
  final IconData icon;
  final List<String> keys;
  final VoidCallback run;
}

class CommandPalette extends ConsumerStatefulWidget {
  const CommandPalette({super.key, required this.commands});
  final List<AppCommand> commands;

  @override
  ConsumerState<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends ConsumerState<CommandPalette> {
  final _query = TextEditingController();
  int _selected = 0;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<(String, List<_Result>)> _groups() {
    final platform = ref.read(appPlatformProvider);
    final q = _query.text;
    _Result fromCommand(AppCommand c) => _Result(
      title: c.label,
      subtitle: c.subtitle,
      icon: c.icon ?? Icons.bolt,
      keys: c.shortcutKeys(platform),
      run: c.onInvoke,
    );
    final enabled = widget.commands.where((c) => c.enabled && c.matches(q));
    final sections = enabled.where((c) => c.group == CommandGroup.go).map(fromCommand).toList();
    final actions = enabled.where((c) => c.group != CommandGroup.go).map(fromCommand).toList();

    final docs = q.trim().isEmpty
        ? <_Result>[]
        : (ref.read(documentsListProvider).value ?? const [])
              .where((d) => d.displayName.toLowerCase().contains(q.toLowerCase().trim()))
              .take(6)
              .map(
                (d) => _Result(
                  title: d.displayName,
                  subtitle: 'Document',
                  icon: d.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
                  run: () => GoRouter.of(context).go(AppRoutes.documentPreview(d.id)),
                ),
              )
              .toList();

    return [
      if (sections.isNotEmpty) ('Go to', q.isEmpty ? sections.take(8).toList() : sections),
      if (actions.isNotEmpty) ('Actions', actions),
      if (docs.isNotEmpty) ('Documents', docs),
    ];
  }

  void _run(_Result r) {
    Navigator.of(context).pop();
    r.run();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = _groups();
    final flat = [for (final g in groups) ...g.$2];
    if (_selected >= flat.length) _selected = flat.isEmpty ? 0 : flat.length - 1;

    KeyEventResult onKey(FocusNode _, KeyEvent e) {
      if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
      if (e.logicalKey == LogicalKeyboardKey.arrowDown && flat.isNotEmpty) {
        setState(() => _selected = (_selected + 1) % flat.length);
        return KeyEventResult.handled;
      }
      if (e.logicalKey == LogicalKeyboardKey.arrowUp && flat.isNotEmpty) {
        setState(() => _selected = (_selected - 1 + flat.length) % flat.length);
        return KeyEventResult.handled;
      }
      if (e.logicalKey == LogicalKeyboardKey.enter && flat.isNotEmpty) {
        _run(flat[_selected]);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    var index = 0;
    return Align(
      alignment: const Alignment(0, -0.6),
      child: Material(
        color: theme.colorScheme.surface,
        elevation: 16,
        shadowColor: Colors.black38,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xlAll,
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(
                onKeyEvent: onKey,
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w400),
                  decoration: const InputDecoration(
                    hintText: 'Search sections, actions and documents…',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: Padding(padding: EdgeInsets.all(12), child: Kbd('Esc')),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 18),
                  ),
                  onChanged: (_) => setState(() => _selected = 0),
                ),
              ),
              const Divider(),
              Flexible(
                child: flat.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        child: Text('No results for "${_query.text}"', style: theme.textTheme.bodyMedium),
                      )
                    : ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        children: [
                          for (final (label, results) in groups) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                AppSpacing.sm,
                                AppSpacing.md,
                                AppSpacing.xs,
                              ),
                              child: Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
                            ),
                            for (final r in results)
                              _ResultTile(result: r, selected: index++ == _selected, onTap: () => _run(r)),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result, required this.selected, required this.onTap});
  final _Result result;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      dense: true,
      selected: selected,
      selectedTileColor: scheme.primaryContainer.withValues(alpha: 0.6),
      leading: Icon(result.icon, size: 20),
      title: Text(result.title),
      subtitle: result.subtitle == null ? null : Text(result.subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: result.keys.isEmpty ? null : ShortcutKeys(result.keys),
      onTap: onTap,
    );
  }
}
