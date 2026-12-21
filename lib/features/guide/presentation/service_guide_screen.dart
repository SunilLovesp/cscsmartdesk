import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/data/customer_repository.dart';
import '../../portals/data/portal_repository.dart';
import '../../portals/domain/portal.dart';
import 'guide_editor.dart';

enum _Filter {
  all('All'),
  incomplete('Needs details'),
  stale('Verification due');

  const _Filter(this.label);
  final String label;
}

/// For every service: documents, eligibility, how to apply, the official
/// fee (with its source and verification date), the centre's charge and
/// the official links. Filled in by the operator from official sources.
class ServiceGuideScreen extends ConsumerStatefulWidget {
  const ServiceGuideScreen({super.key});

  @override
  ConsumerState<ServiceGuideScreen> createState() => _ServiceGuideScreenState();
}

class _ServiceGuideScreenState extends ConsumerState<ServiceGuideScreen> {
  String _query = '';
  var _filter = _Filter.all;
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    // Counter services (printing, photocopy…) have no documents or official
    // fees; their prices are in Billing → Price list.
    final all = [
      for (final c in ref.watch(catalogProvider).value ?? const <CatalogService>[])
        if (c.serviceKind == 'application') c,
    ];
    final portals = {for (final p in ref.watch(portalsProvider).value ?? const <Portal>[]) p.id: p};
    final shown = all.where((c) {
      final ok = switch (_filter) {
        _Filter.all => true,
        _Filter.incomplete => c.guideEmpty,
        _Filter.stale => verificationStale(c.lastVerifiedOn, now),
      };
      if (!ok) return false;
      final q = _query;
      return q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.portal.toLowerCase().contains(q) ||
          c.requiredDocuments.toLowerCase().contains(q);
    }).toList();
    final selected = all.where((c) => c.id == _selectedId).firstOrNull ?? shown.firstOrNull;
    final incomplete = all.where((c) => c.guideEmpty).length;

