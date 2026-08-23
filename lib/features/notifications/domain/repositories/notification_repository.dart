import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/notification.dart';
import '../entities/notifications_list_result.dart';

/// Repository interface for notification operations
abstract class NotificationRepository {
  /// Get notifications by authentication
  Future<Either<Failure, NotificationsListResult>> getNotificationsByAuth({
    int page = 1,
    int limit = 10,
  });

  /// Delete notification
  Future<Either<Failure, void>> deleteNotification(int notificationId);

  /// Update notification
  Future<Either<Failure, Notification>> updateNotification({
    required int notificationId,
    bool? isRead,
    String? routes,
  });
}
