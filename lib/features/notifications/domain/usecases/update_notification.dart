import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/notification.dart';
import '../repositories/notification_repository.dart';

/// Parameters for updating a notification
class UpdateNotificationParams {
  const UpdateNotificationParams({
    required this.notificationId,
    this.isRead,
    this.routes,
  });

  final int notificationId;
  final bool? isRead;
  final String? routes;
}

/// Use case to update a notification
class UpdateNotification {
  UpdateNotification(this._repository);

  final NotificationRepository _repository;

  Future<Either<Failure, Notification>> call(
    UpdateNotificationParams params,
  ) async {
    return await _repository.updateNotification(
      notificationId: params.notificationId,
      isRead: params.isRead,
      routes: params.routes,
    );
  }
}
