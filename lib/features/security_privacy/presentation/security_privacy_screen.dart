import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../security/app_lock_controller.dart';
import '../../../security/biometric_service.dart';
import '../../../services/cloud/cloud_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../lock/presentation/set_pin_dialog.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';

class SecurityPrivacyScreen extends ConsumerWidget {
  const SecurityPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PageScaffold(
      title: AppSections.security.label,
      subtitle: AppSections.security.description,
      padBody: false,
      body: ListView(
        padding: pageScrollPadding,
        children: const [
          _AppLockCard(),
          SizedBox(height: AppSpacing.xl),
          _CustomerDataCard(),
          SizedBox(height: AppSpacing.xl),
          _AccessLogCard(),
          SizedBox(height: AppSpacing.xl),
          _PrivacyCard(),
        ],
      ),
    );
  }
}

class _AppLockCard extends ConsumerWidget {
  const _AppLockCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockProvider);
    final settings = ref.watch(settingsControllerProvider);
    final platform = ref.watch(appPlatformProvider);
    final deviceAuth = ref.watch(biometricAvailableProvider).value ?? false;
    final controller = ref.read(settingsControllerProvider.notifier);
    final deviceAuthName = platform.isMacOS ? 'Touch ID' : 'Windows Hello';

    Future<void> setPin() async {
      if (lock.pinConfigured && !await _confirmCurrentPin(context, ref)) return;
      if (!context.mounted) return;
      final pin = await showSetPinDialog(context);
      if (pin == null) return;
      await ref.read(appLockProvider.notifier).setPin(pin);
      showAppMessage('PIN saved');
    }

    Future<void> removePin() async {
      if (!await _confirmCurrentPin(context, ref)) return;
      await ref.read(appLockProvider.notifier).removePin();
      showAppMessage('PIN removed');
    }

    return SectionCard(
      title: 'App lock',
      subtitle: 'Stop others from opening SmartDesk when you step away from the counter',
      trailing: StatusPill(
        lock.pinConfigured ? 'Protected' : 'Not protected',
        tone: lock.pinConfigured ? PillTone.success : PillTone.warning,
        icon: lock.pinConfigured ? Icons.verified_user_outlined : Icons.warning_amber_rounded,
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.pin_outlined),
            title: const Text('Unlock PIN'),
            subtitle: Text(
              lock.pinConfigured
                  ? '${AppConstants.pinMinLength}–${AppConstants.pinMaxLength} digit PIN is set'
                  : 'Set a PIN to enable locking',
            ),
            trailing: Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (lock.pinConfigured) TextButton(onPressed: removePin, child: const Text('Remove')),
                FilledButton.tonal(onPressed: setPin, child: Text(lock.pinConfigured ? 'Change PIN' : 'Set PIN')),
              ],
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.lock_clock_outlined),
            title: const Text('Lock when the app starts'),
            subtitle: const Text('Ask for the PIN every time SmartDesk opens'),
            value: settings.lockOnStartup && lock.pinConfigured,
            onChanged: lock.pinConfigured ? controller.setLockOnStartup : null,
          ),
          SwitchListTile(
            secondary: Icon(platform.isMacOS ? Icons.fingerprint : Icons.face_outlined),
            title: Text('Allow $deviceAuthName'),
            subtitle: Text(deviceAuth ? 'Unlock without typing the PIN' : 'Not available on this computer'),
            value: settings.allowDeviceAuth && deviceAuth,
            onChanged: deviceAuth ? controller.setAllowDeviceAuth : null,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }

  Future<bool> _confirmCurrentPin(BuildContext context, WidgetRef ref) async {
    final pin = await showDialog<String>(
      context: context,
      builder: (context) {
        final c = TextEditingController();
        return AlertDialog(
          title: const Text('Enter current PIN'),
          content: SizedBox(
            width: 320,
            child: TextField(
              controller: c,
              autofocus: true,
              obscureText: true,
              maxLength: AppConstants.pinMaxLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(counterText: '', labelText: 'Current PIN'),
              onSubmitted: (v) => Navigator.pop(context, v),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Continue')),
          ],
        );
      },
    );
    if (pin == null) return false;
    final ok = await ref.read(appLockProvider.notifier).verifyPin(pin);
    if (!ok) showAppMessage('Incorrect PIN', error: true);
    return ok;
  }
}

