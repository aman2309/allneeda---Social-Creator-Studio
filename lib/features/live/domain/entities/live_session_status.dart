enum LiveSessionStatus {
  preparing,
  starting,
  active,
  paused,
  reconnecting,
  ending,
  ended,
  failed,
  recordingFinalizing,
  recordingUploading,
  recordingProcessing,
  replayPublished,
  recordingFailed,
  discarded,
}

extension LiveSessionStatusExtension on LiveSessionStatus {
  bool get canInteract =>
      this == LiveSessionStatus.active || this == LiveSessionStatus.paused;
  bool get isTerminal =>
      this == LiveSessionStatus.ended ||
      this == LiveSessionStatus.failed ||
      this == LiveSessionStatus.recordingFinalizing ||
      this == LiveSessionStatus.recordingUploading ||
      this == LiveSessionStatus.recordingProcessing ||
      this == LiveSessionStatus.replayPublished ||
      this == LiveSessionStatus.recordingFailed ||
      this == LiveSessionStatus.discarded;
}
