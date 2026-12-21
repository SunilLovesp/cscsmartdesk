import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../crm/presentation/customer_detail_screen.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../settings/presentation/settings_controller.dart';
import 'application_editor.dart';
import 'status_style.dart';

String shortDate(BuildContext context, DateTime d) {
  final loc = MaterialLocalizations.of(context);
  return d.year == DateTime.now().year ? loc.formatShortMonthDay(d) : loc.formatShortDate(d);
}

/// One application with its status, dates, charges and payment status.
class ApplicationTile extends ConsumerWidget {
  const ApplicationTile({super.key, required this.app, this.customer, this.showCustomer = false});
  final ServiceApplication app;
  final CustomerProfile? customer;
  final bool showCustomer;

  Future<void> _setStatus(WidgetRef ref, ApplicationStatus s) async {
    try {
      await ref.read(crmRepositoryProvider).saveApplication(app.copyWith(status: s), previous: app);
      showAppMessage('${app.service}: ${s.label}');
    } on AppException catch (e) {
      showAppMessage(e.message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(customerPrivacyProvider.notifier)
        .confirmSensitive(
          context,
          title: 'Remove this application?',
          message:
              '${app.service} will be removed, with its follow-up reminders. Bills raised for it are kept. The removal '
              'is noted in the customer\'s history.',
          action: 'Remove',
        );
    if (ok) await ref.read(crmRepositoryProvider).deleteApplication(app);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final money = ref.watch(applicationMoneyProvider)[app.id] ?? const ApplicationMoney();
    final pay = money.statusFor(app);
    final overdue = app.isOverdue(now);
    final reminders = [
      for (final r in ref.watch(remindersProvider).value ?? const <CustomerReminder>[])
        if (r.applicationId == app.id && !r.done) r,
    ];
    final dueReminder = reminders.any((r) => r.isDue(now));
    final small = theme.textTheme.bodySmall;

    final facts = <Widget>[
      if (app.portal.isNotEmpty) _Fact(Icons.language, app.portal),
      if (app.submittedOn != null) _Fact(Icons.send_outlined, 'Submitted ${shortDate(context, app.submittedOn!)}'),
      if (app.expectedOn != null)
        _Fact(
          Icons.event_available_outlined,
          '${overdue ? 'Was due' : 'Expected'} ${shortDate(context, app.expectedOn!)}',
          color: overdue ? theme.colorScheme.error : null,
        ),
      if (app.feesPaise > 0 || money.billedPaise > 0)
        _Fact(
          Icons.currency_rupee,
          [
            if (app.serviceChargePaise > 0) 'charge ${formatInr(app.serviceChargePaise)}',
            if (app.governmentFeePaise > 0) 'govt fee ${formatInr(app.governmentFeePaise)}',
          ].join(' + '),
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        border: Border.all(
          color: overdue
              ? theme.colorScheme.error.withValues(alpha: 0.6)
              : dueReminder
              ? context.appColors.warning
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(statusIcon(app.status), color: statusColor(context, app.status), size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (showCustomer && customer != null)
                      InkWell(
                        onTap: () => context.go(customerPath(customer!.id, tab: CustomerTab.applications)),
                        child: Text(
                          customer!.fullName,
                          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                        ),
                      ),
                    Text(app.service, style: theme.textTheme.titleSmall),
                    StatusPill(app.status.label, tone: statusTone(app.status), compact: true),
                    if (overdue)
                      const StatusPill('Overdue', tone: PillTone.danger, icon: Icons.schedule, compact: true),
                    if (pay != PaymentStatus.noCharge)
                      StatusPill(
                        pay == PaymentStatus.paid
                            ? 'Paid'
                            : '${pay.label} · ${formatInr(money.duePaise > 0 ? money.duePaise : app.feesPaise)} due',
                        tone: paymentTone(pay),
                        icon: Icons.currency_rupee,
                        compact: true,
                      ),
                    if (reminders.isNotEmpty)
                      StatusPill(
                        dueReminder ? 'Follow up due' : 'Follow up ${shortDate(context, reminders.first.dueAt)}',
                        tone: dueReminder ? PillTone.warning : PillTone.neutral,
                        icon: Icons.notifications_active_outlined,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(spacing: AppSpacing.lg, runSpacing: 2, children: facts),
                if (app.referenceNumber.isNotEmpty)
                  Row(
                    children: [
                      Text('Application no. ', style: small),
                      SelectableText(app.referenceNumber, style: theme.textTheme.bodyMedium),
                      IconButton(
                        tooltip: 'Copy application number',
                        visualDensity: VisualDensity.compact,
                        iconSize: 16,
                        onPressed: () =>
                            ref.read(privateClipboardProvider).copy(app.referenceNumber, label: 'application number'),
                        icon: const Icon(Icons.copy),
                      ),
                    ],
                  ),
                if (app.notes.isNotEmpty) Text(app.notes, style: small?.copyWith(fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          PopupMenuButton<ApplicationStatus>(
            tooltip: 'Change status',
            onSelected: (s) => _setStatus(ref, s),
            itemBuilder: (_) => [
              for (final s in ApplicationStatus.values)
                CheckedPopupMenuItem(value: s, checked: s == app.status, child: Text(s.label)),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Row(mainAxisSize: MainAxisSize.min, children: [Text('Status'), Icon(Icons.arrow_drop_down)]),
            ),
          ),
          if (money.billWithDue != null)
            IconButton(
              tooltip: 'Record payment',
              onPressed: () => showPaymentDialog(context, money.billWithDue!),
              icon: const Icon(Icons.payments_outlined, size: 20),
            ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) async {
              switch (v) {
                case 'edit':
                  await showApplicationEditor(context, original: app);
                case 'remind':
                  await showReminderEditor(context, customerId: app.customerId, application: app);
                case 'message':
                  if (customer != null) await showCustomerMessage(context, customer!, app: app);
                case 'bill':
                  await showBillEditor(context, customerId: app.customerId, forApplication: app);
                case 'customer':
                  context.go(customerPath(app.customerId, tab: CustomerTab.applications));
                case 'delete':
                  await _delete(context, ref);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit')),
              ),
              const PopupMenuItem(
                value: 'remind',
                child: ListTile(leading: Icon(Icons.notification_add_outlined), title: Text('Add follow-up reminder')),
              ),
              if (customer != null && customer!.mobile.isNotEmpty)
                const PopupMenuItem(
                  value: 'message',
                  child: ListTile(leading: Icon(Icons.chat_outlined), title: Text('Message customer…')),
                ),
              const PopupMenuItem(
                value: 'bill',
                child: ListTile(leading: Icon(Icons.request_quote_outlined), title: Text('Extra bill…')),
              ),
              if (showCustomer)
                const PopupMenuItem(
                  value: 'customer',
                  child: ListTile(leading: Icon(Icons.person_outline), title: Text('Open customer')),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Remove…')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text, {this.color});
  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: color);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color ?? style?.color),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
    );
  }
}

// ------------------------------------------------------------- reminders

/// Adds or edits a follow-up reminder.
Future<void> showReminderEditor(
  BuildContext context, {
  String? customerId,
  ServiceApplication? application,
  CustomerReminder? original,
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _ReminderEditor(customerId: customerId ?? original?.customerId, application: application, original: original),
);

class _ReminderEditor extends ConsumerStatefulWidget {
  const _ReminderEditor({this.customerId, this.application, this.original});
  final String? customerId;
  final ServiceApplication? application;
  final CustomerReminder? original;

  @override
  ConsumerState<_ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends ConsumerState<_ReminderEditor> {
  late String? _customerId = widget.customerId;
  late String? _applicationId = widget.application?.id ?? widget.original?.applicationId;
  late DateTime _day = DateUtils.dateOnly(widget.original?.dueAt ?? DateTime.now().add(const Duration(days: 1)));
  late TimeOfDay _time = TimeOfDay.fromDateTime(widget.original?.dueAt ?? DateTime(2000, 1, 1, 10));
  late final _note = TextEditingController(text: widget.original?.note ?? '');
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_customerId == null) return setState(() => _error = 'Choose the customer.');
    final due = DateTime(_day.year, _day.month, _day.day, _time.hour, _time.minute);
    final apps = ref.read(applicationsProvider).value ?? const <ServiceApplication>[];
    final about = apps.where((a) => a.id == _applicationId).firstOrNull?.service;
    try {
      final o = widget.original;
      await ref
          .read(crmRepositoryProvider)
          .saveReminder(
            CustomerReminder(
              id: o?.id ?? ref.read(sealedStoreProvider).newId(),
              customerId: _customerId!,
              applicationId: _applicationId,
              dueAt: due,
              note: _note.text,
              doneAt: o?.doneAt,
              // A new date is announced again.
              notifiedAt: o != null && o.dueAt == due ? o.notifiedAt : null,
              createdAt: o?.createdAt ?? DateTime.now(),
            ),
            isNew: o == null,
            about: about,
          );
      if (mounted) Navigator.pop(context);
      showAppMessage(o == null ? 'Reminder set' : 'Reminder updated');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    final profiles = ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[];
    final apps = [
      for (final a in ref.watch(applicationsProvider).value ?? const <ServiceApplication>[])
        if (a.customerId == _customerId && (a.status.isActive || a.id == _applicationId)) a,
    ];
    return AlertDialog(
      title: Text(widget.original == null ? 'Follow-up reminder' : 'Edit reminder'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _customerId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Customer'),
              items: [
                for (final p in [...profiles]..sort((a, b) => a.fullName.compareTo(b.fullName)))
                  DropdownMenuItem(
                    value: p.id,
                    child: Text(p.fullName, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: widget.customerId != null
                  ? null
                  : (v) => setState(() {
                      _customerId = v;
                      _applicationId = null;
                    }),
            ),
            gap,
            DropdownButtonFormField<String?>(
              initialValue: _applicationId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'About (optional)'),
              items: [
                const DropdownMenuItem(child: Text('The customer in general')),
                for (final a in apps)
                  DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.service} · ${a.status.label}', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _applicationId = v),
            ),
            gap,
            Row(
              children: [
                Expanded(
                  child: DateField(
                    label: 'Day',
                    value: _day,
                    allowClear: false,
                    onChanged: (d) => setState(() => _day = d ?? _day),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: InkWell(
                    borderRadius: AppRadius.mdAll,
                    onTap: () async {
                      final t = await showTimePicker(context: context, initialTime: _time);
                      if (t != null) setState(() => _time = t);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Time', suffixIcon: Icon(Icons.schedule, size: 18)),
                      child: Text(_time.format(context)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final (label, days) in const [
                  ('Tomorrow', 1),
                  ('In 3 days', 3),
                  ('In a week', 7),
                  ('In 2 weeks', 14),
                ])
                  ActionChip(
                    label: Text(label),
                    onPressed: () =>
                        setState(() => _day = DateUtils.dateOnly(DateTime.now()).add(Duration(days: days))),
                  ),
              ],
            ),
            gap,
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'What to follow up',
                hintText: 'e.g. call about the status, ask for the missing photo',
              ),
            ),
            if (_error != null) ...[gap, ErrorBox(_error!)],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

/// One reminder with done / snooze / message actions.
class ReminderTile extends ConsumerWidget {
  const ReminderTile({super.key, required this.reminder, this.customer, this.application, this.showCustomer = true});
  final CustomerReminder reminder;
  final CustomerProfile? customer;
  final ServiceApplication? application;
  final bool showCustomer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final r = reminder;
    final repo = ref.read(crmRepositoryProvider);
    final when = DateUtils.isSameDay(r.dueAt, now)
        ? 'Today ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(r.dueAt))}'
        : '${shortDate(context, r.dueAt)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(r.dueAt))}';
    final subtitle = [
      if (application != null)
        [application!.service, if (application!.referenceNumber.isNotEmpty) application!.referenceNumber].join(' · '),
      if (r.note.isNotEmpty) r.note,
      if (application == null && r.note.isEmpty) 'General follow-up',
    ].join('\n');
    return ListTile(
      leading: Checkbox(
        value: r.done,
        onChanged: (v) => repo.setReminderDone(r, done: v ?? false, about: application?.service),
      ),
      title: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (showCustomer)
            Text(
              customer?.fullName ?? 'Customer',
              style: r.done ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
            ),
          Text(
            when,
            style: theme.textTheme.bodySmall?.copyWith(
              color: r.isOverdue(now) ? theme.colorScheme.error : (r.isDue(now) ? context.appColors.warning : null),
              fontWeight: r.isDue(now) ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
      subtitle: Text(subtitle),
      onTap: customer == null ? null : () => context.go(customerPath(customer!.id, tab: CustomerTab.applications)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (customer != null && customer!.mobile.isNotEmpty && !r.done)
            IconButton(
              tooltip: 'Message customer',
              onPressed: () => showCustomerMessage(context, customer!, app: application),
              icon: const Icon(Icons.chat_outlined, size: 20),
            ),
          if (!r.done)
            PopupMenuButton<int>(
              tooltip: 'Snooze',
              icon: const Icon(Icons.snooze, size: 20),
              onSelected: (days) {
                final base = DateUtils.dateOnly(DateTime.now()).add(Duration(days: days));
                repo.saveReminder(
                  r.copyWith(
                    dueAt: DateTime(base.year, base.month, base.day, r.dueAt.hour, r.dueAt.minute),
                    notifiedAt: null,
                  ),
                );
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 1, child: Text('Tomorrow')),
                PopupMenuItem(value: 3, child: Text('In 3 days')),
                PopupMenuItem(value: 7, child: Text('In a week')),
              ],
            ),
          IconButton(
            tooltip: 'Edit',
            onPressed: () => showReminderEditor(context, original: r, application: application),
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => repo.deleteReminder(r),
            icon: const Icon(Icons.delete_outline, size: 20),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- message

/// The message suggested for an application's status.
String followUpMessage({required CustomerProfile customer, ServiceApplication? app, required String centre}) {
  final first = customer.fullName.trim().split(RegExp(r'\s+')).first;
  final from = centre.trim().isEmpty ? 'your CSC centre' : centre.trim();
  if (app == null) return 'Namaste $first ji, this is $from. Please contact us at your convenience.';
  final number = app.referenceNumber.isEmpty ? '' : ' (no. ${app.referenceNumber})';
  final what = switch (app.status) {
    ApplicationStatus.draft ||
    ApplicationStatus.pending => 'is waiting for some details or documents from you. Please visit us or call back.',
    ApplicationStatus.submitted => 'has been submitted. We will update you when there is news.',
    ApplicationStatus.underReview => 'is under review. We will update you when there is news.',
    ApplicationStatus.approved => 'has been approved and is ready. Please visit us to collect it.',
    ApplicationStatus.delivered => 'has been delivered. Thank you.',
    ApplicationStatus.rejected => 'was not approved. Please visit us so we can explain the next steps.',
    ApplicationStatus.cancelled => 'has been cancelled.',
  };
  return 'Namaste $first ji, this is $from. Your ${app.service} application$number $what';
}

/// Shows an editable message for the customer, to copy or open in WhatsApp.
/// Nothing is sent by the app itself.
Future<void> showCustomerMessage(BuildContext context, CustomerProfile customer, {ServiceApplication? app}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _MessageDialog(customer: customer, app: app),
    );

class _MessageDialog extends ConsumerStatefulWidget {
  const _MessageDialog({required this.customer, this.app});
  final CustomerProfile customer;
  final ServiceApplication? app;

  @override
  ConsumerState<_MessageDialog> createState() => _MessageDialogState();
}

class _MessageDialogState extends ConsumerState<_MessageDialog> {
  late final _centre = TextEditingController(text: ref.read(settingsControllerProvider).centreName);
  late final _text = TextEditingController(text: _compose());

  String _compose() => followUpMessage(customer: widget.customer, app: widget.app, centre: _centre.text);

  @override
  void dispose() {
    _centre.dispose();
    _text.dispose();
    super.dispose();
  }

  void _rememberCentre() {
    final name = _centre.text.trim();
    if (name != ref.read(settingsControllerProvider).centreName) {
      ref.read(settingsControllerProvider.notifier).updateSettings((s) => s.copyWith(centreName: name));
    }
  }

  /// Indian mobile numbers become 91XXXXXXXXXX for wa.me links.
  static String? waNumber(String mobile) {
    final digits = mobile.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '91$digits';
    if (digits.length == 12 && digits.startsWith('91')) return digits;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final wa = waNumber(widget.customer.mobile);
    return AlertDialog(
      title: Text('Message ${widget.customer.fullName}'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _centre,
              decoration: const InputDecoration(labelText: 'Your centre name', hintText: 'e.g. Sharma CSC, Rohtak'),
              onChanged: (_) => setState(() => _text.text = _compose()),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _text,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'SmartDesk does not send messages. Copy it, or open it in WhatsApp and press send yourself.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        OutlinedButton.icon(
          onPressed: () async {
            _rememberCentre();
            await ref.read(privateClipboardProvider).copy(_text.text, label: 'message', sensitive: true);
          },
          icon: const Icon(Icons.copy, size: 18),
          label: const Text('Copy'),
        ),
        if (wa != null)
          FilledButton.icon(
            onPressed: () async {
              _rememberCentre();
              final uri = Uri.https('wa.me', '/$wa', {'text': _text.text});
              if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                showAppMessage('Could not open WhatsApp');
              }
            },
            icon: const Icon(Icons.chat, size: 18),
            label: const Text('Open in WhatsApp'),
          ),
      ],
    );
  }
}
