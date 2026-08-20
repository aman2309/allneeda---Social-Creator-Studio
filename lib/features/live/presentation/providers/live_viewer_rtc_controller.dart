import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_repository.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/guest_join_state.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/guest_invite_accept_result.dart';
import 'package:mr_amani_customer_app/features/live/domain/utils/speaking_hysteresis_tracker.dart';
import 'package:permission_handler/permission_handler.dart';

class LiveViewerRtcController extends ChangeNotifier {
  final LiveSocketService _socketService;
  late final String debugInstanceId;

  LiveViewerRtcController(this._socketService) {
    debugInstanceId = '${identityHashCode(this)}';
    debugPrint('[LIVE_RTC][CREATED] instance=$debugInstanceId');
  }

  RtcEngine? _engine;
  bool _isJoined = false;
  GuestJoinState _joinState = GuestJoinState.audience;
  LiveParticipantRole _currentRole = LiveParticipantRole.audience;

  final Map<int, LiveParticipant> _participants = {};
  int? _localAgoraUid;
  String? _currentChannelName;
  int? _hostAgoraUid;
  bool _isAudioOnly = false;

  final SpeakingHysteresisTracker _speakingTracker =
      SpeakingHysteresisTracker();

  bool _isMicrophoneMuted = false;
  bool _isCameraEnabled = true;

  // Store pre-pause state
  bool? _prePauseMicMuted;
  bool? _prePauseCameraEnabled;

  bool _isHostOffline = false;
  bool _terminalCleanupStarted = false;
  bool _coHostDepartureNotified = false;
  bool _isDisposed = false;
  LiveSessionStatus? _lastHandledSessionStatus;

  RtcEngine? get engine => _engine;
  bool get isJoined => _isJoined;
  String? get currentChannelName => _currentChannelName;
  GuestJoinState get joinState => _joinState;
  LiveParticipantRole get currentRole => _currentRole;
  List<LiveParticipant> get participants =>
      _participants.values.toList()
        ..sort((a, b) => a.seatIndex.compareTo(b.seatIndex));
  int? get localAgoraUid => _localAgoraUid;
  bool get isMicrophoneMuted => _isMicrophoneMuted;
  bool get isCameraEnabled => _isCameraEnabled;
  bool get isHostOnline => !_isHostOffline;

  void onSessionStatusChanged(LiveSessionStatus status) {
    // The caller (LiveViewerWidget) forwards every SocialMediaLiveProvider
    // notification here, most of which have nothing to do with the session
    // status (viewer-count polling, gift goals, etc). Without this guard,
    // re-entering the `paused` branch on every one of those would keep
    // overwriting the pre-pause mic/camera snapshot with the *already
    // muted* state, so resuming would incorrectly leave the viewer muted
    // even if they weren't muted before the pause.
    if (status == _lastHandledSessionStatus) return;
    _lastHandledSessionStatus = status;

    if (status == LiveSessionStatus.paused) {
      _prePauseMicMuted = _isMicrophoneMuted;
      _prePauseCameraEnabled = _isCameraEnabled;

      _engine?.muteLocalAudioStream(true);
      _engine?.enableLocalVideo(false);
    } else if (status == LiveSessionStatus.active) {
      if (_prePauseMicMuted != null) {
        _isMicrophoneMuted = _prePauseMicMuted!;
        _engine?.muteLocalAudioStream(_isMicrophoneMuted);
      }
      if (_prePauseCameraEnabled != null) {
        _isCameraEnabled = _prePauseCameraEnabled!;
        _engine?.enableLocalVideo(_isCameraEnabled);
      }
      _prePauseMicMuted = null;
      _prePauseCameraEnabled = null;
    } else if (status.isTerminal) {
      if (_terminalCleanupStarted) return;
      _terminalCleanupStarted = true;
      debugPrint(
        '[LIVE_RTC][TERMINAL_END] Stopping all media and leaving channel '
        'enginePresent=${_engine != null} role=$_currentRole joined=$_isJoined',
      );
      _engine?.stopPreview();
      _engine?.muteLocalAudioStream(true);
      _engine?.enableLocalVideo(false);
      _engine?.muteAllRemoteAudioStreams(true);
      _engine?.muteAllRemoteVideoStreams(true);
      unawaited(leaveSession());
    }
    notifyListeners();
  }

