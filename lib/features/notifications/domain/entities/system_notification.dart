import 'package:equatable/equatable.dart';

class SystemNotification extends Equatable {
  const SystemNotification({
    required this.id,
    required this.userId,
    required this.category,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionRoute,
    this.icon,
    this.meta,
    required this.isRead,
    required this.status,
    required this.createdAt,
    this.systemNotificationId,
    this.categoryLabel,
  });

  final String id;
  final String userId;
  final String category;
  final String title;
  final String message;
  final String? actionLabel;
  final String? actionRoute;
  final String? icon;
  final Map<String, dynamic>? meta;
  final bool isRead;
  final bool status;
  final DateTime createdAt;
  final String? systemNotificationId;
  final String? categoryLabel;

  /// Extracts `Reel_Reports_id` from [meta] for report-category notifications.
  int? get reportId {
    if (meta == null) return null;
    final value = meta!['Reel_Reports_id'];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  bool get isReport => category.toLowerCase() == 'report';

  SystemNotification copyWith({bool? isRead}) {
    return SystemNotification(
      id: id,
      userId: userId,
      category: category,
      title: title,
      message: message,
      actionLabel: actionLabel,
      actionRoute: actionRoute,
      icon: icon,
      meta: meta,
      isRead: isRead ?? this.isRead,
      status: status,
      createdAt: createdAt,
      systemNotificationId: systemNotificationId,
      categoryLabel: categoryLabel,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        category,
        title,
        message,
        actionLabel,
        actionRoute,
        icon,
        meta,
        isRead,
        status,
        createdAt,
        systemNotificationId,
        categoryLabel,
      ];
}
