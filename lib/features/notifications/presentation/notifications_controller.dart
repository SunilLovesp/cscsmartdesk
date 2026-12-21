import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/router/app_routes.dart';
import '../../../security/app_lock_controller.dart';
import '../../../services/cloud/cloud_service.dart';
import '../domain/app_notification.dart';

/// In-app notification centre (newest first).
///
/// Notifications live for the session. System notices use stable ids so
/// they are updated in place instead of duplicated.
class NotificationsController extends Notifier<List<AppNotification>> {
  static const _maxItems = 100;

  @override
  List<AppNotification> build() => const [];

  void push({
    required String title,
    required String message,
    NotificationLevel level = NotificationLevel.info,
    String? id,
    String? route,
  }) {
    final notification = AppNotification(
      id: id ?? const Uuid().v4(),
      title: title,
      message: message,
      level: level,
      route: route,
      createdAt: DateTime.now(),
    );
    final rest = state.where((n) => n.id != notification.id);
    state = [notification, ...rest].take(_maxItems).toList();
  }

  void markRead(String id) => state = [for (final n in state) n.id == id ? n.copyWith(read: true) : n];

  void markAllRead() => state = [for (final n in state) n.copyWith(read: true)];

  void dismiss(String id) => state = state.where((n) => n.id != id).toList();

  void clear() => state = const [];
}

final notificationsProvider = NotifierProvider<NotificationsController, List<AppNotification>>(
  NotificationsController.new,
);

final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => !n.read).length,
);

/// Keeps system notices in sync with app state. Watched by the app shell.
final systemNoticesProvider = Provider<void>((ref) {
  const pinId = 'system.pin';
  const cloudId = 'system.cloud';

  // Riverpod forbids changing other providers while this one is building,
  // so updates are deferred to a microtask.
  void later(void Function(NotificationsController n) action) =>
      Future.microtask(() => action(ref.read(notificationsProvider.notifier)));

  ref.listen(appLockProvider.select((s) => s.pinConfigured), fireImmediately: true, (_, configured) {
    later(
      (n) => configured
          ? n.dismiss(pinId)
          : n.push(
              id: pinId,
              title: 'Protect this computer',
              message: 'Set an unlock PIN so customers cannot open SmartDesk while you are away.',
              level: NotificationLevel.warning,
              route: AppRoutes.security,
            ),
    );
  });

  if (!ref.read(cloudServiceProvider).isReady) {
    later(
      (n) => n.push(
        id: cloudId,
        title: 'Cloud backup is off',
        message: 'Your data is stored only on this computer. Keep regular backups.',
        route: AppSections.backup.path,
      ),
    );
  }
});
