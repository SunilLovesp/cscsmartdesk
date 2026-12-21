import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/empty_state.dart';
import '../../../applications/presentation/application_editor.dart';
import '../../../applications/presentation/application_widgets.dart';
import '../../domain/crm_models.dart';
import '../crm_providers.dart';

export '../../../applications/presentation/status_style.dart' show statusTone;

/// The customer's applications (active first) and their follow-ups.
class ApplicationsTab extends ConsumerWidget {
  const ApplicationsTab({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final customer = ref.watch(customerByIdProvider(customerId)).value;
    final reminders = [
      for (final r in ref.watch(remindersProvider).value ?? const <CustomerReminder>[])
        if (r.customerId == customerId && !r.done) r,
    ];
    return ref
        .watch(applicationsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) {
            final apps =
                [
                  for (final a in list)
                    if (a.customerId == customerId) a,
                ]..sort((a, b) {
                  if (a.status.isActive != b.status.isActive) return a.status.isActive ? -1 : 1;
                  return b.createdAt.compareTo(a.createdAt);
                });
            final byId = {for (final a in apps) a.id: a};
            final active = apps.where((a) => a.status.isActive).length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Text(
                        apps.isEmpty ? 'No applications yet' : '${apps.length} total · $active active',
                        style: theme.textTheme.titleSmall,
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: () => showReminderEditor(context, customerId: customerId),
                        icon: const Icon(Icons.notification_add_outlined, size: 18),
                        label: const Text('Reminder'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton.icon(
                        onPressed: () => showApplicationEditor(context, customerId: customerId),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New application'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: apps.isEmpty && reminders.isEmpty
                      ? const EmptyState(
                          icon: Icons.assignment_outlined,
                          title: 'Track this customer\'s applications',
                          message:
                              'Record the service, portal, application number, dates and charges, then update the '
                              'status as it moves.',
                        )
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          children: [
                            if (reminders.isNotEmpty) ...[
                              Text('Follow-ups', style: theme.textTheme.labelLarge),
                              for (final r in reminders)
                                ReminderTile(
                                  reminder: r,
                                  customer: customer,
                                  application: r.applicationId == null ? null : byId[r.applicationId],
                                  showCustomer: false,
                                ),
                              const Divider(),
                            ],
                            for (final a in apps)
                              Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: ApplicationTile(app: a, customer: customer),
                              ),
                          ],
                        ),
                ),
              ],
            );
          },
        );
  }
}
