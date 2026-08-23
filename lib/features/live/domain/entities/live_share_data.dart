class LiveShareData {
  final String shareLink;
  final String deepLink;
  final String shareTitle;
  final String shareMessage;
  final int shareCount;

  LiveShareData({
    required this.shareLink,
    required this.deepLink,
    required this.shareTitle,
    required this.shareMessage,
    required this.shareCount,
  });

  factory LiveShareData.fromJson(Map<String, dynamic> json) {
    return LiveShareData(
      shareLink: json['shareLink'] ?? '',
      deepLink: json['deepLink'] ?? '',
      shareTitle: json['shareTitle'] ?? '',
      shareMessage: json['shareMessage'] ?? '',
      shareCount: json['shareCount'] ?? 0,
    );
  }
}
