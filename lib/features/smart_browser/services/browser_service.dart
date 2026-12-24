import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import '../../../core/providers/core_providers.dart';

/// Microsoft's download page for the WebView2 Runtime (Windows).
final webView2DownloadUrl = Uri.parse('https://developer.microsoft.com/microsoft-edge/webview2/');

enum BrowserEngineStatus {
  ready,

  /// No web view on this platform (or in widget tests).
  unsupported,

  /// Windows without the Microsoft Edge WebView2 Runtime.
  runtimeMissing,
}

/// The system web engine: WKWebView on macOS, WebView2 on Windows.
@immutable
class BrowserEngine {
  const BrowserEngine(this.status, {this.environment, this.version});

  final BrowserEngineStatus status;

  /// WebView2 environment (Windows only), so browsing data lives in the
  /// app's own data folder rather than next to the program in
  /// Program Files, where it cannot be written.
  final WebViewEnvironment? environment;

  /// WebView2 Runtime version (Windows only).
  final String? version;
}

final _log = Logger('BrowserEngine');

/// Folder for the browser's cookies, cache and site data (Windows).
/// On macOS WKWebView keeps them inside the app's sandbox container.
Directory browserDataDir(Directory support) => Directory(p.join(support.path, 'browser', 'default'));

/// Resolved once; invalidate to check again (after installing WebView2).
final browserEngineProvider = FutureProvider<BrowserEngine>((ref) async {
  if (InAppWebViewPlatform.instance == null) return const BrowserEngine(BrowserEngineStatus.unsupported);
  if (defaultTargetPlatform != TargetPlatform.windows) return const BrowserEngine(BrowserEngineStatus.ready);

  final version = await WebViewEnvironment.getAvailableVersion();
  if (version == null) return const BrowserEngine(BrowserEngineStatus.runtimeMissing);
  final dir = browserDataDir(ref.watch(appDirectoriesProvider).support);
  await dir.create(recursive: true);
  final env = await WebViewEnvironment.create(settings: WebViewEnvironmentSettings(userDataFolder: dir.path));
  ref.onDispose(env.dispose);
  _log.info('WebView2 $version, data in ${dir.path}');
  return BrowserEngine(BrowserEngineStatus.ready, environment: env, version: version);
});
