import '../models/notification_model.dart';
import '../models/system_notification_model.dart';

/// Remote data source for notification operations
abstract class NotificationRemoteDataSource {
  /// Get notifications by authentication
  Future<NotificationResponseModel> getNotificationsByAuth({
    int page = 1,
    int limit = 10,
  });

  /// Delete notification
  Future<void> deleteNotification(int notificationId);

  /// Update notification (mark as read, update routes)
  Future<NotificationModel> updateNotification({
    required int notificationId,
    bool? isRead,
    String? routes,
  });

  /// Get system notifications from chat service
  Future<SystemNotificationsListResult> getSystemNotifications({
    String category = 'all',
    int page = 1,
    int limit = 20,
  });

  /// Mark a system notification as read
  Future<void> markSystemNotificationRead(String notificationId);
}
