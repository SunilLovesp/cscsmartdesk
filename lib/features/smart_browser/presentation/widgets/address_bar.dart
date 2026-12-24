import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/address_input.dart';
import '../../domain/internal_pages.dart';
import '../providers/browser_tabs_provider.dart';
import 'bookmark_bar.dart';
import 'portals_menu.dart';

/// Rounded address bar: security sign, the page's address, and typing an
/// address or a Google search. Esc puts the current address back.
class AddressBar extends ConsumerStatefulWidget {
  const AddressBar({super.key});

  @override
  ConsumerState<AddressBar> createState() => _AddressBarState();
}

/// SmartDesk's own pages (start page, History…) show an empty bar.
String _shown(Uri url) => internalPageOf(url) == null ? displayAddress(url) : '';

class _AddressBarState extends ConsumerState<AddressBar> {
  final _text = TextEditingController();
  late final FocusNode _focus = ref.read(addressBarFocusProvider);

  /// The first click into the bar selects the whole address, as in other
  /// browsers; later clicks place the cursor.
  var _selectAllOnTap = false;

  @override
  void initState() {
    super.initState();
    _text.text = _shown(ref.read(browserProvider).url);
    _focus.addListener(_focusChanged);
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _text.dispose();
    super.dispose();
  }

  void _focusChanged() {
    final url = ref.read(browserProvider).url;
    if (_focus.hasFocus) {
      _text.text = internalPageOf(url) == null ? url.toString() : '';
      _selectAll();
      _selectAllOnTap = true;
    } else {
      _text.text = _shown(url);
      _selectAllOnTap = false;
    }
  }

  void _selectAll() => _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length);

  void _submit(String value) {
    if (ref.read(browserTabsProvider.notifier).submitAddress(value)) _focus.unfocus();
  }

  void _revert() {
    final url = ref.read(browserProvider).url;
    _text.text = internalPageOf(url) == null ? url.toString() : '';
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(browserProvider.select((t) => t.url), (_, url) {
      if (!_focus.hasFocus) _text.text = _shown(url);
    });
    final secure = ref.watch(browserProvider.select((t) => t.isSecure));
    final theme = Theme.of(context);
    final colors = context.appColors;
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _revert},
      child: TextField(
        controller: _text,
        focusNode: _focus,
        onSubmitted: _submit,
        onTap: () {
          if (_selectAllOnTap) {
            _selectAllOnTap = false;
            _selectAll();
          }
        },
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.go,
        autocorrect: false,
        enableSuggestions: false,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
          hintText: 'Search Google or type a web address',
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 36),
          suffixIcon: const Row(mainAxisSize: MainAxisSize.min, children: [OfficialPortalBadge(), BookmarkStar()]),
          suffixIconConstraints: const BoxConstraints(minHeight: 24),
          prefixIcon: Tooltip(
            message: secure
                ? 'Secure connection (HTTPS)'
                : 'Not secure: this page does not use HTTPS. Do not enter personal details.',
            child: Icon(
              secure ? Icons.lock_rounded : Icons.lock_open_rounded,
              size: 16,
              color: secure ? colors.success : colors.warning,
              semanticLabel: secure ? 'Secure connection' : 'Not secure',
            ),
          ),
        ),
      ),
    );
  }
}
