class TemplateModel {
  final int templateId;
  final String name;
  final int clipsCount;
  final double clipDuration;
  final String previewImage;
  final int videoCount;
  final String effectName;
  final String effectImage;
  final String songTitle;
  final String songAlbumArtAsset;
  final String songAlbumOverlayAsset;
  final String? songTrackId;
  final List userIds;

  TemplateModel({
    required this.templateId,
    required this.name,
    required this.clipsCount,
    required this.clipDuration,
    required this.previewImage,
    required this.videoCount,
    required this.effectName,
    required this.effectImage,
    required this.songTitle,
    required this.songAlbumArtAsset,
    required this.songAlbumOverlayAsset,
    this.songTrackId,
    required this.userIds,
  });

  bool get isSaved => userIds.isNotEmpty;

  factory TemplateModel.fromJson(Map<String, dynamic> json) {
    return TemplateModel(
      templateId: json['template_id'],
      name: json['name'] ?? '',
      clipsCount: json['clipsCount'] ?? 0,
      clipDuration: (json['clipDuration'] ?? 0).toDouble(),
      previewImage: json['previewImage'] ?? '',
      videoCount: json['videoCount'] ?? 0,
      effectName: json['effectName'] ?? '',
      effectImage: json['effectImage'] ?? '',
      songTitle: json['songTitle'] ?? '',
      songAlbumArtAsset: json['songAlbumArtAsset'] ?? '',
      songAlbumOverlayAsset: json['songAlbumOverlayAsset'] ?? '',
      songTrackId: json['songTrackId'],
      userIds: json['user_id'] ?? [],
    );
  }
}
