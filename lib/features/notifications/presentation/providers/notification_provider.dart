import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/notification.dart';
import '../../domain/entities/notifications_list_result.dart';
import '../../domain/entities/system_notification.dart';
import '../../domain/usecases/delete_notification.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/get_system_notifications.dart';
import '../../domain/usecases/mark_system_notification_read.dart';
import '../../domain/usecases/update_notification.dart';

/// Owns the paginated notification list and its mutation state.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(
    this._getNotifications,
    this._deleteNotification,
    this._updateNotification,
    this._getSystemNotifications,
    this._markSystemNotificationRead,
  );

  final GetNotifications _getNotifications;
  final DeleteNotification _deleteNotification;
  final UpdateNotification _updateNotification;
  final GetSystemNotifications _getSystemNotifications;
  final MarkSystemNotificationRead _markSystemNotificationRead;

  static const int _defaultPageLimit = 10;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  Failure? _error;
  List<Notification> _notifications = [];
  Set<int> _latestNotificationIds = {};
  NotificationPagination? _pagination;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  Failure? get error => _error;
  List<Notification> get notifications =>
      List<Notification>.unmodifiable(_notifications);
  NotificationPagination? get pagination => _pagination;
  bool get hasNextPage => _pagination?.hasNextPage ?? false;

  // ── System notifications state ──────────────────────────────────────
  bool _systemLoading = false;
  bool _systemLoadingMore = false;
  Failure? _systemError;
  List<SystemNotification> _systemNotifications = [];
  int _systemCurrentPage = 1;
  bool _systemHasNextPage = false;
  String _systemCategory = 'all';

  bool get systemLoading => _systemLoading;
  bool get systemLoadingMore => _systemLoadingMore;
  Failure? get systemError => _systemError;
  List<SystemNotification> get systemNotifications =>
      List<SystemNotification>.unmodifiable(_systemNotifications);
  bool get systemHasNextPage => _systemHasNextPage;
  String get systemCategory => _systemCategory;

  int get systemLatestUnreadCount =>
      _systemNotifications.where((n) => !n.isRead).length;

  Iterable<Notification> get unreadNotifications =>
      _notifications.where((notification) => !notification.isRead);

  Iterable<Notification> get readNotifications =>
      _notifications.where((notification) => notification.isRead);

  /// Number of unread notifications in the latest API page.
  ///
  /// Older unread items loaded through pagination must not inflate the inbox
  /// badge. The first page is the backend's latest notification window.
  int get latestUnreadCount => _notifications
      .where(
        (notification) =>
            _latestNotificationIds.contains(notification.notificationId) &&
            !notification.isRead,
      )
      .length;

  /// Get notifications grouped by day
  Map<String, List<Notification>> get notificationsByDay {
    final grouped = <String, List<Notification>>{};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final notification in _notifications) {
      final createdAt = notification.createdAt.toLocal();
      final notificationDay = DateTime(
        createdAt.year,
        createdAt.month,
        createdAt.day,
      );
      final difference = today.difference(notificationDay).inDays;

      final key = switch (difference) {
        <= 0 => 'Today',
        1 => 'Yesterday',
        < 7 => '$difference days ago',
        _ => 'Older',
      };
      grouped.putIfAbsent(key, () => []).add(notification);
    }

    return grouped;
  }

  /// Load notifications (first page or append when [page] > 1).
  Future<void> loadNotifications({
    int page = 1,
    int limit = _defaultPageLimit,
  }) async {
    final isFirstPage = page == 1;
    _isLoading = isFirstPage;
    _isLoadingMore = !isFirstPage;
    if (isFirstPage) {
      _error = null;
    }
    notifyListeners();

    final result = await _getNotifications(
      GetNotificationsParams(page: page, limit: limit),
    );

    result.fold(
      (failure) {
        _error = failure;
      },
      (response) {
        if (isFirstPage) {
          _notifications = List<Notification>.of(response.notifications);
          _latestNotificationIds = response.notifications
              .map((notification) => notification.notificationId)
              .toSet();
        } else {
          final existingIds = _notifications
              .map((notification) => notification.notificationId)
              .toSet();
          _notifications = [
            ..._notifications,
            ...response.notifications.where(
              (notification) => existingIds.add(notification.notificationId),
            ),
          ];
        }
        _pagination = response.pagination;
      },
    );

    _isLoading = false;
    _isLoadingMore = false;
    notifyListeners();
  }

  /// Load the next page when the user scrolls near the end of the list.
  Future<void> loadMoreNotifications() async {
    if (_isLoading || _isLoadingMore || !hasNextPage) return;

    final nextPage = (_pagination?.currentPage ?? 1) + 1;
    await loadNotifications(page: nextPage);
  }

  /// Refresh notifications (resets to page 1).
  Future<void> refreshNotifications() async {
    await loadNotifications();
  }

  /// Delete notification
  Future<bool> deleteNotificationById(int notificationId) async {
    final result = await _deleteNotification(notificationId);

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        _removeLocally(notificationId);
        notifyListeners();
        return true;
      },
    );
  }

  /// Removes a notification from the local list without calling the API.
  /// Use after actions (e.g. friend request accept) where the server may delete
  /// the notification before a mark-as-read update can succeed.
  void removeNotificationLocally(int notificationId) {
    _removeLocally(notificationId);
    notifyListeners();
  }

  /// Mark notification as read
  Future<bool> markAsRead(int notificationId) async {
    final result = await _updateNotification(
      UpdateNotificationParams(notificationId: notificationId, isRead: true),
    );

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        final index = _notifications.indexWhere(
          (notification) => notification.notificationId == notificationId,
        );
        if (index != -1) {
          // Some update endpoints return the pre-update or a partial object.
          // A successful request is authoritative, so preserve the requested
          // read state locally instead of allowing a stale response to restore
          // the unread badge.
          _notifications[index] = _notifications[index].copyWith(isRead: true);
        }
        notifyListeners();
        return true;
      },
    );
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final unread = _notifications
        .where((notification) => !notification.isRead)
        .toList();
    if (unread.isEmpty) return;

    // Optimistic update: mark all locally first, then notify once
    for (final notification in unread) {
      final index = _notifications.indexWhere(
        (n) => n.notificationId == notification.notificationId,
      );
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
      }
    }
    notifyListeners();

    // Fire API calls in parallel
    await Future.wait(
      unread.map(
        (notification) => _updateNotification(
          UpdateNotificationParams(
            notificationId: notification.notificationId,
            isRead: true,
          ),
        ),
      ),
    );
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _removeLocally(int notificationId) {
    _notifications.removeWhere(
      (notification) => notification.notificationId == notificationId,
    );
    _latestNotificationIds.remove(notificationId);
  }

  // ── System notifications ──────────────────────────────────────────

  /// Load system notifications (first page or append).
  Future<void> loadSystemNotifications({
    String category = 'all',
    int page = 1,
    int limit = 20,
  }) async {
    final isFirstPage = page == 1;
    _systemCategory = category;
    _systemLoading = isFirstPage;
    _systemLoadingMore = !isFirstPage;
    if (isFirstPage) _systemError = null;
    notifyListeners();

    final result = await _getSystemNotifications(
      GetSystemNotificationsParams(
        category: category,
        page: page,
        limit: limit,
      ),
    );

    result.fold(
      (failure) => _systemError = failure,
      (response) {
        if (isFirstPage) {
          _systemNotifications =
              List<SystemNotification>.of(response.notifications);
        } else {
          final existingIds =
              _systemNotifications.map((n) => n.id).toSet();
          _systemNotifications = [
            ..._systemNotifications,
            ...response.notifications
                .where((n) => existingIds.add(n.id)),
          ];
        }
        _systemCurrentPage = response.currentPage;
        _systemHasNextPage = response.hasNextPage;
      },
    );

    _systemLoading = false;
    _systemLoadingMore = false;
    notifyListeners();
  }

  /// Load next page of system notifications.
  Future<void> loadMoreSystemNotifications() async {
    if (_systemLoading || _systemLoadingMore || !_systemHasNextPage) return;
    await loadSystemNotifications(
      category: _systemCategory,
      page: _systemCurrentPage + 1,
    );
  }

  /// Refresh system notifications (resets to page 1).
  Future<void> refreshSystemNotifications() async {
    await loadSystemNotifications(category: _systemCategory);
  }

  /// Mark a system notification as read.
  Future<bool> markSystemNotificationAsRead(String notificationId) async {
    final result = await _markSystemNotificationRead(notificationId);
    return result.fold(
      (failure) {
        _systemError = failure;
        notifyListeners();
        return false;
      },
      (_) {
        final index =
            _systemNotifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _systemNotifications[index] =
              _systemNotifications[index].copyWith(isRead: true);
        }
        notifyListeners();
        return true;
      },
    );
  }

  /// Clear system notification error.
  void clearSystemError() {
    _systemError = null;
    notifyListeners();
  }
}
