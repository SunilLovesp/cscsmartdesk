import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/providers/core_providers.dart';
import '../data/repositories/downloads_repository.dart';
import '../data/repositories/history_repository.dart';
import '../presentation/providers/browser_tabs_provider.dart';
import 'browser_service.dart';

/// What "Clear browsing data" can remove.
enum BrowserDataKind {
  history('Browsing history', 'Pages visited in the Smart Browser'),
  downloads('Download list', 'The list only: downloaded files stay on the computer'),
  cookies('Cookies and sign-ins', 'You will be signed out of portals and websites'),
  cache('Cached files and site storage', 'Images, files and data websites stored to load faster'),
  savedTabs('Saved tabs', 'The tabs that would come back when SmartDesk starts');

  const BrowserDataKind(this.label, this.description);
  final String label;
  final String description;
}

final _log = Logger('BrowserPrivacy');

/// Removes Smart Browser data. Cookies and cached files are the web
/// engine's (WKWebView / WebView2); history, downloads list and saved tabs
/// are SmartDesk's own (encrypted database).
class BrowserPrivacyService {
  BrowserPrivacyService(this._ref);
  final Ref _ref;

  /// Preference that wipes the WebView2 data folder at the next start
  /// (Windows: site storage cannot be cleared while it is in use).
  static const wipeOnStartKey = wipeBrowserDataOnStartKey;

  /// Removes [kinds]. Returns a note for the operator about anything that
  /// finishes later (Windows site storage), or null.
  Future<String?> clear(Set<BrowserDataKind> kinds) async {
    String? note;
    if (kinds.contains(BrowserDataKind.history)) await _ref.read(historyRepositoryProvider).clear();
    if (kinds.contains(BrowserDataKind.downloads)) await _ref.read(downloadsRepositoryProvider).clear();
    if (kinds.contains(BrowserDataKind.savedTabs)) {
      await _ref.read(browserTabsProvider.notifier).forgetSavedTabs();
    }
    final web = kinds.contains(BrowserDataKind.cookies) || kinds.contains(BrowserDataKind.cache);
    if (web && InAppWebViewPlatform.instance != null) {
      final engine = await _ref.read(browserEngineProvider.future);
      final env = engine.environment;
      try {
        if (kinds.contains(BrowserDataKind.cookies)) {
          await CookieManager.instance(webViewEnvironment: env).deleteAllCookies();
        }
        if (kinds.contains(BrowserDataKind.cache)) {
          await InAppWebViewController.clearAllCache();
          if (defaultTargetPlatform == TargetPlatform.macOS) {
            await WebStorageManager.instance().removeDataModifiedSince(
              dataTypes: {
                WebsiteDataType.WKWebsiteDataTypeDiskCache,
                WebsiteDataType.WKWebsiteDataTypeMemoryCache,
                WebsiteDataType.WKWebsiteDataTypeFetchCache,
                WebsiteDataType.WKWebsiteDataTypeLocalStorage,
                WebsiteDataType.WKWebsiteDataTypeSessionStorage,
                WebsiteDataType.WKWebsiteDataTypeIndexedDBDatabases,
                WebsiteDataType.WKWebsiteDataTypeWebSQLDatabases,
              },
              date: DateTime.fromMillisecondsSinceEpoch(0),
            );
          } else if (defaultTargetPlatform == TargetPlatform.windows) {
            await _ref.read(sharedPreferencesProvider).setBool(wipeOnStartKey, true);
            note = 'Site storage is removed completely the next time SmartDesk starts.';
          }
        }
      } catch (e, st) {
        _log.warning('Clearing web data failed', e, st);
        rethrow;
      }
    }
    return note;
  }
}

final browserPrivacyServiceProvider = Provider<BrowserPrivacyService>(BrowserPrivacyService.new);
