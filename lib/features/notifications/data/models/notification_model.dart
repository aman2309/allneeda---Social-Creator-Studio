import '../../domain/entities/notification.dart';

/// Notification model for JSON serialization
class NotificationModel extends Notification {
  const NotificationModel({
    required super.id,
    required super.notificationTypeId,
    required super.userId,
    required super.mainUserId,
    required super.notification,
    required super.routes,
    required super.isRead,
    required super.status,
    super.createdBy,
    super.updatedBy,
    required super.createdAt,
    required super.updatedAt,
    required super.notificationId,
    super.friendRequestId,
    super.socialMediaLiveId,
  });

  /// Create model from JSON
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // Handle user_id as either string or int
    String userId;
    final userIdValue = json['user_id'];
    if (userIdValue is String) {
      userId = userIdValue;
    } else if (userIdValue is int) {
      userId = userIdValue.toString();
    } else {
      userId = '';
    }

    return NotificationModel(
      id: json['_id']?.toString() ?? '',
      notificationTypeId: json['Notification_type_id'] as int? ?? 0,
      userId: userId,
      mainUserId: json['userId'] as int? ?? 0,

      notification: json['Notification']?.toString() ?? '',
      routes: json['routes']?.toString() ?? '',
      isRead: json['isRead'] as bool? ?? false,
      status: json['Status'] as bool? ?? true,
      createdBy: json['created_by'] as int?,
      updatedBy: json['updated_by'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      notificationId: json['Notification_id'] as int? ?? 0,
      friendRequestId: json['friendRequest_id']?.toString(),
      socialMediaLiveId: json['SocialMedia_Live_id']?.toString(),
    );
  }

  /// Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Notification_type_id': notificationTypeId,
      'user_id': userId,
      'userId': mainUserId,
      'Notification': notification,
      'routes': routes,
      'isRead': isRead,
      'Status': status,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'Notification_id': notificationId,
      if (friendRequestId != null) 'friendRequest_id': friendRequestId,
      if (socialMediaLiveId != null) 'SocialMedia_Live_id': socialMediaLiveId,
    };
  }
}

/// Pagination info for notification list
class NotificationPaginationModel {
  const NotificationPaginationModel({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  factory NotificationPaginationModel.fromJson(Map<String, dynamic> json) {
    return NotificationPaginationModel(
      currentPage: json['currentPage'] as int? ?? 1,
      totalPages: json['totalPages'] as int? ?? 1,
      totalItems: json['totalItems'] as int? ?? 0,
      itemsPerPage: json['itemsPerPage'] as int? ?? 10,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }
}

/// Notification response model
class NotificationResponseModel {
  const NotificationResponseModel({
    required this.success,
    required this.message,
    required this.data,
    this.pagination,
  });

  final bool success;
  final String message;
  final List<NotificationModel> data;
  final NotificationPaginationModel? pagination;

  factory NotificationResponseModel.fromJson(Map<String, dynamic> json) {
    NotificationPaginationModel? pagination;
    final paginationJson = json['pagination'] as Map<String, dynamic>?;
    if (paginationJson != null) {
      pagination =
          NotificationPaginationModel.fromJson(paginationJson);
    }

    return NotificationResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((item) =>
                  NotificationModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      pagination: pagination,
    );
  }
}
