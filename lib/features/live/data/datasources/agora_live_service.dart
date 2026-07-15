import 'dart:async';
import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/repositories/live_streaming_repository.dart';
import '../../domain/entities/live_recording_source.dart';

/// Service for managing live streaming with Agora
class LiveStreamingService extends LiveStreamingRepository {
  static final LiveStreamingService instance = LiveStreamingService._();
  LiveStreamingService._();

  RtcEngine? _engine;
  bool _isStreaming = false;
  bool _isInitialized = false;
  bool _isChannelJoined = false;
  int? _localUid;
  String? _currentChannelName;
  String? _mediaPushTaskId;
  int? _currentLiveId;

  /// MongoDB _id for API calls (addUser, delete, getById expect Mongo ObjectId)
  String? _currentLiveMongoId;

  /// Preserved after DELETE for SocialMedia_Live/download.
  String? _pendingDownloadMongoId;

  bool _lastDeleteLiveSucceeded = false;

  int _audienceCount = 0;
  Timer? _audienceCountTimer;

  final Dio _dio = ApiClient.instance;

  /// Completer to track when channel join is complete
  Completer<bool>? _joinChannelCompleter;

  /// Completer to track when leaveChannel completes
  Completer<void>? _leaveChannelCompleter;

  /// Guards against overlapping joinChannel calls
  bool _isJoiningChannel = false;

  /// True when video is enabled and camera preview is running (video mode only).
  bool _videoSetupDone = false;

  /// True when we joined as cohost (audio-only). Used by SocialCreatePage cohost UI.
  bool _isCohostAudioOnly = true;

  /// Remote broadcaster UIDs that have joined the channel (for multi-host layout).
  final Set<int> _remoteUids = {};

  /// Ant Media conference room ID for multi-host streaming.
  String? _currentAntMediaRoomId;

  /// Ant Media stream ID for the current user's publish stream.
  String? _currentAntMediaStreamId;

  /// True when joined as co-host via Ant Media conference (not Agora).
  bool _isAntMediaCohost = false;

  /// Local Agora media-recorder output path (video lives only).
  String? _localRecordingPath;

  bool _isLocalRecording = false;

  MediaRecorder? _mediaRecorder;

  // Agora App ID
  static const String agoraAppId = '1c6504cd50c3409abd842038110c344c';

  @override
  bool get isStreaming => _isStreaming;
  @override
  bool get isInitialized => _isInitialized;
  @override
  bool get isChannelJoined => _isChannelJoined;
  @override
  String? get localRecordingPath => _localRecordingPath;
  @override
  bool get isLocalRecording => _isLocalRecording;

  @override
  RtcEngine? get engine => _engine;

  /// Audience count: Agora does NOT fire onUserJoined for audience role, only
  /// for broadcasters. So we use API-polled _audienceCount. Backend must
  /// increment when viewers join (e.g. on generateAccessToken or addUser).
  @override
  int get audienceCount => _audienceCount;
  @override
  int? get currentLiveId => _currentLiveId;

  /// MongoDB _id - use for addUser/delete/getById API path params
  @override
  String? get currentLiveMongoId => _currentLiveMongoId;
  @override
  String? get currentChannelName => _currentChannelName;
  @override
  List<int> get remoteUids => _remoteUids.toList()..sort();

  /// True when we joined as cohost in audio-only mode.
  bool get isCohostAudioOnly => _isCohostAudioOnly;

  /// Ant Media room ID for the current conference session.
  @override
  String? get antMediaRoomId => _currentAntMediaRoomId;

  /// Ant Media stream ID for the current publish stream.
  @override
  String? get antMediaStreamId => _currentAntMediaStreamId;

  /// True when joined as co-host via Ant Media conference.
  bool get isAntMediaCohost => _isAntMediaCohost;

  /// Initialize Agora engine (minimal: no video, no camera).
  /// For video preview/streaming call [ensureVideoPreview] after this.
  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _engine = createAgoraRtcEngine();

