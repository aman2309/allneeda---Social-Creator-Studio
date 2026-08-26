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
      duration: _parseDuration(json['durationMs'], json['duration']),
      width: _parseInt(json['width']),
      height: _parseInt(json['height']),
      fileSize: _parseInt(json['fileSize']),
      recordedAt: DateTime.tryParse(json['recordedAt']?.toString() ?? ''),
      publishedAt: DateTime.tryParse(json['publishedAt']?.toString() ?? ''),
      failureCode: json['failureCode'],
      failureMessage: json['failureMessage'],
    );
  }

  static int? _parseInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static Duration? _parseDuration(dynamic durationMs, dynamic duration) {
    final milliseconds = _parseInt(durationMs);
    if (milliseconds != null) {
      return Duration(milliseconds: milliseconds);
    }

    final seconds = _parseInt(duration);
    if (seconds != null) return Duration(seconds: seconds);

    final text = duration?.toString().trim();
    if (text == null || text.isEmpty) return null;
    final parts = text.split(RegExp(r'[:.]'));
    if (parts.length != 3) return null;
    final hours = int.tryParse(parts[0]);
    final minutes = int.tryParse(parts[1]);
    final remainingSeconds = int.tryParse(parts[2]);
    if (hours == null || minutes == null || remainingSeconds == null) {
      return null;
    }
    return Duration(hours: hours, minutes: minutes, seconds: remainingSeconds);
  }

  static LiveRecordingMode _parseMode(String? mode) {
    switch (mode?.toLowerCase()) {
      case 'cloudcomposite':
        return LiveRecordingMode.cloudComposite;
      case 'cloudindividual':
        return LiveRecordingMode.cloudIndividual;
      default:
        return LiveRecordingMode.localHostOnly;
    }
  }

  static LiveRecordingStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'recording':
        return LiveRecordingStatus.recording;
      case 'finalizing':
        return LiveRecordingStatus.finalizing;
      case 'ready_for_upload':
        return LiveRecordingStatus.readyForUpload;
      case 'uploading':
        return LiveRecordingStatus.uploading;
      case 'processing':
        return LiveRecordingStatus.processing;
      case 'published':
        return LiveRecordingStatus.published;
      case 'failed':
        return LiveRecordingStatus.failed;
      case 'discarded':
        return LiveRecordingStatus.discarded;
      default:
        return LiveRecordingStatus.none;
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
