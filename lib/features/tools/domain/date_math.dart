// Calendar arithmetic for ages, eligibility and date differences. Dates
// are calendar days (time of day ignored).

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Whole calendar days from [a] to [b] (negative if b is earlier). Uses UTC
/// so daylight-saving changes cannot shift the count.
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Years, months and days between two dates, counted the calendar way: one
/// month from 15 Jan is 15 Feb. [to] must not be before [from].
class Span {
  const Span(this.years, this.months, this.days);
  final int years;
  final int months;
  final int days;

  static Span between(DateTime from, DateTime to) {
    final a = dateOnly(from), b = dateOnly(to);
    if (b.isBefore(a)) throw ArgumentError('to is before from');
    // Whole months first (anniversaries clamp to the month's last day),
    // then the days left over.
    var months = (b.year - a.year) * 12 + (b.month - a.month);
    if (addMonths(a, months).isAfter(b)) months -= 1;
    return Span(months ~/ 12, months % 12, daysBetween(addMonths(a, months), b));
  }

  int get totalMonths => years * 12 + months;

  String describe() {
    String unit(int n, String one) => '$n $one${n == 1 ? '' : 's'}';
    return [unit(years, 'year'), unit(months, 'month'), unit(days, 'day')].join(', ');
  }

  @override
  bool operator ==(Object other) =>
      other is Span && other.years == years && other.months == months && other.days == days;

  @override
  int get hashCode => Object.hash(years, months, days);

  @override
  String toString() => 'Span($years y, $months m, $days d)';
}

/// [d] moved by whole months; the day is kept, or the month's last day when
/// it does not exist (31 Jan + 1 month = 28/29 Feb).
DateTime addMonths(DateTime d, int months) {
  final total = d.year * 12 + (d.month - 1) + months;
  final y = total ~/ 12, m = total % 12 + 1;
  return DateTime(y, m, d.day.clamp(1, daysInMonth(y, m)));
}

DateTime addYears(DateTime d, int years) => addMonths(d, years * 12);

/// The date someone born on [dob] completes [years] years. A 29 February
/// birthday falls on 28 February in other years (as in [Span.between]).
DateTime anniversary(DateTime dob, int years) => addYears(dateOnly(dob), years);

class AgeResult {
  const AgeResult({
    required this.age,
    required this.totalDays,
    required this.nextBirthday,
    required this.daysToBirthday,
  });
  final Span age;
  final int totalDays;
  final DateTime nextBirthday;
  final int daysToBirthday;
}

/// Age on [on] of someone born on [dob]. Someone born on 29 February has
/// their birthday on 28 February in other years. Null if [on] is before [dob].
AgeResult? ageOn(DateTime dob, DateTime on) {
  final b = dateOnly(dob), d = dateOnly(on);
  if (d.isBefore(b)) return null;
  final age = Span.between(b, d);
  var next = anniversary(b, d.year - b.year);
  if (next.isBefore(d)) next = anniversary(b, d.year - b.year + 1);
  return AgeResult(age: age, totalDays: daysBetween(b, d), nextBirthday: next, daysToBirthday: daysBetween(d, next));
}

/// Age rule on a cut-off date: at least [minYears] completed years and not
/// more than [maxYears] (+ [relaxationYears]) completed years.
class AgeRule {
  const AgeRule({required this.cutoff, this.minYears, this.maxYears, this.relaxationYears = 0});
  final DateTime cutoff;
  final int? minYears;
  final int? maxYears;
  final int relaxationYears;

  int? get upper => maxYears == null ? null : maxYears! + relaxationYears;

  /// Born on or after this date (null: no upper age limit).
  DateTime? get bornFrom {
    if (upper == null) return null;
    final d = addYears(dateOnly(cutoff), -(upper! + 1)).add(const Duration(days: 1));
    // In a common cut-off year a 29 February birthday falls on the 28th, so
    // someone born on 29 February is as old as someone born on the 28th.
    return d.month == 2 && d.day == 29 && _cutoffInCommonYear ? DateTime(d.year, 3, 1) : d;
  }

  bool get _cutoffInCommonYear => daysInMonth(cutoff.year, 2) == 28;

  /// Born on or before this date (null: no lower age limit): the latest
  /// birth date that completes [minYears] by the cut-off.
  DateTime? get bornTo {
    if (minYears == null) return null;
    final c = dateOnly(cutoff);
    final y = c.year - minYears!;
    if (c.month == 2 && c.day == 28 && _cutoffInCommonYear && daysInMonth(y, 2) == 29) return DateTime(y, 2, 29);
    return DateTime(y, c.month, c.day.clamp(1, daysInMonth(y, c.month)));
  }
}

class Eligibility {
  const Eligibility({required this.age, required this.eligible, this.shortBy, this.overBy});
  final Span age;
  final bool eligible;

  /// Time still needed to reach the minimum age.
  final Span? shortBy;

  /// How far past the upper limit (completed years over the limit, as the
  /// time since the limit was crossed).
  final Span? overBy;
}

/// Null when the birth date is after the cut-off.
Eligibility? checkEligibility(DateTime dob, AgeRule rule) {
  final a = ageOn(dob, rule.cutoff);
  if (a == null) return null;
  final b = dateOnly(dob), c = dateOnly(rule.cutoff);
  Span? short, over;
  if (rule.minYears != null && a.age.years < rule.minYears!) {
    short = Span.between(c, anniversary(b, rule.minYears!));
  }
  if (rule.upper != null && a.age.years > rule.upper!) {
    over = Span.between(anniversary(b, rule.upper! + 1), c);
  }
  return Eligibility(age: a.age, eligible: short == null && over == null, shortBy: short, overBy: over);
}

/// Sundays from [from] to [to], both inclusive.
int sundaysBetween(DateTime from, DateTime to) {
  final a = dateOnly(from), b = dateOnly(to);
  if (b.isBefore(a)) return 0;
  final first = a.add(Duration(days: (DateTime.sunday - a.weekday) % 7));
  if (first.isAfter(b)) return 0;
  return daysBetween(first, b) ~/ 7 + 1;
}

/// Reads 21/12/2026, 21-12-2026, 21.12.2026, 21122026 and 2026-12-21.
/// Two-digit years are not accepted (ambiguous for birth dates).
DateTime? parseDate(String input) {
  final s = input.trim();
  int? d, m, y;
  final dmy = RegExp(r'^(\d{1,2})[/\-. ](\d{1,2})[/\-. ](\d{4})$').firstMatch(s);
  final ymd = RegExp(r'^(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})$').firstMatch(s);
  final compact = RegExp(r'^(\d{2})(\d{2})(\d{4})$').firstMatch(s);
  if (dmy != null) {
    (d, m, y) = (int.parse(dmy[1]!), int.parse(dmy[2]!), int.parse(dmy[3]!));
  } else if (ymd != null) {
    (y, m, d) = (int.parse(ymd[1]!), int.parse(ymd[2]!), int.parse(ymd[3]!));
  } else if (compact != null) {
    (d, m, y) = (int.parse(compact[1]!), int.parse(compact[2]!), int.parse(compact[3]!));
  } else {
    return null;
  }
  if (m < 1 || m > 12 || y < 1800 || y > 2200 || d < 1 || d > daysInMonth(y, m)) return null;
  return DateTime(y, m, d);
}

String two(int n) => n.toString().padLeft(2, '0');

/// DD/MM/YYYY.
String formatDmy(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';

const weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String weekdayOf(DateTime d) => weekdayNames[d.weekday - 1];
