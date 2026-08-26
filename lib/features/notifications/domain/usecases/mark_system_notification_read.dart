import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/notification_repository.dart';

class MarkSystemNotificationRead {
  MarkSystemNotificationRead(this._repository);

  final NotificationRepository _repository;

  Future<Either<Failure, void>> call(String notificationId) async {
    return await _repository.markSystemNotificationRead(notificationId);
  }
}
