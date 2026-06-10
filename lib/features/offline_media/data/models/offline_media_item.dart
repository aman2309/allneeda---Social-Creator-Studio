/// Model for media saved for offline viewing.
/// Stored locally in app documents directory.
class OfflineMediaItem {
  const OfflineMediaItem({
    required this.id,
    required this.realPostId,
    required this.mediaType,
    required this.localPath,
    required this.thumbnailUrl,
    required this.title,
    required this.creatorName,
    required this.viewCount,
    required this.savedAt,
    this.durationSeconds,
  });

  final String id;
  final int realPostId;
  final OfflineMediaType mediaType;
  final String localPath;
  final String thumbnailUrl;
  final String title;
  final String creatorName;
  final int viewCount;
  final DateTime savedAt;
  final int? durationSeconds;

  factory OfflineMediaItem.fromJson(Map<String, dynamic> json) {
    return OfflineMediaItem(
      id: json['id'] as String,
      realPostId: json['realPostId'] as int,
      mediaType: OfflineMediaType.values.firstWhere(
        (e) => e.name == json['mediaType'],
        orElse: () => OfflineMediaType.video,
      ),
      localPath: json['localPath'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
      title: json['title'] as String? ?? '',
      creatorName: json['creatorName'] as String? ?? '',
      viewCount: json['viewCount'] as int? ?? 0,
      savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ??
          DateTime.now(),
      durationSeconds: json['durationSeconds'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'realPostId': realPostId,
      'mediaType': mediaType.name,
      'localPath': localPath,
      'thumbnailUrl': thumbnailUrl,
      'title': title,
      'creatorName': creatorName,
      'viewCount': viewCount,
      'savedAt': savedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
    };
  }

  OfflineMediaItem copyWith({
    String? id,
    int? realPostId,
    OfflineMediaType? mediaType,
    String? localPath,
    String? thumbnailUrl,
    String? title,
    String? creatorName,
    int? viewCount,
    DateTime? savedAt,
    int? durationSeconds,
  }) {
    return OfflineMediaItem(
      id: id ?? this.id,
      realPostId: realPostId ?? this.realPostId,
      mediaType: mediaType ?? this.mediaType,
      localPath: localPath ?? this.localPath,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      title: title ?? this.title,
      creatorName: creatorName ?? this.creatorName,
      viewCount: viewCount ?? this.viewCount,
      savedAt: savedAt ?? this.savedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }
}

enum OfflineMediaType {
  video,
  image,
}