  static const String agoraAppId = '1c6504cd50c3409abd842038110c344c';

  Future<void> initializeAsAudience({
    required String appId,
    required String channelName,
    required String token,
    required int uid,
    required int hostAgoraUid,
    required SocialMediaLiveProvider provider,
    bool isAudioOnly = false,
  }) async {
    debugPrint(
      '[LIVE_RTC][INIT_AUDIENCE] instance=$debugInstanceId channel=$channelName',
    );
    if (_engine != null) {
      await leaveSession();
    }
    _terminalCleanupStarted = false;

    _currentChannelName = channelName;
    _localAgoraUid = uid;
    _hostAgoraUid = hostAgoraUid;
    _isAudioOnly = isAudioOnly;

    _engine = createAgoraRtcEngine();
    notifyListeners(); // Notify that engine is available for rendering placeholders if needed

    await _engine!.initialize(
      RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ),
    );

    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint('[LIVE_RTC][JOIN_SUCCESS] uid=${connection.localUid}');
          _isJoined = true;
          _localAgoraUid = connection.localUid;
          notifyListeners();
        },
        onRejoinChannelSuccess: (connection, elapsed) {
          debugPrint('[LIVE_RTC][REJOIN_SUCCESS] uid=${connection.localUid}');
          _isJoined = true;
          notifyListeners();
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint(
            '[LIVE_RTC][USER_JOINED] uid=$remoteUid hostUid=$_hostAgoraUid',
          );
          _isJoined = true; // If we see others, we are definitely joined
          _addParticipant(remoteUid);
          final role = remoteUid == _hostAgoraUid
              ? LiveParticipantRole.host
              : LiveParticipantRole.coHost;
          provider.onAgoraUserJoined(remoteUid, role: role);
          notifyListeners();
        },
        onUserOffline: (connection, remoteUid, reason) {
          debugPrint('[LIVE_RTC][USER_OFFLINE] uid=$remoteUid reason=$reason');
          if (remoteUid == _hostAgoraUid) {
            _isHostOffline = true;
          }
          _removeParticipant(remoteUid);
          provider.onAgoraUserOffline(remoteUid);
        },
        onRemoteVideoStateChanged: (connection, remoteUid, state, reason, elapsed) {
          debugPrint(
            '[LIVE_RTC][REMOTE_VIDEO_STATE] uid=$remoteUid state=$state reason=$reason',
          );
          final isVideoAvailable =
              state == RemoteVideoState.remoteVideoStateDecoding;
          // `remoteVideoStateStopped` fires for many transient reasons that
          // are not the host turning their camera off — network congestion,
          // a brief platform-view surface hiccup (a well-known Agora +
          // Flutter quirk that can be triggered by an ordinary touch event),
          // codec issues, or even the viewer's own mute action. Only treat
          // it as "camera off" when Agora explicitly reports the remote
          // side muted their video; everything else is a transient
          // unavailability that `isVideoAvailable` already covers via a
          // buffering/placeholder state, without the misleading "Live
          // Paused" full-screen overlay.
          final isCameraEnabled =
              reason !=
              RemoteVideoStateReason.remoteVideoStateReasonRemoteMuted;

          _updateParticipantMediaState(
            remoteUid,
            videoState: state,
            videoReason: reason,
          );
          provider.onParticipantMediaChanged(
            remoteUid,
            isVideoAvailable: isVideoAvailable,
            isCameraEnabled: isCameraEnabled,
          );
        },
        onRemoteAudioStateChanged: (connection, remoteUid, state, reason, elapsed) {
          debugPrint(
            '[LIVE_RTC][REMOTE_AUDIO_STATE] uid=$remoteUid state=$state reason=$reason',
          );
          final isMicrophoneMuted =
              state == RemoteAudioState.remoteAudioStateStopped;

          _updateParticipantMediaState(remoteUid, audioState: state);
          provider.onParticipantMediaChanged(
            remoteUid,
            isMicrophoneMuted: isMicrophoneMuted,
          );
        },
        onAudioVolumeIndication:
            (connection, speakers, speakerNumber, totalVolume) {
              final nowMs = DateTime.now().millisecondsSinceEpoch;
              for (var speaker in speakers) {
                final uid = speaker.uid == 0
                    ? (_localAgoraUid ?? 0)
                    : (speaker.uid ?? 0);
                if (uid == 0) continue;
                _speakingTracker.recordVolume(uid, speaker.volume ?? 0, nowMs);
              }
              _applySpeakingHysteresis(nowMs, provider);
            },
        onTokenPrivilegeWillExpire: (connection, token) {
          debugPrint('[LIVE_RTC][TOKEN_EXPIRE_SOON]');
          _renewToken();
        },
        onRequestToken: (connection) {
          debugPrint('[LIVE_RTC][TOKEN_REQUIRED]');
          _renewToken();
        },
        onError: (err, msg) {
          debugPrint('[LIVE_RTC][ERROR] err=$err msg=$msg');
        },
        onLocalVideoStateChanged: (source, state, reason) {
          debugPrint(
            '[LIVE_RTC][LOCAL_VIDEO_STATE] state=$state reason=$reason',
          );
          if (state == LocalVideoStreamState.localVideoStreamStateFailed) {
            // Camera capture never actually started (e.g. permission denied/
            // revoked, device busy) even though startPreview()'s Future
            // resolved without error. Reflect that in participant state so
            // the local tile shows "Camera is off" instead of a blank/black
            // tile that never recovers.
            _isCameraEnabled = false;
            notifyListeners();
          }
        },
      ),
    );

    await _engine!.setClientRole(role: ClientRoleType.clientRoleAudience);

    await _engine!.enableAudioVolumeIndication(
      interval: 250,
      smooth: 3,
      reportVad: true,
    );

    if (isAudioOnly) {
      await _engine!.enableAudio();
      await _engine!.disableVideo();
    } else {
      await _engine!.enableVideo();
      await _engine!.enableAudio();
    }

    await _engine!.joinChannel(
      token: token,
      channelId: channelName,
      uid: uid,
      options: ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleAudience,
        autoSubscribeAudio: true,
        autoSubscribeVideo: !isAudioOnly,
        publishCameraTrack: false,
        publishMicrophoneTrack: false,
      ),
    );
  }

  void _addParticipant(int uid) {
    if (!_participants.containsKey(uid)) {
      _participants[uid] = LiveParticipant(
        appUserId: '', // Will be updated via socket/REST reconciliation
        agoraUid: uid,
        liveId: '',
        role: uid == _hostAgoraUid
            ? LiveParticipantRole.host
            : LiveParticipantRole.coHost,
        seatIndex: _participants.length,
        displayName: 'User $uid',
        connectionState: LiveParticipantConnectionState.connected,
        joinedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void _removeParticipant(int uid) {
    if (_participants.containsKey(uid)) {
      _participants.remove(uid);
      notifyListeners();
    }
  }

  void _updateParticipantMediaState(
    int uid, {
    RemoteVideoState? videoState,
    RemoteAudioState? audioState,
    RemoteVideoStateReason? videoReason,
  }) {
    if (_participants.containsKey(uid)) {
      var p = _participants[uid]!;
      if (videoState != null) {
        p = p.copyWith(
          isVideoAvailable:
              videoState == RemoteVideoState.remoteVideoStateDecoding,
          // See the matching comment in onRemoteVideoStateChanged above:
          // only an explicit "remote muted" reason means the host actually
          // turned their camera off.
          isCameraEnabled:
              videoReason !=
              RemoteVideoStateReason.remoteVideoStateReasonRemoteMuted,
        );
      }
      if (audioState != null) {
        p = p.copyWith(
          isAudioAvailable:
              audioState == RemoteAudioState.remoteAudioStateDecoding,
          isMicrophoneMuted:
              audioState == RemoteAudioState.remoteAudioStateStopped,
        );
      }
      _participants[uid] = p;
      notifyListeners();
    }
  }

  /// Forwards hysteresis-applied speaking transitions to the authoritative
  /// participant registry (SocialMediaLiveProvider). Only calls into the
  /// provider when a uid's speaking state actually flips.
  void _applySpeakingHysteresis(int nowMs, SocialMediaLiveProvider provider) {
    _speakingTracker.apply(nowMs, (uid, isSpeaking) {
      provider.onParticipantSpeaking(uid, isSpeaking);
    });
  }

  Future<void> _renewToken() async {
    if (_currentChannelName == null || _engine == null) return;

    try {
      debugPrint('[LIVE_RTC][TOKEN_RENEW_START] channel=$_currentChannelName');

      // Stop if session ended during async gap
      if (_engine == null) {
        debugPrint('[LIVE_RTC][TOKEN_RENEW_ABORT] engine is null');
        return;
      }

      final repo = sl<SocialMediaLiveRepository>();

      String? newToken;
      if (_currentRole == LiveParticipantRole.coHost &&
          _localAgoraUid != null) {
        // Use liveId (Mongo) for co-host token if we have it
        final coHostData = await repo.getCoHostToken(
          liveId:
              _participants[_localAgoraUid!]?.liveId ?? _currentChannelName!,
          userId: _participants[_localAgoraUid!]?.appUserId ?? '',
        );
        newToken = coHostData.token;
      } else {
        final tokenResponse = await ApiClient.instance.get(
          ApiEndpoints.generateAgoraToken,
          queryParameters: {'channelName': _currentChannelName},
        );
        if (tokenResponse.statusCode == 200 && tokenResponse.data != null) {
          newToken = tokenResponse.data['token']?.toString();
        }
      }

      // The engine may have been released by a concurrent leaveSession()
      // while the token fetch above was in flight; re-check rather than
      // trusting the null check from before the await.
      if (newToken != null && newToken.isNotEmpty && _engine != null) {
        await _engine!.renewToken(newToken);
        debugPrint('[LIVE_RTC][TOKEN_RENEW_SUCCESS]');
      }
    } catch (e) {
      debugPrint('[LIVE_RTC][TOKEN_RENEW_ERROR] error=$e');
    }
  }

  Future<void> promoteToCoHost({
    required String liveId,
    required String userId,
    required String userName,
    required int seatIndex,
    required SocialMediaLiveProvider provider,
    String? userAvatar,
    GuestInviteAcceptResult? credentials,
  }) async {
    debugPrint(
      '[LIVE_COHOST][PROMOTION_ENTERED] instance=$debugInstanceId liveId=$liveId userId=$userId userName=$userName seatIndex=$seatIndex',
    );
    if (_engine == null || _joinState == GuestJoinState.promoting) {
      debugPrint(
        '[LIVE_COHOST][PROMOTION_ABORTED] engineNull=${_engine == null} joinState=$_joinState',
      );
      return;
    }

    _joinState = GuestJoinState.requestingPermissions;
    notifyListeners();

    debugPrint('[LIVE_COHOST][PERMISSION_START] audioOnly=$_isAudioOnly');
    final status = await [
      if (!_isAudioOnly) Permission.camera,
      Permission.microphone,
    ].request();
    debugPrint(
      '[LIVE_COHOST][PERMISSION_RESULT] camera=${status[Permission.camera]} mic=${status[Permission.microphone]}',
    );
    if ((!_isAudioOnly &&
            status[Permission.camera] != PermissionStatus.granted) ||
        status[Permission.microphone] != PermissionStatus.granted) {
      _joinState = GuestJoinState.failed;
      notifyListeners();
      return;
    }

    _joinState = GuestJoinState.promoting;
    notifyListeners();

    try {
      debugPrint('[LIVE_COHOST][TOKEN_API_START]');
      // 1. Get broadcaster token from backend
      late final String coHostToken;
      late final int coHostUid;
      final bool usedInviteCredentials =
          credentials != null && credentials.channelName == _currentChannelName;

      // Only use credentials if the channel name matches our active one.
      // If they mismatch, the credentials are for a different room and must be ignored
      // in favor of a fresh token for the room the host is actually in.
      if (usedInviteCredentials) {
        coHostToken = credentials.token;
        coHostUid = credentials.uid;
        debugPrint('[LIVE_COHOST][TOKEN_USE_CREDENTIALS] uid=$coHostUid');
      } else {
        debugPrint(
          '[LIVE_COHOST][TOKEN_FETCH_NEW] channel=$_currentChannelName '
          'credentialsMismatch=${credentials != null && credentials.channelName != _currentChannelName}',
        );
        final generated = await sl<SocialMediaLiveRepository>().getCoHostToken(
          liveId: liveId,
          userId: userId,
        );
        coHostToken = generated.token;
        coHostUid = generated.uid;
        debugPrint('[LIVE_COHOST][TOKEN_FETCH_SUCCESS] uid=$coHostUid');
      }

      // 2. Renew/Join with broadcaster token
      // We NEVER switch channels here anymore to ensure we stay with the host.
      // We only rejoin if the UID changed.
      bool uidChanged = _localAgoraUid != coHostUid;
      debugPrint(
        '[LIVE_COHOST][UID_CHECK] localUid=$_localAgoraUid newUid=$coHostUid uidChanged=$uidChanged',
      );

      if (uidChanged) {
        debugPrint('[LIVE_COHOST][REJOIN_START] channel=$_currentChannelName');
        await _engine!.leaveChannel();
        _isJoined = false;
        _localAgoraUid = coHostUid;
      }

      // 3. Change role in Agora
      debugPrint('[LIVE_COHOST][SET_ROLE_START] broadcaster');
      await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      await _engine!.enableAudioVolumeIndication(
        interval: 250,
        smooth: 3,
        reportVad: true,
      );

      // publishCameraTrack stays false in these two calls even for a video
      // co-host: the local camera hasn't been enabled/previewed yet at this
      // point, and telling Agora to publish a camera track before any local
      // video source exists is more likely to leave iOS's stricter
      // AVCaptureSession lifecycle in a broken state than Android's. The
      // final updateChannelMediaOptions call below (after enableVideo()/
      // startPreview() actually run) turns real camera publishing on.
      if (uidChanged) {
        await _engine!.joinChannel(
          token: coHostToken,
          channelId: _currentChannelName!,
          uid: coHostUid,
          options: ChannelMediaOptions(
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
            publishCameraTrack: false,
            publishMicrophoneTrack: true,
            autoSubscribeAudio: true,
            autoSubscribeVideo: true,
          ),
        );
        _isJoined = true;
        notifyListeners();
        debugPrint('[LIVE_COHOST][REJOIN_COMPLETE]');
      } else {
        debugPrint('[LIVE_COHOST][TOKEN_APPLY_START]');
        await _engine!.renewToken(coHostToken);
        await _engine!.updateChannelMediaOptions(
          ChannelMediaOptions(
            publishCameraTrack: false,
            publishMicrophoneTrack: true,
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
            autoSubscribeAudio: true,
            autoSubscribeVideo: true,
          ),
        );
        _isJoined = true;
        debugPrint('[LIVE_COHOST][TOKEN_APPLIED]');
      }

      // Video setup only applies when this co-host is actually publishing
      // a camera track — an audio-only guest never does.
      if (!_isAudioOnly) {
        await _engine!.enableVideo();
        await _engine!.setVideoEncoderConfiguration(
          const VideoEncoderConfiguration(
            dimensions: VideoDimensions(width: 640, height: 360),
            frameRate: 15,
            bitrate: 800,
            orientationMode: OrientationMode.orientationModeFixedPortrait,
          ),
        );
        await _engine!.enableLocalVideo(true);
        await _engine!.muteLocalVideoStream(false);
        await _engine!.startPreview();
      }

      await _engine!.enableLocalAudio(true);
      await _engine!.muteLocalAudioStream(false);

      // Final options update to ensure tracks are published
      await _engine!.updateChannelMediaOptions(
        ChannelMediaOptions(
          publishCameraTrack: !_isAudioOnly,
          publishMicrophoneTrack: true,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
        ),
      );

      debugPrint('[LIVE_COHOST][LOCAL_MEDIA_READY]');

      _isCameraEnabled = !_isAudioOnly;
      _isMicrophoneMuted = false;
      _currentRole = LiveParticipantRole.coHost;
      _joinState = GuestJoinState.coHost;
      _coHostDepartureNotified = false;

      // Add local participant to registry
      final localParticipant = LiveParticipant(
        appUserId: userId,
        agoraUid: coHostUid,
        liveId: liveId,
        role: LiveParticipantRole.coHost,
        seatIndex: seatIndex,
        displayName: userName,
        avatarUrl: userAvatar,
        isLocal: true,
        isCameraEnabled: !_isAudioOnly,
        isVideoAvailable: !_isAudioOnly,
        isMicrophoneMuted: false,
        isAudioAvailable: true,
        connectionState: LiveParticipantConnectionState.connected,
        joinedAt: DateTime.now(),
      );
      _participants[coHostUid] = localParticipant;
      provider.onLocalParticipantJoined(localParticipant);
      debugPrint('[LIVE_COHOST][REGISTRY_UPDATED]');

      // Acceptance only grants permission/credentials. Always confirm the
      // actual broadcaster join after Agora publication is ready, including
      // invitation-based joins. The backend should treat this mutation as
      // idempotent and use it to update presence and recording layout.
      debugPrint('[LIVE_COHOST][NOTIFY_BACKEND_START]');
      final joinedAck = await _socketService.notifyCoHostJoined(
        liveId: liveId,
        userId: userId,
        agoraUid: coHostUid,
        seatIndex: seatIndex,
        role: 'coHost',
        firstName: userName.split(' ').first,
        lastName: userName.contains(' ') ? userName.split(' ').last : '',
        userImage: userAvatar,
      );
      if (!joinedAck.success) {
        if (joinedAck.code == 'LIVE_ENDED') {
          await provider.handleLiveEnded(liveId: joinedAck.liveId ?? liveId);
        }
        throw StateError(
          'Co-host join was not confirmed: '
          '${joinedAck.code ?? joinedAck.message}',
        );
      }
      debugPrint('[LIVE_COHOST][PROMOTION_SUCCESS]');

      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('[LIVE_COHOST][PROMOTION_ERROR] error=$e');
      debugPrint('[LIVE_COHOST][PROMOTION_ERROR_STACK] $stackTrace');
      _joinState = GuestJoinState.failed;
      await demoteToAudience();
      notifyListeners();
    }
  }

  Future<void> demoteToAudience({bool notifyBackend = true}) async {
    if (_engine == null) return;

    _joinState = GuestJoinState.demoting;
    notifyListeners();

    final localParticipant = _localCoHostParticipant;
    try {
      await _engine!.stopPreview();
      await _engine!.updateChannelMediaOptions(
        const ChannelMediaOptions(
          publishCameraTrack: false,
          publishMicrophoneTrack: false,
          clientRoleType: ClientRoleType.clientRoleAudience,
        ),
      );
      await _engine!.setClientRole(role: ClientRoleType.clientRoleAudience);
    } catch (e) {
      debugPrint('[LIVE_COHOST][LOCAL_DEMOTION_ERROR] error=$e');
    }

    if (notifyBackend && localParticipant != null) {
      await _notifyCoHostDeparture(localParticipant);
    }
    _currentRole = LiveParticipantRole.audience;
    _joinState = GuestJoinState.audience;

    if (_localAgoraUid != null) {
      _participants.remove(_localAgoraUid);
    }

    notifyListeners();
  }

  LiveParticipant? get _localCoHostParticipant {
    final uid = _localAgoraUid;
    if (_currentRole != LiveParticipantRole.coHost || uid == null) return null;
    return _participants[uid];
  }

  Future<void> _notifyCoHostDeparture(LiveParticipant participant) async {
    if (_coHostDepartureNotified) return;
    _coHostDepartureNotified = true;

    // REST is authoritative and still works when the live socket is
    // reconnecting. Socket notification is retained for immediate UI updates.
    await Future.wait<void>([
      _notifyCoHostDepartureByRest(participant),
      _notifyCoHostDepartureBySocket(participant),
    ]);
  }

  Future<void> _notifyCoHostDepartureByRest(LiveParticipant participant) async {
    try {
      await sl<SocialMediaLiveRepository>().leaveCohost(
        liveId: participant.liveId,
      );
    } catch (e) {
      debugPrint('[LIVE_COHOST][LEAVE_REST_ERROR] error=$e');
    }
  }

  Future<void> _notifyCoHostDepartureBySocket(
    LiveParticipant participant,
  ) async {
    try {
      final ack = await _socketService.notifyCoHostLeft(
        liveId: participant.liveId,
        userId: participant.appUserId,
      );
      if (!ack.success) {
        debugPrint(
          '[LIVE_COHOST][LEAVE_SOCKET_REJECTED] '
          'code=${ack.code} message=${ack.message}',
        );
      }
    } catch (e) {
      debugPrint('[LIVE_COHOST][LEAVE_SOCKET_ERROR] error=$e');
    }
  }

  Future<void> toggleLocalMicrophone() async {
    _isMicrophoneMuted = !_isMicrophoneMuted;
    await _engine?.muteLocalAudioStream(_isMicrophoneMuted);
    if (_localAgoraUid != null && _participants.containsKey(_localAgoraUid)) {
      final p = _participants[_localAgoraUid!]!;
      _participants[_localAgoraUid!] = p.copyWith(
        isMicrophoneMuted: _isMicrophoneMuted,
      );

      await _socketService.updateCoHostMediaState(
        liveId: p.liveId,
        userId: p.appUserId,
        microphoneMuted: _isMicrophoneMuted,
      );
    }
    notifyListeners();
  }

  Future<void> toggleLocalCamera() async {
    _isCameraEnabled = !_isCameraEnabled;
    await _engine?.enableLocalVideo(_isCameraEnabled);
    if (_localAgoraUid != null && _participants.containsKey(_localAgoraUid)) {
      final p = _participants[_localAgoraUid!]!;
      _participants[_localAgoraUid!] = p.copyWith(
        isCameraEnabled: _isCameraEnabled,
      );

      await _socketService.updateCoHostMediaState(
        liveId: p.liveId,
        userId: p.appUserId,
        cameraEnabled: _isCameraEnabled,
      );
    }
    notifyListeners();
  }

  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  Future<void> leaveSession({bool notifyBackend = true}) async {
    debugPrint(
      '[LIVE_RTC][LEAVE_START] enginePresent=${_engine != null} '
      'role=$_currentRole joined=$_isJoined',
    );
    final localParticipant = _localCoHostParticipant;
    _isJoined = false;
    final departureFuture = notifyBackend && localParticipant != null
        ? _notifyCoHostDeparture(localParticipant)
        : Future<void>.value();
    if (_engine != null) {
      await _engine!.leaveChannel();
      await _engine!.release();
      _engine = null;
    }
    await departureFuture;
    _isJoined = false;
    _participants.clear();
    _speakingTracker.clear();
    _currentRole = LiveParticipantRole.audience;
    _joinState = GuestJoinState.audience;
    debugPrint('[LIVE_RTC][LEAVE_COMPLETE]');
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(leaveSession());
    super.dispose();
  }
}
