import '../models/notification_model.dart';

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
}
