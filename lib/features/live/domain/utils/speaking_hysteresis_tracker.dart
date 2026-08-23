/// Tracks which Agora UIDs are currently "speaking" from raw per-tick audio
/// volume samples, applying hysteresis so the speaking indicator doesn't
/// flicker between words/breaths: a uid is marked speaking the moment it
/// goes loud, but only cleared after it has stayed quiet for [holdMs].
///
/// Shared by the host (`LiveStreamingService`) and viewer
/// (`LiveViewerRtcController`) Agora integrations, which previously each
/// carried their own copy of this exact algorithm.
class SpeakingHysteresisTracker {
  SpeakingHysteresisTracker({
    this.volumeThreshold = 20,
    this.holdMs = 700,
    this.staleMs = 5000,
  });

  final int volumeThreshold;
  final int holdMs;
  final int staleMs;

  final Set<int> _speakingUids = {};
  final Map<int, int> _lastLoudAtMs = {};

  Set<int> get speakingUids => _speakingUids;

  /// Records a raw volume sample for [uid] at [nowMs]. Call this for every
  /// speaker in an `onAudioVolumeIndication` callback before calling [apply].
  void recordVolume(int uid, int volume, int nowMs) {
    if (volume > volumeThreshold) {
      _lastLoudAtMs[uid] = nowMs;
    }
  }

  /// Applies hysteresis using the samples recorded via [recordVolume].
  /// [onChanged] is invoked once per uid whose speaking state actually
  /// flips, so callers can decide what to do with the transition (forward
  /// it to a provider, aggregate into a single notifyListeners, etc).
  void apply(int nowMs, void Function(int uid, bool isSpeaking) onChanged) {
    final stale = <int>[];
    _lastLoudAtMs.forEach((uid, lastLoudMs) {
      final quietFor = nowMs - lastLoudMs;
      if (quietFor <= holdMs) {
        if (_speakingUids.add(uid)) onChanged(uid, true);
      } else {
        if (_speakingUids.remove(uid)) onChanged(uid, false);
        if (quietFor > staleMs) stale.add(uid);
      }
    });
    for (final uid in stale) {
      _lastLoudAtMs.remove(uid);
    }
  }

  void clear() {
    _speakingUids.clear();
    _lastLoudAtMs.clear();
  }
}
