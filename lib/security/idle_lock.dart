import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/presentation/settings_controller.dart';
import 'app_lock_controller.dart';

/// Locks the app (session timeout) after the minutes set in Security &
/// Privacy without keyboard or mouse use. Needs a PIN: without one there is
/// nothing to unlock with, so nothing happens.
class IdleLockGuard extends ConsumerStatefulWidget {
  const IdleLockGuard({super.key, required this.child, this.checkEvery = const Duration(seconds: 15)});
  final Widget child;
  final Duration checkEvery;

  @override
  ConsumerState<IdleLockGuard> createState() => _IdleLockGuardState();
}

class _IdleLockGuardState extends ConsumerState<IdleLockGuard> {
  /// Idle time, counted in timer ticks (robust to clock changes).
  Duration _idle = Duration.zero;
  Timer? _timer;

  void _touch() => _idle = Duration.zero;

  bool _onKey(KeyEvent _) {
    _touch();
    return false; // never consume keys
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _timer = Timer.periodic(widget.checkEvery, (_) => _check());
  }

  void _check() {
    _idle += widget.checkEvery;
    final minutes = ref.read(settingsControllerProvider).autoLockMinutes;
    final lock = ref.read(appLockProvider);
    if (minutes == null || !lock.pinConfigured || lock.locked) return;
    if (_idle >= Duration(minutes: minutes)) ref.read(appLockProvider.notifier).lock();
  }

  @override
  void dispose() {
    _timer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Unlocking counts as activity.
    ref.listen(appLockProvider.select((s) => s.locked), (_, locked) {
      if (!locked) _touch();
    });
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _touch(),
      onPointerMove: (_) => _touch(),
      onPointerHover: (_) => _touch(),
      onPointerSignal: (_) => _touch(),
      child: widget.child,
    );
  }
}
