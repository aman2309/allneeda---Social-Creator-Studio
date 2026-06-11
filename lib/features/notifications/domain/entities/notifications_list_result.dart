import 'notification.dart';

/// Pagination metadata for notification list API responses.
class NotificationPagination {
  const NotificationPagination({
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.itemsPerPage = 10,
    this.hasNextPage = false,
    this.hasPrevPage = false,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;
}

/// Paginated notifications list from the API.
class NotificationsListResult {
  const NotificationsListResult({
    required this.notifications,
    required this.pagination,
  });

  final List<Notification> notifications;
  final NotificationPagination pagination;
}
