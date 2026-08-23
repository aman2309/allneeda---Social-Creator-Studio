import 'dart:io';

/// Remote and/or local paths for downloading a finished live session.
class LiveRecordingSource {
  const LiveRecordingSource({
    this.remoteUrl,
    this.localPath,
    this.liveMongoId,
    this.deleteSucceeded = false,
    this.downloadApiSucceeded = false,
  });

  final String? remoteUrl;
  final String? localPath;

  /// Mongo _id used with SocialMedia_Live/download after DELETE.
  final String? liveMongoId;

  /// Whether DELETE /SocialMedia_Live/delete succeeded.
  final bool deleteSucceeded;

  /// Whether GET /SocialMedia_Live/download returned success.
  final bool downloadApiSucceeded;

  bool get hasSource {
    if (localPath != null && localPath!.isNotEmpty) {
      if (File(localPath!).existsSync()) return true;
    }
    return remoteUrl != null && remoteUrl!.isNotEmpty;
  }

  /// End + download APIs completed, or a local recording exists.
  bool get isDownloadReady =>
      hasSource || (deleteSucceeded && downloadApiSucceeded);
}
