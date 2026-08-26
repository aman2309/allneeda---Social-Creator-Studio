import '../../domain/entities/system_notification.dart';

class SystemNotificationModel extends SystemNotification {
  const SystemNotificationModel({
    required super.id,
    required super.userId,
    required super.category,
    required super.title,
    required super.message,
    super.actionLabel,
    super.actionRoute,
    super.icon,
    super.meta,
    required super.isRead,
    required super.status,
    required super.createdAt,
    super.systemNotificationId,
    super.categoryLabel,
  });

  factory SystemNotificationModel.fromJson(Map<String, dynamic> json) {
    return SystemNotificationModel(
      id: json['_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      actionLabel: json['actionLabel']?.toString(),
      actionRoute: json['actionRoute']?.toString(),
      icon: json['icon']?.toString(),
      meta: json['meta'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['meta'] as Map)
          : null,
      isRead: _parseBool(json['isRead']),
      status: json['Status'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      systemNotificationId:
          json['SystemNotification_id']?.toString(),
      categoryLabel: json['categoryLabel']?.toString(),
    );
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      switch (value.trim().toLowerCase()) {
        case 'true':
        case '1':
        case 'yes':
          return true;
      }
    }
    return false;
  }
}

class SystemNotificationsListResult {
  const SystemNotificationsListResult({
    required this.notifications,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.hasNextPage,
  });

  final List<SystemNotification> notifications;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final bool hasNextPage;

  factory SystemNotificationsListResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final List<SystemNotification> list;
    if (data is List) {
      list = data
          .map((e) =>
              SystemNotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      list = [];
    }

    final pagination = json['pagination'] as Map<String, dynamic>?;
    return SystemNotificationsListResult(
      notifications: list,
      currentPage: pagination?['currentPage'] as int? ?? 1,
      totalPages: pagination?['totalPages'] as int? ?? 1,
      totalItems: pagination?['totalItems'] as int? ?? list.length,
      hasNextPage: pagination?['hasNextPage'] as bool? ?? false,
    );
  }
}
