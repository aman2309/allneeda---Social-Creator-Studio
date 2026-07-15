import 'package:mr_amani_customer_app/features/live/data/models/live_stats_model.dart';

class LiveSocketAck {
  final bool success;
  final String message;

  LiveSocketAck({required this.success, required this.message});

  factory LiveSocketAck.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return LiveSocketAck(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
      );
    }
    return LiveSocketAck(success: false, message: 'Invalid response');
  }
}

class LiveStatsEvent {
  final int viewerCount;
  final String duration;
  final GiftGoalModel? giftGoal;

  LiveStatsEvent({
    required this.viewerCount,
    required this.duration,
    this.giftGoal,
  });

  factory LiveStatsEvent.fromJson(Map<String, dynamic> json) {
    return LiveStatsEvent(
      viewerCount: json['viewerCount'] ?? 0,
      duration: json['duration'] ?? '00:00:00',
      giftGoal: json['giftGoal'] != null
          ? GiftGoalModel.fromJson(json['giftGoal'])
          : null,
    );
  }
}

class LiveViewerEvent {
  final String userId;
  final String firstName;
  final String lastName;
  final String? userImage;

  LiveViewerEvent({
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.userImage,
  });

  factory LiveViewerEvent.fromJson(Map<String, dynamic> json) {
    return LiveViewerEvent(
      userId: json['userId']?.toString() ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userImage: json['user_image'],
    );
  }
}

class LiveCommentEvent {
  final int commentId;
  final String commentText;
  final String userId;
  final String firstName;
  final String lastName;
  final String? userImage;

  LiveCommentEvent({
    required this.commentId,
    required this.commentText,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.userImage,
  });

  factory LiveCommentEvent.fromJson(Map<String, dynamic> json) {
    final comment = (json['comment'] is Map) ? json['comment'] as Map<String, dynamic> : {};
    final commenter = (json['commenter'] is Map) ? json['commenter'] as Map<String, dynamic> : {};
    return LiveCommentEvent(
      commentId: comment['SocialMedia_Live_Comment_id'] ?? 0,
      commentText: comment['commentText'] ?? '',
      userId: commenter['userId']?.toString() ?? '',
      firstName: commenter['firstName'] ?? '',
      lastName: commenter['lastName'] ?? '',
      userImage: commenter['user_image']?.toString(),
    );
  }
}

class LiveLikeEvent {
  final int likeId;
  final String userId;
  final String firstName;
  final String lastName;
  final String? userImage;

  LiveLikeEvent({
    required this.likeId,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.userImage,
  });

  factory LiveLikeEvent.fromJson(Map<String, dynamic> json) {
    return LiveLikeEvent(
      likeId: json['likeId'] ?? 0,
      userId: json['userId']?.toString() ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userImage: json['user_image'],
    );
  }
}

class LiveGiftEvent {
  final String? transactionId;
  final String senderId;
  final String senderName;
  final String giftName;
  final String emoji;
  final int quantity;
  final int totalCoins;
  final Map<String, dynamic>? goalProgress;

  LiveGiftEvent({
    this.transactionId,
    required this.senderId,
    required this.senderName,
    required this.giftName,
    required this.emoji,
    required this.quantity,
    required this.totalCoins,
    this.goalProgress,
  });

  factory LiveGiftEvent.fromJson(Map<String, dynamic> json) {
    return LiveGiftEvent(
      transactionId: json['transactionId']?.toString(),
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName'] ?? '',
      giftName: json['giftName'] ?? '',
      emoji: json['emoji'] ?? '',
      quantity: json['quantity'] ?? 0,
      totalCoins: json['totalCoins'] ?? 0,
      goalProgress: json['goalProgress'],
    );
  }
}

class LiveViewerMutedEvent {
  final String userId;
  final bool isMuted;

  LiveViewerMutedEvent({required this.userId, required this.isMuted});

  factory LiveViewerMutedEvent.fromJson(Map<String, dynamic> json) {
    return LiveViewerMutedEvent(
      userId: json['userId']?.toString() ?? '',
      isMuted: json['isMuted'] ?? false,
    );
  }
}

class LiveEndedEvent {
  final String liveId;
  final String? endedBy;

  LiveEndedEvent({required this.liveId, this.endedBy});

  factory LiveEndedEvent.fromJson(Map<String, dynamic> json) {
    return LiveEndedEvent(
      liveId: json['liveId']?.toString() ?? '',
      endedBy: json['endedBy']?.toString(),
    );
  }
}

enum LiveSocketConnectionState {
  disconnected,
  connecting,
  connected,
  error,
}
