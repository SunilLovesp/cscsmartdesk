import 'dart:typed_data';

import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_session_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/downloads_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/history_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_download.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved tabs in memory.
class MemorySessionStore implements BrowserSessionStore {
  MemorySessionStore([this.saved = const []]);
  List<SavedTab> saved;
  var saves = 0;

  @override
  Future<List<SavedTab>> load() async => saved;

  @override
  Future<void> save(List<SavedTab> tabs) async {
    saved = tabs;
    saves++;
  }
}

/// Records what the toolbar asked a page to do.
class FakePage implements PageCommands {
  FakePage({this.files = const {}, this.cookie});

  /// What [fetchInPage] returns, by address.
  final Map<String, ({Uint8List bytes, String? mimeType})> files;

  /// Sent as the page's Cookie header.
  final String? cookie;
  final calls = <String>[];
  @override
  Future<void> load(Uri url) async => calls.add('load $url');
  @override
  Future<void> goBack() async => calls.add('back');
  @override
  Future<void> goForward() async => calls.add('forward');
  @override
  Future<void> reload() async => calls.add('reload');
  @override
  Future<void> stopLoading() async => calls.add('stop');
  @override
  Future<void> releaseFocus() async => calls.add('release focus');
  @override
  Future<({Uint8List bytes, String? mimeType})?> fetchInPage(Uri url) async {
    calls.add('fetch in page ${url.scheme}');
    return files[url.toString()];
  }

  @override
  Future<Map<String, String>> requestHeaders(Uri url) async => {'Cookie': ?cookie};
  @override
  Future<void> findAll(String text) async => calls.add('find $text');
  @override
  Future<void> findNext({bool forward = true}) async => calls.add(forward ? 'find next' : 'find previous');
  @override
  Future<void> clearFind() async => calls.add('clear find');
  @override
  Future<void> setZoom(double zoom) async => calls.add('zoom $zoom');

  /// What createPdf returns.
  Uint8List? pdf;
  @override
  Future<Uint8List?> createPdf() async {
    calls.add('pdf');
    return pdf;
  }

  @override
  Future<void> printPage() async => calls.add('print');

  /// What attachFiles returns.
  String? attachResult = 'set:1';
  final attached = <AttachedFile>[];
  @override
  Future<String?> attachFiles(List<AttachedFile> files, {required bool whatsapp}) async {
    calls.add(whatsapp ? 'attach to whatsapp' : 'attach');
    attached.addAll(files);
    return attachResult;
  }

  @override
  Future<Object?> evaluate(String js) async => null;

  @override
  Future<void> applyAdBlocking({required bool on, required Set<String> paused, bool reload = false}) async => calls.add(
    'ads ${on ? 'on' : 'off'}${paused.isEmpty ? '' : ' paused:${paused.join(',')}'}${reload ? ' reload' : ''}',
  );
}

/// Visits in memory.
class MemoryHistory implements HistoryStore {
  final visits = <(String url, String title)>[];
  @override
  Future<void> record(Uri url, String title, DateTime at) async => visits.add((url.toString(), title));
  @override
  Future<void> updateTitle(Uri url, String title) async {
    if (visits.isNotEmpty && visits.last.$1 == url.toString()) visits.last = (url.toString(), title);
  }
}

/// A container with in-memory tab storage and history, after the (empty)
/// restore.
Future<ProviderContainer> browserContainer([
  MemorySessionStore? store,
  MemoryHistory? history,
  Map<String, Object> prefs = const {},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(
    overrides: [
      browserSessionStoreProvider.overrideWithValue(store ?? MemorySessionStore()),
      historyStoreProvider.overrideWithValue(history ?? MemoryHistory()),
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
    ],
  );
  c.read(browserTabsProvider);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return c;
}

/// Saved downloads in memory, newest first.
class MemoryDownloads implements DownloadsStore {
  final items = <BrowserDownload>[];
  BrowserDownload get latest => items.first;
  @override
  Future<void> save(BrowserDownload d) async {
    items
      ..removeWhere((x) => x.id == d.id)
      ..insert(0, d);
  }
}
