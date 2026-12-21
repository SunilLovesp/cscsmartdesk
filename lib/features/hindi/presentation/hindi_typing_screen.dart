import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../../snippets/data/snippet_repository.dart';
import '../../snippets/domain/snippet.dart';
import '../../snippets/presentation/snippet_actions.dart';
import '../data/hindi_words_repository.dart';
import '../domain/transliterator.dart';

const _transliterator = Transliterator();

/// Ends a word: the word before it is converted.
final _terminator = RegExp(r'''[\s.,!?;:'"()\[\]{}\-/|।]''');
final _devanagari = RegExp('[\u0900-\u097F]');
final _latinLetter = RegExp('[A-Za-z]');

const _specialCharacters = [
  'ं',
  'ँ',
  'ः',
  '्',
  '़',
  'ॉ',
  'ऑ',
  'ृ',
  'ऋ',
  'क्ष',
  'त्र',
  'ज्ञ',
  'श्र',
  'द्य',
  'ॐ',
  '।',
  '॥',
  '₹',
  '०',
  '१',
  '२',
  '३',
  '४',
  '५',
  '६',
  '७',
  '८',
  '९',
];

/// Hindi Typing: type Hindi in English letters. Each word turns into Hindi
/// when a space or punctuation follows; other spellings can be picked with
/// 1–9 or a click, and the choice is remembered. Offline: nothing typed
/// here leaves the computer.
class HindiTypingScreen extends ConsumerStatefulWidget {
  const HindiTypingScreen({super.key});

  @override
  ConsumerState<HindiTypingScreen> createState() => _HindiTypingScreenState();
}

class _HindiTypingScreenState extends ConsumerState<HindiTypingScreen> {
  final _c = TextEditingController();
  late final _focus = FocusNode(onKeyEvent: _onKey);
  var _hindi = true;
  var _hindiDigits = false;
  var _purnaViram = true;
  var _fontSize = 22.0;
  var _prevText = '';

  /// A word the operator chose to keep in English (Esc).
  String? _keepEnglish;

  /// Recently converted Hindi words and what was typed, to offer other
  /// spellings when the caret is on one.
  final _typed = <String, String>{}; // insertion-ordered

