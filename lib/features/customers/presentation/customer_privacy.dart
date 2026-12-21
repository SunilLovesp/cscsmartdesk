import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../security/app_lock_controller.dart';
import '../../../security/biometric_service.dart';
import '../../../widgets/app_messenger.dart';
import '../../crm/data/sealed_store.dart';
import '../../crm/domain/crm_models.dart';
import '../../notifications/domain/app_notification.dart';
import '../../notifications/presentation/notifications_controller.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/customer_repository.dart';

/// The privacy lock in front of customer data.
///
/// Customer data is only decrypted and shown while unlocked. It locks again
/// after the configured minutes without activity, and whenever the app
/// locks. Unlocking needs the app PIN (or Touch ID / Windows Hello) when a
/// PIN is set.
class CustomerPrivacyController extends Notifier<bool> {
  Timer? _timer;
  DateTime _lastActivity = DateTime.now();

  @override
  bool build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(appLockProvider.select((s) => s.locked), (_, locked) {
      if (locked) lock();
    });
    return false;
  }

  bool get pinConfigured => ref.read(appLockProvider).pinConfigured;

  /// Records activity (keeps the data unlocked).
  void touch() => _lastActivity = DateTime.now();

  void lock() {
    _timer?.cancel();
    // Decrypted records are dropped from memory, not just hidden.
    ref.read(sealedStoreProvider).forgetDecrypted();
    state = false;
  }

  void _unlocked() {
    unawaited(ref.read(sealedStoreProvider).audit(AccessAction.unlocked, pinConfigured ? 'PIN' : 'no PIN set'));
    _lastActivity = DateTime.now();
    state = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      final minutes = ref.read(settingsControllerProvider).privacyLockMinutes;
      if (DateTime.now().difference(_lastActivity) >= Duration(minutes: minutes)) lock();
    });
  }

  /// Asks for the PIN / device authentication if a PIN is set.
  Future<bool> unlock(BuildContext context) async {
    if (state) return true;
    if (!pinConfigured) {
      _unlocked();
      return true;
    }
    final settings = ref.read(settingsControllerProvider);
    final deviceAuth = settings.allowDeviceAuth && await ref.read(biometricAvailableProvider.future);
    if (!context.mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _UnlockDialog(deviceAuth: deviceAuth),
    );
    if (ok == true) _unlocked();
    return ok == true;
  }

  /// Confirms a destructive or exporting action. When a PIN is set the PIN
  /// (or device authentication) is asked for again, even while unlocked, so
  /// someone using an unattended counter cannot delete or take data.
  Future<bool> confirmSensitive(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
    bool destructive = true,
  }) async {
    if (!pinConfigured) {
      return await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(title),
              content: SizedBox(width: 400, child: Text(message)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                FilledButton(
                  style: destructive
                      ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error)
                      : null,
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(action),
                ),
              ],
            ),
          ) ==
          true;
    }
    final settings = ref.read(settingsControllerProvider);
    final deviceAuth = settings.allowDeviceAuth && await ref.read(biometricAvailableProvider.future);
    if (!context.mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _UnlockDialog(
        deviceAuth: deviceAuth,
        title: title,
        message: '$message\n\nEnter the PIN to continue.',
        action: action,
      ),
    );
    touch();
    return ok == true;
  }
}

final customerPrivacyProvider = NotifierProvider<CustomerPrivacyController, bool>(CustomerPrivacyController.new);

/// Decrypted profiles, only while unlocked (nothing decrypted otherwise).
final customersProvider = StreamProvider<CustomerList>((ref) {
  final unlocked = ref.watch(customerPrivacyProvider);
  if (!unlocked) return Stream.value(const CustomerList([]));
  return ref.watch(customerRepositoryProvider).watchAll();
});

class _UnlockDialog extends ConsumerStatefulWidget {
  const _UnlockDialog({required this.deviceAuth, this.title, this.message, this.action});
  final bool deviceAuth;
  final String? title;
  final String? message;
  final String? action;

  @override
  ConsumerState<_UnlockDialog> createState() => _UnlockDialogState();
}

class _UnlockDialogState extends ConsumerState<_UnlockDialog> {
  final _pin = TextEditingController();
  String? _error;

