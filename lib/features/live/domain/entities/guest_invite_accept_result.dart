class GuestInviteAcceptResult {
  const GuestInviteAcceptResult({
    required this.token,
    required this.uid,
    required this.channelName,
    required this.appId,
    required this.seatIndex,
  });

  final String token;
  final int uid;
  final String channelName;
  final String appId;
  final int seatIndex;

  factory GuestInviteAcceptResult.fromJson(Map<String, dynamic> json) {
    int parseInt(Object? value) =>
        value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;

    return GuestInviteAcceptResult(
      token: json['token']?.toString() ?? '',
      uid: parseInt(json['uid']),
      channelName: json['channelName']?.toString() ?? '',
      appId: json['appId']?.toString() ?? '',
      seatIndex: parseInt(json['seatIndex']),
    );
  }
}
