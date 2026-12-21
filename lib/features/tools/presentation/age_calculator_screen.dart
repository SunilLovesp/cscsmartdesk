import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../domain/date_math.dart';
import 'date_input.dart';

/// Age & Date Calculator: age on a date, eligibility by age limits on a
/// cut-off date, the difference between two dates, and adding or
/// subtracting days, weeks, months or years.
class AgeCalculatorScreen extends StatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  State<AgeCalculatorScreen> createState() => _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
  DateTime? _dob;

  @override
  Widget build(BuildContext context) {
    final age = _AgeCard(dob: _dob, onDob: (d) => setState(() => _dob = d));
    final eligibility = _EligibilityCard(dob: _dob);
    const diff = _DifferenceCard();
    const add = _AddCard();
    return PageScaffold(
      title: AppSections.ageCalculator.label,
      subtitle: AppSections.ageCalculator.description,
      padBody: false,
      body: LayoutBuilder(
        builder: (context, cons) {
          if (cons.maxWidth < 1000) {
            return ListView(
              padding: pageScrollPadding,
              children: [
                age,
                const SizedBox(height: AppSpacing.lg),
                eligibility,
                const SizedBox(height: AppSpacing.lg),
                diff,
                const SizedBox(height: AppSpacing.lg),
                add,
              ],
            );
          }
          return SingleChildScrollView(
            padding: pageScrollPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      age,
                      const SizedBox(height: AppSpacing.lg),
                      eligibility,
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                const Expanded(
                  child: Column(
                    children: [
                      diff,
                      SizedBox(height: AppSpacing.lg),
                      add,
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.headline, this.lines = const [], this.tone, this.copy});
  final String headline;
  final List<String> lines;

  /// null: neutral, true: good, false: bad.
  final bool? tone;
  final String? copy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: switch (tone) {
          true => c.successContainer,
          false => c.dangerContainer,
          null => theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        },
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(headline, style: theme.textTheme.titleLarge),
                for (final l in lines) ...[const SizedBox(height: AppSpacing.xs), SelectableText(l)],
              ],
            ),
          ),
          if (copy != null)
            IconButton(
              tooltip: 'Copy',
              icon: const Icon(Icons.copy, size: 18),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: copy!));
                showAppMessage('Copied "$copy"');
              },
            ),
        ],
      ),
    );
  }
}

