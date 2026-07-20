import 'package:equatable/equatable.dart';

enum LiveContentType {
  activeLive,
  recordedReplay,
}

enum LiveRecordingMode {
  localHostOnly,
  cloudComposite,
  cloudIndividual,
}

enum LiveRecordingStatus {
  none,
  recording,
  finalizing,
  readyForUpload,
  uploading,
  processing,
  published,
  failed,
  discarded,
}

enum LiveRecordingFailureReason {
  recorderFailedToStart,
  finalizationTimeout,
  fileMissing,
  fileEmpty,
  cloudRecordingUnavailable,
  uploadFailed,
  unknown,
}

sealed class LiveRecordingFinalizeResult {}

class LocalRecordingReady extends LiveRecordingFinalizeResult {
  final String filePath;
  final int fileSizeBytes;
  final Duration duration;
  final String mimeType;

  LocalRecordingReady({
    required this.filePath,
    required this.fileSizeBytes,
    required this.duration,
    this.mimeType = 'video/mp4',
  });
}

class CloudRecordingReady extends LiveRecordingFinalizeResult {
  final String recordingId;
  CloudRecordingReady({required this.recordingId});
}

class LiveRecordingUnavailable extends LiveRecordingFinalizeResult {
  final LiveRecordingFailureReason reason;
  final String userMessage;
  final bool canRetry;

  LiveRecordingUnavailable({
    required this.reason,
    required this.userMessage,
    this.canRetry = false,
  });
}

class LiveRecording extends Equatable {
  final String? recordingId;
  final LiveRecordingMode mode;
  final LiveRecordingStatus status;
  final String? localFilePath;
  final String? playbackUrl;
  final String? thumbnailUrl;
  final Duration? duration;
  final int? width;
  final int? height;
  final int? fileSize;
  final DateTime? recordedAt;
  final DateTime? publishedAt;
  final String? failureCode;
  final String? failureMessage;
  final double? uploadProgress;

  const LiveRecording({
    this.recordingId,
    this.mode = LiveRecordingMode.localHostOnly,
    this.status = LiveRecordingStatus.none,
    this.localFilePath,
    this.playbackUrl,
    this.thumbnailUrl,
    this.duration,
    this.width,
    this.height,
    this.fileSize,
    this.recordedAt,
    this.publishedAt,
    this.failureCode,
    this.failureMessage,
    this.uploadProgress,
  });

  bool get isPublished => status == LiveRecordingStatus.published && playbackUrl != null;
  bool get isProcessing => status == LiveRecordingStatus.processing || status == LiveRecordingStatus.uploading;

  LiveRecording copyWith({
    String? recordingId,
    LiveRecordingMode? mode,
    LiveRecordingStatus? status,
    String? localFilePath,
    String? playbackUrl,
    String? thumbnailUrl,
    Duration? duration,
    int? width,
    int? height,
    int? fileSize,
    DateTime? recordedAt,
    DateTime? publishedAt,
    String? failureCode,
    String? failureMessage,
    double? uploadProgress,
  }) {
    return LiveRecording(
      recordingId: recordingId ?? this.recordingId,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      localFilePath: localFilePath ?? this.localFilePath,
      playbackUrl: playbackUrl ?? this.playbackUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      duration: duration ?? this.duration,
      width: width ?? this.width,
      height: height ?? this.height,
      fileSize: fileSize ?? this.fileSize,
      recordedAt: recordedAt ?? this.recordedAt,
      publishedAt: publishedAt ?? this.publishedAt,
      failureCode: failureCode ?? this.failureCode,
      failureMessage: failureMessage ?? this.failureMessage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }

  @override
  List<Object?> get props => [
        recordingId,
        mode,
        status,
        localFilePath,
        playbackUrl,
        thumbnailUrl,
        duration,
        width,
        height,
        fileSize,
        recordedAt,
        publishedAt,
        failureCode,
        failureMessage,
        uploadProgress,
      ];
}
