import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/notification.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/delete_notification.dart';
import '../../domain/usecases/update_notification.dart';

/// Provider for notification operations
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(
    this._getNotifications,
    this._deleteNotification,
    this._updateNotification,
  );

  final GetNotifications _getNotifications;
  final DeleteNotification _deleteNotification;
  final UpdateNotification _updateNotification;

  bool _isLoading = false;
  Failure? _error;
  List<Notification> _notifications = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<Notification> get notifications => _notifications;

  /// Get unread notifications
  List<Notification> get unreadNotifications {
    return _notifications.where((n) => !n.isRead).toList();
  }

  /// Get read notifications
  List<Notification> get readNotifications {
    return _notifications.where((n) => n.isRead).toList();
  }

  /// Get notifications grouped by day
  Map<String, List<Notification>> get notificationsByDay {
    final Map<String, List<Notification>> grouped = {};
    final now = DateTime.now();

    for (final notification in _notifications) {
      final notifDate = notification.createdAt;
      final difference = now.difference(notifDate).inDays;

      String key;
      if (difference == 0) {
        key = 'Today';
      } else if (difference == 1) {
        key = 'Yesterday';
      } else if (difference < 7) {
        key = '$difference days ago';
      } else {
        key = 'Older';
      }

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(notification);
    }

    return grouped;
  }

  /// Load notifications
  Future<void> loadNotifications({
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getNotifications(
      GetNotificationsParams(page: page, limit: limit),
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (notifications) {
        _notifications = notifications;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Refresh notifications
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
        // Remove notification from local list
        _notifications.removeWhere((n) => n.notificationId == notificationId);
        notifyListeners();
        return true;
      },
    );
  }

  /// Mark notification as read
  Future<bool> markAsRead(int notificationId) async {
    final result = await _updateNotification(
      UpdateNotificationParams(
        notificationId: notificationId,
        isRead: true,
      ),
    );

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (updatedNotification) {
        // Update notification in local list
        final index = _notifications.indexWhere(
          (n) => n.notificationId == notificationId,
        );
        if (index != -1) {
          _notifications[index] = updatedNotification;
        }
        notifyListeners();
        return true;
      },
    );
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final unread = unreadNotifications;
    for (final notification in unread) {
      await markAsRead(notification.notificationId);
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
