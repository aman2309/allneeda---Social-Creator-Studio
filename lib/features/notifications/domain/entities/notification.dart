import 'package:equatable/equatable.dart';

/// Notification entity
class Notification extends Equatable {
  const Notification({
    required this.id,
    required this.notificationTypeId,
    required this.userId,
    required this.mainUserId,
    required this.notification,
    required this.routes,
    required this.isRead,
    required this.status,
    this.createdBy,
    this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.notificationId,
    this.friendRequestId,
    this.socialMediaLiveId,
    this.realPostId,
    this.reelMongoId,
    this.senderUserId,
    this.liveHostUserId,
    this.liveHostMongoUserId,
  });

  final String id;
  final int notificationTypeId;
  final String userId;
  final int mainUserId;
  final String notification;
  final String routes;
  final bool isRead;
  final bool status;
  final int? createdBy;
  final int? updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int notificationId;
  final String? friendRequestId;
  final String? socialMediaLiveId;
  final int? realPostId;
  /// Mongo `_id` of the reel/post when API sends `Reel_id` without `Real_Post_id`.
  final String? reelMongoId;
  /// Numeric user id of the actor (liker, sharer, commenter).
  final int? senderUserId;
  /// Live host numeric user id when [SocialMedia_Live_id] is populated.
  final int? liveHostUserId;
  /// Live host Mongo user id when [SocialMedia_Live_id] is populated.
  final String? liveHostMongoUserId;

  /// True when this notification is for a live invitation (has SocialMedia_Live_id).
  bool get isLiveNotification =>
      socialMediaLiveId != null && socialMediaLiveId!.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        notificationTypeId,
        userId,
        mainUserId,
        notification,
        routes,
        isRead,
        status,
        createdBy,
        updatedBy,
        createdAt,
        updatedAt,
        notificationId,
        friendRequestId,
        socialMediaLiveId,
        realPostId,
        reelMongoId,
        senderUserId,
        liveHostUserId,
        liveHostMongoUserId,
      ];
}
