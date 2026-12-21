import 'package:flutter/material.dart';

import '../../autofill/domain/fill_fields.dart';
import '../../customers/domain/customer_profile.dart';
import '../../settings/domain/app_settings.dart';

enum SnippetCategory {
  centre('Centre & operator', Icons.storefront_outlined),
  customer('Customer templates', Icons.badge_outlined),
  remarks('Common remarks', Icons.chat_bubble_outline),
  hindi('Hindi phrases', Icons.translate),
  general('General', Icons.notes);

  const SnippetCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  static SnippetCategory parse(String name) => values.firstWhere((c) => c.name == name, orElse: () => general);
}

@immutable
class Snippet {
  const Snippet({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.pinned = false,
    this.useCount = 0,
    this.lastUsedAt,
    this.sortOrder = 0,
    this.builtIn = false,
  });

  final String id;
  final String title;
  final String body;
  final SnippetCategory category;
  final bool pinned;
  final int useCount;
  final DateTime? lastUsedAt;
  final int sortOrder;
  final bool builtIn;

  bool get needsCustomer => placeholdersIn(body).any((p) => p.customer != null);

  /// Copies customer details that are cleared from the clipboard later.
  bool get sensitive => placeholdersIn(body).any((p) => p.customer?.sensitive ?? false);

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty || title.toLowerCase().contains(q) || body.toLowerCase().contains(q);
  }

  Snippet copyWith({String? title, String? body, SnippetCategory? category, bool? pinned}) => Snippet(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
    pinned: pinned ?? this.pinned,
    useCount: useCount,
    lastUsedAt: lastUsedAt,
    sortOrder: sortOrder,
    builtIn: builtIn,
  );
}

/// A `{key}` that is replaced when the snippet is copied.
class SnippetPlaceholder {
  const SnippetPlaceholder(this.key, this.label, {this.customer, this.centre});
  final String key;
  final String label;

  /// Filled from the chosen customer's profile.
  final FillSource? customer;

  /// Filled from Settings → Centre & receipts, or the clock.
  final String Function(AppSettings s, DateTime now)? centre;

  String get token => '{$key}';
}

String _two(int n) => n.toString().padLeft(2, '0');

const snippetPlaceholders = <SnippetPlaceholder>[
  SnippetPlaceholder('centre', 'Centre name', centre: _centreName),
  SnippetPlaceholder('centre_address', 'Centre address', centre: _centreAddress),
  SnippetPlaceholder('centre_phone', 'Centre phone', centre: _centrePhone),
  SnippetPlaceholder('csc_id', 'CSC / VLE ID', centre: _cscId),
  SnippetPlaceholder('operator', 'Operator name', centre: _operator),
  SnippetPlaceholder('upi_id', 'UPI ID', centre: _upi),
  SnippetPlaceholder('today', "Today's date (DD/MM/YYYY)", centre: _today),
  SnippetPlaceholder('time', 'Time now', centre: _time),
  SnippetPlaceholder('name', 'Customer name', customer: FillSource.fullName),
  SnippetPlaceholder('first_name', 'First name', customer: FillSource.firstName),
  SnippetPlaceholder('last_name', 'Last name', customer: FillSource.lastName),
  SnippetPlaceholder('father', "Father's / spouse's name", customer: FillSource.fatherOrSpouseName),
  SnippetPlaceholder('gender', 'Gender', customer: FillSource.gender),
  SnippetPlaceholder('dob', 'Date of birth', customer: FillSource.dobDdMmYyyy),
  SnippetPlaceholder('age', 'Age', customer: FillSource.age),
  SnippetPlaceholder('mobile', 'Mobile', customer: FillSource.mobile),
  SnippetPlaceholder('email', 'Email', customer: FillSource.email),
  SnippetPlaceholder('address', 'Full address', customer: FillSource.fullAddress),
  SnippetPlaceholder('village', 'City / village', customer: FillSource.cityOrVillage),
  SnippetPlaceholder('district', 'District', customer: FillSource.district),
  SnippetPlaceholder('state', 'State', customer: FillSource.state),
  SnippetPlaceholder('pincode', 'PIN code', customer: FillSource.pincode),
];

String _centreName(AppSettings s, DateTime _) => s.centreName;
String _centreAddress(AppSettings s, DateTime _) => s.centreAddress;
String _centrePhone(AppSettings s, DateTime _) => s.centrePhone;
String _cscId(AppSettings s, DateTime _) => s.cscId;
String _operator(AppSettings s, DateTime _) => s.operatorName;
String _upi(AppSettings s, DateTime _) => s.upiId;
String _today(AppSettings _, DateTime n) => '${_two(n.day)}/${_two(n.month)}/${n.year}';
String _time(AppSettings _, DateTime n) => '${_two(n.hour)}:${_two(n.minute)}';

final _token = RegExp(r'\{([a-z_]+)\}');

List<SnippetPlaceholder> placeholdersIn(String body) {
  final keys = {for (final m in _token.allMatches(body)) m.group(1)!};
  return [
    for (final p in snippetPlaceholders)
      if (keys.contains(p.key)) p,
  ];
}

/// The text to copy: placeholders replaced from [settings], the clock and
/// [customer]. Unknown `{words}` are left as typed. Returns the text and the
/// placeholders that came out empty (e.g. no centre address in Settings).
(String, List<SnippetPlaceholder>) fillSnippet(
  String body, {
  required AppSettings settings,
  CustomerProfile? customer,
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  final byKey = {for (final p in snippetPlaceholders) p.key: p};
  final empty = <SnippetPlaceholder>[];
  final text = body.replaceAllMapped(_token, (m) {
    final p = byKey[m.group(1)];
    if (p == null) return m.group(0)!;
    final value = p.centre != null
        ? p.centre!(settings, at)
        : (customer == null ? '' : resolveFill(customer, p.customer!, today: at));
    if (value.trim().isEmpty && !empty.contains(p)) empty.add(p);
    return value;
  });
  return (text, empty);
}