class _PrivacyCard extends ConsumerWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cloud = ref.watch(cloudServiceProvider);
    final platform = ref.watch(appPlatformProvider);
    Widget point(IconData icon, String title, String body) =>
        ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(body));
    return SectionCard(
      title: 'Your data',
      subtitle: 'How SmartDesk handles customer information',
      child: Column(
        children: [
          point(
            Icons.computer_outlined,
            'Stored on this computer',
            'Documents and records are kept in the app’s private data folder, not in your shared folders.',
          ),
          point(
            Icons.cloud_off_outlined,
            cloud.isReady ? 'Cloud backup connected' : 'Nothing leaves this computer',
            cloud.isReady
                ? 'Backups are sent to your configured cloud account.'
                : 'Cloud backup is off. No customer data is uploaded.',
          ),
          point(
            Icons.key_outlined,
            'Secrets in the system vault',
            'Your PIN is stored only as a secure hash in ${platform.isMacOS ? 'the macOS Keychain' : 'Windows Credential Manager'}.',
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

/// Retention and protection settings for customer profiles.
class _CustomerDataCard extends ConsumerWidget {
  const _CustomerDataCard();

  Future<void> _eraseAll(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Erase all customer data?'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Every customer profile is deleted and the encryption key is destroyed. This cannot be undone. '
                  'Form templates are kept.',
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Type ERASE to confirm'),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
              onPressed: controller.text.trim() == 'ERASE' ? () => Navigator.pop(context, true) : null,
              child: const Text('Erase everything'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final privacy = ref.read(customerPrivacyProvider.notifier);
    if (privacy.pinConfigured &&
        !await privacy.confirmSensitive(
          context,
          title: 'Erase all customer data',
          message: 'Every customer, application, bill, document and note will be destroyed.',
          action: 'Erase everything',
        )) {
      return;
    }
    privacy.lock();
    await ref.read(customerRepositoryProvider).eraseAll();
    showAppMessage('All customer data erased');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsControllerProvider);
    final c = ref.read(settingsControllerProvider.notifier);
    Widget choice<T>(String title, String subtitle, T value, List<(T, String)> options, ValueChanged<T> onChanged) =>
        ListTile(
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: DropdownButton<T>(
            value: value,
            items: [for (final (v, label) in options) DropdownMenuItem(value: v, child: Text(label))],
            onChanged: (v) => onChanged(v as T),
          ),
        );
    return SectionCard(
      title: 'Customer data',
      subtitle: 'Customers, applications, bills, notes and documents: encrypted on this computer',
      child: Column(
        children: [
          choice<TempRetention>('Keep temporary profiles', 'Deleted automatically after this', s.tempRetention, [
            for (final r in TempRetention.values) (r, r.label),
          ], (v) => c.updateSettings((x) => x.copyWith(tempRetention: v))),
          choice<int?>(
            'Delete unused saved profiles',
            'Saved profiles not used for this long are deleted',
            s.deleteUnusedAfterDays,
            const [(null, 'Never'), (30, 'After 30 days'), (90, 'After 90 days'), (180, 'After 180 days')],
            (v) => c.updateSettings((x) => x.copyWith(deleteUnusedAfterDays: v)),
          ),
          choice<int>(
            'Lock customer data after',
            'Without activity; unlocking needs the PIN',
            s.privacyLockMinutes,
            const [(2, '2 minutes'), (5, '5 minutes'), (10, '10 minutes'), (15, '15 minutes')],
            (v) => c.updateSettings((x) => x.copyWith(privacyLockMinutes: v)),
          ),
          choice<int?>(
            'Clear copied sensitive values',
            'Mobile, date of birth, documents… are wiped from the clipboard',
            s.clipboardClearSeconds,
            const [(30, 'After 30 seconds'), (60, 'After 1 minute'), (120, 'After 2 minutes'), (null, 'Never')],
            (v) => c.updateSettings((x) => x.copyWith(clipboardClearSeconds: v)),
          ),
          ListTile(
            title: const Text('Close the day'),
            subtitle: const Text('Delete temporary customers now (those with dues or open applications are kept)'),
            trailing: OutlinedButton(onPressed: () => closeTheDay(ref), child: const Text('Delete temporary')),
          ),
          ListTile(
            title: const Text('Erase all customer data'),
            subtitle: const Text(
              'Deletes every customer, bill and receipt with their records and documents, and destroys the encryption key',
            ),
            trailing: TextButton(
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              onPressed: () => _eraseAll(context, ref),
              child: const Text('Erase…'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

/// Who did what to customer data. Entries hold counts only, no customer
/// details, so the log stays readable even after "Erase all".
class _AccessLogCard extends ConsumerWidget {
  const _AccessLogCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final log = ref.watch(accessLogProvider).value ?? const [];
    return SectionCard(
      title: 'Customer data access log',
      subtitle: 'Unlocks, wrong PINs, deletions, documents saved outside the app and cleanups (latest 200)',
      child: log.isEmpty
          ? const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text('Nothing recorded yet.'))
          : SizedBox(
              height: 280,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                itemCount: log.length,
                itemBuilder: (context, i) {
                  final e = log[i];
                  final action = AccessAction.parse(e.action);
                  final warn =
                      action == AccessAction.unlockFailed ||
                      action == AccessAction.fileExported ||
                      action == AccessAction.erasedAll;
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      warn ? Icons.warning_amber_rounded : Icons.history,
                      size: 18,
                      color: warn ? theme.colorScheme.error : null,
                    ),
                    title: Text(action?.label ?? e.action),
                    subtitle: e.detail.isEmpty ? null : Text(e.detail),
                    trailing: Text(
                      '${loc.formatMediumDate(e.at)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(e.at))}',
                      style: theme.textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
    );
  }
}
