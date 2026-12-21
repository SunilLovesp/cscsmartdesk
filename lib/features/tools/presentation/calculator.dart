import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../domain/calc_engine.dart';
import '../domain/number_words.dart';

/// Calculations done this session (newest first), shared by the dialog and
/// the Office Tools tab. Not saved.
class CalcHistory extends Notifier<List<(String, double)>> {
  @override
  List<(String, double)> build() => const [];

  void add(String expression, double result) => state = [(expression, result), ...state.take(49)];
  void clear() => state = const [];
}

final calcHistoryProvider = NotifierProvider<CalcHistory, List<(String, double)>>(CalcHistory.new);

/// The calculator in a dialog (⌘/Ctrl+Shift+M anywhere).
Future<void> showCalculatorDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    child: SizedBox(
      width: 380,
      height: 620,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, 0),
            child: Row(
              children: [
                Text('Calculator', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                IconButton(tooltip: 'Close', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
          ),
          const Expanded(child: CalculatorPanel(showHistory: false)),
        ],
      ),
    ),
  ),
);

class CalculatorPanel extends ConsumerStatefulWidget {
  const CalculatorPanel({super.key, this.showHistory = true});
  final bool showHistory;

  @override
  ConsumerState<CalculatorPanel> createState() => _CalculatorPanelState();
}

class _CalculatorPanelState extends ConsumerState<CalculatorPanel> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _type(String s) {
    final v = _input.value;
    final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
    _input.value = TextEditingValue(
      text: v.text.replaceRange(sel.start, sel.end, s),
      selection: TextSelection.collapsed(offset: sel.start + s.length),
    );
    setState(() => _error = null);
    _focus.requestFocus();
  }

  void _backspace() {
    final v = _input.value;
    final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
    if (sel.isCollapsed && sel.start == 0) return;
    final start = sel.isCollapsed ? sel.start - 1 : sel.start;
    _input.value = TextEditingValue(
      text: v.text.replaceRange(start, sel.end, ''),
      selection: TextSelection.collapsed(offset: start),
    );
    setState(() => _error = null);
  }

  void _clear() {
    _input.clear();
    setState(() => _error = null);
    _focus.requestFocus();
  }

  void _equals() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    try {
      final r = evaluate(text);
      ref.read(calcHistoryProvider.notifier).add(text, r);
      final shown = formatNumber(r, group: false);
      _input.value = TextEditingValue(
        text: shown,
        selection: TextSelection.collapsed(offset: shown.length),
      );
      setState(() => _error = null);
    } on CalcError catch (e) {
      setState(() => _error = e.message);
    }
    _focus.requestFocus();
  }

  Future<void> _copy(double v) async {
    await Clipboard.setData(ClipboardData(text: formatNumber(v, group: false)));
    showAppMessage('Copied ${formatNumber(v)}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final live = tryEvaluate(_input.text);
    final history = ref.watch(calcHistoryProvider);
    final paise = live == null || live.abs() >= 1e13 ? null : (live * 100).round();

    Widget key(String label, {VoidCallback? onTap, bool accent = false, bool strong = false}) => Padding(
      padding: const EdgeInsets.all(3),
      child: SizedBox(
        height: 48,
        child: strong
            ? FilledButton(
                onPressed: onTap ?? () => _type(label),
                child: Text(label, style: const TextStyle(fontSize: 18)),
              )
            : accent
            ? FilledButton.tonal(
                onPressed: onTap ?? () => _type(label),
                child: Text(label, style: const TextStyle(fontSize: 18)),
              )
            : OutlinedButton(
                onPressed: onTap ?? () => _type(label),
                child: Text(label, style: const TextStyle(fontSize: 18)),
              ),
      ),
    );

    final pad = Column(
      children: [
        for (final row in [
          ['C', '⌫', '%', '÷'],
          ['7', '8', '9', '×'],
          ['4', '5', '6', '−'],
          ['1', '2', '3', '+'],
          ['(', '0', '.', ')'],
        ])
          Row(
            children: [
              for (final k in row)
                Expanded(
                  child: switch (k) {
                    'C' => key(k, onTap: _clear, accent: true),
                    '⌫' => Padding(
                      padding: const EdgeInsets.all(3),
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.tonal(
                          onPressed: _backspace,
                          child: const Icon(Icons.backspace_outlined, size: 20, semanticLabel: 'Delete'),
                        ),
                      ),
                    ),
                    '%' || '÷' || '×' || '−' || '+' => key(k, accent: true),
                    _ => key(k),
                  },
                ),
            ],
          ),
        Row(
          children: [
            Expanded(child: key('00')),
            Expanded(flex: 3, child: key('=', onTap: _equals, strong: true)),
          ],
        ),
      ],
    );

    final calc = Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CallbackShortcuts(
            bindings: {const SingleActivator(LogicalKeyboardKey.escape): _clear},
            child: TextField(
              controller: _input,
              focusNode: _focus,
              autofocus: true,
              textAlign: TextAlign.end,
              style: theme.textTheme.headlineSmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,+\-*/xX×÷−%() ]'))],
              decoration: const InputDecoration(hintText: '0'),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _equals(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  _error ?? (live == null ? ' ' : '= ${formatNumber(live)}'),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: _error != null ? theme.colorScheme.error : theme.colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Copy the result',
                onPressed: live == null ? null : () => _copy(live),
                icon: const Icon(Icons.copy, size: 18),
              ),
            ],
          ),
          SizedBox(
            height: 36,
            child: Text(
              paise == null || paise == 0 ? '' : rupeesInWords(paise),
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          pad,
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Type or click. Enter = result, Esc = clear. 200 + 18% = 236; 500 − 10% = 450.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );

    if (!widget.showHistory) return SingleChildScrollView(child: calc);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 400, child: SingleChildScrollView(child: calc)),
        const VerticalDivider(width: 1),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.sm, 0),
                child: Row(
                  children: [
                    Text('History', style: theme.textTheme.titleSmall),
                    const Spacer(),
                    if (history.isNotEmpty)
                      TextButton(
                        onPressed: () => ref.read(calcHistoryProvider.notifier).clear(),
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: history.isEmpty
                    ? Center(child: Text('Results appear here.', style: theme.textTheme.bodySmall))
                    : ListView(
                        children: [
                          for (final (expr, result) in history)
                            ListTile(
                              dense: true,
                              title: Text(expr, style: theme.textTheme.bodySmall),
                              subtitle: Text(
                                '= ${formatNumber(result)}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              trailing: IconButton(
                                tooltip: 'Copy',
                                icon: const Icon(Icons.copy, size: 16),
                                onPressed: () => _copy(result),
                              ),
                              onTap: () => _type(formatNumber(result, group: false)),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
