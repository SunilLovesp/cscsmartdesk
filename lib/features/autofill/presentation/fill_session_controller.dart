import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/form_template.dart';

@immutable
class FillValue {
  const FillValue(this.field, this.value);
  final TemplateField field;
  final String value;
}

@immutable
class FillSession {
  const FillSession({
    required this.customer,
    required this.template,
    required this.startedAt,
    this.nextIndex = 0,
    this.shareWithBrowser = true,
  });

  final CustomerProfile customer;
  final FormTemplate template;
  final DateTime startedAt;

  /// The field "Copy next" will copy.
  final int nextIndex;
  final bool shareWithBrowser;

  List<FillValue> get values => [for (final f in template.fields) FillValue(f, f.valueFor(customer))];

  /// Groups in template order.
  List<String> get groups => {
    for (final f in template.fields)
      if (f.group.isNotEmpty) f.group,
  }.toList();

  /// Customer shown without full details (for the browser and headers).
  String get customerLabel {
    final initials = customer.fullName
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase())
        .join();
    final mobile = customer.mobile.length >= 4 ? ' · …${customer.mobile.substring(customer.mobile.length - 4)}' : '';
    return '$initials$mobile';
  }

  FillSession copyWith({int? nextIndex, bool? shareWithBrowser}) => FillSession(
    customer: customer,
    template: template,
    startedAt: startedAt,
    nextIndex: nextIndex ?? this.nextIndex,
    shareWithBrowser: shareWithBrowser ?? this.shareWithBrowser,
  );
}

/// The form being filled right now: one customer and one template.
/// Ends automatically when customer data locks.
class FillSessionController extends Notifier<FillSession?> {
  @override
  FillSession? build() {
    ref.listen(customerPrivacyProvider, (_, unlocked) {
      if (!unlocked) end();
    });
    return null;
  }

  Future<void> start(CustomerProfile customer, FormTemplate template) async {
    state = FillSession(customer: customer, template: template, startedAt: DateTime.now());
    await ref.read(customerRepositoryProvider).markUsed(customer, activity: 'Form assistant: ${template.name}');
  }

  void end() => state = null;

  void setShare(bool v) => state = state?.copyWith(shareWithBrowser: v);

  Future<void> copyField(int index) async {
    final s = state;
    if (s == null || index < 0 || index >= s.template.fields.length) return;
    ref.read(customerPrivacyProvider.notifier).touch();
    final v = s.values[index];
    await ref.read(privateClipboardProvider).copy(v.value, label: v.field.label, sensitive: v.field.sensitive);
    state = s.copyWith(nextIndex: (index + 1).clamp(0, s.template.fields.length));
  }

  /// Copies the next field in order, then advances.
  Future<void> copyNext() async {
    final s = state;
    if (s == null || s.template.fields.isEmpty) return;
    await copyField(s.nextIndex >= s.template.fields.length ? 0 : s.nextIndex);
  }

  /// Copies a group's values, one per line (e.g. an address block).
  Future<void> copyGroup(String group, {String separator = '\n'}) async {
    final s = state;
    if (s == null) return;
    ref.read(customerPrivacyProvider.notifier).touch();
    final values = [
      for (final v in s.values)
        if (v.field.group == group && v.value.isNotEmpty) v,
    ];
    await ref
        .read(privateClipboardProvider)
        .copy(
          values.map((v) => v.value).join(separator),
          label: group,
          sensitive: values.any((v) => v.field.sensitive),
        );
  }
}

final fillSessionProvider = NotifierProvider<FillSessionController, FillSession?>(FillSessionController.new);

/// What the browser extension may read: the active session's fields, only
/// while sharing is on and the bridge is enabled.
final bridgeSessionProvider = Provider<Map<String, Object?>?>((ref) {
  final s = ref.watch(fillSessionProvider);
  final enabled = ref.watch(settingsControllerProvider.select((x) => x.browserBridgeEnabled));
  if (s == null || !s.shareWithBrowser || !enabled) return null;
  return {
    'template': s.template.name,
    'customer': s.customerLabel,
    'fields': [
      for (final v in s.values)
        {
          'id': v.field.id,
          'label': v.field.label,
          'value': v.value,
          'group': v.field.group,
          'selector': v.field.selector,
          'sensitive': v.field.sensitive,
        },
    ],
  };
});
