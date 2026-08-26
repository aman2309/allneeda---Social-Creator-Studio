class LiveSessionIdentity {
  final String liveMongoId;
  final int socialMediaLiveId;
  final String channelName;
  final int hostAgoraUid;
  final String? hostAppUserId;

  const LiveSessionIdentity({
    required this.liveMongoId,
    required this.socialMediaLiveId,
    required this.channelName,
    required this.hostAgoraUid,
    this.hostAppUserId,
  });
}
