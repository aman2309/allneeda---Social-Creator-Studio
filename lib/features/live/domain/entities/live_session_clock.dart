class LiveSessionClock {
  final DateTime startedAt;
  final DateTime? pausedAt;
  final Duration accumulatedPausedDuration;

  /// The duration provided by the server
  final Duration serverDuration;

  /// The local time when serverDuration was last synchronized
  final DateTime? synchronizedAt;

  final bool isRunning;

  LiveSessionClock({
    required this.startedAt,
    this.pausedAt,
    this.accumulatedPausedDuration = Duration.zero,
    this.serverDuration = Duration.zero,
    this.synchronizedAt,
    this.isRunning = true,
  });

  Duration get currentDuration {
    if (!isRunning) {
      if (pausedAt != null && synchronizedAt != null) {
        // If we are paused, show the duration at the moment of pause
        // or the last synchronized duration if it happened during pause
        return serverDuration;
      }
      return serverDuration;
    }

    if (synchronizedAt != null) {
      final now = DateTime.now();
      final elapsedSinceSync = now.difference(synchronizedAt!);
      return serverDuration + elapsedSinceSync;
    }

    final now = DateTime.now();
    return now.difference(startedAt) - accumulatedPausedDuration;
  }

  LiveSessionClock copyWith({
    DateTime? startedAt,
    DateTime? pausedAt,
    Duration? accumulatedPausedDuration,
    Duration? serverDuration,
    DateTime? synchronizedAt,
    bool? isRunning,
    bool clearPausedAt = false,
  }) {
    return LiveSessionClock(
      startedAt: startedAt ?? this.startedAt,
      pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
      accumulatedPausedDuration:
          accumulatedPausedDuration ?? this.accumulatedPausedDuration,
      serverDuration: serverDuration ?? this.serverDuration,
      synchronizedAt: synchronizedAt ?? this.synchronizedAt,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}
