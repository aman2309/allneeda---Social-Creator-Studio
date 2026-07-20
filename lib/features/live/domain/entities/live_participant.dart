enum LiveParticipantRole { host, coHost, audience }

enum LiveParticipantConnectionState {
  invited,
  accepted,
  connecting,
  connected,
  reconnecting,
  disconnected,
  removed,
  failed,
}

enum LiveParticipantSource { hostLocal, rtc, socket, staticAccepted }

class LiveParticipant {
  final String appUserId;
  final int agoraUid;
  final String liveId;
  final LiveParticipantRole role;
  final int seatIndex;
  final String displayName;
  final String? avatarUrl;
  final bool isLocal;
  final bool isMicrophoneMuted;
  final bool isCameraEnabled;
  final bool isVideoAvailable;
  final bool isAudioAvailable;
  final LiveParticipantConnectionState connectionState;
  final DateTime joinedAt;
  final LiveParticipantSource source;

  const LiveParticipant({
    required this.appUserId,
    required this.agoraUid,
    required this.liveId,
    required this.role,
    required this.seatIndex,
    required this.displayName,
    this.avatarUrl,
    this.isLocal = false,
    this.isMicrophoneMuted = false,
    this.isCameraEnabled = true,
    this.isVideoAvailable = true,
    this.isAudioAvailable = true,
    required this.connectionState,
    required this.joinedAt,
    this.source = LiveParticipantSource.rtc,
  });

  LiveParticipant copyWith({
    String? appUserId,
    int? agoraUid,
    String? liveId,
    LiveParticipantRole? role,
    int? seatIndex,
    String? displayName,
    String? avatarUrl,
    bool? isLocal,
    bool? isMicrophoneMuted,
    bool? isCameraEnabled,
    bool? isVideoAvailable,
    bool? isAudioAvailable,
    LiveParticipantConnectionState? connectionState,
    DateTime? joinedAt,
    LiveParticipantSource? source,
  }) {
    return LiveParticipant(
      appUserId: appUserId ?? this.appUserId,
      agoraUid: agoraUid ?? this.agoraUid,
      liveId: liveId ?? this.liveId,
      role: role ?? this.role,
      seatIndex: seatIndex ?? this.seatIndex,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isLocal: isLocal ?? this.isLocal,
      isMicrophoneMuted: isMicrophoneMuted ?? this.isMicrophoneMuted,
      isCameraEnabled: isCameraEnabled ?? this.isCameraEnabled,
      isVideoAvailable: isVideoAvailable ?? this.isVideoAvailable,
      isAudioAvailable: isAudioAvailable ?? this.isAudioAvailable,
      connectionState: connectionState ?? this.connectionState,
      joinedAt: joinedAt ?? this.joinedAt,
      source: source ?? this.source,
    );
  }
}
