/// A small calculator for the counter: + − × ÷, brackets, decimals and
/// percent the way desk calculators do it:
/// * `200 + 10%` = 220, `200 − 10%` = 180 (percent of the left side);
/// * `200 × 10%` = 20, `50%` = 0.5.
class CalcError implements Exception {
  const CalcError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Evaluates [input]. Accepts × ÷ x X * / − and Indian digit grouping
/// commas. Throws [CalcError] for incomplete or invalid input.
double evaluate(String input) {
  final p = _Parser(_normalise(input));
  final v = p.expression();
  p.skipSpace();
  if (!p.done) throw CalcError('Unexpected "${p.rest}"');
  if (v.$1.isNaN || v.$1.isInfinite) throw const CalcError('Cannot divide by zero');
  return v.$1;
}

/// Evaluates, or null while the input is incomplete.
double? tryEvaluate(String input) {
  if (input.trim().isEmpty) return null;
  try {
    return evaluate(input);
  } on CalcError {
    return null;
  }
}

String _normalise(String s) => s
    .replaceAll(',', '')
    .replaceAll('×', '*')
    .replaceAll(RegExp('[xX]'), '*')
    .replaceAll('÷', '/')
    .replaceAll('−', '-')
    .replaceAll('–', '-');

class _Parser {
  _Parser(this.s);
  final String s;
  var i = 0;

  bool get done => i >= s.length;
  String get rest => s.substring(i);

  void skipSpace() {
    while (i < s.length && s[i] == ' ') {
      i++;
    }
  }

  String? peek() {
    skipSpace();
    return done ? null : s[i];
  }

  /// (value, isPercent): isPercent when the term is a bare `n%`.
  (double, bool) expression() {
    var (left, _) = term();
    while (true) {
      final op = peek();
      if (op != '+' && op != '-') return (left, false);
      i++;
      final (right, percent) = term();
      final r = percent ? left * right : right;
      left = op == '+' ? left + r : left - r;
    }
  }

  (double, bool) term() {
    var (left, percent) = factor();
    while (true) {
      final op = peek();
      if (op != '*' && op != '/') return (left, percent);
      i++;
      final (right, _) = factor();
      left = op == '*' ? left * right : left / right;
      percent = false;
    }
  }

  (double, bool) factor() {
    final c = peek();
    if (c == '-') {
      i++;
      final (v, p) = factor();
      return (-v, p);
    }
    if (c == '+') {
      i++;
      return factor();
    }
    final v = primary();
    if (peek() == '%') {
      i++;
      return (v / 100, true);
    }
    return (v, false);
  }

  double primary() {
    final c = peek();
    if (c == null) throw const CalcError('Incomplete');
    if (c == '(') {
      i++;
      final (v, _) = expression();
      if (peek() != ')') throw const CalcError('Missing )');
      i++;
      return v;
    }
    final m = RegExp(r'\d+(\.\d*)?|\.\d+').matchAsPrefix(s, i);
    if (m == null) throw CalcError('Unexpected "$c"');
    i = m.end;
    return double.parse(m.group(0)!);
  }
}

/// Up to [decimals] places, trailing zeros removed, Indian grouping
/// (12,34,567.5). Hides floating-point noise such as 0.30000000000000004.
String formatNumber(double v, {int decimals = 6, bool group = true}) {
  if (v.isNaN || v.isInfinite) return '–';
  final fixed = v.abs().toStringAsFixed(decimals);
  var (whole, frac) = (fixed.split('.')[0], fixed.contains('.') ? fixed.split('.')[1] : '');
  frac = frac.replaceAll(RegExp(r'0+$'), '');
  if (group && whole.length > 3) {
    final last3 = whole.substring(whole.length - 3);
    var head = whole.substring(0, whole.length - 3);
    final parts = <String>[];
    while (head.length > 2) {
      parts.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    if (head.isNotEmpty) parts.insert(0, head);
    whole = '${parts.join(',')},$last3';
  }
  final negative = v < 0 && (whole != '0' || frac.isNotEmpty);
  return '${negative ? '-' : ''}$whole${frac.isEmpty ? '' : '.$frac'}';
}
