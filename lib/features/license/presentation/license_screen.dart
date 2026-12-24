import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:license_protocol/license_protocol.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../data/license_controller.dart';
import '../domain/entitlements.dart';

PillTone _tone(LicenseStatus s) => switch (s) {
  LicenseStatus.active || LicenseStatus.notConfigured => PillTone.success,
  LicenseStatus.trial => PillTone.info,
  LicenseStatus.needsCheck || LicenseStatus.clockProblem || LicenseStatus.unlicensed => PillTone.warning,
  _ => PillTone.danger,
};

String _date(BuildContext context, DateTime d) => MaterialLocalizations.of(context).formatMediumDate(d.toLocal());

/// License & Subscription: status, trial, activation, renewal, devices.
class LicenseScreen extends ConsumerStatefulWidget {
  const LicenseScreen({super.key});

  @override
  ConsumerState<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends ConsumerState<LicenseScreen> {
  final _key = TextEditingController();

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action, String ok) async {
    final error = await action();
    showAppMessage(error ?? ok, error: error != null);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(licenseProvider);
    final config = ref.watch(licenseConfigProvider);
    final ctl = ref.read(licenseProvider.notifier);
    final theme = Theme.of(context);
    final c = s.claims;
    final now = DateTime.now();
    final days = s.daysLeft(now);

    Widget fact(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 180, child: Text(label, style: theme.textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );

    final status = SectionCard(
      title: c == null ? 'This computer' : '${c.plan.label} license',
      subtitle: s.status == LicenseStatus.notConfigured
          ? 'This build is not connected to a license server, so every feature is open.'
          : 'Checked by the license server; works offline for a while between checks',
      trailing: s.busy
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : StatusPill(s.status.label, tone: _tone(s.status)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (c != null) ...[
              if (c.licensee.isNotEmpty) fact('Licensed to', c.licensee),
              if (c.keyHint.isNotEmpty) fact('License key', 'CSCD-…-${c.keyHint}'),
              fact(
                c.plan == LicensePlan.trial ? 'Trial ends' : 'Valid until',
                c.expiresAt == null
                    ? 'No end date (lifetime)'
                    : '${_date(context, c.expiresAt!)}'
                          '${days == null
                              ? ''
                              : days < 0
                              ? ' (ended)'
                              : ' ($days day${days == 1 ? '' : 's'} left)'}',
              ),
              fact('Computers allowed', '${c.maxDevices}'),
              fact('Features', tierOf(c.plan).label),
              fact(
                'Last checked online',
                s.lastCheckedAt == null
                    ? 'Not yet'
                    : '${_date(context, s.lastCheckedAt!)} '
                          '${TimeOfDay.fromDateTime(s.lastCheckedAt!).format(context)}',
              ),
              fact('Works offline until', _date(context, c.offlineUntil)),
            ],
            if (s.status == LicenseStatus.needsCheck)
              _note(context, 'SmartDesk has been offline too long. Connect to the internet and press "Check now".'),
            if (s.status == LicenseStatus.clockProblem)
              _note(context, 'This computer\'s date looks wrong (set back). Correct it, then press "Check now".'),
            if (s.status == LicenseStatus.expired)
              _note(context, 'The license has ended. Renew it, then press "Check now". Your data is untouched.'),
            if (s.message != null && !s.busy) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(s.message!, style: theme.textTheme.bodySmall),
            ],
            if (config.configured) ...[
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (c != null)
                    OutlinedButton.icon(
                      onPressed: s.busy ? null : () => _run(ctl.refresh, 'License checked'),
                      icon: const Icon(Icons.sync, size: 18),
                      label: const Text('Check now'),
                    ),
                  if (config.purchaseUrl != null)
                    FilledButton.tonalIcon(
                      onPressed: () => launchUrl(config.purchaseUrl!, mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                      label: Text(c == null || c.plan == LicensePlan.trial ? 'Buy a license' : 'Renew or upgrade'),
                    ),
                  if (c != null && c.plan != LicensePlan.trial)
                    TextButton(
                      onPressed: s.busy
                          ? null
                          : () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Deactivate this computer?'),
                                  content: const Text(
                                    'The license is freed for another computer. Your data stays here; features '
                                    'lock until a license is activated again.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Deactivate'),
                                    ),
                                  ],
                                ),
                              );
                              if (ok == true) await _run(ctl.deactivate, 'This computer was deactivated');
                            },
                      child: const Text('Deactivate this computer…'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );

    final showActivation =
        config.configured && (c == null || c.plan == LicensePlan.trial || s.status == LicenseStatus.expired);
    final activate = SectionCard(
      title: 'Activate',
      subtitle: 'Enter the license key you received, or start a free trial',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _key,
                    decoration: const InputDecoration(
                      labelText: 'License key',
                      hintText: 'CSCD-XXXXX-XXXXX-XXXXX-XXXXX',
                      prefixIcon: Icon(Icons.key_outlined, size: 20),
                    ),
                    onSubmitted: (_) => _run(() => ctl.activate(_key.text), 'License activated'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                FilledButton(
                  onPressed: s.busy ? null : () => _run(() => ctl.activate(_key.text), 'License activated'),
                  child: const Text('Activate'),
                ),
              ],
            ),
            if (c == null) ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  const Expanded(child: Text('New here? Try every feature free for 14 days on this computer.')),
                  OutlinedButton.icon(
                    onPressed: s.busy ? null : () => _run(ctl.startTrial, 'Free trial started'),
                    icon: const Icon(Icons.rocket_launch_outlined, size: 18),
                    label: const Text('Start free trial'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'Activation sends the license server this computer\'s name, a key made for this installation, a '
              'one-way hash of the machine id and the app version. No customer data is ever sent.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );

    final plans = SectionCard(
      title: 'Plans',
      child: Column(
        children: [
          for (final p in LicensePlan.values)
            ListTile(
              leading: Icon(
                p == c?.plan ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: p == c?.plan ? context.appColors.success : null,
              ),
              title: Text(p.label),
              subtitle: Text(planHighlights[p] ?? ''),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: Text(
              'Without a valid license, customers, backups, security and settings stay available, so your data is '
              'never locked away.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );

    return PageScaffold(
      title: AppSections.license.label,
      subtitle: AppSections.license.description,
      padBody: false,
      body: ListView(
        padding: pageScrollPadding,
        children: [
          status,
          if (showActivation) ...[const SizedBox(height: AppSpacing.lg), activate],
          const SizedBox(height: AppSpacing.lg),
          plans,
        ],
      ),
    );
  }

  Widget _note(BuildContext context, String text) => Container(
    margin: const EdgeInsets.only(top: AppSpacing.md),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: context.appColors.warningContainer, borderRadius: AppRadius.mdAll),
    child: Text(text),
  );
}

/// Shown instead of a section the current license does not include.
class LicenseGate extends ConsumerWidget {
  const LicenseGate({super.key, required this.section, required this.child});
  final AppSection section;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(licenseProvider);
    final needed = tierFor(section);
    if (s.allows(needed)) return child;
    // While the stored license is still being read, don't flash a lock.
    if (s.busy && s.claims == null && s.status == LicenseStatus.unlicensed) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context);
    return PageScaffold(
      title: section.label,
      subtitle: section.description,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.lg),
              Text('${section.label} needs the ${needed.label} plan', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(switch (s.status) {
                LicenseStatus.expired => 'Your license has ended. Renew it to continue; your data is safe.',
                LicenseStatus.needsCheck => 'Connect to the internet so SmartDesk can check the license.',
                LicenseStatus.clockProblem => 'Correct the computer\'s date and time, then check the license.',
                LicenseStatus.unlicensed ||
                LicenseStatus.deactivated => 'Activate a license key or start the free trial.',
                LicenseStatus.revoked => 'This license was revoked. Contact support.',
                _ => 'Your ${s.tier.label} plan does not include it. Upgrade to use it.',
              }, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: () => context.go(AppSections.license.path),
                icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                label: const Text('Go to License & Subscription'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A slim strip under the top bar when the license needs attention: trial
/// or license ending within 5 days, ended, offline too long, clock wrong.
class LicenseBanner extends ConsumerWidget {
  const LicenseBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(licenseProvider);
    final days = s.daysLeft(DateTime.now());
    final text = switch (s.status) {
      LicenseStatus.trial when days != null && days <= 5 => 'Free trial: $days day${days == 1 ? '' : 's'} left.',
      LicenseStatus.active when days != null && days <= 5 =>
        'Your license ends in $days day${days == 1 ? '' : 's'}. Renew to keep every feature.',
      LicenseStatus.expired => 'Your license has ended. Some sections are locked; your data is safe.',
      LicenseStatus.needsCheck => 'Connect to the internet: the license needs an online check.',
      LicenseStatus.clockProblem => 'The computer\'s date looks wrong. Correct it to keep using SmartDesk.',
      LicenseStatus.revoked => 'This license was revoked.',
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    final c = context.appColors;
    return Material(
      color: c.warningContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 6),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium_outlined, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(text)),
            TextButton(onPressed: () => context.go(AppSections.license.path), child: const Text('License')),
          ],
        ),
      ),
    );
  }
}