    return PageScaffold(
      title: AppSections.serviceGuide.label,
      subtitle: AppSections.serviceGuide.description,
      actions: [
        FilledButton.icon(
          onPressed: () async {
            final id = await showGuideEditor(context);
            if (id != null) setState(() => _selectedId = id);
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add service'),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: context.appColors.warningContainer, borderRadius: AppRadius.mdAll),
            child: Row(
              children: [
                Icon(Icons.gavel_outlined, size: 20, color: context.appColors.warning),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Fees, documents and rules change and differ by state. SmartDesk ships none of them: enter each '
                    'from the official source, with its link, and re-check before relying on it.'
                    '${incomplete > 0 ? ' $incomplete service${incomplete == 1 ? ' has' : 's have'} no details yet.' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 330,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Search services or documents',
                              prefixIcon: Icon(Icons.search, size: 20),
                            ),
                            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Wrap(
                            spacing: AppSpacing.xs,
                            children: [
                              for (final f in _Filter.values)
                                ChoiceChip(
                                  label: Text(f.label),
                                  selected: _filter == f,
                                  onSelected: (_) => setState(() => _filter = f),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const Divider(height: 1),
                        Expanded(
                          child: ListView(
                            children: [
                              for (final c in shown)
                                ListTile(
                                  selected: c.id == selected?.id,
                                  selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                                  title: Text(
                                    c.archived ? '${c.name} (hidden)' : c.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    c.portal.isEmpty ? 'No portal linked' : c.portal,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: c.guideEmpty
                                      ? const StatusPill('No details', compact: true)
                                      : verificationStale(c.lastVerifiedOn, now)
                                      ? const StatusPill('Check', tone: PillTone.warning, compact: true)
                                      : const StatusPill('Verified', tone: PillTone.success, compact: true),
                                  onTap: () => setState(() => _selectedId = c.id),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: selected == null
                        ? const EmptyState(icon: Icons.menu_book_outlined, title: 'No services match')
                        : _GuideDetail(service: selected, portal: portals[selected.portalId]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideDetail extends ConsumerWidget {
  const _GuideDetail({required this.service, this.portal});
  final CatalogService service;
  final Portal? portal;

  Future<void> _open(WidgetRef ref, String url) async {
    if (portalUrlProblem(url) != null) return;
    if (!await ref.read(portalLauncherProvider).open(Uri.parse(url))) showAppMessage('Could not open the link');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = service;
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final stale = verificationStale(c.lastVerifiedOn, now);
    final docs = c.documentList;

    Widget block(String title, IconData icon, Widget child, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(title, style: theme.textTheme.titleSmall),
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
    Widget missing(String what) => Text(
      'Not filled in. Add $what from the official source.',
      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline, fontStyle: FontStyle.italic),
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(c.name, style: theme.textTheme.headlineSmall)),
            OutlinedButton.icon(
              onPressed: () => showGuideEditor(context, original: c),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // Verification status.
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: stale ? context.appColors.warningContainer : context.appColors.success.withValues(alpha: 0.08),
            borderRadius: AppRadius.mdAll,
          ),
          child: Row(
            children: [
              Icon(
                stale ? Icons.history_toggle_off : Icons.verified_outlined,
                color: stale ? context.appColors.warning : context.appColors.success,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  c.lastVerifiedOn == null
                      ? 'Not verified. Check the official source before telling a customer.'
                      : 'Last verified ${loc.formatMediumDate(c.lastVerifiedOn!)}'
                            '${stale ? ' — over six months ago, check again' : ''}'
                            '${c.sourceUrl.isEmpty ? '' : ' · source: ${Uri.tryParse(c.sourceUrl)?.host ?? c.sourceUrl}'}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
              if (c.sourceUrl.isNotEmpty)
                TextButton(onPressed: () => _open(ref, c.sourceUrl), child: const Text('Open source')),
              TextButton(
                onPressed: () async {
                  try {
                    await ref
                        .read(crmRepositoryProvider)
                        .saveCatalogService(c.copyWith(lastVerifiedOn: DateTime.now()));
                    showAppMessage('Marked verified today');
                  } on AppException catch (e) {
                    showAppMessage(e.message);
                  }
                },
                child: const Text('Mark verified today'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Links.
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (portal != null)
              FilledButton.icon(
                onPressed: () => openPortal(ref, portal!),
                icon: Icon(portal!.iconData, size: 18),
                label: Text('Open ${portal!.name}'),
              )
            else if (c.portal.isNotEmpty)
              Chip(label: Text('Portal: ${c.portal} (not linked to a saved portal)')),
            if (c.officialUrl.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => _open(ref, c.officialUrl),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text('Official page · ${Uri.tryParse(c.officialUrl)?.host ?? ''}'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        // Fees.
        block(
          'Fees',
          Icons.currency_rupee,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Figure(
                    'Official fee',
                    c.governmentFeePaise == 0 ? 'Not entered' : formatInr(c.governmentFeePaise, forceDecimals: true),
                  ),
                  _Figure(
                    'Your service charge',
                    c.serviceChargePaise == 0 ? 'Not set' : formatInr(c.serviceChargePaise, forceDecimals: true),
                  ),
                  if (c.governmentFeePaise > 0 || c.serviceChargePaise > 0)
                    _Figure(
                      'Customer pays',
                      formatInr(c.governmentFeePaise + c.serviceChargePaise, forceDecimals: true),
                    ),
                  if (c.typicalDays != null) _Figure('Typical time', '${c.typicalDays} days'),
                ],
              ),
              if (c.feeNotes.isNotEmpty) ...[const SizedBox(height: AppSpacing.sm), SelectableText(c.feeNotes)],
            ],
          ),
        ),
        block(
          'Required documents',
          Icons.checklist,
          docs.isEmpty
              ? missing('the documents')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final d in docs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_box_outline_blank, size: 18),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: Text(d)),
                          ],
                        ),
                      ),
                  ],
                ),
          trailing: docs.isEmpty
              ? null
              : TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: checklistText(c)));
                    showAppMessage('Checklist copied');
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy checklist'),
                ),
        ),
        block(
          'Eligibility',
          Icons.how_to_reg_outlined,
          c.eligibility.isEmpty ? missing('who can apply') : SelectableText(c.eligibility),
        ),
        block(
          'How to apply',
          Icons.format_list_numbered,
          c.instructions.isEmpty ? missing('the steps') : SelectableText(c.instructions),
        ),
      ],
    );
  }
}

/// A plain-text checklist to give the customer (copy, WhatsApp, print).
String checklistText(CatalogService c) {
  final b = StringBuffer('Documents for ${c.name}:\n');
  for (final d in c.documentList) {
    b.writeln('☐ $d');
  }
  if (c.governmentFeePaise > 0 || c.serviceChargePaise > 0) {
    b.writeln('\nFee: ${formatInr(c.governmentFeePaise + c.serviceChargePaise)}');
  }
  return b.toString().trimRight();
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
