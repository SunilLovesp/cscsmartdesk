import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/ui_bits.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../customers/presentation/privacy_gate.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/template_repository.dart';
import '../domain/form_template.dart';
import 'autofill_navigation.dart';
import 'bridge_controller.dart';
import 'fill_session_controller.dart';

const _digits = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

class FillTab extends ConsumerWidget {
  const FillTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(fillSessionProvider);
    return PrivacyGate(child: session == null ? const _StartPanel() : _SessionPanel(session: session));
  }
}

class _StartPanel extends ConsumerStatefulWidget {
  const _StartPanel();

  @override
  ConsumerState<_StartPanel> createState() => _StartPanelState();
}

class _StartPanelState extends ConsumerState<_StartPanel> {
  String? _customerId;
  String? _templateId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customers = ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[];
    final templates = ref.watch(templatesProvider).value ?? const <FormTemplate>[];
    _customerId ??= ref.read(autofillNavProvider).customerId;
    final customer = customers.where((c) => c.id == _customerId).firstOrNull;
    final template = templates.where((t) => t.id == _templateId).firstOrNull;

    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Start filling a form', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Pick the customer and the form template. Then copy each value into the portal, or fill it with the browser extension.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xl),
              DropdownMenu<String>(
                initialSelection: customer?.id,
                expandedInsets: EdgeInsets.zero,
                enableFilter: true,
                requestFocusOnTap: true,
                label: const Text('Customer'),
                hintText: customers.isEmpty ? 'No customers saved yet' : 'Type to search',
                dropdownMenuEntries: [
                  for (final c in customers)
                    DropdownMenuEntry(
                      value: c.id,
                      label: c.fullName,
                      trailingIcon: Text(c.maskedMobile, style: theme.textTheme.bodySmall),
                    ),
                ],
                onSelected: (id) => setState(() => _customerId = id),
              ),
              if (customers.isEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.go(AppSections.customers.path),
                    child: const Text('Add customers in Customer Management'),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              DropdownMenu<String>(
                initialSelection: template?.id,
                expandedInsets: EdgeInsets.zero,
                label: const Text('Form template'),
                dropdownMenuEntries: [
                  for (final t in templates)
                    DropdownMenuEntry(value: t.id, label: t.portal.isEmpty ? t.name : '${t.name} · ${t.portal}'),
                ],
                onSelected: (id) => setState(() => _templateId = id),
              ),
              const SizedBox(height: AppSpacing.xl),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: customer == null || template == null
                      ? null
                      : () => ref.read(fillSessionProvider.notifier).start(customer, template),
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Start'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionPanel extends ConsumerStatefulWidget {
  const _SessionPanel({required this.session});
  final FillSession session;

  @override
  ConsumerState<_SessionPanel> createState() => _SessionPanelState();
}

class _SessionPanelState extends ConsumerState<_SessionPanel> {
  final _revealed = <String>{};
  Timer? _hide;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _reveal(String id) {
    setState(() => _revealed.add(id));
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 20), () {
      if (mounted) setState(_revealed.clear);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = widget.session;
    final c = ref.read(fillSessionProvider.notifier);
    final values = s.values;
    final bridgeOn = ref.watch(settingsControllerProvider.select((x) => x.browserBridgeEnabled));
    final bridge = ref.watch(bridgeProvider);
    final mod = ref.watch(appPlatformProvider).isMacOS ? '⌥' : 'Alt+';

    return CallbackShortcuts(
      bindings: {
        for (final (i, key) in _digits.indexed)
          if (i < values.length) SingleActivator(key, alt: true): () => c.copyField(i),
        const SingleActivator(LogicalKeyboardKey.enter): c.copyNext,
      },
      child: Focus(
        autofocus: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.template.name, style: theme.textTheme.titleMedium),
                                Text('for ${s.customer.fullName}', style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: c.copyNext,
                            icon: const Icon(Icons.content_paste_go, size: 18),
                            label: Text(
                              s.nextIndex < values.length
                                  ? 'Copy next: ${values[s.nextIndex].field.label} (Enter)'
                                  : 'Start again (Enter)',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton(onPressed: c.end, child: const Text('Finish')),
                        ],
                      ),
                    ),
                    if (s.groups.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          children: [
                            for (final g in s.groups)
                              ActionChip(
                                avatar: const Icon(Icons.copy_all, size: 16),
                                label: Text('Copy $g'),
                                onPressed: () => c.copyGroup(g),
                              ),
                          ],
                        ),
                      ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        itemCount: values.length,
                        itemBuilder: (context, i) {
                          final v = values[i];
                          final hidden = v.field.sensitive && !_revealed.contains(v.field.id);
                          final next = i == s.nextIndex;
                          return Material(
                            color: next ? theme.colorScheme.primary.withValues(alpha: 0.06) : Colors.transparent,
                            borderRadius: AppRadius.mdAll,
                            child: ListTile(
                              leading: i < 9 ? Kbd('$mod${i + 1}') : const SizedBox(width: 28),
                              title: Text(v.field.label, style: theme.textTheme.bodySmall),
                              subtitle: Text(
                                v.value.isEmpty ? '— not in profile —' : (hidden ? maskValue(v.value) : v.value),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: v.value.isEmpty ? context.appColors.muted : null,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (v.field.group.isNotEmpty) StatusPill(v.field.group, compact: true),
                                  if (v.field.sensitive)
                                    IconButton(
                                      tooltip: hidden ? 'Show for 20 seconds' : 'Hide',
                                      onPressed: hidden
                                          ? () => _reveal(v.field.id)
                                          : () => setState(() => _revealed.remove(v.field.id)),
                                      icon: Icon(
                                        hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        size: 18,
                                      ),
                                    ),
                                  IconButton(
                                    tooltip: 'Copy',
                                    onPressed: v.value.isEmpty ? null : () => c.copyField(i),
                                    icon: const Icon(Icons.copy, size: 18),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            SizedBox(
              width: 300,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Browser extension', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    if (!bridgeOn)
                      Text('The browser link is off.', style: theme.textTheme.bodySmall)
                    else
                      StatusPill(
                        bridge.running ? 'Link on · port ${bridge.port}' : 'Link not running',
                        tone: bridge.running ? PillTone.success : PillTone.warning,
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Share this form with the extension'),
                      subtitle: const Text('Only these fields, only while this form is open'),
                      value: s.shareWithBrowser && bridgeOn,
                      onChanged: bridgeOn ? c.setShare : null,
                    ),
                    TextButton(
                      onPressed: () => ref.read(autofillNavProvider.notifier).show(AutofillTab.browser),
                      child: const Text('Set up the extension'),
                    ),
                    const Divider(height: AppSpacing.xl),
                    Text('Keyboard', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${mod}1 … ${mod}9  copy that field\nEnter  copy the next field',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'In the browser: Alt+Shift+F fills the selected field with the next value.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const Divider(height: AppSpacing.xl),
                    Text(
                      'You review and submit every form yourself. SmartDesk never submits forms, and never fills passwords, OTPs or CAPTCHAs.',
                      style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