  Future<void> _submit() async {
    if (await ref.read(appLockProvider.notifier).verifyPin(_pin.text)) {
      if (mounted) Navigator.pop(context, true);
    } else {
      unawaited(ref.read(sealedStoreProvider).audit(AccessAction.unlockFailed));
      setState(() => _error = 'Incorrect PIN');
      _pin.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title ?? 'Unlock customer data'),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message ?? 'Customer details are protected. Enter the app PIN to view and use them.'),
            const SizedBox(height: 12),
            TextField(
              controller: _pin,
              autofocus: true,
              obscureText: true,
              maxLength: AppConstants.pinMaxLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: 'PIN', errorText: _error, counterText: ''),
              onSubmitted: (_) => _submit(),
            ),
            if (widget.deviceAuth)
              TextButton.icon(
                onPressed: () async {
                  if (await ref.read(biometricServiceProvider).authenticate(widget.title ?? 'Unlock customer data') &&
                      context.mounted) {
                    Navigator.pop(context, true);
                  }
                },
                icon: const Icon(Icons.fingerprint),
                label: const Text('Use Touch ID / Windows Hello'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: Text(widget.action ?? 'Unlock')),
      ],
    );
  }
}

/// Copies values, clearing sensitive ones from the clipboard after the
/// configured delay (only if the clipboard still holds that value).
class PrivateClipboard {
  PrivateClipboard(this._ref);
  final Ref _ref;
  Timer? _clear;

  Future<void> copy(String value, {required String label, bool sensitive = false}) async {
    await Clipboard.setData(ClipboardData(text: value));
    final seconds = _ref.read(settingsControllerProvider).clipboardClearSeconds;
    _clear?.cancel();
    if (sensitive && seconds != null) {
      _clear = Timer(Duration(seconds: seconds), () async {
        final now = await Clipboard.getData(Clipboard.kTextPlain);
        if (now?.text == value) await Clipboard.setData(const ClipboardData(text: ''));
      });
      showAppMessage('Copied $label · clipboard clears in $seconds s');
    } else {
      showAppMessage('Copied $label');
    }
  }
}

final privateClipboardProvider = Provider<PrivateClipboard>((ref) => PrivateClipboard(ref));

/// "Close the day": removes temporary customers, except those with dues or
/// open applications, and says what happened.
Future<CleanupResult> closeTheDay(WidgetRef ref) async {
  final r = await ref.read(customerRepositoryProvider).deleteTemporary();
  showAppMessage(switch (r) {
    CleanupResult(removed: 0, kept: 0) => 'No temporary customers to remove',
    CleanupResult(kept: 0) => 'Removed ${plural(r.removed, 'temporary customer')}',
    _ =>
      'Removed ${plural(r.removed, 'temporary customer')}. Kept ${r.kept} who still owe money or have an open '
          'application — make them permanent or settle up first.',
  });
  return r;
}

/// Deletes expired temporary profiles at start-up and every 10 minutes.
/// Watched by the app shell.
final customerCleanupProvider = Provider<void>((ref) {
  final log = Logger('CustomerCleanup');
  Future<void> run() async {
    try {
      final settings = ref.read(settingsControllerProvider);
      final result = await ref
          .read(customerRepositoryProvider)
          .cleanup(now: DateTime.now(), unusedDays: settings.deleteUnusedAfterDays);
      if (result.removed > 0 || result.files > 0) {
        ref
            .read(notificationsProvider.notifier)
            .push(
              title: 'Customer data cleaned up',
              message: [
                if (result.removed > 0) 'Deleted ${plural(result.removed, 'expired customer profile')}.',
                if (result.files > 0) 'Deleted ${plural(result.files, 'document')} past their keep-until date.',
                if (result.kept > 0) 'Kept ${result.kept} with dues or open applications.',
              ].join(' '),
              level: NotificationLevel.info,
            );
      }
    } catch (e) {
      log.warning('Cleanup failed', e);
    }
  }

  Future.microtask(run);
  final timer = Timer.periodic(const Duration(minutes: 10), (_) => run());
  ref.onDispose(timer.cancel);
});

/// Announces follow-up reminders as they come due (checked every minute),
/// once each. Uses plain columns only, so it works while customer data is
/// locked; the notification names no customer. Watched by the app shell.
final reminderAlertsProvider = Provider<void>((ref) {
  final log = Logger('ReminderAlerts');
  Future<void> run() async {
    try {
      final n = await ref.read(crmRepositoryProvider).takeNewlyDueReminders(DateTime.now());
      if (n > 0) {
        ref
            .read(notificationsProvider.notifier)
            .push(
              title: 'Follow-up due',
              message: n == 1 ? 'A customer follow-up is due.' : '$n customer follow-ups are due.',
              level: NotificationLevel.warning,
              route: '${AppSections.applicationTracker.path}?tab=follow-ups',
            );
      }
    } catch (e) {
      log.warning('Reminder check failed', e);
    }
  }

  Future.microtask(run);
  final timer = Timer.periodic(const Duration(minutes: 1), (_) => run());
  ref.onDispose(timer.cancel);
});