String _n(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

// ------------------------------------------------------------------- age

class _AgeCard extends StatefulWidget {
  const _AgeCard({required this.dob, required this.onDob});
  final DateTime? dob;
  final ValueChanged<DateTime?> onDob;

  @override
  State<_AgeCard> createState() => _AgeCardState();
}

class _AgeCardState extends State<_AgeCard> {
  var _on = dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final dob = widget.dob;
    final today = dateOnly(DateTime.now());
    final r = dob == null ? null : ageOn(dob, _on);
    return SectionCard(
      title: 'Age',
      subtitle: 'On today or any other date',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DateInput(label: 'Date of birth', value: dob, autofocus: true, onChanged: widget.onDob),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DateInput(label: 'Age on', value: _on, onChanged: (d) => setState(() => _on = d ?? today)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('Today'),
                  selected: _on == today,
                  onSelected: (_) => setState(() => _on = today),
                ),
                for (final d in [DateTime(today.year, 1, 1), DateTime(today.year + 1, 1, 1)])
                  ChoiceChip(
                    label: Text('1 Jan ${d.year}'),
                    selected: _on == d,
                    onSelected: (_) => setState(() => _on = d),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (dob == null)
              const _Result(headline: 'Enter a date of birth')
            else if (r == null)
              const _Result(headline: 'The date of birth is after this date', tone: false)
            else
              _Result(
                headline: r.age.describe(),
                copy: _n(r.age.years, 'year'),
                lines: [
                  '${_n(r.age.totalMonths, 'month')} · ${_n(r.totalDays ~/ 7, 'week')} ${_n(r.totalDays % 7, 'day')} · '
                      '${_n(r.totalDays, 'day')} in all',
                  'Born on a ${weekdayOf(dob)}.',
                  r.daysToBirthday == 0
                      ? 'Birthday today: turns ${r.age.years}.'
                      : 'Next birthday: ${formatDmy(r.nextBirthday)} (${weekdayOf(r.nextBirthday)}), in '
                            '${_n(r.daysToBirthday, 'day')}.',
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- eligibility

class _EligibilityCard extends StatefulWidget {
  const _EligibilityCard({required this.dob});
  final DateTime? dob;

  @override
  State<_EligibilityCard> createState() => _EligibilityCardState();
}

class _EligibilityCardState extends State<_EligibilityCard> {
  DateTime? _cutoff = dateOnly(DateTime.now());
  final _min = TextEditingController();
  final _max = TextEditingController();
  final _relax = TextEditingController();

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    _relax.dispose();
    super.dispose();
  }

  Widget _years(TextEditingController c, String label, {String? helper}) => TextField(
    controller: c,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
    decoration: InputDecoration(labelText: label, suffixText: 'years', helperText: helper),
    onChanged: (_) => setState(() {}),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final min = int.tryParse(_min.text), max = int.tryParse(_max.text);
    final relax = int.tryParse(_relax.text) ?? 0;
    final cutoff = _cutoff;
    final rule = cutoff == null || (min == null && max == null)
        ? null
        : AgeRule(cutoff: cutoff, minYears: min, maxYears: max, relaxationYears: relax);
    final dob = widget.dob;
    final e = rule == null || dob == null ? null : checkEligibility(dob, rule);
    final badRange = min != null && max != null && min > max + relax;

    String window(AgeRule r) {
      final from = r.bornFrom, to = r.bornTo;
      if (from != null && to != null) {
        return 'Eligible if born from ${formatDmy(from)} to ${formatDmy(to)} (both included).';
      }
      if (from != null) return 'Eligible if born on or after ${formatDmy(from)}.';
      return 'Eligible if born on or before ${formatDmy(to!)}.';
    }

    return SectionCard(
      title: 'Eligibility by age',
      subtitle: 'Age limits on a cut-off date, as given in the notification',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DateInput(label: 'Age as on (cut-off date)', value: cutoff, onChanged: (d) => setState(() => _cutoff = d)),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _years(_min, 'Minimum age')),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _years(_max, 'Maximum age')),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _years(_relax, 'Relaxation', helper: 'Added to the maximum')),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Use the limits and cut-off date from the official notification. "Maximum 40" counts as eligible until '
              'the day before the 41st birthday.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (badRange)
              const _Result(headline: 'The minimum age is above the maximum', tone: false)
            else if (rule == null)
              const _Result(headline: 'Enter the cut-off date and an age limit')
            else if (dob == null)
              _Result(headline: 'Enter the date of birth above', lines: [window(rule)])
            else if (e == null)
              const _Result(headline: 'Born after the cut-off date', tone: false)
            else
              _Result(
                tone: e.eligible,
                headline: e.eligible
                    ? 'Eligible: ${e.age.describe()} on ${formatDmy(rule.cutoff)}'
                    : 'Not eligible: ${e.age.describe()} on ${formatDmy(rule.cutoff)}',
                lines: [
                  if (e.shortBy != null) 'Reaches $min years ${e.shortBy!.describe()} after the cut-off date.',
                  if (e.overBy != null)
                    'Above the limit of ${rule.upper} years${relax > 0 ? ' (incl. $relax years relaxation)' : ''}.',
                  window(rule),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ difference

class _DifferenceCard extends StatefulWidget {
  const _DifferenceCard();

  @override
  State<_DifferenceCard> createState() => _DifferenceCardState();
}

class _DifferenceCardState extends State<_DifferenceCard> {
  DateTime? _from;
  DateTime? _to = dateOnly(DateTime.now());
  var _inclusive = false;

  @override
  Widget build(BuildContext context) {
    final a = _from, b = _to;
    Widget result;
    if (a == null || b == null) {
      result = const _Result(headline: 'Enter both dates');
    } else {
      final (start, end) = b.isBefore(a) ? (b, a) : (a, b);
      final endUsed = _inclusive ? end.add(const Duration(days: 1)) : end;
      final span = Span.between(start, endUsed);
      final days = daysBetween(start, endUsed);
      final sundays = sundaysBetween(start, _inclusive ? end : end.subtract(const Duration(days: 1)));
      result = _Result(
        headline: span.describe(),
        copy: _n(days, 'day'),
        lines: [
          '${_n(days, 'day')} · ${_n(days ~/ 7, 'week')} ${_n(days % 7, 'day')} · ${_n(span.totalMonths, 'month')}',
          '${_n(days - sundays, 'day')} excluding Sundays',
          if (b.isBefore(a)) 'The second date is earlier; counted from ${formatDmy(start)}.',
        ],
      );
    }
    return SectionCard(
      title: 'Date difference',
      subtitle: 'Time between two dates',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DateInput(label: 'From', value: _from, onChanged: (d) => setState(() => _from = d)),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DateInput(label: 'To', value: _to, onChanged: (d) => setState(() => _to = d)),
                ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _inclusive,
              onChanged: (v) => setState(() => _inclusive = v ?? false),
              title: const Text('Count the end date too'),
            ),
            result,
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- add

enum _Unit {
  days('Days'),
  weeks('Weeks'),
  months('Months'),
  years('Years');

  const _Unit(this.label);
  final String label;
}

class _AddCard extends StatefulWidget {
  const _AddCard();

  @override
  State<_AddCard> createState() => _AddCardState();
}

class _AddCardState extends State<_AddCard> {
  DateTime? _date = dateOnly(DateTime.now());
  final _n = TextEditingController(text: '30');
  var _unit = _Unit.days;
  var _subtract = false;

  @override
  void dispose() {
    _n.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = int.tryParse(_n.text);
    final d = _date;
    DateTime? out;
    if (d != null && n != null) {
      final k = _subtract ? -n : n;
      out = switch (_unit) {
        _Unit.days => DateTime(d.year, d.month, d.day + k),
        _Unit.weeks => DateTime(d.year, d.month, d.day + 7 * k),
        _Unit.months => addMonths(d, k),
        _Unit.years => addYears(d, k),
      };
    }
    return SectionCard(
      title: 'Add or subtract',
      subtitle: 'Calendar days, e.g. delivery in 15 days or validity of 6 months',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DateInput(label: 'Start date', value: d, onChanged: (v) => setState(() => _date = v)),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('Add'), icon: Icon(Icons.add, size: 16)),
                    ButtonSegment(value: true, label: Text('Subtract'), icon: Icon(Icons.remove, size: 16)),
                  ],
                  selected: {_subtract},
                  onSelectionChanged: (s) => setState(() => _subtract = s.first),
                ),
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _n,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DropdownButtonFormField<_Unit>(
                    initialValue: _unit,
                    isExpanded: true,
                    items: [for (final u in _Unit.values) DropdownMenuItem(value: u, child: Text(u.label))],
                    onChanged: (u) => setState(() => _unit = u!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (out == null)
              const _Result(headline: 'Enter a date and a number')
            else
              _Result(
                headline: '${formatDmy(out)} · ${weekdayOf(out)}',
                copy: formatDmy(out),
                lines: [
                  if (_unit == _Unit.months || _unit == _Unit.years)
                    'If the day does not exist in that month, the last day of the month is used.',
                  if (out.weekday == DateTime.sunday) 'This is a Sunday.',
                ],
              ),
          ],
        ),
      ),
    );
  }
}
