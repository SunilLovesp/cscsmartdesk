import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/date_math.dart';

/// A date typed as DD/MM/YYYY (or picked from a calendar). Typing is faster
/// than a picker for birth dates read off a document.
class DateInput extends StatefulWidget {
  const DateInput({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool autofocus;

  @override
  State<DateInput> createState() => _DateInputState();
}

class _DateInputState extends State<DateInput> {
  late final _c = TextEditingController(text: widget.value == null ? '' : formatDmy(widget.value!));
  bool _invalid = false;

  @override
  void didUpdateWidget(DateInput old) {
    super.didUpdateWidget(old);
    final v = widget.value;
    // Follow changes made from outside (picker, "Today" chips), but not
    // while the operator is midway through typing a different value.
    if (v != null && parseDate(_c.text) != v) {
      _c.text = formatDmy(v);
      _invalid = false;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final d = parseDate(text);
    setState(() => _invalid = text.trim().isNotEmpty && d == null);
    if (d != null || text.trim().isEmpty) widget.onChanged(d);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    return TextField(
      controller: _c,
      autofocus: widget.autofocus,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/\-. ]')), LengthLimitingTextInputFormatter(10)],
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: 'DD/MM/YYYY',
        errorText: _invalid ? 'Not a valid date (DD/MM/YYYY)' : null,
        helperText: v == null || _invalid ? null : weekdayOf(v),
        suffixIcon: IconButton(
          tooltip: 'Pick from a calendar',
          icon: const Icon(Icons.event_outlined, size: 18),
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: v ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
            );
            if (d != null) {
              _c.text = formatDmy(d);
              setState(() => _invalid = false);
              widget.onChanged(d);
            }
          },
        ),
      ),
      onChanged: _typed,
    );
  }
}
