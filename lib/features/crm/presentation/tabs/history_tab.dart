import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/empty_state.dart';
import '../../domain/crm_models.dart';
import '../crm_providers.dart';

/// Customer history: everything done for the customer, newest first,
/// grouped by day.
class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key, required this.customerId});
  final String customerId;

  static (IconData, Color?) _look(BuildContext context, CustomerEventKind k) {
    final c = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    return switch (k) {
      CustomerEventKind.created => (Icons.person_add_alt, scheme.primary),
      CustomerEventKind.updated => (Icons.edit_outlined, null),
      CustomerEventKind.formFilled => (Icons.edit_note, scheme.primary),
      CustomerEventKind.applicationAdded => (Icons.assignment_add, scheme.primary),
      CustomerEventKind.applicationUpdated => (Icons.assignment_outlined, null),
      CustomerEventKind.applicationStatus => (Icons.published_with_changes, c.warning),
      CustomerEventKind.applicationDeleted => (Icons.assignment_late_outlined, scheme.error),
      CustomerEventKind.billAdded => (Icons.receipt_long_outlined, null),
      CustomerEventKind.billDeleted => (Icons.receipt_long_outlined, scheme.error),
      CustomerEventKind.paymentReceived => (Icons.payments_outlined, c.success),
      CustomerEventKind.paymentDeleted => (Icons.money_off, scheme.error),
      CustomerEventKind.noteAdded => (Icons.sticky_note_2_outlined, null),
      CustomerEventKind.reminderAdded => (Icons.notification_add_outlined, scheme.primary),
      CustomerEventKind.reminderDone => (Icons.notifications_off_outlined, c.success),
      CustomerEventKind.fileAdded => (Icons.upload_file, null),
      CustomerEventKind.fileDeleted => (Icons.delete_outline, scheme.error),
      CustomerEventKind.fileExported => (Icons.ios_share, c.warning),
    };
  }

  static String _title(CustomerEventKind k) => switch (k) {
    CustomerEventKind.created => 'Added',
    CustomerEventKind.updated => 'Profile',
    CustomerEventKind.formFilled => 'Form filled',
    CustomerEventKind.applicationAdded => 'New application',
    CustomerEventKind.applicationUpdated => 'Application',
    CustomerEventKind.applicationStatus => 'Status changed',
    CustomerEventKind.applicationDeleted => 'Application removed',
    CustomerEventKind.billAdded => 'Bill',
    CustomerEventKind.billDeleted => 'Bill deleted',
    CustomerEventKind.paymentReceived => 'Payment received',
    CustomerEventKind.paymentDeleted => 'Payment deleted',
    CustomerEventKind.noteAdded => 'Note',
    CustomerEventKind.reminderAdded => 'Follow-up set',
    CustomerEventKind.reminderDone => 'Followed up',
    CustomerEventKind.fileAdded => 'Document added',
    CustomerEventKind.fileDeleted => 'Document deleted',
    CustomerEventKind.fileExported => 'Document saved outside',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(customerEventsProvider(customerId));
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    return events.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (list) {
        if (list.isEmpty) {
          return const EmptyState(icon: Icons.history, title: 'No history yet');
        }
        final sorted = [...list]..sort((a, b) => b.at.compareTo(a.at));
        final children = <Widget>[];
        DateTime? day;
        for (final e in sorted) {
          final d = DateUtils.dateOnly(e.at);
          if (day != d) {
            day = d;
            final now = DateTime.now();
            children.add(
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
                child: Text(
                  DateUtils.isSameDay(d, now)
                      ? 'Today'
                      : DateUtils.isSameDay(d, now.subtract(const Duration(days: 1)))
                      ? 'Yesterday'
                      : loc.formatFullDate(d),
                  style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            );
          }
          final (icon, color) = _look(context, e.kind);
          children.add(
            ListTile(
              dense: true,
              leading: Icon(icon, color: color, size: 20),
              title: Text(_title(e.kind), style: theme.textTheme.labelLarge),
              subtitle: Text(e.text),
              trailing: Text(loc.formatTimeOfDay(TimeOfDay.fromDateTime(e.at)), style: theme.textTheme.bodySmall),
            ),
          );
        }
        if (list.length >= 500) {
          children.add(
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text('Showing the latest 500 entries.', style: theme.textTheme.bodySmall),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: children,
        );
      },
    );
  }
}
