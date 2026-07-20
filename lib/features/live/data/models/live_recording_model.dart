import '../../domain/entities/live_recording.dart';
import '../../../../core/utils/url_util.dart';

class LiveRecordingModel extends LiveRecording {
  const LiveRecordingModel({
    super.recordingId,
    super.mode = LiveRecordingMode.localHostOnly,
    super.status = LiveRecordingStatus.none,
    super.localFilePath,
    super.playbackUrl,
    super.thumbnailUrl,
    super.duration,
    super.width,
    super.height,
    super.fileSize,
    super.recordedAt,
    super.publishedAt,
    super.failureCode,
    super.failureMessage,
    super.uploadProgress,
  });

  factory LiveRecordingModel.fromJson(Map<String, dynamic> json) {
    return LiveRecordingModel(
      recordingId: json['recordingId']?.toString() ?? json['_id']?.toString(),
      mode: _parseMode(json['mode']?.toString()),
      status: _parseStatus(json['status']?.toString()),
      playbackUrl: UrlUtil.fixDigitalOceanUrl(
        json['playbackUrl'] ??
            json['downloadUrl'] ??
            json['videoUrl'] ??
            json['recordingUrl'],
      ),
      thumbnailUrl: UrlUtil.fixDigitalOceanUrl(
        json['thumbnailUrl'] ?? json['coverImage'],
      ),
      duration: json['durationMs'] != null 
          ? Duration(milliseconds: json['durationMs'] as int) 
          : (json['duration'] != null ? Duration(seconds: json['duration'] as int) : null),
      width: json['width'] as int?,
      height: json['height'] as int?,
      fileSize: json['fileSize'] as int?,
      recordedAt: json['recordedAt'] != null ? DateTime.parse(json['recordedAt']) : null,
      publishedAt: json['publishedAt'] != null ? DateTime.parse(json['publishedAt']) : null,
      failureCode: json['failureCode'],
      failureMessage: json['failureMessage'],
    );
  }

  static LiveRecordingMode _parseMode(String? mode) {
    switch (mode?.toLowerCase()) {
      case 'cloudcomposite': return LiveRecordingMode.cloudComposite;
      case 'cloudindividual': return LiveRecordingMode.cloudIndividual;
      default: return LiveRecordingMode.localHostOnly;
    }
  }

  static LiveRecordingStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'recording': return LiveRecordingStatus.recording;
      case 'finalizing': return LiveRecordingStatus.finalizing;
      case 'ready_for_upload': return LiveRecordingStatus.readyForUpload;
      case 'uploading': return LiveRecordingStatus.uploading;
      case 'processing': return LiveRecordingStatus.processing;
      case 'published': return LiveRecordingStatus.published;
      case 'failed': return LiveRecordingStatus.failed;
      case 'discarded': return LiveRecordingStatus.discarded;
      default: return LiveRecordingStatus.none;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'recordingId': recordingId,
      'mode': mode.name,
      'status': status.name,
      'playbackUrl': playbackUrl,
      'thumbnailUrl': thumbnailUrl,
      'durationMs': duration?.inMilliseconds,
      'width': width,
      'height': height,
      'fileSize': fileSize,
      'recordedAt': recordedAt?.toIso8601String(),
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }
}
