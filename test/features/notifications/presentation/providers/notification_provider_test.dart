import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/features/notifications/data/models/system_notification_model.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/notification.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/notifications_list_result.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/repositories/notification_repository.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/usecases/delete_notification.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/usecases/get_notifications.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/usecases/get_system_notifications.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/usecases/mark_system_notification_read.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/usecases/update_notification.dart';
import 'package:mr_amani_customer_app/features/notifications/presentation/providers/notification_provider.dart';

void main() {
  group('NotificationProvider latest unread count', () {
    late _FakeNotificationRepository repository;
    late NotificationProvider provider;

    setUp(() {
      repository = _FakeNotificationRepository();
      provider = NotificationProvider(
        GetNotifications(repository),
        DeleteNotification(repository),
        UpdateNotification(repository),
        GetSystemNotifications(repository),
        MarkSystemNotificationRead(repository),
      );
    });

    test('counts unread notifications from the latest page only', () async {
      repository.pages = {
        1: [_notification(1), _notification(2, isRead: true), _notification(3)],
        2: [_notification(4), _notification(5)],
      };

      await provider.loadNotifications(limit: 3);
      expect(provider.latestUnreadCount, 2);

      await provider.loadNotifications(page: 2, limit: 3);

      expect(provider.notifications, hasLength(5));
      expect(provider.unreadNotifications, hasLength(4));
      expect(provider.latestUnreadCount, 2);
    });

    test('updates the count after an item is read or deleted', () async {
      repository.pages = {
        1: [_notification(1), _notification(2)],
      };
      await provider.loadNotifications();

      expect(provider.latestUnreadCount, 2);

      await provider.markAsRead(1);
      expect(provider.latestUnreadCount, 1);

      await provider.deleteNotificationById(2);
      expect(provider.latestUnreadCount, 0);
    });

    test('replaces stale latest-page membership on refresh', () async {
      repository.pages = {
        1: [_notification(1), _notification(2)],
      };
      await provider.loadNotifications();

      repository.pages = {
        1: [_notification(10)],
      };
      await provider.refreshNotifications();

      expect(provider.notifications.map((item) => item.notificationId), [10]);
      expect(provider.latestUnreadCount, 1);
    });
  });
}

Notification _notification(int id, {bool isRead = false}) {
  final timestamp = DateTime.utc(2026, 7, 23, 12);
  return Notification(
    id: 'mongo-$id',
    notificationTypeId: 1,
    userId: 'user',
    mainUserId: 1,
    notification: 'Notification $id',
    routes: '/',
    isRead: isRead,
    status: true,
    createdAt: timestamp,
    updatedAt: timestamp,
    notificationId: id,
  );
}

class _FakeNotificationRepository implements NotificationRepository {
  Map<int, List<Notification>> pages = {};

  @override
  Future<Either<Failure, NotificationsListResult>> getNotificationsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    final notifications = pages[page] ?? [];
    return Right(
      NotificationsListResult(
        notifications: notifications,
        pagination: NotificationPagination(
          currentPage: page,
          totalPages: pages.length,
          totalItems: pages.values.fold(
            0,
            (total, items) => total + items.length,
          ),
          itemsPerPage: limit,
          hasNextPage: page < pages.length,
          hasPrevPage: page > 1,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, void>> deleteNotification(int notificationId) async {
    return const Right(null);
  }

  @override
  Future<Either<Failure, Notification>> updateNotification({
    required int notificationId,
    bool? isRead,
    String? routes,
  }) async {
    final existing = pages.values
        .expand((notifications) => notifications)
        .firstWhere(
          (notification) => notification.notificationId == notificationId,
        );
    return Right(
      Notification(
        id: existing.id,
        notificationTypeId: existing.notificationTypeId,
        userId: existing.userId,
        mainUserId: existing.mainUserId,
        notification: existing.notification,
        routes: routes ?? existing.routes,
        // Simulate an endpoint returning stale read state after success.
        isRead: existing.isRead,
        status: existing.status,
        createdAt: existing.createdAt,
        updatedAt: existing.updatedAt,
        notificationId: existing.notificationId,
      ),
    );
  }

  @override
  Future<Either<Failure, SystemNotificationsListResult>>
      getSystemNotifications({
    String category = 'all',
    int page = 1,
    int limit = 20,
  }) async {
    return Right(
      const SystemNotificationsListResult(
        notifications: [],
        currentPage: 1,
        totalPages: 1,
        totalItems: 0,
        hasNextPage: false,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> markSystemNotificationRead(
    String notificationId,
  ) async {
    return const Right(null);
  }
}
