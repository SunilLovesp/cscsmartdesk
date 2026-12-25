import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;

import '../features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import '../services/imaging/heic_converter.dart';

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
  // Runs JavaScript in the tab in front and returns the value.
  developer.registerExtension('ext.smartdesk.eval', (method, params) async {
    final tabs = ref.read(browserTabsProvider.notifier);
    final page = tabs.pageFor(ref.read(browserProvider).id);
    final value = await page?.evaluate(params['js'] ?? '');
    return developer.ServiceExtensionResponse.result(jsonEncode({'value': '$value'}));
  });
  // Attaches a small test file to the tab in front (as "Attach from
  // Document Studio" does).
  developer.registerExtension('ext.smartdesk.attach', (method, params) async {
    final page = ref.read(browserTabsProvider.notifier).pageFor(ref.read(browserProvider).id);
    final result = await page?.attachFiles([
      (name: params['name'] ?? 'test.pdf', mimeType: 'application/pdf', bytes: utf8.encode('%PDF-1.4 test')),
    ], whatsapp: params['whatsapp'] == 'true');
    return developer.ServiceExtensionResponse.result(jsonEncode({'result': result}));
  });
  // Converts a HEIC photo as SmartDesk would and describes the JPEG.
  developer.registerExtension('ext.smartdesk.heic', (method, params) async {
    try {
      final jpeg = await ref.read(heicConverterProvider).toJpeg(params['path'] ?? '');
      final image = img.decodeJpg(jpeg);
      return developer.ServiceExtensionResponse.result(
        jsonEncode({'bytes': jpeg.length, 'width': image?.width, 'height': image?.height}),
      );
    } catch (e) {
      return developer.ServiceExtensionResponse.result(jsonEncode({'error': '$e'}));
    }
  });
  // The native web views' state (macOS): hidden, place, site.
  developer.registerExtension('ext.smartdesk.webviews', (method, params) async {
    final views = await const MethodChannel('cscsmartdesk/webviews').invokeMethod<List<Object?>>('describe');
    return developer.ServiceExtensionResponse.result(jsonEncode({'webviews': views}));
  });
}
