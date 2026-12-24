import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_session_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
}

/// A container with in-memory tab storage, after the (empty) restore.
Future<ProviderContainer> browserContainer([MemorySessionStore? store]) async {
  final c = ProviderContainer(
    overrides: [browserSessionStoreProvider.overrideWithValue(store ?? MemorySessionStore())],
  );
  c.read(browserTabsProvider);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return c;
}
