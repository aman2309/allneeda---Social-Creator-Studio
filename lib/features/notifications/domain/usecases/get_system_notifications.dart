import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/system_notification_model.dart';
import '../repositories/notification_repository.dart';

class GetSystemNotificationsParams {
  const GetSystemNotificationsParams({
    this.category = 'all',
    this.page = 1,
    this.limit = 20,
  });

  final String category;
  final int page;
  final int limit;
}

class GetSystemNotifications {
  GetSystemNotifications(this._repository);

  final NotificationRepository _repository;

  Future<Either<Failure, SystemNotificationsListResult>> call(
    GetSystemNotificationsParams params,
  ) async {
    return await _repository.getSystemNotifications(
      category: params.category,
      page: params.page,
      limit: params.limit,
    );
  }
}
