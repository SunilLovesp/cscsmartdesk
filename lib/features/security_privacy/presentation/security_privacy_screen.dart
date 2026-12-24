import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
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
import 'cleanup_dialog.dart';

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
          _EncryptionCard(),
          SizedBox(height: AppSpacing.xl),
          _CleanupCard(),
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
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Lock automatically'),
            subtitle: Text(
              lock.pinConfigured
                  ? 'After this long without keyboard or mouse use; the PIN opens it again'
                  : 'Set a PIN first: without one the app cannot lock',
            ),
            trailing: DropdownButton<int?>(
              value: settings.autoLockMinutes,
              items: const [
                DropdownMenuItem(value: 2, child: Text('After 2 minutes')),
                DropdownMenuItem(value: 5, child: Text('After 5 minutes')),
                DropdownMenuItem(value: 10, child: Text('After 10 minutes')),
                DropdownMenuItem(value: 15, child: Text('After 15 minutes')),
                DropdownMenuItem(value: 30, child: Text('After 30 minutes')),
                DropdownMenuItem(value: null, child: Text('Never')),
              ],
              onChanged: lock.pinConfigured
                  ? (v) => controller.updateSettings((s) => s.copyWith(autoLockMinutes: v))
                  : null,
            ),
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
            Icons.wifi_off_outlined,
            'Works offline',
            'Everything works without the internet. Only portals you open, and updates, use the network.',
          ),
          point(
            Icons.cloud_off_outlined,
            'Nothing is uploaded without your consent',
            'Customer data leaves this computer only if you save a backup into a cloud-synced folder, and '
                'SmartDesk asks for your consent every time${cloud.isReady ? '. Cloud services are used for licensing only' : ''}.',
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

/// How data is protected at rest, stated honestly.
class _EncryptionCard extends ConsumerWidget {
  const _EncryptionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mac = ref.watch(appPlatformProvider).isMacOS;
    final vault = mac ? 'the macOS Keychain' : 'Windows Credential Manager';
    Widget point(IconData icon, String title, String body, {bool ok = true}) => ListTile(
      leading: Icon(icon, color: ok ? context.appColors.success : context.appColors.warning),
      title: Text(title),
      subtitle: Text(body),
    );
    return SectionCard(
      title: 'Encryption',
      subtitle: 'How data is protected on this computer',
      trailing: const StatusPill('Encrypted', tone: PillTone.success, icon: Icons.lock_outline),
      child: Column(
        children: [
          point(
            Icons.storage_outlined,
            'Database file encrypted',
            'All records (customers, applications, bills, accounts, wallets, snippets) are in one database file '
                'encrypted with SQLite3 Multiple Ciphers (ChaCha20-Poly1305) and a random 256-bit key kept in $vault.',
          ),
          point(
            Icons.enhanced_encryption_outlined,
            'Customer details sealed twice',
            'Names, addresses, notes and attached customer documents are also sealed with AES-256-GCM under a '
                'separate key, and are only opened while customer data is unlocked.',
          ),
          point(
            Icons.folder_outlined,
            'Document Studio files are not encrypted',
            'Imported and scanned files are kept as normal files in SmartDesk\'s private data folder, so they can be '
                'printed and edited. Clear them with the end-of-day cleanup; backups include them encrypted.',
            ok: false,
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Backups'),
            subtitle: const Text('Encrypted with your backup password; restore on this or another computer'),
            trailing: OutlinedButton(
              onPressed: () => context.go(AppSections.backup.path),
              child: const Text('Backup & Restore'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _CleanupCard extends StatelessWidget {
  const _CleanupCard();

  @override
  Widget build(BuildContext context) => SectionCard(
    title: 'End-of-day cleanup',
    subtitle: 'Temporary files, images and PDFs, temporary customers and auto-fill data, with a report',
    child: ListTile(
      leading: const Icon(Icons.cleaning_services_outlined),
      title: const Text('Clean up before closing'),
      subtitle: const Text(
        'Choose what to remove: scans and imports, leftover files, Document Studio documents, temporary '
        'customers, the auto-fill session and browser pairings, the clipboard.',
      ),
      trailing: FilledButton.tonal(onPressed: () => showCleanupDialog(context), child: const Text('Run cleanup…')),
    ),
  );
}
