import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';

/// What a site may use.
enum SitePermission {
  camera('Camera'),
  microphone('Microphone');

  const SitePermission(this.label);
  final String label;
}

/// A remembered answer for one site.
typedef SitePermissionRule = ({String host, SitePermission permission, bool allowed});

/// Camera and microphone answers the operator chose to remember, per site.
/// Kept in the app's preferences. Location and other device access are
/// always refused.
class SitePermissionsController extends Notifier<List<SitePermissionRule>> {
  static const key = 'smartBrowser.sitePermissions';

  @override
  List<SitePermissionRule> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(key);
    if (raw == null) return const [];
    try {
      return [
        for (final e in (jsonDecode(raw) as List).cast<Map<String, Object?>>())
          if (SitePermission.values.asNameMap()[e['permission']] case final permission?)
            (host: e['host']! as String, permission: permission, allowed: e['allowed']! as bool),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save(List<SitePermissionRule> rules) async {
    state = rules;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          key,
          jsonEncode([
            for (final r in rules) {'host': r.host, 'permission': r.permission.name, 'allowed': r.allowed},
          ]),
        );
  }

  /// The remembered answer, or null to ask.
  bool? decision(String host, SitePermission permission) {
    for (final r in state) {
      if (r.host == host.toLowerCase() && r.permission == permission) return r.allowed;
    }
    return null;
  }

  Future<void> remember(String host, SitePermission permission, {required bool allowed}) => _save([
    for (final r in state)
      if (!(r.host == host.toLowerCase() && r.permission == permission)) r,
    (host: host.toLowerCase(), permission: permission, allowed: allowed),
  ]);

  Future<void> forget(String host, SitePermission permission) => _save([
    for (final r in state)
      if (!(r.host == host && r.permission == permission)) r,
  ]);

  Future<void> forgetAll() => _save(const []);
}

final sitePermissionsProvider = NotifierProvider<SitePermissionsController, List<SitePermissionRule>>(
  SitePermissionsController.new,
);
