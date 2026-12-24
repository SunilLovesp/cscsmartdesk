import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/smart_browser/presentation/providers/browser_tabs_provider.dart';

var _registered = false;

/// Debug builds only: lets developer tools drive the app through the Dart
/// VM service, to check on the real platform what tests cannot see
/// (native web views over other modules).
///
/// `ext.smartdesk.go`: `path` (a route) and optionally `url` (opened in the
/// Smart Browser tab in front).
void registerDebugHooks(Ref ref, GoRouter router) {
  if (!kDebugMode || _registered) return;
  _registered = true;
  developer.registerExtension('ext.smartdesk.go', (method, params) async {
    final url = params['url'];
    if (url != null) ref.read(browserTabsProvider.notifier).openHere(Uri.parse(url));
    final path = params['path'];
    if (path != null) router.go(path);
    return developer.ServiceExtensionResponse.result(jsonEncode({'ok': true}));
  });
  // The native web views' state (macOS): hidden, place, site.
  developer.registerExtension('ext.smartdesk.webviews', (method, params) async {
    final views = await const MethodChannel('cscsmartdesk/webviews').invokeMethod<List<Object?>>('describe');
    return developer.ServiceExtensionResponse.result(jsonEncode({'webviews': views}));
  });
}
