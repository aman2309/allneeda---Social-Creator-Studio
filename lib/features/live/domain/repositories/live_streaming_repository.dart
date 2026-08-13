import 'package:flutter/foundation.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../entities/live_recording_source.dart';
import '../entities/live_background_effect.dart';
import '../entities/social_media_live.dart';

abstract class LiveStreamingRepository extends ChangeNotifier {
  bool get isStreaming;
  bool get isInitialized;
  bool get isChannelJoined;
  int get audienceCount;
  List<int> get remoteUids;
  String? get currentChannelName;
  String? get currentLiveMongoId;
  int? get currentLiveId;
  RtcEngine? get engine;
  String? get antMediaStreamId;
  String? get antMediaRoomId;
  String? get localRecordingPath;
  bool get isLocalRecording;
  bool get isMusicPlaying;
  bool get isMusicPaused;
  String? get currentMusicPath;
  int get musicVolume;
  Set<int> get speakingUids;
  LiveBackgroundEffectSelection get currentBackgroundEffect;

  Future<void> initialize();
  Future<bool> startStreaming({
    required String liveSubject,
    String liveDescription = 'Live streaming session',
    bool isAudioOnly = false,
    String? profilePic,
    bool audience18Plus = false,
    bool captionsEnabled = false,
    bool allowGifts = true,
    bool useFrontCamera = false,
    String privacy = 'everyone',
  });
  Future<void> stopStreaming();
  Future<void> stopLocalRecording();
  Future<String?> stopAndUploadRecording();
  Future<SocialMediaLive?> terminateLiveSession();
  Future<void> switchCamera();
  Future<void> toggleMute(bool mute);
  Future<void> setNoiseSuppression(bool enabled);
  Future<void> reset();
  void startAudienceCountPolling();
  void stopAudienceCountPolling();

  Future<bool> startBackgroundMusic(String url);
  Future<bool> stopBackgroundMusic();
  Future<bool> pauseBackgroundMusic();
  Future<bool> resumeBackgroundMusic();
  Future<void> adjustMusicVolume(int volume);

  Future<void> startRtmpPush({
    required String rtmpUrl,
    required String streamKey,
  });
  Future<void> stopRtmpPush({
    required String rtmpUrl,
    required String streamKey,
  });

  Future<bool> joinAsCohost(String liveMongoId, String userId);
  Future<bool> rejectLiveInvitation(String liveMongoId, String userId);
  Future<void> restartPreview();

  Future<LiveRecordingSource> finalizeHostLiveEnd({
    String? antMediaStreamId,
    bool pollUntilReady = true,
  });

  Future<LiveRecordingSource> resolveRecordingForDownload({
    String? antMediaStreamId,
    bool pollUntilReady = true,
  });

  Future<String?> fetchLiveDownloadUrl(
    String mongoId, {
    bool pollUntilReady = true,
    int maxAttempts = 10,
    Duration retryDelay = const Duration(seconds: 2),
  });

  Future<void> ensureVideoPreview({bool useFrontCamera = false});
  Future<void> stopLocalRecordingForDownload();
  Future<bool> saveRecordingToGallery(String filePath);
  void clearRecordingCache();
  Future<void> tearDownLiveRtcMedia();

  Future<bool> setBackgroundEffect(LiveBackgroundEffectSelection selection);
}
