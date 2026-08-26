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
    super.realPostId,
    super.reelMongoId,
    super.senderUserId,
    super.senderMongoUserId,
    super.liveHostUserId,
    super.liveHostMongoUserId,
    super.actionType,
    super.actionStatus,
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
      isRead: _parseBool(
        json['isRead'] ??
            json['is_read'] ??
            json['IsRead'] ??
            json['read'] ??
            json['read_status'],
      ),
      status: json['Status'] as bool? ?? true,
      createdBy: _parseCreatedBy(json),
      updatedBy: json['updated_by'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      notificationId: json['Notification_id'] as int? ?? 0,
      friendRequestId:
          (json['friendRequest_id'] ??
                  json['friendRequestId'] ??
                  json['friend_request_id'])
              ?.toString(),
      socialMediaLiveId: _parseSocialMediaLiveMongoId(json),
      realPostId: _parseRealPostId(json),
      reelMongoId: _parseReelMongoId(json),
      senderUserId: _parseSenderUserId(json) ?? _parseLiveHostUserId(json),
      senderMongoUserId: _parseSenderMongoUserId(json),
      liveHostUserId: _parseLiveHostUserId(json),
      liveHostMongoUserId: _parseLiveHostMongoUserId(json),
      actionType: json['actionType']?.toString(),
      actionStatus: json['actionStatus']?.toString(),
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
      if (realPostId != null) 'Real_Post_id': realPostId,
      if (actionType != null) 'actionType': actionType,
      if (actionStatus != null) 'actionStatus': actionStatus,
    };
  }

  static int? _parseRealPostId(Map<String, dynamic> json) {
    final value =
        json['Real_Post_id'] ??
        json['realPostId'] ??
        json['post_id'] ??
        json['real_post_id'];
    if (value is int && value > 0) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null && parsed > 0) return parsed;
    }

    final reelId = json['Reel_id'];
    if (reelId is int && reelId > 0) return reelId;
    if (reelId is String) {
      final parsed = int.tryParse(reelId);
      if (parsed != null && parsed > 0) return parsed;
    }
    if (reelId is Map<String, dynamic>) {
      final nested =
          reelId['Real_Post_id'] ??
          reelId['realPostId'] ??
          reelId['real_post_id'];
      if (nested is int && nested > 0) return nested;
      if (nested is String) {
        final parsed = int.tryParse(nested);
        if (parsed != null && parsed > 0) return parsed;
      }
    }
    return null;
  }

  static String? _parseReelMongoId(Map<String, dynamic> json) {
    final reelId = json['Reel_id'];
    if (reelId is String &&
        reelId.isNotEmpty &&
        !RegExp(r'^\d+$').hasMatch(reelId)) {
      return reelId;
    }
    if (reelId is Map<String, dynamic>) {
      final id = reelId['_id'] ?? reelId['id'];
      if (id is String && id.isNotEmpty) return id;
    }
    return null;
  }

  static int? _parseSenderUserId(Map<String, dynamic> json) {
    final sender = json['sender_id'] ?? json['sender'] ?? json['from_user'];
    if (sender is int && sender > 0) return sender;
    if (sender is String) {
      final parsed = int.tryParse(sender);
      if (parsed != null && parsed > 0) return parsed;
    }
    if (sender is Map<String, dynamic>) {
      final uid = sender['user_id'] ?? sender['userId'] ?? sender['id'];
      if (uid is int && uid > 0) return uid;
      if (uid is String) return int.tryParse(uid);
    }

    final actorId =
        json['actor_id'] ?? json['from_user_id'] ?? json['liker_id'];
    if (actorId is int && actorId > 0) return actorId;
    if (actorId is String) return int.tryParse(actorId);

    return _parseCreatedBy(json);
  }

  static String? _parseSenderMongoUserId(Map<String, dynamic> json) {
    final sender =
        json['sender_id'] ??
        json['sender'] ??
        json['from_user'] ??
        json['actor'];
    if (sender is Map<String, dynamic>) {
      final id = sender['_id'] ?? sender['mongoId'] ?? sender['id'];
      final value = id?.toString().trim();
      if (value != null &&
          RegExp(r'^[a-f0-9]{24}$', caseSensitive: false).hasMatch(value)) {
        return value;
      }
    }
    final value = sender?.toString().trim();
    if (value != null &&
        RegExp(r'^[a-f0-9]{24}$', caseSensitive: false).hasMatch(value)) {
      return value;
    }

    final createdBy = json['created_by'];
    if (createdBy is Map<String, dynamic>) {
      final id = createdBy['_id'] ?? createdBy['mongoId'] ?? createdBy['id'];
      final createdById = id?.toString().trim();
      if (createdById != null &&
          RegExp(
            r'^[a-f0-9]{24}$',
            caseSensitive: false,
          ).hasMatch(createdById)) {
        return createdById;
      }
    }
    return null;
  }

  static String? _parseSocialMediaLiveMongoId(Map<String, dynamic> json) {
    final value = json['SocialMedia_Live_id'];
    if (value is String && value.isNotEmpty) return value;
    if (value is Map<String, dynamic>) {
      final id = value['_id'] ?? value['id'];
      if (id is String && id.isNotEmpty) return id;
    }
    return null;
  }

  static int? _parseLiveHostUserId(Map<String, dynamic> json) {
    final value = json['SocialMedia_Live_id'];
    if (value is! Map<String, dynamic>) return null;
    final createdBy = value['created_by'];
    if (createdBy is! Map<String, dynamic>) return null;
    final uid = createdBy['user_id'] ?? createdBy['userId'];
    if (uid is int && uid > 0) return uid;
    if (uid is String) return int.tryParse(uid);
    return null;
  }

  static String? _parseLiveHostMongoUserId(Map<String, dynamic> json) {
    final value = json['SocialMedia_Live_id'];
    if (value is! Map<String, dynamic>) return null;
    final createdBy = value['created_by'];
    if (createdBy is! Map<String, dynamic>) return null;
    final id = createdBy['_id'] ?? createdBy['id'];
    if (id is String && id.isNotEmpty) return id;
    return null;
  }

  static int? _parseCreatedBy(Map<String, dynamic> json) {
    final value = json['created_by'];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is Map<String, dynamic>) {
      final uid = value['user_id'];
      if (uid is int) return uid;
      if (uid is String) return int.tryParse(uid);
    }
    return null;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      switch (value.trim().toLowerCase()) {
        case 'true':
        case '1':
        case 'yes':
        case 'read':
          return true;
        case 'false':
        case '0':
        case 'no':
        case 'unread':
        case '':
          return false;
      }
    }
    return false;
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
      pagination = NotificationPaginationModel.fromJson(paginationJson);
    }

    return NotificationResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (item) =>
                    NotificationModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      pagination: pagination,
    );
  }
}