      await _engine!.initialize(
        RtcEngineContext(
          appId: agoraAppId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );

      // Ensure audio is enabled for both host and co-hosts
      await _engine!.enableAudio();

      await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      // Register event handler for channel and RTMP streaming status
      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            debugPrint('LiveStreamingService: Channel joined successfully');
            debugPrint('  - Channel: ${connection.channelId}');
            debugPrint('  - Local UID: ${connection.localUid}');
            debugPrint('  - Elapsed: ${elapsed}ms');

            _isChannelJoined = true;
            _localUid = connection.localUid;

            // Complete the join channel completer if waiting
            if (_joinChannelCompleter != null &&
                !_joinChannelCompleter!.isCompleted) {
              _joinChannelCompleter!.complete(true);
            }

            notifyListeners();
          },
          onError: (err, msg) {
            debugPrint('LiveStreamingService: Agora error occurred');
            debugPrint('  - Error code: $err');
            debugPrint('  - Error message: $msg');

            // If join channel failed, complete with false
            if (_joinChannelCompleter != null &&
                !_joinChannelCompleter!.isCompleted) {
              debugPrint(
                'LiveStreamingService: Completing join with false due to error',
              );
              _joinChannelCompleter!.complete(false);
            }
          },
          onRtmpStreamingStateChanged: (url, state, errCode) {
            debugPrint('LiveStreamingService: RTMP state changed');
            debugPrint('  - URL: $url');
            debugPrint('  - State: $state');
            debugPrint('  - Error code: $errCode');

            if (state == RtmpStreamPublishState.rtmpStreamPublishStateRunning) {
              debugPrint('LiveStreamingService: RTMP stream is now running');
            } else if (state ==
                RtmpStreamPublishState.rtmpStreamPublishStateFailure) {
              debugPrint(
                'LiveStreamingService: RTMP stream failed with error: $errCode',
              );
            }
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            debugPrint(
              'LiveStreamingService: Remote user joined - uid=$remoteUid',
            );
            _remoteUids.add(remoteUid);
            notifyListeners();
          },
          onUserOffline: (connection, remoteUid, reason) {
            debugPrint(
              'LiveStreamingService: Remote user offline - uid=$remoteUid, reason=$reason',
            );
            _remoteUids.remove(remoteUid);
            notifyListeners();
          },
          onLeaveChannel: (connection, stats) {
            debugPrint(
              'LiveStreamingService: Left channel ${connection.channelId}',
            );
            _isChannelJoined = false;
            _localUid = null;
            _completeLeaveChannelCompleter();
            notifyListeners();
          },
          onConnectionStateChanged: (connection, state, reason) {
            debugPrint(
              'LiveStreamingService: Connection state=$state, reason=$reason',
            );
            if (state == ConnectionStateType.connectionStateDisconnected) {
              _isChannelJoined = false;
              _localUid = null;
              _completeLeaveChannelCompleter();
            } else if (state == ConnectionStateType.connectionStateConnected) {
              _isChannelJoined = true;
            }
          },
        ),
      );

      _isInitialized = true;
      notifyListeners();
      debugPrint('LiveStreamingService: Agora initialized (minimal, no video)');
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to initialize Agora - $e');
      rethrow;
    }
  }

  /// Enable video and start camera preview. Call this when showing Live with Video
  /// UI or before starting a video stream. No-op if video is already set up.
  @override
  Future<void> ensureVideoPreview({bool useFrontCamera = false}) async {
    if (!_isInitialized || _engine == null) {
      await initialize();
    }
    if (_videoSetupDone) return;

    try {
      await _engine!.enableVideo();
      await _engine!.setVideoEncoderConfiguration(
        const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 720, height: 1280),
          frameRate: 30,
          bitrate: 2000,
        ),
      );
      await _engine!.setCameraCapturerConfiguration(
        CameraCapturerConfiguration(
          cameraDirection: useFrontCamera
              ? CameraDirection.cameraFront
              : CameraDirection.cameraRear,
        ),
      );
      await _engine!.startPreview();
      _videoSetupDone = true;
      _lastUseFrontCamera = useFrontCamera;
      notifyListeners();
      debugPrint('LiveStreamingService: Video preview enabled');
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to enable video preview - $e');
      rethrow;
    }
  }

  bool _lastUseFrontCamera = false;

  Future<void> _setupVideoForStreaming({bool useFrontCamera = false}) async {
    if (_engine == null) return;
    try {
      if (!_videoSetupDone) {
        await _engine!.enableVideo();
        await _engine!.setVideoEncoderConfiguration(
          const VideoEncoderConfiguration(
            dimensions: VideoDimensions(width: 720, height: 1280),
            frameRate: 30,
            bitrate: 2000,
          ),
        );
        await _engine!.setCameraCapturerConfiguration(
          CameraCapturerConfiguration(
            cameraDirection: useFrontCamera
                ? CameraDirection.cameraFront
                : CameraDirection.cameraRear,
          ),
        );
        await _engine!.startPreview();
        _videoSetupDone = true;
        _lastUseFrontCamera = useFrontCamera;
        debugPrint('LiveStreamingService: Video setup for streaming');
      } else if (_lastUseFrontCamera != useFrontCamera) {
        // Video already set up; switch camera if direction changed
        await _engine!.switchCamera();
        _lastUseFrontCamera = useFrontCamera;
        debugPrint('LiveStreamingService: Switched camera for streaming');
      }
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to setup video - $e');
      rethrow;
    }
  }

  Future<void> _teardownVideoForStreaming() async {
    if (!_videoSetupDone || _engine == null) return;
    try {
      await _engine!.stopPreview();
      await _engine!.disableVideo();
      _videoSetupDone = false;
      notifyListeners();
      debugPrint('LiveStreamingService: Video teardown (camera released)');
    } catch (e) {
      debugPrint('LiveStreamingService: Error during video teardown - $e');
      _videoSetupDone = false;
    }
  }

  void _completeLeaveChannelCompleter() {
    if (_leaveChannelCompleter != null &&
        !_leaveChannelCompleter!.isCompleted) {
      _leaveChannelCompleter!.complete();
    }
  }

  /// Leaves any active Agora channel and waits until disconnected.
  /// Prevents ERR_JOIN_CHANNEL_REJECTED (-17) on retry.
  Future<void> _ensureChannelLeft() async {
    if (_engine == null) {
      _isChannelJoined = false;
      _localUid = null;
      return;
    }

    ConnectionStateType? connectionState;
    try {
      connectionState = await _engine!.getConnectionState();
    } catch (e) {
      debugPrint(
        'LiveStreamingService: getConnectionState failed (continuing leave): $e',
      );
    }

    if (connectionState == ConnectionStateType.connectionStateDisconnected) {
      _isChannelJoined = false;
      _localUid = null;
      return;
    }

    debugPrint(
      'LiveStreamingService: Leaving channel before join '
      '(joined=$_isChannelJoined, state=$connectionState)',
    );

    _leaveChannelCompleter = Completer<void>();
    try {
      await _engine!.leaveChannel();
    } catch (e) {
      debugPrint('LiveStreamingService: leaveChannel error: $e');
      _completeLeaveChannelCompleter();
    }

    if (_leaveChannelCompleter != null &&
        !_leaveChannelCompleter!.isCompleted) {
      await _leaveChannelCompleter!.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('LiveStreamingService: leaveChannel wait timed out');
        },
      );
    }

    _leaveChannelCompleter = null;
    _isChannelJoined = false;
    _localUid = null;
    _remoteUids.clear();
  }

  /// Joins channel after ensuring disconnected; retries once on -17.
  Future<void> _joinChannelSafely({
    required String token,
    required String channelName,
    required int uid,
    required bool isAudioOnly,
  }) async {
    if (_engine == null) {
      throw StateError('Agora engine not initialized');
    }
    if (_isJoiningChannel) {
      throw StateError('Channel join already in progress');
    }

    _isJoiningChannel = true;
    try {
      await _ensureChannelLeft();

      // Sanitize channel name to match Agora requirements and viewer sanitization
      final sanitizedChannelName = channelName.trim().replaceAll(
        RegExp(r'[^a-zA-Z0-9!#\$%&()+;:\-\?=@\[\]\^_\{\}\|~,.]'),
        '',
      );

      debugPrint('LiveStreamingService: Joining channel safely');
      debugPrint('  - Original name: $channelName');
      debugPrint('  - Sanitized name: $sanitizedChannelName');
      debugPrint('  - Audio Only: $isAudioOnly');

      final options = ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: !isAudioOnly,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        autoSubscribeVideo: !isAudioOnly,
      );

      try {
        await _engine!.joinChannel(
          token: token,
          channelId: sanitizedChannelName,
          uid: uid,
          options: options,
        );
      } on AgoraRtcException catch (e) {
        final rejected = e.code == -17 || e.code == 17;
        if (!rejected) rethrow;

        debugPrint(
          'LiveStreamingService: join rejected (-17), leaving and retrying once',
        );
        await _ensureChannelLeft();
        await Future<void>.delayed(const Duration(milliseconds: 400));
        await _engine!.joinChannel(
          token: token,
          channelId: sanitizedChannelName,
          uid: uid,
          options: options,
        );
      }
    } finally {
      _isJoiningChannel = false;
    }
  }

  Future<void> _cleanupAfterFailedJoin({
    bool keepVideoPreview = true,
    bool endLiveOnBackend = true,
  }) async {
    await _ensureChannelLeft();
    _isStreaming = false;
    _updateWakelock(false);
    _isChannelJoined = false;
    _joinChannelCompleter = null;

    if (endLiveOnBackend && _currentLiveId != null) {
      await _endSocialMediaLive();
      _currentLiveId = null;
      _currentLiveMongoId = null;
    }

    if (!keepVideoPreview) {
      await _teardownVideoForStreaming();
    }
    notifyListeners();
  }

  /// Start live streaming.
  ///
  /// This now uses the SocialMedia_Live/create API to generate the Agora
  /// token + channel info on the backend, instead of calling the
  /// `/api/v2/Agora/generateAccessToken` endpoint directly.
  ///
  /// [liveSubject] is used as the subject/title of the live session and is
  /// sent to the backend when creating the SocialMedia_Live entry.
  ///
  /// [isAudioOnly] if true, only publishes audio track (no video).
  ///
  /// [profilePic] is the host's profile picture URL.
  ///
  /// Returns true if channel was joined successfully, false otherwise.
  @override
  Future<bool> startStreaming({
    required String liveSubject,
    String liveDescription = 'Live streaming session',
    bool isAudioOnly = false,
    String? profilePic,
    bool audience18Plus = false,
    bool captionsEnabled = false,
    bool allowGifts = true,
    bool useFrontCamera = false,
  }) async {
    debugPrint('LiveStreamingService.startStreaming() called');
    debugPrint(
      '  - Current state: initialized=$_isInitialized, streaming=$_isStreaming, joined=$_isChannelJoined',
    );

    try {
      if (!_isInitialized) {
        debugPrint(
          'LiveStreamingService: Not initialized, initializing now...',
        );
        await initialize();
      }

      if (_isStreaming && _isChannelJoined) {
        debugPrint(
          'LiveStreamingService: Already streaming and joined, returning true',
        );
        return true;
      }

      // Clear stale SDK channel state (e.g. previous failed join left engine in-channel)
      if (_isChannelJoined || _isJoiningChannel) {
        debugPrint(
          'LiveStreamingService: Stale channel state detected, leaving first',
        );
        await _ensureChannelLeft();
      }

      // Audio-only: tear down video so no camera is used. Video: ensure video/preview is set up.
      if (isAudioOnly) {
        await _teardownVideoForStreaming();
      } else {
        await _setupVideoForStreaming(useFrontCamera: useFrontCamera);
      }

      // Step 1: Create social media live entry and get Agora credentials
      debugPrint(
        'LiveStreamingService: Creating SocialMedia_Live entry before joining channel',
      );
      debugPrint('  - Audio Only: $isAudioOnly');
      debugPrint('  - Profile Pic: $profilePic');
      final liveConfig = await _createSocialMediaLive(
        liveSubject: liveSubject,
        liveDescription: liveDescription,
        isAudioOnly: isAudioOnly,
        profilePic: profilePic,
        audience18Plus: audience18Plus,
        captionsEnabled: captionsEnabled,
        allowGifts: allowGifts,
      );

      if (liveConfig == null) {
        debugPrint(
          'LiveStreamingService: Failed to create SocialMedia_Live entry, aborting startStreaming',
        );
        return false;
      }

      final channelName = liveConfig.channelName;
      final token = liveConfig.token;
      final uid = liveConfig.uid;

      // Create a completer to wait for channel join callback
      _joinChannelCompleter = Completer<bool>();

      debugPrint('LiveStreamingService: Joining channel: $channelName');
      debugPrint('  - Token length: ${token.length}');
      debugPrint('  - Token prefix: ${token.substring(0, 40)}...');
      debugPrint('  - App ID used: $agoraAppId');

      // Store channel name for media push
      _currentChannelName = channelName;

      // Join channel - callback confirms success; leave first to avoid -17
      await _joinChannelSafely(
        token: token,
        channelName: channelName,
        uid: uid,
        isAudioOnly: isAudioOnly,
      );

      debugPrint(
        'LiveStreamingService: joinChannel() completed, setting _isStreaming = true',
      );
      _isStreaming = true;
      _updateWakelock(true);
      notifyListeners();

      // Wait for the channel join callback with a timeout
      debugPrint('LiveStreamingService: Waiting for channel join callback...');
      final joinSuccess = await _joinChannelCompleter!.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint(
            'LiveStreamingService: Channel join timeout after 10 seconds',
          );
          return false;
        },
      );

      debugPrint(
        'LiveStreamingService: Completer completed with joinSuccess=$joinSuccess',
      );
      debugPrint(
        '  - State after wait: streaming=$_isStreaming, joined=$_isChannelJoined',
      );

      if (joinSuccess) {
        debugPrint(
          'LiveStreamingService: Successfully joined channel: $channelName',
        );
        debugPrint(
          '  - Final state: streaming=$_isStreaming, joined=$_isChannelJoined, uid=$_localUid',
        );

        // Start audience count polling
        startAudienceCountPolling();

        // if (!isAudioOnly) {
        //   await startLocalRecording();
        // }

        if (!isAudioOnly) {
          try {
            debugPrint('🎥 Waiting before MediaRecorder start...');

            await Future.delayed(const Duration(seconds: 2));

            if (!_isChannelJoined || _localUid == null) {
              debugPrint('❌ Recorder skipped. Channel not fully joined.');
            } else {
              debugPrint(
                '🎥 Starting local live recording...'
                '\nChannel=$_currentChannelName'
                '\nUID=$_localUid',
              );

              await startLocalRecording();

              debugPrint(
                '✅ Recording Start Finished'
                '\nPath=$_localRecordingPath'
                '\nRecording=$_isLocalRecording',
              );
            }
          } catch (e, s) {
            debugPrint('❌ Local recording failed: $e');
            debugPrint('$s');

            _isLocalRecording = false;
            _localRecordingPath = null;
            _mediaRecorder = null;
          }
        }
        return true;
      } else {
        debugPrint(
          'LiveStreamingService: Failed to join channel (joinSuccess=false)',
        );
        await _cleanupAfterFailedJoin();
        return false;
      }
    } catch (e) {
      debugPrint('LiveStreamingService: Exception in startStreaming - $e');
      await _cleanupAfterFailedJoin();
      rethrow;
    }
  }

  /// Create Ant Media live entry via API.
  /// Sends platform: "antmedia", antmedia_streamId, and antmedia_roomId for
  /// backend to store. Uses conference mode so co-hosts can join the same room.
  /// [isAudioOnly] when true, creates audio-only live (same UI as Agora audio).
  /// Returns (liveId, mongoId, antMediaStreamId, antMediaRoomId) or null on failure.
  Future<
    ({
      int liveId,
      String mongoId,
      String antMediaStreamId,
      String antMediaRoomId,
    })?
  >
  createAntMediaLive({
    required String liveSubject,
    required String streamId,
    String liveDescription = 'Live streaming session',
    String? profilePic,
    bool audience18Plus = false,
    bool captionsEnabled = false,
    bool allowGifts = true,
    bool isAudioOnly = false,
  }) async {
    final antmediaStreamId = 'AntMedia_$streamId';
    final antmediaRoomId = 'room_$streamId';
    try {
      debugPrint(
        'LiveStreamingService: Creating Ant Media live - platform=antmedia, '
        'antmedia_streamId=$antmediaStreamId, antmedia_roomId=$antmediaRoomId, '
        'isAudioOnly=$isAudioOnly',
      );

      final typeOfCall = isAudioOnly ? 'audio' : 'video';
      final response = await _dio.post(
        ApiEndpoints.createSocialMediaLive,
        data: {
          'liveSubject': liveSubject,
          'liveDescription': liveDescription,
          'PlatForms': {'showTalk': true, 'ourApp': true},
          'isAudioOnly': isAudioOnly,
          'audience18Plus': audience18Plus,
          'captionsEnabled': captionsEnabled,
          'allowGifts': allowGifts,
          'typeOfCall': typeOfCall,
          'platform': 'antmedia',
          'antmedia_streamId': antmediaStreamId,
          'antmedia_roomId': antmediaRoomId,
          if (profilePic != null && profilePic.isNotEmpty)
            'profilePic': profilePic,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic> &&
            data['data'] is Map<String, dynamic>) {
          final liveData = data['data'] as Map<String, dynamic>;
          final liveId = liveData['SocialMedia_Live_id'] as int? ?? 0;
          final mongoId = (liveData['_id'] ?? liveData['id'] ?? '').toString();

          _currentLiveId = liveId;
          _currentLiveMongoId = mongoId.isNotEmpty ? mongoId : null;
          _currentAntMediaRoomId = antmediaRoomId;
          _currentAntMediaStreamId = antmediaStreamId;

          debugPrint(
            'LiveStreamingService: Ant Media live created - liveId=$liveId, '
            'mongoId=$mongoId, antmedia_streamId=$antmediaStreamId, '
            'antmedia_roomId=$antmediaRoomId',
          );
          return (
            liveId: liveId,
            mongoId: mongoId,
            antMediaStreamId: antmediaStreamId,
            antMediaRoomId: antmediaRoomId,
          );
        }
      }
      return null;
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to create Ant Media live - $e');
      return null;
    }
  }

  /// Create social media live entry via API and return Agora credentials.
  ///
  /// This uses the `/api/v2/SocialMedia_Live/create` endpoint which returns:
  /// - token
  /// - channelName
  /// - uid
  /// - appId
  /// - SocialMedia_Live_id
  ///
  /// Returns a record with the credentials, or null if the API call fails.
  Future<({String token, String channelName, int uid, String appId})?>
  _createSocialMediaLive({
    required String liveSubject,
    String liveDescription = 'Live streaming session',
    bool isAudioOnly = false,
    String? profilePic,
    bool audience18Plus = false,
    bool captionsEnabled = false,
    bool allowGifts = true,
  }) async {
    try {
      debugPrint('LiveStreamingService: Creating social media live entry');
      debugPrint('  - Subject: $liveSubject');
      debugPrint('  - Audio Only: $isAudioOnly');
      debugPrint('  - Profile Pic: $profilePic');

      final typeOfCall = isAudioOnly ? 'audio' : 'video';

      final response = await _dio.post(
        ApiEndpoints.createSocialMediaLive,
        data: {
          'liveSubject': liveSubject,
          'liveDescription': liveDescription,
          'PlatForms': {'showTalk': true, 'ourApp': true},
          'isAudioOnly': isAudioOnly,
          'audience18Plus': audience18Plus,
          'captionsEnabled': captionsEnabled,
          'allowGifts': allowGifts,
          'typeOfCall': typeOfCall,
          if (profilePic != null && profilePic.isNotEmpty)
            'profilePic': profilePic,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        debugPrint(
          'LiveStreamingService: Social media live created successfully',
        );
        debugPrint('  - Raw response: $data');

        if (data is Map<String, dynamic> &&
            data['data'] is Map<String, dynamic>) {
          final liveData = data['data'] as Map<String, dynamic>;

          // Store IDs for API calls
          final liveId = liveData['SocialMedia_Live_id'] as int?;
          final mongoId = (liveData['_id'] ?? liveData['id']) as String?;
          if (liveId != null) {
            _currentLiveId = liveId;
            debugPrint('  - Live ID stored: $_currentLiveId');
          }
          if (mongoId != null && mongoId.isNotEmpty) {
            _currentLiveMongoId = mongoId;
            debugPrint('  - Live Mongo ID stored: $_currentLiveMongoId');
          } else {
            debugPrint(
              'LiveStreamingService: _id (Mongo) not found in response data',
            );
          }

          final token = (liveData['token'] as String?)?.trim();
          final channelName = (liveData['channelName'] as String?)?.trim();
          final uid = liveData['uid'] as int?;
          final appId = (liveData['appId'] as String?)?.trim();

          if (token == null ||
              token.isEmpty ||
              channelName == null ||
              channelName.isEmpty ||
              uid == null ||
              appId == null ||
              appId.isEmpty) {
            debugPrint(
              'LiveStreamingService: Missing token/channel/uid/appId in SocialMedia_Live response',
            );
            return null;
          }

          debugPrint('  - Channel from API: $channelName');
          debugPrint('  - UID from API: $uid');

          return (
            token: token,
            channelName: channelName,
            uid: uid,
            appId: appId,
          );
        }

        debugPrint(
          'LiveStreamingService: Unexpected SocialMedia_Live response format',
        );
        return null;
      } else {
        debugPrint('LiveStreamingService: Failed to create social media live');
        debugPrint('  - Status: ${response.statusCode}');
        debugPrint('  - Response: ${response.data}');
        return null;
      }
    } on DioException catch (e) {
      debugPrint(
        'LiveStreamingService: Social media live API error - ${e.message}',
      );
      debugPrint('  - Response: ${e.response?.data}');
      // Don't rethrow - we don't want to fail the live stream if API fails
      return null;
    } catch (e) {
      debugPrint(
        'LiveStreamingService: Failed to create social media live - $e',
      );
      // Don't rethrow - we don't want to fail the live stream if API fails
      return null;
    }
  }

  /// Accept live invitation and join as cohost (broadcaster).
  /// Calls acceptUser API, then getById to fetch credentials, then joins channel.
  /// Detects Ant Media platform and uses conference mode instead of Agora.
  /// [liveMongoId] is SocialMedia_Live MongoDB _id from the notification.
  /// [userId] is the current user's MongoDB _id (e.g. from notification.userId or TokenStorage).
  /// Returns true if joined successfully.
  @override
  Future<bool> joinAsCohost(String liveMongoId, String userId) async {
    debugPrint(
      'LiveStreamingService.joinAsCohost: liveMongoId=$liveMongoId, userId=$userId',
    );

    try {
      // Step 1: Call accept API
      debugPrint('LiveStreamingService: Calling acceptUser API');
      final acceptResponse = await _dio.post(
        ApiEndpoints.acceptSocialMediaLiveUser(liveMongoId),
        data: {'userId': userId},
      );
      if (acceptResponse.statusCode != 200 &&
          acceptResponse.statusCode != 201) {
        debugPrint(
          'LiveStreamingService: Accept API failed: ${acceptResponse.statusCode}',
        );
        return false;
      }

      // Step 2: Fetch live details via getById
      debugPrint('LiveStreamingService: Fetching live via getById');
      final getResponse = await _dio.get(
        ApiEndpoints.getSocialMediaLiveByMongoId(liveMongoId),
      );
      if (getResponse.statusCode != 200) {
        debugPrint(
          'LiveStreamingService: getById failed: ${getResponse.statusCode}',
        );
        return false;
      }

      final data = getResponse.data;
      if (data is! Map<String, dynamic> || data['success'] != true) {
        debugPrint('LiveStreamingService: Invalid getById response');
        return false;
      }

      final liveData = data['data'] as Map<String, dynamic>?;
      if (liveData == null) {
        debugPrint('LiveStreamingService: No data in getById response');
        return false;
      }

      final channelName = (liveData['channelName'] as String?)?.trim();
      final typeOfCall =
          (liveData['typeOfCall'] as String?)?.toLowerCase() ?? 'audio';
      final isAudioOnly = typeOfCall == 'audio';

      final liveId = liveData['SocialMedia_Live_id'] as int?;
      final mongoId = (liveData['_id'] ?? liveData['id']) as String?;

      // Detect Ant Media platform
      final platform = (liveData['platform'] as String?)?.trim().toLowerCase();
      final antMediaRoomId = (liveData['antmedia_roomId'] as String?)?.trim();

      // Store live IDs
      _currentLiveId = liveId;
      _currentLiveMongoId = mongoId ?? liveMongoId;
      _isCohostAudioOnly = isAudioOnly;

      // ─── Ant Media conference co-host path ───
      if (platform == 'antmedia' &&
          antMediaRoomId != null &&
          antMediaRoomId.isNotEmpty) {
        debugPrint(
          'LiveStreamingService: Ant Media co-host path - roomId=$antMediaRoomId',
        );

        final cohostStreamId =
            'cohost_${userId}_${DateTime.now().millisecondsSinceEpoch}';
        _currentAntMediaRoomId = antMediaRoomId;
        _currentAntMediaStreamId = cohostStreamId;
        _isAntMediaCohost = true;

        startAudienceCountPolling();
        debugPrint(
          'LiveStreamingService: Ant Media co-host ready - '
          'roomId=$antMediaRoomId, streamId=$cohostStreamId',
        );
        return true;
      }

      // ─── Agora co-host path (original) ───
      if (channelName == null || channelName.isEmpty) {
        debugPrint(
          'LiveStreamingService: Missing channelName in getById response',
        );
        return false;
      }

      debugPrint(
        'LiveStreamingService: Fetching co-host token via generateAccessToken',
      );
      final tokenResponse = await _dio.get(
        ApiEndpoints.generateAgoraToken,
        queryParameters: {'channelName': channelName},
      );
      if (tokenResponse.statusCode != 200 || tokenResponse.data == null) {
        debugPrint(
          'LiveStreamingService: generateAccessToken failed: ${tokenResponse.statusCode}',
        );
        return false;
      }
      final tokenData = tokenResponse.data as Map<String, dynamic>;
      final token = (tokenData['token'] as String?)?.trim();
      final cohostUid = tokenData['uid'] as int? ?? 0;

      if (token == null || token.isEmpty) {
        debugPrint(
          'LiveStreamingService: Empty token from generateAccessToken',
        );
        return false;
      }

      debugPrint(
        'LiveStreamingService: Co-host token received: channel=$channelName, uid=$cohostUid',
      );

      // Initialize engine if needed
      if (!_isInitialized) {
        await initialize();
      }

      if (_isStreaming && _isChannelJoined) {
        debugPrint('LiveStreamingService: Already in a channel');
        return true;
      }

      if (_isChannelJoined || _isJoiningChannel) {
        await _ensureChannelLeft();
      }

      // Audio-only: no video. Video: setup video for cohost.
      if (isAudioOnly) {
        await _teardownVideoForStreaming();
      } else {
        await _setupVideoForStreaming();
      }

      _joinChannelCompleter = Completer<bool>();
      _currentChannelName = channelName;

      debugPrint(
        'LiveStreamingService: Joining as cohost: channel=$channelName, uid=$cohostUid, audioOnly=$isAudioOnly',
      );

      await _joinChannelSafely(
        token: token,
        channelName: channelName,
        uid: cohostUid,
        isAudioOnly: isAudioOnly,
      );

      _isStreaming = true;
      _updateWakelock(true);
      notifyListeners();

      final joinSuccess = await _joinChannelCompleter!.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('LiveStreamingService: Cohost join timeout');
          return false;
        },
      );

      if (joinSuccess) {
        startAudienceCountPolling();

        debugPrint('LiveStreamingService: Joined as cohost successfully');
        return true;
      }

      await _cleanupAfterFailedJoin(
        keepVideoPreview: !isAudioOnly,
        endLiveOnBackend: false,
      );
      return false;
    } catch (e) {
      debugPrint('LiveStreamingService: joinAsCohost failed - $e');
      await _cleanupAfterFailedJoin(
        keepVideoPreview: true,
        endLiveOnBackend: false,
      );
      rethrow;
    }
  }

  /// Reject live invitation. Does not join channel.
  /// [liveMongoId] is SocialMedia_Live MongoDB _id.
  /// [userId] is the current user's MongoDB _id.
  @override
  Future<bool> rejectLiveInvitation(String liveMongoId, String userId) async {
    try {
      debugPrint(
        'LiveStreamingService.rejectLiveInvitation: liveMongoId=$liveMongoId',
      );
      final response = await _dio.post(
        ApiEndpoints.rejectSocialMediaLiveUser(liveMongoId),
        data: {'userId': userId},
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('LiveStreamingService: rejectLiveInvitation failed - $e');
      return false;
    }
  }

  /// Stops local Agora recording only. Call before ending the live session.
  @override
  Future<void> stopLocalRecordingForDownload() => stopLocalRecording();

  /// DELETE live on backend, then fetch download URL. Does not tear down Agora/Ant Media.
  // Future<LiveRecordingSource> finalizeHostLiveEnd({
  //   String? antMediaStreamId,
  //   bool pollUntilReady = true,
  // }) async {
  //   if (_currentLiveId != null) {
  //     await endLiveSession();
  //   } else {
  //     debugPrint(
  //       '🎥 finalizeHostLiveEnd START path=$_localRecordingPath',
  //     );
  //
  //     _pendingDownloadMongoId ??= _currentLiveMongoId;
  //     debugPrint(
  //       'LiveStreamingService: finalizeHostLiveEnd without liveId, '
  //       'mongoId=$_pendingDownloadMongoId',
  //     );
  //   }
  //   return resolveRecordingForDownload(
  //     antMediaStreamId: antMediaStreamId,
  //     pollUntilReady: pollUntilReady,
  //   );
  // }

  @override
  Future<LiveRecordingSource> finalizeHostLiveEnd({
    String? antMediaStreamId,
    bool pollUntilReady = true,
  }) async {
    debugPrint('🎥 finalizeHostLiveEnd START path=$_localRecordingPath');

    if (_currentLiveId != null) {
      await endLiveSession();
    } else {
      _pendingDownloadMongoId ??= _currentLiveMongoId;
    }

    final result = await resolveRecordingForDownload(
      antMediaStreamId: antMediaStreamId,
      pollUntilReady: pollUntilReady,
    );

    debugPrint(
      '🎥 finalizeHostLiveEnd RESULT '
      'local=${result.localPath} '
      'remote=${result.remoteUrl}',
    );

    return result;
  }

  /// Leaves Agora channel and releases camera after live ended (no DELETE).
  @override
  Future<void> tearDownLiveRtcMedia() async {
    if (!_isStreaming && !_isChannelJoined && _engine == null) {
      return;
    }

    try {
      await _ensureChannelLeft();
      _isStreaming = false;
      _updateWakelock(false);
      _isChannelJoined = false;
      _localUid = null;
      _joinChannelCompleter = null;
      _remoteUids.clear();
      _currentAntMediaRoomId = null;
      _currentAntMediaStreamId = null;
      _isAntMediaCohost = false;

      await _teardownVideoForStreaming();
      stopAudienceCountPolling();
      notifyListeners();
      debugPrint('LiveStreamingService: RTC media torn down');
    } catch (e) {
      debugPrint('LiveStreamingService: tearDownLiveRtcMedia failed - $e');
    }
  }

  /// Resolves download URL after DELETE via SocialMedia_Live/download/{mongoId}.
  /// Call only after [endLiveSession] / stream stop has completed.
  @override
  Future<LiveRecordingSource> resolveRecordingForDownload({
    String? antMediaStreamId,
    bool pollUntilReady = true,
  }) async {
    final mongoId = _pendingDownloadMongoId;
    var downloadApiSucceeded = false;
    String? remoteUrl;

    if (mongoId != null && mongoId.isNotEmpty) {
      debugPrint(
        'LiveStreamingService: resolveRecordingForDownload mongoId=$mongoId',
      );
      final result = await fetchLiveDownload(
        mongoId,
        pollUntilReady: pollUntilReady,
      );
      downloadApiSucceeded = result.apiSuccess;
      remoteUrl = result.url;
      debugPrint(
        'LiveStreamingService: download API done success=$downloadApiSucceeded '
        'url=${remoteUrl != null}',
      );
    } else {
      debugPrint(
        'LiveStreamingService: skip download API — no pending mongo id',
      );
    }

    // remoteUrl ??= AntMediaConfig.vodMp4Url(
    //   antMediaStreamId ?? _currentAntMediaStreamId,
    // );

    return LiveRecordingSource(
      remoteUrl: remoteUrl,
      localPath: _localRecordingPath,
      liveMongoId: mongoId,
      deleteSucceeded: _lastDeleteLiveSucceeded,
      downloadApiSucceeded: downloadApiSucceeded,
    );
  }

  /// GET /SocialMedia_Live/download/{mongoId} — available after DELETE succeeds.
  @override
  Future<String?> fetchLiveDownloadUrl(
    String mongoId, {
    bool pollUntilReady = true,
    int maxAttempts = 10,
    Duration retryDelay = const Duration(seconds: 2),
  }) async {
    final result = await fetchLiveDownload(
      mongoId,
      pollUntilReady: pollUntilReady,
      maxAttempts: maxAttempts,
      retryDelay: retryDelay,
    );
    return result.url;
  }

  /// Polls download API until [url] is set, attempts exhausted, or [maxWait] elapsed.
  Future<({bool apiSuccess, String? url})> fetchLiveDownload(
    String mongoId, {
    bool pollUntilReady = true,
    int maxAttempts = 6,
    Duration retryDelay = const Duration(seconds: 2),
    Duration maxWait = const Duration(seconds: 20),
  }) async {
    final attempts = pollUntilReady ? maxAttempts : 1;
    var lastApiSuccess = false;
    final deadline = DateTime.now().add(maxWait);

    for (var i = 0; i < attempts; i++) {
      if (DateTime.now().isAfter(deadline)) break;

      debugPrint(
        'LiveStreamingService: download API attempt ${i + 1}/$attempts',
      );
      final result = await _requestLiveDownload(mongoId);
      lastApiSuccess = result.apiSuccess;
      if (result.url != null && result.url!.isNotEmpty) {
        return (apiSuccess: true, url: result.url);
      }
      if (!pollUntilReady) {
        return (apiSuccess: result.apiSuccess, url: null);
      }
      if (i < attempts - 1 && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(retryDelay);
      }
    }
    return (apiSuccess: lastApiSuccess, url: null);
  }

  /// Start Agora local MP4 recording (host video lives).
  Future<void> startLocalRecording() async {
    if (_engine == null ||
        _isLocalRecording ||
        _currentChannelName == null ||
        _localUid == null) {
      debugPrint(
        '❌ Local recording skipped | '
        'engine=${_engine != null} '
        'recording=$_isLocalRecording '
        'channel=$_currentChannelName '
        'uid=$_localUid',
      );
      return;
    }

    try {
      // Use app temp directory instead of system temp
      final tempDir = await Directory(
        '${Directory.systemTemp.path}/live_recordings',
      ).create(recursive: true);

      final recordingPath =
          '${tempDir.path}/live_${DateTime.now().millisecondsSinceEpoch}.mp4';

      debugPrint('🎥 Creating MediaRecorder...');
      debugPrint('🎥 Channel: $_currentChannelName');
      debugPrint('🎥 UID: $_localUid');
      debugPrint('🎥 Recording Path: $recordingPath');

      _mediaRecorder = await _engine!.createMediaRecorder(
        RecorderStreamInfo(channelId: _currentChannelName, uid: _localUid),
      );

      await _mediaRecorder!.startRecording(
        MediaRecorderConfiguration(
          storagePath: recordingPath,
          containerFormat: MediaRecorderContainerFormat.formatMp4,
        ),
      );

      _localRecordingPath = recordingPath;
      _isLocalRecording = true;

      debugPrint('✅ Local recording started');
      debugPrint('✅ Path: $_localRecordingPath');

      // Verify file creation after recorder starts
      Future.delayed(const Duration(seconds: 2), () {
        try {
          final exists = File(_localRecordingPath ?? '').existsSync();

          debugPrint('🎥 Recording File Exists After Start: $exists');

          if (exists) {
            debugPrint(
              '🎥 Recording Size: '
              '${File(_localRecordingPath!).lengthSync()} bytes',
            );
          }
        } catch (e) {
          debugPrint('⚠️ Recording verification failed: $e');
        }
      });
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to start local recording');
      debugPrint('❌ Error: $e');
      debugPrint('❌ StackTrace: $stackTrace');

      _mediaRecorder = null;
      _localRecordingPath = null;
      _isLocalRecording = false;
    }
  }

  /// Stop Agora local recording and keep [localPath] for download.
  // Future<void> stopLocalRecording() async {
  //   if (!_isLocalRecording) return;
  //   try {
  //     await _mediaRecorder?.stopRecording();
  //     if (_mediaRecorder != null && _engine != null) {
  //       await _engine!.destroyMediaRecorder(_mediaRecorder!);
  //     }
  //     debugPrint(
  //       'LiveStreamingService: Local recording stopped at $_localRecordingPath',
  //     );
  //   } catch (e) {
  //     debugPrint('LiveStreamingService: Failed to stop local recording - $e');
  //   } finally {
  //     _mediaRecorder = null;
  //     _isLocalRecording = false;
  //   }
  // }

  Future<void> stopLocalRecording() async {
    if (!_isLocalRecording) {
      debugPrint(
        '⚠️ stopLocalRecording skipped. '
        'path=$_localRecordingPath',
      );
      return;
    }

    try {
      await _mediaRecorder?.stopRecording();

      await Future.delayed(const Duration(seconds: 2));

      if (_mediaRecorder != null && _engine != null) {
        await _engine!.destroyMediaRecorder(_mediaRecorder!);
      }

      final exists =
          _localRecordingPath != null &&
          File(_localRecordingPath!).existsSync();

      final size = exists ? File(_localRecordingPath!).lengthSync() : 0;

      debugPrint(
        '✅ Recording stopped'
        '\nPath=$_localRecordingPath'
        '\nExists=$exists'
        '\nSize=$size',
      );
    } catch (e) {
      debugPrint('❌ stopLocalRecording error: $e');
    } finally {
      _mediaRecorder = null;
      _isLocalRecording = false;
    }
  }

  @override
  void clearRecordingCache() {
    _localRecordingPath = null;
    _isLocalRecording = false;
    _mediaRecorder = null;
    _pendingDownloadMongoId = null;
  }

  Future<({bool apiSuccess, String? url})> _requestLiveDownload(
    String mongoId,
  ) async {
    try {
      debugPrint(
        'LiveStreamingService: fetch download URL for mongoId=$mongoId',
      );
      final response = await _dio.get(
        ApiEndpoints.downloadSocialMediaLive(mongoId),
      );
      if (response.statusCode != 200) {
        return (apiSuccess: false, url: null);
      }
      final body = response.data;
      final apiSuccess = body is Map && body['success'] == true;
      final url = _parseLiveDownloadApiResponse(body);
      return (apiSuccess: apiSuccess, url: url);
    } catch (e) {
      debugPrint('LiveStreamingService: download API failed - $e');
      return (apiSuccess: false, url: null);
    }
  }

  static String? _parseLiveDownloadApiResponse(dynamic body) {
    if (body is! Map) return null;
    final data = body['data'];
    if (data is! Map) return null;
    final map = Map<String, dynamic>.from(data);

    final downloadUrl = map['downloadUrl'];
    if (downloadUrl is String && downloadUrl.isNotEmpty) return downloadUrl;

    final files = map['downloadFiles'];
    if (files is List && files.isNotEmpty) {
      for (final item in files) {
        if (item is String && item.isNotEmpty) return item;
        if (item is Map) {
          final fileMap = Map<String, dynamic>.from(item);
          for (final key in [
            'url',
            'downloadUrl',
            'fileUrl',
            'path',
            'mp4Url',
          ]) {
            final value = fileMap[key];
            if (value is String && value.isNotEmpty) return value;
          }
        }
      }
    }

    return _parseRecordingUrlFromLiveData(map);
  }

  static String? _parseRecordingUrlFromLiveData(Map<String, dynamic> data) {
    const keys = [
      'liveVideoUrl',
      'recordingUrl',
      'videoUrl',
      'vodUrl',
      'playbackUrl',
      'streamUrl',
      'mp4Url',
      'liveRecordingUrl',
      'downloadUrl',
    ];
    for (final key in keys) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }
    final recording = data['recording'];
    if (recording is Map<String, dynamic>) {
      return _parseRecordingUrlFromLiveData(recording);
    }
    return null;
  }

  /// Stop live streaming
  @override
  Future<void> stopStreaming() async {
    final hadActiveSession =
        _isStreaming || _isChannelJoined || _currentLiveId != null;
    if (!hadActiveSession) {
      debugPrint('LiveStreamingService: Not currently streaming');
      return;
    }

    try {
      await stopLocalRecording();
      if (_currentLiveId != null) {
        await endLiveSession();
      }
      await tearDownLiveRtcMedia();
      _updateWakelock(false);
      debugPrint('LiveStreamingService: Streaming stopped');
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to stop streaming - $e');
      rethrow;
    }
  }

  /// Set streaming state for Ant Media (audio or video).
  /// Call with true when Ant Media publish succeeds; false when stopping.
  /// Ensures isStreaming/timer/audience count work for Ant Media flows.
  void setAntMediaStreaming(bool streaming) {
    if (_isStreaming == streaming) return;
    _isStreaming = streaming;
    _updateWakelock(streaming);
    if (streaming) {
      startAudienceCountPolling();
    } else {
      stopAudienceCountPolling();
    }
    notifyListeners();
    debugPrint('LiveStreamingService: Ant Media streaming=$streaming');
  }

  /// End live session via delete API. Call when host stops (Agora or Ant Media).
  /// Used by stopStreaming (Agora) and Ant Media stop flow.
  Future<bool> endLiveSession() async {
    _pendingDownloadMongoId = _currentLiveMongoId ?? _pendingDownloadMongoId;
    _lastDeleteLiveSucceeded = await _endSocialMediaLive();
    _currentLiveId = null;
    _currentLiveMongoId = null;
    return _lastDeleteLiveSucceeded;
  }

  /// End social media live session via API
  Future<bool> _endSocialMediaLive() async {
    if (_currentLiveId == null) {
      debugPrint('LiveStreamingService: No live ID to end');
      return false;
    }

    try {
      debugPrint('LiveStreamingService: Ending social media live session');
      debugPrint('  - Live ID: $_currentLiveId');

      final response = await _dio.delete(
        ApiEndpoints.deleteSocialMediaLive(_currentLiveId!),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint(
          'LiveStreamingService: Social media live ended successfully',
        );
        return true;
      }
      debugPrint('LiveStreamingService: Failed to end social media live');
      debugPrint('  - Status: ${response.statusCode}');
      debugPrint('  - Response: ${response.data}');
      return false;
    } on DioException catch (e) {
      debugPrint(
        'LiveStreamingService: End social media live API error - ${e.message}',
      );
      debugPrint('  - Response: ${e.response?.data}');
      return false;
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to end social media live - $e');
      return false;
    }
  }

  /// Start RTMP push via Backend Media Push API
  /// This uses Agora's server-side Media Push REST API instead of client SDK
  @override
  Future<void> startRtmpPush({
    required String rtmpUrl,
    required String streamKey,
  }) async {
    debugPrint('LiveStreamingService.startRtmpPush() called (Backend API)');
    debugPrint(
      '  - State check: streaming=$_isStreaming, joined=$_isChannelJoined, uid=$_localUid',
    );

    if (!_isStreaming || !_isChannelJoined) {
      debugPrint('LiveStreamingService: RTMP push precondition failed!');
      throw Exception(
        'Must join Agora channel before RTMP push (streaming: $_isStreaming, joined: $_isChannelJoined)',
      );
    }

    try {
      final fullRtmpUrl = '$rtmpUrl/$streamKey';
      debugPrint('LiveStreamingService: Starting Media Push via backend API');
      debugPrint('  - Channel: $_currentChannelName');
      debugPrint('  - UID: $_localUid');
      debugPrint('  - RTMP URL: ${fullRtmpUrl.substring(0, 50)}...');

      final response = await _dio.post(
        ApiEndpoints.startMediaPush,
        data: {
          'channelName': _currentChannelName,
          'uid': _localUid,
          'rtmpUrl': fullRtmpUrl,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        // API returns 'converterId' which is used as 'taskId' for stopping
        _mediaPushTaskId =
            response.data['converterId'] ?? response.data['taskId'];
        debugPrint('LiveStreamingService: Media Push started successfully');
        debugPrint('  - Converter ID (Task ID): $_mediaPushTaskId');
        debugPrint('  - Full response: ${response.data}');
        if (_mediaPushTaskId == null) {
          debugPrint(
            'WARNING: converterId/taskId is null - Agora REST API credentials may not be configured on backend',
          );
        }
      } else {
        throw Exception(response.data['error'] ?? 'Failed to start media push');
      }
    } on DioException catch (e) {
      debugPrint('LiveStreamingService: Media Push API error - ${e.message}');
      debugPrint('  - Response: ${e.response?.data}');
      rethrow;
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to start RTMP push - $e');
      rethrow;
    }
  }

  /// Stop RTMP push via Backend Media Push API
  @override
  Future<void> stopRtmpPush({
    required String rtmpUrl,
    required String streamKey,
  }) async {
    // Backend requires taskId (converterId) to stop media push
    // Skip API call if we don't have it to avoid 400 error
    if (_mediaPushTaskId == null) {
      debugPrint(
        'LiveStreamingService: No taskId (converterId) available, skipping stop API call',
      );
      debugPrint(
        '  - This may happen if media push was never started or converterId was not received',
      );
      return;
    }

    try {
      debugPrint('LiveStreamingService: Stopping Media Push via backend API');
      debugPrint('  - Task ID (Converter ID): $_mediaPushTaskId');
      debugPrint('  - Channel: $_currentChannelName');
      debugPrint('  - UID: $_localUid');

      final response = await _dio.post(
        ApiEndpoints.stopMediaPush,
        data: {
          'taskId': _mediaPushTaskId,
          'channelName': _currentChannelName,
          'uid': _localUid,
        },
      );

      if (response.statusCode == 200) {
        debugPrint('LiveStreamingService: Media Push stopped successfully');
        _mediaPushTaskId = null;
      }
    } on DioException catch (e) {
      debugPrint('LiveStreamingService: Stop Media Push error - ${e.message}');
      debugPrint('  - This may be expected if taskId was null');
      // Don't rethrow - stopping should be best effort
      _mediaPushTaskId = null;
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to stop RTMP push - $e');
      // Don't rethrow - stopping should be best effort
      _mediaPushTaskId = null;
    }
  }

  /// Restart camera preview (useful after app returns from background)
  /// This ensures the local camera view is properly displayed
  @override
  Future<void> restartPreview() async {
    debugPrint('LiveStreamingService.restartPreview() called');
    debugPrint(
      '  - Current state: initialized=$_isInitialized, engine=${_engine != null}',
    );

    if (!_isInitialized || _engine == null) {
      debugPrint(
        'LiveStreamingService: Not initialized, initializing first...',
      );
      await initialize();
    }

    try {
      // Stop and restart the preview to refresh the camera view
      await _engine?.stopPreview();
      await Future.delayed(const Duration(milliseconds: 100));
      await _engine?.startPreview();
      debugPrint('LiveStreamingService: Preview restarted successfully');
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to restart preview - $e');
      // Try to reinitialize completely if restart fails
      try {
        await reset();
        await initialize();
        debugPrint(
          'LiveStreamingService: Reinitialized after preview restart failure',
        );
      } catch (reinitError) {
        debugPrint('LiveStreamingService: Reinit also failed - $reinitError');
      }
    }
  }

  /// Switch camera (front/back)
  @override
  Future<void> switchCamera() async {
    if (!_isInitialized) return;

    try {
      await _engine?.switchCamera();
      debugPrint('LiveStreamingService: Camera switched');
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to switch camera - $e');
    }
  }

  /// Toggle mute
  @override
  Future<void> toggleMute(bool mute) async {
    if (!_isInitialized) return;

    try {
      await _engine?.muteLocalAudioStream(mute);
      debugPrint('LiveStreamingService: Mute toggled to $mute');
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to toggle mute - $e');
    }
  }

  /// Reset the service state without disposing the ChangeNotifier
  /// Use this when navigating away from the live page
  @override
  Future<void> reset() async {
    if (_isStreaming || _isChannelJoined || _currentLiveId != null) {
      await stopStreaming();
    } else {
      await _ensureChannelLeft();
    }

    await _teardownVideoForStreaming();
    await _engine?.release();
    _isInitialized = false;
    _isChannelJoined = false;
    _localUid = null;
    _currentChannelName = null;
    _mediaPushTaskId = null;
    _currentLiveId = null;
    _currentLiveMongoId = null;
    _joinChannelCompleter = null;
    _engine = null;
    _currentAntMediaRoomId = null;
    _currentAntMediaStreamId = null;
    _isAntMediaCohost = false;
    _isCohostAudioOnly = true;
    debugPrint('LiveStreamingService: Reset');
  }

  /// Start polling for audience count updates
  @override
  void startAudienceCountPolling() {
    if (_currentLiveId == null) {
      debugPrint(
        'LiveStreamingService: No live ID available for audience count polling',
      );
      return;
    }

    _audienceCountTimer?.cancel();
    _audienceCountTimer = Timer.periodic(const Duration(seconds: 3), (
      timer,
    ) async {
      await _fetchAudienceCount();
    });

    // Fetch initial audience count
    _fetchAudienceCount();
    debugPrint('LiveStreamingService: Started audience count polling');
  }

  /// Stop polling for audience count updates
  @override
  void stopAudienceCountPolling() {
    _audienceCountTimer?.cancel();
    _audienceCountTimer = null;
    _audienceCount = 0;
    notifyListeners();
    debugPrint('LiveStreamingService: Stopped audience count polling');
  }

  /// Fetch audience count from API
  /// Tries Mongo ID first (backend may use Mongo _id for getById), then numeric ID
  Future<void> _fetchAudienceCount() async {
    if (_currentLiveId == null && _currentLiveMongoId == null) return;

    try {
      // Try Mongo ID first - some backends use Mongo _id for getById
      final url = _currentLiveMongoId != null && _currentLiveMongoId!.isNotEmpty
          ? ApiEndpoints.getSocialMediaLiveByMongoId(_currentLiveMongoId!)
          : ApiEndpoints.getSocialMediaLiveById(_currentLiveId!);
      final response = await _dio.get(url);

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final joinedUser = data['joinedUser'];
        int newAudienceCount;
        if (joinedUser is List) {
          newAudienceCount = joinedUser.length;
        } else {
          final v =
              data['joinedUserCount'] ??
              data['audienceCount'] ??
              data['audience_count'] ??
              data['viewerCount'] ??
              0;
          newAudienceCount = v is int ? v : (v is num ? v.toInt() : 0);
        }

        if (newAudienceCount != _audienceCount) {
          _audienceCount = newAudienceCount;
          notifyListeners();
          debugPrint(
            'LiveStreamingService: Audience count updated to $_audienceCount',
          );
        }
      }
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to fetch audience count: $e');
    }
  }

  void _updateWakelock(bool enable) {
    try {
      if (enable) {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
      debugPrint(
        'LiveStreamingService: Wakelock ${enable ? "enabled" : "disabled"}',
      );
    } catch (e) {
      debugPrint('LiveStreamingService: Failed to update wakelock - $e');
    }
  }

  /// Dispose and cleanup - only call when app is terminating
  /// WARNING: After calling this, the singleton cannot be reused
  @override
  void dispose() {
    // Stop audience count polling
    _audienceCountTimer?.cancel();
    _audienceCountTimer = null;

    // Synchronously clean up what we can
    _isInitialized = false;
    _isStreaming = false;
    _updateWakelock(false);
    _isChannelJoined = false;
    _localUid = null;
    _joinChannelCompleter = null;
    _engine = null;
    super.dispose();
    debugPrint('LiveStreamingService: Disposed');
  }
}
