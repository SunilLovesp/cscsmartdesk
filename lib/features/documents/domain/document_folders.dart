import 'package:flutter/foundation.dart';

import 'document_item.dart';

enum DocFolderKind { all, recent, unfiled, expiring, duplicates, customer, service, type }

/// A virtual folder of the Document Studio. Documents are not moved on
/// disk; folders are views by customer, service, type and state.
@immutable
class DocFolder {
  const DocFolder(this.kind, {this.id, this.type});
  const DocFolder.customer(String customerId) : this(DocFolderKind.customer, id: customerId);
  const DocFolder.service(String serviceId) : this(DocFolderKind.service, id: serviceId);
  const DocFolder.ofType(DocType t) : this(DocFolderKind.type, type: t);

  static const all = DocFolder(DocFolderKind.all);
  static const recent = DocFolder(DocFolderKind.recent);
  static const unfiled = DocFolder(DocFolderKind.unfiled);
  static const expiring = DocFolder(DocFolderKind.expiring);
  static const duplicates = DocFolder(DocFolderKind.duplicates);

  final DocFolderKind kind;
  final String? id;
  final DocType? type;

  @override
  bool operator ==(Object other) => other is DocFolder && other.kind == kind && other.id == id && other.type == type;

  @override
  int get hashCode => Object.hash(kind, id, type);
}

/// Days ahead that count as "expiring soon".
const expiringSoonDays = 30;

/// Documents whose content appears more than once, grouped.
Map<String, List<DocumentItem>> duplicateGroups(List<DocumentItem> all) {
  final byHash = <String, List<DocumentItem>>{};
  for (final d in all) {
    if (d.contentHash != null) byHash.putIfAbsent(d.contentHash!, () => []).add(d);
  }
  return {
    for (final e in byHash.entries)
      if (e.value.length > 1) e.key: e.value,
  };
}

/// The documents [folder] shows, matching [query] against the file name,
/// customer name, service name, type and note.
List<DocumentItem> documentsIn(
  List<DocumentItem> all,
  DocFolder folder, {
  String query = '',
  Map<String, String> customerNames = const {},
  Map<String, String> serviceNames = const {},
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final dupIds = folder.kind == DocFolderKind.duplicates
      ? {for (final g in duplicateGroups(all).values) ...g.map((d) => d.id)}
      : const <String>{};
  final inFolder = all.where(
    (d) => switch (folder.kind) {
      DocFolderKind.all => true,
      DocFolderKind.recent => d.lastOpenedAt != null,
      DocFolderKind.unfiled => d.customerId == null,
      DocFolderKind.expiring => d.expiresWithin(today, expiringSoonDays),
      DocFolderKind.duplicates => dupIds.contains(d.id),
      DocFolderKind.customer => d.customerId == folder.id,
      DocFolderKind.service => d.serviceId == folder.id,
      DocFolderKind.type => d.docType == folder.type,
    },
  );
  final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  final matching = inFolder.where((d) {
    if (words.isEmpty) return true;
    final hay = [
      d.displayName,
      if (d.customerId != null) customerNames[d.customerId] ?? '',
      if (d.serviceId != null) serviceNames[d.serviceId] ?? '',
      d.docType.label,
      d.note,
    ].join(' ').toLowerCase();
    return words.every(hay.contains);
  }).toList();
  switch (folder.kind) {
    case DocFolderKind.recent:
      matching.sort((a, b) => b.lastOpenedAt!.compareTo(a.lastOpenedAt!));
    case DocFolderKind.expiring:
      matching.sort((a, b) => a.expiresOn!.compareTo(b.expiresOn!));
    case DocFolderKind.duplicates:
      matching.sort((a, b) => '${a.contentHash}${a.createdAt}'.compareTo('${b.contentHash}${b.createdAt}'));
    default:
      matching.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  return matching;
}

String _two(int n) => n.toString().padLeft(2, '0');

/// A document name from a pattern: {customer} {type} {service} {date}
/// {name} (the current name) and {n} (1, 2, 3… in the order given).
String nameFromPattern(
  String pattern,
  DocumentItem d,
  int index, {
  String customer = '',
  String service = '',
  DateTime? date,
}) {
  final when = date ?? d.createdAt;
  final current = d.displayName.replaceAll(RegExp(r'\.[A-Za-z0-9]{1,5}$'), '');
  var out = pattern
      .replaceAll('{customer}', customer)
      .replaceAll('{type}', d.docType == DocType.other ? '' : d.docType.label)
      .replaceAll('{service}', service)
      .replaceAll('{date}', '${when.year}-${_two(when.month)}-${_two(when.day)}')
      .replaceAll('{name}', current)
      .replaceAll('{n}', '${index + 1}');
  // Tidy separators left by empty parts: "Ramesh -  - 2026" → "Ramesh - 2026".
  out = out
      .replaceAll(RegExp(r'(\s*[-_]\s*){2,}'), ' - ')
      .replaceAll(RegExp(r'^\s*[-_]\s*|\s*[-_]\s*$'), '')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .trim();
  final ext = RegExp(r'\.[A-Za-z0-9]{1,5}$').firstMatch(d.displayName)?.group(0) ?? '';
  return out.isEmpty ? d.displayName : '$out$ext';
}

/// The suggested name when filing a document to a customer.
const defaultFilingPattern = '{customer} - {type} - {date}';