  @override
  void initState() {
    super.initState();
    _c.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  Map<String, String> get _learned => ref.read(learnedHindiProvider).value ?? const {};

  void _remember(String hindi, String latin) {
    _typed.remove(hindi);
    _typed[hindi] = latin;
    if (_typed.length > 300) _typed.remove(_typed.keys.first);
  }

  /// The Latin word just before the caret, still being typed.
  (int, String)? _pending() {
    final sel = _c.selection;
    if (!sel.isValid || !sel.isCollapsed) return null;
    final text = _c.text;
    final caret = sel.baseOffset;
    if (caret < text.length && _latinLetter.hasMatch(text[caret])) return null;
    var start = caret;
    while (start > 0 && _latinLetter.hasMatch(text[start - 1])) {
      start--;
    }
    return start == caret ? null : (start, text.substring(start, caret));
  }

  /// The converted Hindi word at the caret, if it was typed here.
  (int, int, String)? _convertedAtCaret() {
    final sel = _c.selection;
    if (!sel.isValid || !sel.isCollapsed) return null;
    final text = _c.text;
    var start = sel.baseOffset, end = sel.baseOffset;
    while (start > 0 && _devanagari.hasMatch(text[start - 1])) {
      start--;
    }
    while (end < text.length && _devanagari.hasMatch(text[end])) {
      end++;
    }
    if (start == end) return null;
    final word = text.substring(start, end);
    return _typed.containsKey(word) ? (start, end, word) : null;
  }

  void _replace(int start, int end, String with_, {int? caretShift}) {
    final text = _c.text;
    final caret = _c.selection.baseOffset;
    final next = text.replaceRange(start, end, with_);
    final delta = with_.length - (end - start);
    final newCaret = (caret >= end ? caret + delta : start + with_.length) + (caretShift ?? 0);
    _prevText = next;
    _c.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: newCaret.clamp(0, next.length)),
    );
  }

  void _onChanged(String text) {
    final grewByOne = text.length == _prevText.length + 1;
    _prevText = text;
    if (!_hindi || !grewByOne) return;
    final sel = _c.selection;
    if (!sel.isValid || !sel.isCollapsed || sel.baseOffset == 0) return;
    final caret = sel.baseOffset;
    final typed = text[caret - 1];

    if (_hindiDigits && RegExp('[0-9]').hasMatch(typed)) {
      _replace(caret - 1, caret, toHindiDigits(typed));
      return;
    }
    if (!_terminator.hasMatch(typed)) return;

    // Convert the Latin word before the terminator.
    var end = caret - 1, start = end;
    while (start > 0 && _latinLetter.hasMatch(text[start - 1])) {
      start--;
    }
    var shift = 0;
    if (start < end) {
      final word = text.substring(start, end);
      if (word != _keepEnglish) {
        final hindi = _transliterator.best(word, learned: _learned);
        _remember(hindi, word);
        _replace(start, end, hindi);
        shift = hindi.length - word.length;
      }
    }
    _keepEnglish = null;
    // A full stop (or |) after Hindi text becomes the purna viram.
    final at = caret - 1 + shift;
    final current = _c.text;
    if (_purnaViram && (typed == '.' || typed == '|') && at > 0 && _devanagari.hasMatch(current[at - 1])) {
      _replace(at, at + 1, '।');
    }
  }

  void _pick(String choice, {required int start, required int end, required String latin, required bool learn}) {
    _replace(start, end, choice);
    _remember(choice, latin);
    if (learn) ref.read(hindiWordsRepositoryProvider).learn(latin, choice);
    _focus.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent || !_hindi) return KeyEventResult.ignored;
    final hw = HardwareKeyboard.instance;
    if (e.logicalKey == LogicalKeyboardKey.keyG && hw.isControlPressed) {
      setState(() => _hindi = !_hindi);
      return KeyEventResult.handled;
    }
    if (hw.isControlPressed || hw.isMetaPressed || hw.isAltPressed) return KeyEventResult.ignored;
    final pending = _pending();
    if (pending == null) return KeyEventResult.ignored;
    final (start, word) = pending;
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      setState(() => _keepEnglish = word);
      return KeyEventResult.handled;
    }
    const digits = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit9,
    ];
    final n = digits.indexOf(e.logicalKey);
    if (n < 0 || word == _keepEnglish) return KeyEventResult.ignored;
    final options = _transliterator.candidates(word, learned: _learned, max: 9);
    if (n >= options.length) return KeyEventResult.ignored;
    _pick(options[n], start: start, end: start + word.length, latin: word, learn: n > 0);
    return KeyEventResult.handled;
  }

  void _insert(String s) {
    final v = _c.value;
    final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
    final next = v.text.replaceRange(sel.start, sel.end, s);
    _prevText = next;
    _c.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: sel.start + s.length),
    );
    _focus.requestFocus();
  }

  Future<void> _copyAll() async {
    if (_c.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _c.text));
    showAppMessage('Copied ${_c.text.length} characters');
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) _insert(data!.text!);
  }

  void _convertAll() {
    final sel = _c.selection;
    final hasSelection = sel.isValid && !sel.isCollapsed;
    final start = hasSelection ? sel.start : 0, end = hasSelection ? sel.end : _c.text.length;
    final part = _c.text.substring(start, end);
    final converted = _transliterator.convertText(part, learned: _learned, hindiDigits: _hindiDigits);
    for (final m in RegExp('[A-Za-z]+').allMatches(part)) {
      _remember(_transliterator.best(m[0]!, learned: _learned), m[0]!);
    }
    _replace(start, end, converted);
  }

  Future<void> _manageWords() => showDialog<void>(context: context, builder: (_) => const _LearnedWordsDialog());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    ref.watch(learnedHindiProvider);
    final pending = _hindi ? _pending() : null;
    final converted = pending == null && _hindi ? _convertedAtCaret() : null;
    final phrases = [
      for (final s in ref.watch(snippetsProvider).value ?? const <Snippet>[])
        if (s.category == SnippetCategory.hindi) s,
    ];
    final words = _c.text.trim().isEmpty ? 0 : _c.text.trim().split(RegExp(r'\s+')).length;

    Widget suggestions() {
      if (!_hindi) {
        return Text(
          'English typing. Press Ctrl+G or switch on Hindi to type in Hindi.',
          style: theme.textTheme.bodySmall,
        );
      }
      if (pending != null) {
        final (start, word) = pending;
        if (word == _keepEnglish) {
          return Text('"$word" stays in English.', style: theme.textTheme.bodySmall);
        }
        final options = _transliterator.candidates(word, learned: _learned, max: 9);
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (i, o) in options.indexed)
              ActionChip(
                key: ValueKey('cand-$i'),
                avatar: Text('${i + 1}', style: theme.textTheme.labelSmall),
                label: Text(o, style: TextStyle(fontSize: 18, fontWeight: i == 0 ? FontWeight.w700 : null)),
                onPressed: () => _pick(o, start: start, end: start + word.length, latin: word, learn: i > 0),
              ),
            Text(
              '  Space: ${options.isEmpty ? word : options.first} · 1–9: choose · Esc: keep "$word"',
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
      }
      if (converted != null) {
        final (start, end, word) = converted;
        final latin = _typed[word]!;
        final options = [
          for (final o in _transliterator.candidates(latin, learned: _learned, max: 9))
            if (o != word) o,
        ];
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Other spellings for "$latin":', style: theme.textTheme.bodySmall),
            for (final o in options)
              ActionChip(
                label: Text(o, style: const TextStyle(fontSize: 18)),
                onPressed: () => _pick(o, start: start, end: end, latin: latin, learn: true),
              ),
            ActionChip(
              label: Text(latin),
              tooltip: 'Back to English',
              onPressed: () => _pick(latin, start: start, end: end, latin: latin, learn: false),
            ),
          ],
        );
      }
      return Text(
        'Type Hindi in English letters, e.g. "mera naam ramesh hai" → मेरा नाम रमेश है. Click a Hindi word to see '
        'other spellings.',
        style: theme.textTheme.bodySmall,
      );
    }

    final editor = AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: true, label: Text('हिंदी')),
                    ButtonSegment(value: false, label: Text('English')),
                  ],
                  selected: {_hindi},
                  onSelectionChanged: (s) {
                    setState(() => _hindi = s.first);
                    _focus.requestFocus();
                  },
                ),
                FilterChip(
                  label: const Text('Hindi digits ०१२'),
                  selected: _hindiDigits,
                  onSelected: (v) => setState(() => _hindiDigits = v),
                ),
                FilterChip(
                  label: const Text('। for full stop'),
                  selected: _purnaViram,
                  onSelected: (v) => setState(() => _purnaViram = v),
                ),
                IconButton(
                  tooltip: 'Smaller text',
                  onPressed: _fontSize <= 14 ? null : () => setState(() => _fontSize -= 2),
                  icon: const Icon(Icons.text_decrease, size: 20),
                ),
                IconButton(
                  tooltip: 'Larger text',
                  onPressed: _fontSize >= 40 ? null : () => setState(() => _fontSize += 2),
                  icon: const Icon(Icons.text_increase, size: 20),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: TextField(
                key: const ValueKey('hindi-editor'),
                controller: _c,
                focusNode: _focus,
                autofocus: true,
                expands: true,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                keyboardType: TextInputType.multiline,
                style: TextStyle(fontSize: _fontSize, height: 1.6),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  hintText: 'यहाँ लिखें… (type here)',
                ),
                onChanged: _onChanged,
              ),
            ),
          ),
          const Divider(height: 1),
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            alignment: Alignment.centerLeft,
            child: suggestions(),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                Text('$words words · ${_c.text.characters.length} characters', style: theme.textTheme.bodySmall),
                const SizedBox(width: AppSpacing.md),
                TextButton.icon(
                  onPressed: _c.text.contains(RegExp('[A-Za-z]')) ? _convertAll : null,
                  icon: const Icon(Icons.translate, size: 18),
                  label: const Text('Convert English words'),
                ),
                TextButton.icon(
                  onPressed: _paste,
                  icon: const Icon(Icons.content_paste, size: 18),
                  label: const Text('Paste'),
                ),
                TextButton.icon(
                  onPressed: _c.text.isEmpty
                      ? null
                      : () => showSnippetEditor(context, category: SnippetCategory.hindi, body: _c.text),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: const Text('Save as phrase'),
                ),
                TextButton.icon(
                  onPressed: _c.text.isEmpty
                      ? null
                      : () {
                          _prevText = '';
                          _c.clear();
                          _focus.requestFocus();
                        },
                  icon: const Icon(Icons.clear_all, size: 18),
                  label: const Text('Clear'),
                ),
                FilledButton.icon(
                  onPressed: _c.text.isEmpty ? null : _copyAll,
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copy all'),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final side = ListView(
      children: [
        SectionCard(
          title: 'Common phrases',
          subtitle: 'Click to insert',
          trailing: IconButton(
            tooltip: 'Add a phrase',
            onPressed: () => showSnippetEditor(context, category: SnippetCategory.hindi),
            icon: const Icon(Icons.add, size: 20),
          ),
          child: Column(
            children: [
              for (final s in phrases)
                ListTile(
                  dense: true,
                  title: Text(s.title, style: const TextStyle(fontSize: 16)),
                  subtitle: s.body.trim() == s.title.trim()
                      ? null
                      : Text(s.body.replaceAll('\n', ' '), maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () => _insert(s.body),
                ),
              if (phrases.isEmpty)
                const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: Text('No Hindi phrases saved.')),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SectionCard(
          title: 'Letters and signs',
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final ch in _specialCharacters)
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => _insert(ch),
                      // Vowel signs and marks are shown on a dotted circle.
                      child: Text(
                        ch.length == 1 && '्ंँः़ॉृ'.contains(ch) ? '◌$ch' : ch,
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SectionCard(
          title: 'Your words',
          subtitle: '${_learned.length} spelling${_learned.length == 1 ? '' : 's'} remembered',
          trailing: TextButton(onPressed: _manageWords, child: const Text('Manage')),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              'When you pick another spelling, SmartDesk offers it first next time. Kept on this computer only.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ),
      ],
    );

    return PageScaffold(
      title: AppSections.hindiTyping.label,
      subtitle: AppSections.hindiTyping.description,
      body: LayoutBuilder(
        builder: (context, cons) => cons.maxWidth < 900
            ? Column(
                children: [
                  Expanded(flex: 3, child: editor),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(flex: 2, child: side),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: editor),
                  const SizedBox(width: AppSpacing.lg),
                  SizedBox(width: 320, child: side),
                ],
              ),
      ),
    );
  }
}

class _LearnedWordsDialog extends ConsumerStatefulWidget {
  const _LearnedWordsDialog();

  @override
  ConsumerState<_LearnedWordsDialog> createState() => _LearnedWordsDialogState();
}

class _LearnedWordsDialogState extends ConsumerState<_LearnedWordsDialog> {
  final _latin = TextEditingController();
  final _hindi = TextEditingController();

  @override
  void dispose() {
    _latin.dispose();
    _hindi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(hindiWordsRepositoryProvider);
    final words = (ref.watch(learnedHindiProvider).value ?? const <String, String>{}).entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return AlertDialog(
      title: const Text('Your words'),
      content: SizedBox(
        width: 460,
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latin,
                    decoration: const InputDecoration(labelText: 'Typed as', hintText: 'e.g. jitender'),
                    onChanged: (v) => _hindi.text = _transliterator.best(v.trim()),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _hindi,
                    style: const TextStyle(fontSize: 18),
                    decoration: const InputDecoration(labelText: 'Hindi'),
                  ),
                ),
                IconButton(
                  tooltip: 'Add',
                  onPressed: () async {
                    if (!isLatinWord(_latin.text.trim())) {
                      return showAppMessage('Type the word in English letters only', error: true);
                    }
                    await repo.learn(_latin.text, _hindi.text);
                    _latin.clear();
                    _hindi.clear();
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: words.isEmpty
                  ? const Center(child: Text('No words yet.'))
                  : ListView(
                      children: [
                        for (final w in words)
                          ListTile(
                            dense: true,
                            title: Text(w.value, style: const TextStyle(fontSize: 18)),
                            subtitle: Text(w.key),
                            trailing: IconButton(
                              tooltip: 'Forget',
                              icon: const Icon(Icons.delete_outline, size: 18),
                              onPressed: () => repo.forget(w.key),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: [
        if (words.isNotEmpty)
          TextButton(
            onPressed: () async {
              await repo.forgetAll();
              showAppMessage('Forgot all remembered spellings');
            },
            child: const Text('Forget all'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ],
    );
  }
}
