import 'package:mr_amani_customer_app/features/live/data/models/live_stats_model.dart';

class LiveSocketAck {
  final bool success;
  final String message;
  final String? code;
  final Map<String, dynamic>? data;

  LiveSocketAck({
    required this.success,
    required this.message,
    this.code,
    this.data,
  });

  String? get liveId => data?['liveId']?.toString();
  int? get socialMediaLiveId => _asInt(data?['socialMediaLiveId']);
  String? get status => data?['status']?.toString();
  int? get version => _asInt(data?['version']);

  factory LiveSocketAck.fromJson(dynamic json) {
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      return LiveSocketAck(
        success: map['success'] ?? false,
        message: map['message'] ?? '',
        code: map['code']?.toString(),
        data: map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : null,
      );
    }
    return LiveSocketAck(success: false, message: 'Invalid response');
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '');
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
    final comment = (json['comment'] is Map)
        ? json['comment'] as Map<String, dynamic>
        : {};
    final commenter = (json['commenter'] is Map)
        ? json['commenter'] as Map<String, dynamic>
        : {};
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
  final int? socialMediaLiveId;
  final String status;
  final String? endedBy;
  final DateTime? endedAt;
  final String? duration;
  final int? version;
  final Map<String, dynamic>? recording;

  LiveEndedEvent({
    required this.liveId,
    this.socialMediaLiveId,
    this.status = 'ended',
    this.endedBy,
    this.endedAt,
    this.duration,
    this.version,
    this.recording,
  });

  factory LiveEndedEvent.fromJson(Map<String, dynamic> json) {
    return LiveEndedEvent(
      liveId: json['liveId']?.toString() ?? '',
      socialMediaLiveId: _asInt(json['socialMediaLiveId']),
      status: json['status']?.toString() ?? 'ended',
      endedBy: json['endedBy']?.toString(),
      endedAt: DateTime.tryParse(json['endedAt']?.toString() ?? ''),
      duration: json['duration']?.toString(),
      version: _asInt(json['version']),
      recording: json['recording'] is Map
          ? Map<String, dynamic>.from(json['recording'] as Map)
          : null,
    );
  }
}

class LiveStateChangedEvent {
  final String liveId;
  final int? socialMediaLiveId;
  final String status; // 'active' or 'paused'
  final String? changedBy;
  final DateTime? pausedAt;
  final DateTime? resumedAt;
  final int? version;
  final String? duration; // authoritative duration HH:mm:ss

  LiveStateChangedEvent({
    required this.liveId,
    this.socialMediaLiveId,
    required this.status,
    this.changedBy,
    this.pausedAt,
    this.resumedAt,
    this.version,
    this.duration,
  });

  factory LiveStateChangedEvent.fromJson(Map<String, dynamic> json) {
    final socialMediaLiveId = _asInt(json['socialMediaLiveId']);
    return LiveStateChangedEvent(
      liveId:
          json['liveId']?.toString() ??
          json['id']?.toString() ??
          socialMediaLiveId?.toString() ??
          '',
      socialMediaLiveId: socialMediaLiveId,
      status: json['status']?.toString().toLowerCase() ?? 'active',
      changedBy: json['changedBy']?.toString(),
      pausedAt: json['pausedAt'] != null
          ? DateTime.tryParse(json['pausedAt'])
          : null,
      resumedAt: json['resumedAt'] != null
          ? DateTime.tryParse(json['resumedAt'])
          : null,
      version: json['version'],
      duration: json['duration']?.toString(),
    );
  }
}

class LiveSessionSnapshotEvent {
  final String liveId;
  final int? socialMediaLiveId;
  final String status;
  final String duration;
  final DateTime startedAt;
  final DateTime? pausedAt;
  final DateTime? endedAt;
  final int version;
  final List<LiveCoHostJoinedEvent> participants;

  LiveSessionSnapshotEvent({
    required this.liveId,
    this.socialMediaLiveId,
    required this.status,
    required this.duration,
    required this.startedAt,
    this.pausedAt,
    this.endedAt,
    required this.version,
    required this.participants,
  });

