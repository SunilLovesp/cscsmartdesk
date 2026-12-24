import 'package:flutter/foundation.dart';

/// One visit to a page.
@immutable
class HistoryEntry {
  const HistoryEntry({required this.id, required this.url, required this.title, required this.visitedAt});
  final int id;
  final Uri url;
  final String title;
  final DateTime visitedAt;

  String get displayTitle {
    final t = title.trim();
    return t.isNotEmpty ? t : url.host;
  }
}

/// How long history is kept.
enum HistoryRetention {
  week(7, '1 week'),
  month(30, '1 month'),
  threeMonths(90, '3 months'),
  year(365, '1 year'),
  off(0, 'Do not keep history');

  const HistoryRetention(this.days, this.label);
  final int days;
  final String label;

  static HistoryRetention parse(String? s) =>
      HistoryRetention.values.firstWhere((r) => r.name == s, orElse: () => HistoryRetention.threeMonths);
}

/// Query parameters that may carry a secret or a personal number. They are
/// removed before a visit is stored.
final _sensitive = RegExp(
  'pass|pwd|otp|token|secret|session|sid|auth|code|key|captcha|aadha|aadhar|uid|mobile|phone|pin|account|'
  'card|cvv|dob|email|login|user|signature|sig|nonce|state|ticket|jwt|bearer',
  caseSensitive: false,
);

/// The address as stored in history: no `user:password@`, no #fragment,
/// and without query parameters that look like secrets or ID numbers
/// (passwords, OTPs, tokens, session ids, Aadhaar / mobile numbers). Also
/// drops any parameter whose value is a long run of digits. Null for
/// addresses that are not web pages.
Uri? historySafeUrl(Uri url) {
  if (url.scheme != 'https' && url.scheme != 'http') return null;
  if (url.host.isEmpty) return null;
  final digits = RegExp(r'\d{6,}');
  final kept = <String, List<String>>{};
  url.queryParametersAll.forEach((name, values) {
    if (_sensitive.hasMatch(name)) return;
    final safe = values.where((v) => !digits.hasMatch(v)).toList();
    if (safe.isNotEmpty) kept[name] = safe;
  });
  return Uri(
    scheme: url.scheme,
    host: url.host,
    port: url.hasPort ? url.port : null,
    path: url.path,
    queryParameters: kept.isEmpty ? null : kept,
  );
}

/// History grouped by day for display: "Today", "Yesterday", then dates.
List<(DateTime day, List<HistoryEntry> entries)> historyByDay(List<HistoryEntry> entries) {
  final groups = <DateTime, List<HistoryEntry>>{};
  for (final e in entries) {
    final d = DateTime(e.visitedAt.year, e.visitedAt.month, e.visitedAt.day);
    (groups[d] ??= []).add(e);
  }
  final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final d in days) (d, groups[d]!..sort((a, b) => b.visitedAt.compareTo(a.visitedAt)))];
}
