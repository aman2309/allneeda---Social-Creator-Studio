import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/notification_repository.dart';

/// Use case to delete a notification
class DeleteNotification {
  DeleteNotification(this._repository);

  final NotificationRepository _repository;

  Future<Either<Failure, void>> call(int notificationId) async {
    return await _repository.deleteNotification(notificationId);
  }
}
