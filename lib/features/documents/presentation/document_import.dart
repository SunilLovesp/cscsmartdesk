import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_routes.dart';
import '../../../widgets/app_messenger.dart';
import '../../notifications/domain/app_notification.dart';
import '../../notifications/presentation/notifications_controller.dart';
import '../domain/document_item.dart';
import 'documents_controller.dart';

/// Shared import flows used by the Document Studio, dashboard, scanner page
/// and the Import shortcut, so they all report results the same way:
/// a toast now, and an entry in the notification centre.
Future<void> importWithPicker(WidgetRef ref) async {
  try {
    final summary = await ref.read(documentsActionsProvider).pickAndImport();
    if (summary != null) reportImport(ref, summary);
  } catch (e) {
    showAppMessage('Could not open the file picker: $e', error: true);
  }
}

Future<void> importDropped(WidgetRef ref, List<String> paths, {String? customerId, String? serviceId}) async {
  final summary = await ref
      .read(documentsActionsProvider)
      .importPaths(paths, DocumentSource.drop, customerId: customerId, serviceId: serviceId);
  reportImport(ref, summary);
}

Future<void> importFolderWithPicker(WidgetRef ref, {String? customerId}) async {
  final summary = await ref.read(documentsActionsProvider).pickFolderAndImport(customerId: customerId);
  if (summary != null) reportImport(ref, summary);
}

void reportImport(WidgetRef ref, ImportSummary summary, {String? successTitle}) {
  final ok = summary.imported > 0;
  showAppMessage(summary.message, error: !ok && summary.duplicates.isEmpty);
  ref
      .read(notificationsProvider.notifier)
      .push(
        title: ok ? (successTitle ?? 'Files imported') : 'Import failed',
        message: summary.message,
        level: !ok && summary.duplicates.isEmpty
            ? NotificationLevel.error
            : (summary.skipped.isNotEmpty || summary.errors.isNotEmpty)
            ? NotificationLevel.warning
            : NotificationLevel.success,
        route: AppRoutes.documents,
      );
}
