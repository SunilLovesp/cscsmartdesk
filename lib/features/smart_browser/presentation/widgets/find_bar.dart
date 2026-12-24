import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../providers/browser_tabs_provider.dart';

/// Whether the find bar is open.
class FindBarOpen extends Notifier<bool> {
  @override
  bool build() => false;
  void open() => state = true;
  void close() => state = false;
}

final findBarOpenProvider = NotifierProvider<FindBarOpen, bool>(FindBarOpen.new);

/// Focus of the find field (⌘F / Ctrl+F puts the cursor there).
final findFieldFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode(debugLabel: 'Smart Browser find');
  ref.onDispose(node.dispose);
  return node;
});

/// Opens the find bar and puts the cursor in it (⌘F / Ctrl+F).
Future<void> openFindBar(WidgetRef ref) async {
  ref.read(findBarOpenProvider.notifier).open();
  final page = ref.read(browserTabsProvider.notifier).pageFor(ref.read(browserProvider).id);
  await page?.releaseFocus();
  WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(findFieldFocusProvider).requestFocus());
}

/// Find in page: matches are highlighted as you type; Enter / ⇧Enter move
/// between them; Esc closes.
class FindBar extends ConsumerStatefulWidget {
  const FindBar({super.key});

  @override
  ConsumerState<FindBar> createState() => _FindBarState();
}

class _FindBarState extends ConsumerState<FindBar> {
  final _text = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () => ref.read(browserTabsProvider.notifier).find(value));
  }

  void _close() {
    ref.read(browserTabsProvider.notifier).endFind();
    ref.read(findBarOpenProvider.notifier).close();
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(findBarOpenProvider)) return const SizedBox.shrink();
    // A new tab in front: search it for what is typed.
    ref.listen(browserProvider.select((t) => t.id), (_, _) {
      if (_text.text.isNotEmpty) ref.read(browserTabsProvider.notifier).find(_text.text);
    });
    final tab = ref.watch(browserProvider);
    final tabs = ref.read(browserTabsProvider.notifier);
    final theme = Theme.of(context);
    final count = switch ((tab.findMatches, _text.text.isEmpty)) {
      (_, true) => '',
      (null, false) => '…',
      (0, false) => 'No matches',
      (final n?, false) => '${tab.findActive ?? 1} of $n',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      color: theme.colorScheme.surfaceContainerLow,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _close,
          const SingleActivator(LogicalKeyboardKey.enter, shift: true): () => tabs.findNext(forward: false),
        },
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 18),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              width: 320,
              child: TextField(
                controller: _text,
                focusNode: ref.watch(findFieldFocusProvider),
                onChanged: _changed,
                onSubmitted: (_) {
                  tabs.findNext();
                  ref.read(findFieldFocusProvider).requestFocus();
                },
                decoration: const InputDecoration(isDense: true, hintText: 'Find in page'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(width: 90, child: Text(count, style: theme.textTheme.bodySmall)),
            IconButton(
              tooltip: 'Previous match (⇧Enter)',
              onPressed: () => tabs.findNext(forward: false),
              icon: const Icon(Icons.keyboard_arrow_up_rounded),
            ),
            IconButton(
              tooltip: 'Next match (Enter)',
              onPressed: tabs.findNext,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            const Spacer(),
            IconButton(tooltip: 'Close (Esc)', onPressed: _close, icon: const Icon(Icons.close_rounded)),
          ],
        ),
      ),
    );
  }
}
