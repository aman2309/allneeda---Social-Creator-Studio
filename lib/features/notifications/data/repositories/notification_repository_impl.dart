import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/notification.dart';
import '../../domain/entities/notifications_list_result.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';
import '../models/system_notification_model.dart';

/// Notification repository implementation
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._remoteDataSource);

  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, NotificationsListResult>> getNotificationsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _remoteDataSource.getNotificationsByAuth(
        page: page,
        limit: limit,
      );
      final paginationModel = response.pagination;
      final pagination = paginationModel != null
          ? NotificationPagination(
              currentPage: paginationModel.currentPage,
              totalPages: paginationModel.totalPages,
              totalItems: paginationModel.totalItems,
              itemsPerPage: paginationModel.itemsPerPage,
              hasNextPage: paginationModel.hasNextPage,
              hasPrevPage: paginationModel.hasPrevPage,
            )
          : NotificationPagination(
              currentPage: page,
              itemsPerPage: limit,
              hasNextPage: response.data.length >= limit,
            );

      return Right(
        NotificationsListResult(
          notifications: response.data,
          pagination: pagination,
        ),
      );
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotification(int notificationId) async {
    try {
      await _remoteDataSource.deleteNotification(notificationId);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Notification>> updateNotification({
    required int notificationId,
    bool? isRead,
    String? routes,
  }) async {
    try {
      final notification = await _remoteDataSource.updateNotification(
        notificationId: notificationId,
        isRead: isRead,
        routes: routes,
      );
      return Right(notification);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, SystemNotificationsListResult>>
      getSystemNotifications({
    String category = 'all',
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final result = await _remoteDataSource.getSystemNotifications(
        category: category,
        page: page,
        limit: limit,
      );
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> markSystemNotificationRead(
    String notificationId,
  ) async {
    try {
      await _remoteDataSource.markSystemNotificationRead(notificationId);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }
}
