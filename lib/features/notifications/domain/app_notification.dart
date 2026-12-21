import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_notification.freezed.dart';

enum NotificationLevel { info, success, warning, error }

@freezed
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required String title,
    required String message,
    required NotificationLevel level,
    required DateTime createdAt,
    @Default(false) bool read,

    /// Where clicking the notification navigates, if anywhere.
    String? route,
  }) = _AppNotification;
}
