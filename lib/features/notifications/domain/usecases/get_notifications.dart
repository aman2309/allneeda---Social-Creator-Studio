import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/notifications_list_result.dart';
import '../repositories/notification_repository.dart';

/// Parameters for getting notifications
class GetNotificationsParams {
  const GetNotificationsParams({
    this.page = 1,
    this.limit = 10,
  });

  final int page;
  final int limit;
}

/// Use case to get notifications by authentication
class GetNotifications {
  GetNotifications(this._repository);

  final NotificationRepository _repository;

  Future<Either<Failure, NotificationsListResult>> call(
    GetNotificationsParams params,
  ) async {
    return await _repository.getNotificationsByAuth(
      page: params.page,
      limit: params.limit,
    );
  }
}
