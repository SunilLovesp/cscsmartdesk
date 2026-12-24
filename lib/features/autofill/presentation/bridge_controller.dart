import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../security/secure_storage_service.dart';
import '../../../services/browser_bridge/bridge_server.dart';
import '../../license/data/license_controller.dart';
import '../../license/domain/entitlements.dart';
import '../../settings/presentation/settings_controller.dart';
import 'fill_session_controller.dart';

@immutable
class BridgeStatus {
  const BridgeStatus({this.port, this.error, this.pairingCode, this.pairings = const []});
  final int? port;
  final String? error;
  final String? pairingCode;
  final List<PairedBrowser> pairings;

  bool get running => port != null;
}

/// Switched on in settings, and included in the license (Premium).
final _bridgeWantedProvider = Provider<bool>(
  (ref) =>
      ref.watch(settingsControllerProvider.select((s) => s.browserBridgeEnabled)) &&
      ref.watch(licenseProvider.select((s) => s.allows(browserExtensionTier))),
);

/// Runs the browser bridge while it is enabled in settings.
class BridgeController extends Notifier<BridgeStatus> {
  BrowserBridgeServer? _server;

  @override
  BridgeStatus build() {
    ref.onDispose(() => _server?.stop());
    ref.listen(_bridgeWantedProvider, (_, wanted) => wanted ? _start() : _stop(), fireImmediately: true);
    Future.microtask(refreshPairings);
    return const BridgeStatus();
  }

  PairingStore get _store => PairingStore(ref.read(secureStorageProvider));

  Future<void> _start() async {
    _server ??= BrowserBridgeServer(store: _store, session: () => ref.read(bridgeSessionProvider));
    try {
      final port = await _server!.start();
      state = BridgeStatus(port: port, pairings: state.pairings);
    } catch (e) {
      state = BridgeStatus(error: '$e', pairings: state.pairings);
    }
  }

  Future<void> _stop() async {
    await _server?.stop();
    state = BridgeStatus(pairings: state.pairings);
  }

  Future<void> setEnabled(bool v) =>
      ref.read(settingsControllerProvider.notifier).updateSettings((s) => s.copyWith(browserBridgeEnabled: v));

  void startPairing() {
    final server = _server;
    if (server == null || !server.running) return;
    state = BridgeStatus(port: state.port, pairingCode: server.newPairingCode(), pairings: state.pairings);
  }

  Future<void> finishPairing() async {
    _server?.cancelPairing();
    await refreshPairings();
  }

  Future<void> refreshPairings() async {
    final list = await _store.list();
    state = BridgeStatus(port: state.port, error: state.error, pairingCode: state.pairingCode, pairings: list);
  }

  Future<void> revoke(String id) async {
    await _store.revoke(id);
    await refreshPairings();
  }
}

final bridgeProvider = NotifierProvider<BridgeController, BridgeStatus>(BridgeController.new);