  factory LiveSessionSnapshotEvent.fromJson(Map<String, dynamic> json) {
    return LiveSessionSnapshotEvent(
      liveId: json['liveId']?.toString() ?? '',
      socialMediaLiveId: _asInt(json['socialMediaLiveId']),
      status: json['status']?.toString() ?? 'active',
      duration: json['duration']?.toString() ?? '00:00:00',
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'])
          : DateTime.now(),
      pausedAt: json['pausedAt'] != null
          ? DateTime.tryParse(json['pausedAt'])
          : null,
      endedAt: json['endedAt'] != null
          ? DateTime.tryParse(json['endedAt'])
          : null,
      version: _asInt(json['version']) ?? 0,
      participants: (json['participants'] as List? ?? [])
          .where((e) => e is Map && e['role']?.toString() != 'viewer')
          .map((e) {
            final participant = Map<String, dynamic>.from(e as Map);
            participant['liveId'] ??= json['liveId'];
            return LiveCoHostJoinedEvent.fromJson(participant);
          })
          .toList(),
    );
  }
}

class LiveGuestRequestEvent {
  final String liveId;
  final String userId;
  final String firstName;
  final String lastName;
  final String? userImage;

  LiveGuestRequestEvent({
    required this.liveId,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.userImage,
  });

  factory LiveGuestRequestEvent.fromJson(Map<String, dynamic> json) {
    return LiveGuestRequestEvent(
      liveId: json['liveId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userImage: json['user_image'],
    );
  }
}

class LiveGuestAcceptedEvent {
  final String liveId;
  final int socialMediaLiveId;
  final String userId;
  final int seatIndex;
  final int agoraUid;
  final String? channelName;
  final String? appId;
  final String? token;
  final String? acceptedBy;
  final DateTime? acceptedAt;
  final int? version;

  LiveGuestAcceptedEvent({
    required this.liveId,
    required this.socialMediaLiveId,
    required this.userId,
    required this.seatIndex,
    required this.agoraUid,
    this.channelName,
    this.appId,
    this.token,
    this.acceptedBy,
    this.acceptedAt,
    this.version,
  });

  factory LiveGuestAcceptedEvent.fromJson(Map<String, dynamic> json) {
    return LiveGuestAcceptedEvent(
      liveId: json['liveId']?.toString() ?? '',
      socialMediaLiveId: _asInt(json['socialMediaLiveId']) ?? 0,
      userId: json['userId']?.toString() ?? '',
      seatIndex: json['seatIndex'] ?? 0,
      agoraUid: json['agoraUid'] ?? 0,
      channelName: json['channelName'],
      appId: json['appId'],
      token: json['token'],
      acceptedBy: json['acceptedBy']?.toString(),
      acceptedAt: DateTime.tryParse(json['acceptedAt']?.toString() ?? ''),
      version: _asInt(json['version']),
    );
  }
}

class LiveGuestRejectedEvent {
  final String liveId;
  final String userId;
  final String? reason;

  LiveGuestRejectedEvent({
    required this.liveId,
    required this.userId,
    this.reason,
  });

  factory LiveGuestRejectedEvent.fromJson(Map<String, dynamic> json) {
    return LiveGuestRejectedEvent(
      liveId: json['liveId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      reason: json['reason'],
    );
  }
}

class LiveCoHostJoinedEvent {
  final String liveId;
  final String userId;
  final int agoraUid;
  final int seatIndex;
  final String role;
  final String firstName;
  final String lastName;
  final String? userImage;
  final bool microphoneMuted;
  final bool cameraEnabled;

  LiveCoHostJoinedEvent({
    required this.liveId,
    required this.userId,
    required this.agoraUid,
    required this.seatIndex,
    required this.role,
    required this.firstName,
    required this.lastName,
    this.userImage,
    required this.microphoneMuted,
    required this.cameraEnabled,
  });

  factory LiveCoHostJoinedEvent.fromJson(Map<String, dynamic> json) {
    return LiveCoHostJoinedEvent(
      liveId: json['liveId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      agoraUid: json['agoraUid'] ?? 0,
      seatIndex: json['seatIndex'] ?? 0,
      role: json['role'] ?? 'coHost',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userImage: json['userImage'] ?? json['user_image'],
      microphoneMuted: json['microphoneMuted'] ?? false,
      cameraEnabled: json['cameraEnabled'] ?? true,
    );
  }
}

class LiveCoHostMediaStateEvent {
  final String liveId;
  final String userId;
  final bool? microphoneMuted;
  final bool? cameraEnabled;

  LiveCoHostMediaStateEvent({
    required this.liveId,
    required this.userId,
    this.microphoneMuted,
    this.cameraEnabled,
  });

  factory LiveCoHostMediaStateEvent.fromJson(Map<String, dynamic> json) {
    return LiveCoHostMediaStateEvent(
      liveId: json['liveId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      microphoneMuted: json['microphoneMuted'],
      cameraEnabled: json['cameraEnabled'],
    );
  }
}

enum LiveSocketConnectionState { disconnected, connecting, connected, error }
