import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../domain/internal_pages.dart';
import '../presentation/providers/browser_tabs_provider.dart';

final _log = Logger('NativeWebViews');

/// macOS: web views are native views on top of Flutter's drawing. When the
/// browser is not on screen (another module, or a SmartDesk page such as
/// History in front), they are hidden natively as well as not drawn, so
/// none can stay over the rest of SmartDesk. Windows draws WebView2 through
/// Flutter, so nothing is needed there.
abstract final class NativeWebViews {
  static const _channel = MethodChannel('cscsmartdesk/webviews');

  /// Each [sync] bumps this; older pending re-sends then stop.
  static var _generation = 0;

  /// Delays after which [sync] sends the same state again.
  @visibleForTesting
  static const resendAfter = [Duration(milliseconds: 150), Duration(milliseconds: 600), Duration(milliseconds: 1500)];

  /// Shows or hides the web views now, and again after the next frame and
  /// shortly after. A web view being attached, moved or created while the
  /// browser comes back (another module was in front) can miss a single
  /// call and stay hidden over a blank browser; sending the state again
  /// once things settle puts it right. A newer call cancels the re-sends.
  static void sync(bool visible) {
    if (defaultTargetPlatform != TargetPlatform.macOS) return;
    final generation = ++_generation;
    void send() {
      if (generation == _generation) setVisible(visible);
    }

    send();
    SchedulerBinding.instance.addPostFrameCallback((_) => send());
    for (final delay in resendAfter) {
      Future.delayed(delay, send);
    }
  }

  static Future<void> setVisible(bool visible) async {
    if (defaultTargetPlatform != TargetPlatform.macOS) return;
    try {
      await _channel.invokeMethod<int>('setVisible', {'visible': visible});
    } on MissingPluginException {
      // Widget tests: no native side.
    } catch (e) {
      _log.warning('Could not ${visible ? 'show' : 'hide'} web views', e);
    }
  }
}

/// Whether the Smart Browser is on screen (set by SmartBrowserHost).
class BrowserOnScreen extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}

final browserOnScreenProvider = NotifierProvider<BrowserOnScreen, bool>(BrowserOnScreen.new);

/// Web views are shown (and drawn) only while the browser is on screen with
/// a web page in front.
final webViewsVisibleProvider = Provider<bool>(
  (ref) => ref.watch(browserOnScreenProvider) && internalPageOf(ref.watch(browserProvider).url) == null,
);
