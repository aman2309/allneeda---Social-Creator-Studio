import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/live/data/models/live_socket_events.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_end_reason.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_clock.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import '../../domain/repositories/live_repository.dart';
import '../../domain/entities/guest_request.dart';
import '../../domain/entities/invite_guest.dart';
import '../../domain/entities/guest_invite_accept_result.dart';
import '../../domain/entities/moderator_control.dart';
import '../../domain/entities/moderator.dart';
import '../../domain/entities/live_stats.dart';
import '../../domain/entities/live_viewer.dart';
import '../../domain/entities/social_media_live.dart';
import '../../domain/entities/live_settings.dart';
import '../../domain/entities/live_session_summary_data.dart';
import '../../domain/entities/live_share_data.dart';
import '../../data/models/live_comment_settings_request_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/app_snackbar.dart';

import '../../domain/usecases/publish_live_replay_use_case.dart';
import '../../domain/usecases/discard_live_recording_use_case.dart';

/// Provider for social media live streams
class SocialMediaLiveProvider extends ChangeNotifier {
  SocialMediaLiveProvider(
    this._repository,
    this._socketService,
    this._publishLiveReplay,
    this._discardLiveRecording,
    this._liveStreamingService,
  ) {
    _liveStreamingService.addListener(_onStreamingServiceUpdate);
  }

  final SocialMediaLiveRepository _repository;
  final LiveSocketService _socketService;
  final PublishLiveReplayUseCase _publishLiveReplay;
  final DiscardLiveRecordingUseCase _discardLiveRecording;
  final LiveStreamingRepository _liveStreamingService;

  StreamSubscription? _statsSub;
  StreamSubscription? _viewerJoinedSub;
  StreamSubscription? _viewerLeftSub;
  StreamSubscription? _liveEndedSub;
  StreamSubscription? _announcementSub;
  StreamSubscription? _liveStateChangedSub;
  StreamSubscription? _sessionSnapshotSub;
  StreamSubscription? _guestLimitUpdatedSub;
  StreamSubscription? _connectionSub;
  Timer? _sessionReconciliationTimer;
  bool _isReconcilingSession = false;
  bool _isDisposed = false;

  /// App-side infrastructure for a backend presence TTL (see
  /// LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md) — emits `live:host-heartbeat`
  /// periodically while this client is the host of an active Live. Inert
  /// until the backend consumes it.
  Timer? _hostHeartbeatTimer;
  static const Duration hostHeartbeatInterval = Duration(seconds: 15);

  // New co-host subscriptions
  StreamSubscription? _guestRequestReceivedSub;
  StreamSubscription? _guestRequestAcceptedSub;
  StreamSubscription? _guestRequestRejectedSub;
  StreamSubscription? _coHostJoinedSub;
  StreamSubscription? _coHostLeftSub;
  StreamSubscription? _coHostRemovedSub;
  StreamSubscription? _coHostMediaStateSub;
  StreamSubscription? _participantsSnapshotSub;

  String? _activeLiveId;
  final Set<String> _activeLiveAliases = <String>{};
  final Set<String> _requestedLiveIds = <String>{};

  bool hasRequested(String liveId) => _requestedLiveIds.contains(liveId);

  String? _currentUserId;
  void setCurrentUserId(String? userId) {
    _currentUserId = userId;
    if (!_isDisposed) notifyListeners();
  }

  bool _matchesActiveLiveId(
    String candidate, {
    String? alternateId,
    bool allowWhenNoActiveLive = false,
  }) {
    final active = _activeLiveId;
    if (active == null) return allowWhenNoActiveLive;
    if (candidate == active || _activeLiveAliases.contains(candidate)) {
      return true;
    }
    if (alternateId != null &&
        (alternateId == active || _activeLiveAliases.contains(alternateId))) {
      return true;
    }

    return _liveStreams.any((live) {
      final identifiers = <String>{live.id, live.socialMediaLiveId.toString()};
      return identifiers.contains(active) && identifiers.contains(candidate);
    });
  }

  LiveSessionStatus _statusFromSocket(String status) {
    return switch (status.trim().toLowerCase()) {
      'preparing' => LiveSessionStatus.preparing,
      'starting' => LiveSessionStatus.starting,
      'active' => LiveSessionStatus.active,
      'paused' => LiveSessionStatus.paused,
      'reconnecting' => LiveSessionStatus.reconnecting,
      'ending' => LiveSessionStatus.ending,
      'ended' => LiveSessionStatus.ended,
      'failed' => LiveSessionStatus.failed,
      'recording_finalizing' ||
      'recordingfinalizing' => LiveSessionStatus.recordingFinalizing,
      'recording_uploading' ||
      'recordinguploading' => LiveSessionStatus.recordingUploading,
      'recording_processing' ||
      'recordingprocessing' => LiveSessionStatus.recordingProcessing,
      'replay_published' ||
      'replaypublished' => LiveSessionStatus.replayPublished,
      'recording_failed' ||
      'recordingfailed' => LiveSessionStatus.recordingFailed,
      'discarded' => LiveSessionStatus.discarded,
      _ => LiveSessionStatus.reconnecting,
    };
  }

  LiveSocketConnectionState _connectionState =
      LiveSocketConnectionState.disconnected;
  LiveSocketConnectionState get connectionState => _connectionState;

  LiveSessionStatus _sessionStatus = LiveSessionStatus.preparing;
  LiveSessionStatus get sessionStatus => _sessionStatus;

  LiveSessionClock? _sessionClock;
  LiveSessionClock? get sessionClock => _sessionClock;

  // Local media state preserved during session pause
  bool _cameraEnabledBeforeSessionPause = true;
  bool _microphoneEnabledBeforeSessionPause = false;

  bool _isLoading = false;
  bool _isInviting = false;

  bool get isInviting => _isInviting;
  String? _error;
  List<SocialMediaLive> _liveStreams = [];
  int _currentPage = 1;
  bool _hasMore = true;

  // Participant registry
  final Map<int, LiveParticipant> _participants = {};
  final Map<int, Timer> _participantDisconnectTimers = {};
  final Set<int> _rtcOfflineParticipantUids = {};
  static const Duration participantReconnectGracePeriod = Duration(seconds: 10);
  List<LiveParticipant> get participants =>
      _participants.values.toList()
        ..sort((a, b) => a.seatIndex.compareTo(b.seatIndex));

  void onAgoraUserJoined(
    int uid, {
    LiveParticipantRole role = LiveParticipantRole.coHost,
  }) {
    debugPrint('[LIVE_PARTICIPANT][JOINED_CALLBACK] uid=$uid role=$role');
    if (uid == 0) return;
    _rtcOfflineParticipantUids.remove(uid);
    _participantDisconnectTimers.remove(uid)?.cancel();
    if (!_participants.containsKey(uid)) {
      debugPrint('[LIVE_PARTICIPANT][ADDING_PLACEHOLDER] uid=$uid');
      _participants[uid] = LiveParticipant(
        appUserId: '',
        agoraUid: uid,
        liveId: _activeLiveId ?? '',
        role: role,
        seatIndex: _participants.length,
        displayName:
            'User ${uid.toString().substring(0, uid.toString().length > 4 ? 4 : uid.toString().length)}',
        connectionState: LiveParticipantConnectionState.connected,
        joinedAt: DateTime.now(),
      );
      notifyListeners();
    } else {
      // Update existing participant to connected state
      final existing = _participants[uid]!;
      if (existing.connectionState !=
              LiveParticipantConnectionState.connected ||
          existing.role != role) {
        _participants[uid] = existing.copyWith(
          connectionState: LiveParticipantConnectionState.connected,
          role: role,
        );
        notifyListeners();
      }
    }
  }

  void onParticipantMediaChanged(
    int uid, {
    bool? isVideoAvailable,
    bool? isCameraEnabled,
    bool? isMicrophoneMuted,
  }) {
    if (_participants.containsKey(uid)) {
      var p = _participants[uid]!;
      bool changed = false;
      if (isVideoAvailable != null && p.isVideoAvailable != isVideoAvailable) {
        p = p.copyWith(isVideoAvailable: isVideoAvailable);
        changed = true;
      }
      if (isCameraEnabled != null && p.isCameraEnabled != isCameraEnabled) {
        p = p.copyWith(isCameraEnabled: isCameraEnabled);
        changed = true;
      }
      if (isMicrophoneMuted != null &&
          p.isMicrophoneMuted != isMicrophoneMuted) {
        p = p.copyWith(isMicrophoneMuted: isMicrophoneMuted);
        changed = true;
      }
      if (changed) {
        _participants[uid] = p;
        notifyListeners();
      }
    }
  }

  void onParticipantSpeaking(int uid, bool isSpeaking) {
    if (_participants.containsKey(uid)) {
      final p = _participants[uid]!;
      if (p.isSpeaking != isSpeaking) {
        _participants[uid] = p.copyWith(isSpeaking: isSpeaking);
        notifyListeners();
      }
    }
  }

  void _onStreamingServiceUpdate() {
    final speakingUids = _liveStreamingService.speakingUids;
    bool changed = false;
    for (var uid in _participants.keys) {
      final isSpeaking = speakingUids.contains(uid);
      if (_participants[uid]!.isSpeaking != isSpeaking) {
        _participants[uid] = _participants[uid]!.copyWith(
          isSpeaking: isSpeaking,
        );
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void onAgoraUserOffline(int uid) {
    final participant = _participants[uid];
    if (participant == null) return;

    _rtcOfflineParticipantUids.add(uid);
    _participantDisconnectTimers.remove(uid)?.cancel();
    _participants[uid] = participant.copyWith(
      connectionState: LiveParticipantConnectionState.reconnecting,
      isVideoAvailable: false,
      isAudioAvailable: false,
    );
    if (!_isDisposed) notifyListeners();

    // Agora reports the same offline callback for a short network interruption
    // and for an app/process termination. Keep the seat briefly so a genuine
    // reconnect is stable, then remove it if Agora never reports a rejoin.
    _participantDisconnectTimers[uid] = Timer(
      participantReconnectGracePeriod,
      () {
        _participantDisconnectTimers.remove(uid);
        if (_rtcOfflineParticipantUids.remove(uid)) {
          debugPrint(
            '[LIVE_PARTICIPANT][DISCONNECT_EXPIRED] uid=$uid '
            'role=${participant.role}',
          );
          _participants.remove(uid);
          notifyListeners();
        }
      },
    );
  }

  void onLocalParticipantJoined(LiveParticipant participant) {
    _participants[participant.agoraUid] = participant;
    notifyListeners();
  }

  void setHostParticipant({
    required String userId,
    required int agoraUid,
    required String displayName,
    String? avatarUrl,
  }) {
    if (_participants.values.any((p) => p.role == LiveParticipantRole.host)) {
      return;
    }

    _participants[agoraUid] = LiveParticipant(
      appUserId: userId,
      agoraUid: agoraUid,
      liveId: _activeLiveId ?? '',
      role: LiveParticipantRole.host,
      seatIndex: 0,
      displayName: displayName,
      avatarUrl: avatarUrl,
      isLocal: true,
      connectionState: LiveParticipantConnectionState.connected,
      joinedAt: DateTime.now(),
      source: LiveParticipantSource.hostLocal,
    );
    notifyListeners();
  }

  List<LiveViewer> _viewers = [];
  List<LiveViewer> _filteredViewers = [];

  bool _isViewerLoading = false;
  bool _isRemovingViewer = false;

  List<LiveViewer> get viewers => _filteredViewers.where((v) {
    if (_currentUserId == null) return true;
    return v.userId != _currentUserId && v.user.id != _currentUserId;
  }).toList();

  bool get isViewerLoading => _isViewerLoading;

  bool get isRemovingViewer => _isRemovingViewer;

  LiveStats? _liveStats;

  bool _isStatsLoading = false;

  LiveStats? get liveStats => _liveStats;

  bool get isStatsLoading => _isStatsLoading;

  LiveSessionSummaryData? _liveSummary;
  LiveSessionSummaryData? get liveSummary => _liveSummary;
  bool _isSummaryLoading = false;
  bool get isSummaryLoading => _isSummaryLoading;

  List<SocialMediaLive> _savedLives = [];
  List<SocialMediaLive> get savedLives => _savedLives;
  bool _isLoadingSavedLives = false;
  bool get isLoadingSavedLives => _isLoadingSavedLives;

  List<SocialMediaLive> _highlightedLives = [];
  List<SocialMediaLive> get highlightedLives => _highlightedLives;
  bool _isLoadingHighlightedLives = false;
  bool get isLoadingHighlightedLives => _isLoadingHighlightedLives;

  int? _viewerCount;
  int get viewerCount {
    int count = _viewerCount ?? _liveStats?.viewerCount ?? 0;

    // Check if current user is broadcasting (Host or Co-host)
    final isBroadcaster = _participants.values.any((p) => p.isLocal);

    // Check if current user is in viewer list
    final isViewer =
        _currentUserId != null &&
        _viewers.any((v) => v.userId == _currentUserId);

    // If I'm broadcasting or in the viewers list, decrement count for display
    if (isBroadcaster || isViewer) {
      count = (count - 1).clamp(0, 999999);
    }
    return count;
  }

  bool get hasRealtimeStats => _viewerCount != null;

  String get liveDuration => _liveStats?.duration ?? "00:00:00";

  GiftGoal? get giftGoal => _liveStats?.giftGoal;

  //=====================================================
  // ANNOUNCEMENT
  //=====================================================

  String? _announcementText;
  bool _announcementEnabled = false;

  /// Null/empty whenever there's nothing to show — pinned announcement
  /// banner, hidden by the host's toggle, or never set for this session.
  String? get announcementText =>
      (_announcementEnabled && (_announcementText?.trim().isNotEmpty ?? false))
      ? _announcementText
      : null;

  bool get announcementEnabled => _announcementEnabled;

  //=====================================================
  // HOST AUDIO / RECORDING PREFERENCES (local to this device; no server
  // persistence — see the More sheet's "Remove background noise" and
  // "Download LIVE" rows)
  //=====================================================

  bool _noiseSuppressionEnabled = false;
  bool get noiseSuppressionEnabled => _noiseSuppressionEnabled;

  Future<void> setNoiseSuppression(bool enabled) async {
    _noiseSuppressionEnabled = enabled;
    notifyListeners();
    try {
      await _liveStreamingService.setNoiseSuppression(enabled);
    } catch (e) {
      debugPrint('[LIVE_AUDIO][NOISE_SUPPRESSION_FAILED] error=$e');
    }
  }

  /// When true, LiveSummaryPage auto-runs the same download flow the host
  /// would otherwise tap manually, as soon as the live ends, and shows the
  /// manual "Download" action. Defaults on; turning it off in the More
  /// sheet also hides that action from the summary screen entirely.
  bool _autoDownloadEnabled = true;
  bool get autoDownloadEnabled => _autoDownloadEnabled;

  void setAutoDownloadEnabled(bool enabled) {
    _autoDownloadEnabled = enabled;
    notifyListeners();
  }

  Future<bool> sendAnnouncement({
    required String text,
    required bool enabled,
  }) async {
    if (_activeLiveId == null) return false;
    // The announcement endpoint requires the Mongo _id (24-hex), same rule
    // as addUser/guests-invite/guest-limit — _activeLiveId itself is often
    // the numeric socialMediaLiveId (whichever id the viewer joined with),
    // so resolve the Mongo form out of the tracked aliases instead of
    // assuming _activeLiveId already is one.
    final liveMongoId = <String>{_activeLiveId!, ..._activeLiveAliases}
        .firstWhere(
          (id) => RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(id),
          orElse: () => _activeLiveId!,
        );
    try {
      final result = await _repository.sendLiveAnnouncement(
        liveId: liveMongoId,
        text: text,
        enabled: enabled,
      );
      // Use the server's authoritative values (e.g. it forces enabled:false
      // when text is empty) rather than echoing back what was sent.
      _announcementText = result.text;
      _announcementEnabled = result.enabled;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[LIVE_ANNOUNCEMENT][SEND_FAILED] error=$e');
      return false;
    }
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<SocialMediaLive> get liveStreams => _liveStreams;
  bool get hasMore => _hasMore;

  /// Flips `isFollowedByMe` on every cached live stream created by [hostId]
  /// after a successful follow/unfollow elsewhere (e.g. the live viewer's
  /// own Follow button). Without this, `isFollowedByMe` only reflects the
  /// value from the last list fetch, so a card rebuild (feed scroll,
  /// pull-to-refresh) would show "Follow" again right after the user just
  /// followed the host.
  void updateHostFollowedState(String hostId, bool isFollowed) {
    bool changed = false;
    for (var i = 0; i < _liveStreams.length; i++) {
      final createdBy = _liveStreams[i].createdBy;
      final matches =
          createdBy != null &&
          (createdBy.id == hostId || createdBy.userId.toString() == hostId);
      if (matches && _liveStreams[i].isFollowedByMe != isFollowed) {
        _liveStreams[i] = _liveStreams[i].copyWith(isFollowedByMe: isFollowed);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  /// True when the current/last join attempt was rejected by the live's
  /// privacy setting (REST 403 or socket `LIVE_ACCESS_DENIED`), as opposed
  /// to a generic failure or the live simply having ended.
  bool _accessDenied = false;
  bool get accessDenied => _accessDenied;

  //=====================================================
  // INVITE GUEST
  //=====================================================

  List<InviteGuest> _inviteGuests = [];

  List<InviteGuest> _filteredInviteGuests = [];

  List<InviteGuest> get inviteGuests => _filteredInviteGuests;

  bool _inviteGuestLoading = false;

  bool get inviteGuestLoading => _inviteGuestLoading;

  final Set<String> _sendingGuestInviteIds = <String>{};
  bool isSendingGuestInvite(String userId) =>
      _sendingGuestInviteIds.contains(userId);

  Set<String> _selectedGuestIds = {};

  Set<String> get selectedGuestIds => _selectedGuestIds;

  bool _sendingInvite = false;

  bool get sendingInvite => _sendingInvite;

  /// Host-configured number of open guest seats (0-9). While this is 0,
  /// viewers cannot request to join and no empty seat tiles are shown.
  int _maxGuestSlots = 0;

  int get maxGuestSlots => _maxGuestSlots;

  void setMaxGuestSlots(int value) {
    _maxGuestSlots = value.clamp(0, 9);
    notifyListeners();
  }

  /// Host-only. Changes the persisted guest limit mid-broadcast without
  /// re-sending invites; the backend broadcasts `live:guest-limit-updated`
  /// to the room so every other client picks up the new value too.
  Future<bool> updateGuestLimit({
    required String liveId,
    required int maxGuestSlots,
  }) async {
    try {
      final updated = await _repository.updateGuestLimit(
        liveId: liveId,
        maxGuestSlots: maxGuestSlots,
      );
      setMaxGuestSlots(updated);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  //=====================================================
  // REQUEST TAB
  //=====================================================

  List<GuestRequest> _guestRequests = [];

  List<GuestRequest> get guestRequests => _guestRequests;

  bool _requestLoading = false;

  bool get requestLoading => _requestLoading;

  String? _processingRequestUserId;

  String? get processingRequestUserId => _processingRequestUserId;

  final Set<String> _acceptedWaitingForGuest = {};
  bool isWaitingForGuest(String userId) =>
      _acceptedWaitingForGuest.contains(userId);

  //=====================================================
  // MODERATOR
  //=====================================================

  List<Moderator> _moderators = [];

  List<Moderator> get moderators => _moderators;

  List<Moderator> _addMoreModerators = [];

  List<Moderator> get addMoreModerators => _addMoreModerators;

  bool _moderatorLoading = false;

  bool get moderatorLoading => _moderatorLoading;

  String? _moderatorActionUserId;

  String? get moderatorActionUserId => _moderatorActionUserId;

  //=====================================================
  // MODERATOR CONTROLS
  //=====================================================

  ModeratorControl? _moderatorControls;

  ModeratorControl? get moderatorControls => _moderatorControls;

  void clearModeratorControls() {
    _moderatorControls = null;
  }

  bool _controlsLoading = false;

  bool get controlsLoading => _controlsLoading;

  bool _updatingControls = false;

  bool get updatingControls => _updatingControls;

  //=====================================================
  // COMMENT SETTING
  //=====================================================

  bool _isUpdatingLiveSettings = false;

  bool get isUpdatingLiveSettings => _isUpdatingLiveSettings;

  //=====================================================
  // SEARCH
  //=====================================================

  Timer? _searchDebounce;

  // Observable for acceptance
  final _onAcceptedController =
      StreamController<LiveGuestAcceptedEvent>.broadcast();
  Stream<LiveGuestAcceptedEvent> get onAccepted => _onAcceptedController.stream;

  // Observable for rejection
  final _onRejectedController =
      StreamController<LiveGuestRejectedEvent>.broadcast();
  Stream<LiveGuestRejectedEvent> get onRejected => _onRejectedController.stream;

  // Observable for co-host removal (self)
  final _onRemovedController = StreamController<String>.broadcast();
  Stream<String> get onRemoved => _onRemovedController.stream;

  //=====================================================
  // SOCKET INTEGRATION
  //=====================================================

  Future<void> initSocket({
    required String baseUrl,
    required String accessToken,
  }) async {
    await _socketService.connect(baseUrl: baseUrl, accessToken: accessToken);
    _connectionSub?.cancel();
    _connectionSub = _socketService.connectionStatus.listen((status) {
      _connectionState = status;
      if (status == LiveSocketConnectionState.connected &&
          _activeLiveId != null) {
        // Re-join room on reconnect
        unawaited(_rejoinLiveRoom());
      }
      notifyListeners();
    });
  }

  Future<void> _rejoinLiveRoom() async {
    final liveId = _activeLiveId;
    if (liveId == null) return;

    _sessionStatus = LiveSessionStatus.reconnecting;
    notifyListeners();
    final ack = await _socketService.joinLive(liveId: liveId);
    debugPrint(
      '[LIVE_PROVIDER][REJOIN_ACK] success=${ack.success} code=${ack.code} '
      'data=${ack.data}',
    );
    if (ack.liveId != null) _activeLiveAliases.add(ack.liveId!);
    if (ack.socialMediaLiveId != null) {
      _activeLiveAliases.add(ack.socialMediaLiveId.toString());
    }
    if (!ack.success && (ack.code == 'LIVE_ENDED' || ack.status == 'ended')) {
      await handleLiveEnded(
        liveId: ack.liveId ?? liveId,
        reason: LiveEndReason.serverEnded,
      );
      return;
    }
    if (!ack.success && ack.code == 'LIVE_ACCESS_DENIED') {
      _accessDenied = true;
      _sessionStatus = LiveSessionStatus.failed;
      _error = ack.message.isEmpty
          ? 'You do not have permission to view this live'
          : ack.message;
      AppSnackbar.showWarning(_error!);
      notifyListeners();
      return;
    }
    if (!ack.success) {
      _sessionStatus = LiveSessionStatus.failed;
      _error = ack.message.isEmpty
          ? 'Unable to reconnect to live'
          : ack.message;
      notifyListeners();
      return;
    }

    // The following session snapshot remains authoritative, but applying the
    // ack immediately prevents the UI staying in reconnecting if delivery is
    // delayed.
    _sessionStatus = _statusFromSocket(ack.status ?? 'active');
    notifyListeners();
  }

  StreamSubscription? _viewerMutedSub;

  Future<void> joinLiveRoom(
    String liveId, {
    Iterable<String> aliases = const <String>[],
  }) async {
    debugPrint('[LIVE_PROVIDER] joinLiveRoom request: $liveId');
    if (_activeLiveId == liveId &&
        _connectionState == LiveSocketConnectionState.connected) {
      _activeLiveAliases.addAll(aliases.where((id) => id.isNotEmpty));
      debugPrint(
        '[LIVE_PROVIDER] Already joined and connected to live room: $liveId',
      );
      return;
    }

    if (_activeLiveId != null && _activeLiveId != liveId) {
      await leaveLiveRoom();
    }

    _activeLiveId = liveId;
    _activeLiveAliases
      ..clear()
      ..add(liveId)
      ..addAll(aliases.where((id) => id.isNotEmpty));
    _error = null;
    _accessDenied = false;
    _sessionStatus = LiveSessionStatus.starting;
    _viewerCount = null; // Reset to uninitialized state
    _sessionClock = LiveSessionClock(startedAt: DateTime.now());
    debugPrint('[LIVE_PROVIDER] Joining live room: $liveId');

    // Subscribe to events (only once per join request)
    _cancelSocketSubscriptions();
    _setupSocketSubscriptions(liveId);

    // Verify live status with REST API to keep list in sync
    try {
      final latestLive = await _repository.getSocialMediaLive(liveId);
      final index = _liveStreams.indexWhere(
        (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
      );
      if (index != -1) {
        _liveStreams[index] = latestLive;
        notifyListeners();
      }

      // Seed this device's guest-limit setting from the host's real,
      // persisted value so viewer/co-host grids stop guessing (previously
      // always 0 on non-host devices — see live_viewer_widget.dart).
      if (latestLive.maxGuestSlots != null) {
        setMaxGuestSlots(latestLive.maxGuestSlots!);
      }

      if (!latestLive.status) {
        _sessionStatus = LiveSessionStatus.ended;
        _error = "Live has ended";
        notifyListeners();
        return; // Don't even try to join socket if it's already ended
      }
    } catch (e) {
      debugPrint('[LIVE_PROVIDER] Failed to verify live status: $e');
      // If we get a 404 or similar, it means the live is definitely gone
      if (e.toString().toLowerCase().contains('not found') ||
          e.toString().toLowerCase().contains('404')) {
        final index = _liveStreams.indexWhere(
          (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
        );
        if (index != -1) {
          _liveStreams[index] = _liveStreams[index].copyWith(status: false);
          notifyListeners();
        }
        _error = "Live has ended";
        notifyListeners();
        return;
      }
      // Live's privacy setting (followers/private) rejected this viewer —
      // the socket join we're about to attempt would be rejected the same
      // way, so short-circuit here instead of waiting on a round trip.
      if (e is ServerException && e.statusCode == 403) {
        _accessDenied = true;
        _sessionStatus = LiveSessionStatus.failed;
        _error = e.message.isEmpty
            ? 'You do not have permission to view this live'
            : e.message;
        AppSnackbar.showWarning(_error!);
        notifyListeners();
        return;
      }
    }

    final ack = await _socketService.joinLive(liveId: liveId);
    debugPrint(
      '[LIVE_PROVIDER] Join result: success=${ack.success} code=${ack.code} '
      'message=${ack.message} data=${ack.data}',
    );

    if (ack.liveId != null) _activeLiveAliases.add(ack.liveId!);
    if (ack.socialMediaLiveId != null) {
      _activeLiveAliases.add(ack.socialMediaLiveId.toString());
    }

    if (!ack.success &&
        (ack.code == 'LIVE_ENDED' ||
            ack.status == 'ended' ||
            ack.message.toLowerCase().contains('end'))) {
      _sessionStatus = LiveSessionStatus.ended;
      _error = "Live has ended";
      // Update status in list as well
      final index = _liveStreams.indexWhere(
        (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
      );
      if (index != -1) {
        _liveStreams[index] = _liveStreams[index].copyWith(status: false);
      }
      notifyListeners();
    } else if (!ack.success && ack.code == 'LIVE_ACCESS_DENIED') {
      _accessDenied = true;
      _sessionStatus = LiveSessionStatus.failed;
      _error = ack.message.isEmpty
          ? 'You do not have permission to view this live'
          : ack.message;
      AppSnackbar.showWarning(_error!);
      notifyListeners();
    } else if (!ack.success) {
      _sessionStatus = LiveSessionStatus.failed;
      _error = ack.message.isEmpty ? 'Unable to join live' : ack.message;
      notifyListeners();
    } else {
      _sessionStatus = _statusFromSocket(ack.status ?? 'active');
      _startSessionReconciliation();
      notifyListeners();
    }
  }

  void _setupSocketSubscriptions(String liveId) {
    _statsSub = _socketService.stats.listen((event) {
      _liveStats = LiveStats(
        viewerCount: event.viewerCount,
        duration: event.duration,
        giftGoal: event.giftGoal,
      );
      _viewerCount = event.viewerCount;

      // Reconcile clock with server duration if needed
      // parse duration HH:mm:ss
      final parts = event.duration.split(RegExp(r'[:.]'));
      if (parts.length == 3) {
        final hours = int.tryParse(parts[0]) ?? 0;
        final minutes = int.tryParse(parts[1]) ?? 0;
        final seconds = int.tryParse(parts[2]) ?? 0;
        final duration = Duration(
          hours: hours,
          minutes: minutes,
          seconds: seconds,
        );

        if (_sessionClock != null &&
            _sessionStatus != LiveSessionStatus.paused) {
          _sessionClock = _sessionClock!.copyWith(
            serverDuration: duration,
            synchronizedAt: DateTime.now(),
          );
        } else {
          _sessionClock ??= LiveSessionClock(
            startedAt: DateTime.now().subtract(duration),
            serverDuration: duration,
            synchronizedAt: DateTime.now(),
            isRunning: _sessionStatus == LiveSessionStatus.active,
          );
        }
      }

      notifyListeners();
    });

    _viewerJoinedSub = _socketService.viewerJoined.listen((event) {
      final exists = _viewers.any((v) => v.userId == event.userId);
      // Only count a genuinely new viewer. A duplicate "joined" event for
      // someone already in `_viewers` (e.g. from a reconnect re-emitting
      // the same event) must not inflate the count when the list itself
      // correctly no-ops for that case.
      if (!exists && _viewerCount != null) _viewerCount = _viewerCount! + 1;
      if (!exists) {
        final newViewer = LiveViewer(
          id: 'temp_${event.userId}',
          userId: event.userId,
          status: 'active',
          isMuted: false,
          joinedAt: DateTime.now(),
          user: LiveViewerUser(
            id: event.userId,
            firstName: event.firstName,
            lastName: event.lastName,
            email: '',
            userId: int.tryParse(event.userId) ?? 0,
          ),
        );
        _viewers.add(newViewer);
        _filteredViewers = List.from(_viewers);
        notifyListeners();
      }
    });

    _viewerLeftSub = _socketService.viewerLeft.listen((userId) {
      // Same reasoning as viewerJoined: only decrement for a viewer we
      // actually had, so a duplicate "left" event can't double-decrement.
      final existed = _viewers.any((v) => v.userId == userId);
      if (existed && _viewerCount != null && _viewerCount! > 0) {
        _viewerCount = _viewerCount! - 1;
      }
      _viewers.removeWhere((v) => v.userId == userId);
      _filteredViewers = List.from(_viewers);
      notifyListeners();
    });

    _viewerMutedSub = _socketService.viewerMuted.listen((event) {
      final index = _viewers.indexWhere((v) => v.userId == event.userId);
      if (index != -1) {
        final v = _viewers[index];
        _viewers[index] = LiveViewer(
          id: v.id,
          userId: v.userId,
          status: v.status,
          isMuted: event.isMuted,
          joinedAt: v.joinedAt,
          leftAt: v.leftAt,
          user: v.user,
        );
        _filteredViewers = List.from(_viewers);
        notifyListeners();
      }
    });

    _announcementSub = _socketService.announcements.listen((event) {
      final numericId = event.socialMediaLiveId?.toString();
      if (!_matchesActiveLiveId(event.liveId, alternateId: numericId)) return;
      _announcementText = event.text;
      _announcementEnabled = event.enabled;
      notifyListeners();
    });

    _liveEndedSub = _socketService.liveEnded.listen((event) {
      debugPrint(
        '[LIVE_SESSION][END_RECEIVED] liveId=${event.liveId} '
        'socialMediaLiveId=${event.socialMediaLiveId} active=$_activeLiveId',
      );
      final numericId = event.socialMediaLiveId?.toString();
      if (!_matchesActiveLiveId(event.liveId, alternateId: numericId)) {
        debugPrint('[LIVE_SESSION][END_IGNORED] liveId mismatch');
        return;
      }
      _activeLiveAliases.add(event.liveId);
      if (numericId != null) _activeLiveAliases.add(numericId);
      unawaited(
        handleLiveEnded(
          liveId: event.liveId,
          endedBy: event.endedBy,
          endedAt: event.endedAt,
          recording: event.recording,
          reason: LiveEndReason.serverEnded,
        ),
      );
    });

    _liveStateChangedSub = _socketService.liveStateChanged.listen((event) {
      final numericId = event.socialMediaLiveId?.toString();
      if (!_matchesActiveLiveId(event.liveId, alternateId: numericId)) {
        debugPrint(
          '[LIVE_PROVIDER][STATE_CHANGED_IGNORED] liveId mismatch: '
          'event=${event.liveId} socialMediaLiveId=$numericId '
          'active=$_activeLiveId aliases=$_activeLiveAliases',
        );
        return;
      }
      _activeLiveAliases.add(event.liveId);
      if (numericId != null) _activeLiveAliases.add(numericId);
      debugPrint('[LIVE_PROVIDER][STATE_CHANGED] status=${event.status}');

      final socketStatus = _statusFromSocket(event.status);
      if (socketStatus.isTerminal) {
        unawaited(
          handleLiveEnded(
            liveId: event.liveId,
            reason: LiveEndReason.serverEnded,
          ),
        );
        return;
      }

      if (event.status == 'paused') {
        if (_sessionStatus == LiveSessionStatus.paused) return;

        _sessionStatus = LiveSessionStatus.paused;

        // Save local media state if we are a broadcaster
        final localParticipants = _participants.values
            .where((p) => p.isLocal)
            .toList();
        if (localParticipants.isNotEmpty) {
          _cameraEnabledBeforeSessionPause =
              localParticipants.first.isCameraEnabled;
          _microphoneEnabledBeforeSessionPause =
              localParticipants.first.isMicrophoneMuted;
        }

        if (_sessionClock != null) {
          Duration duration = _sessionClock!.serverDuration;
          if (event.duration != null) {
            duration = _parseDuration(event.duration!);
          }
          _sessionClock = _sessionClock!.copyWith(
            pausedAt: event.pausedAt ?? DateTime.now(),
            isRunning: false,
            serverDuration: duration,
            synchronizedAt: DateTime.now(),
          );
        }
      } else if (event.status == 'active') {
        if (_sessionStatus == LiveSessionStatus.active) return;

        _sessionStatus = LiveSessionStatus.active;
        if (_sessionClock != null && _sessionClock!.pausedAt != null) {
          final resumeTime = event.resumedAt ?? DateTime.now();
          final pauseDuration = resumeTime.difference(_sessionClock!.pausedAt!);

          Duration duration = _sessionClock!.serverDuration;
          if (event.duration != null) {
            duration = _parseDuration(event.duration!);
          }

          _sessionClock = _sessionClock!.copyWith(
            clearPausedAt: true,
            accumulatedPausedDuration:
                _sessionClock!.accumulatedPausedDuration + pauseDuration,
            isRunning: true,
            serverDuration: duration,
            synchronizedAt: DateTime.now(),
          );
        }

        // Restore local media state in registry
        for (var uid in _participants.keys) {
          final p = _participants[uid]!;
          if (p.isLocal) {
            _participants[uid] = p.copyWith(
              isCameraEnabled: _cameraEnabledBeforeSessionPause,
              isMicrophoneMuted: _microphoneEnabledBeforeSessionPause,
            );
          }
        }
      }
      notifyListeners();
    });

    _sessionSnapshotSub = _socketService.sessionSnapshot.listen((event) {
      final numericId = event.socialMediaLiveId?.toString();
      if (!_matchesActiveLiveId(event.liveId, alternateId: numericId)) return;
      _activeLiveAliases.add(event.liveId);
      if (numericId != null) _activeLiveAliases.add(numericId);
      debugPrint('[LIVE_PROVIDER][SESSION_SNAPSHOT] status=${event.status}');

      if (event.maxGuestSlots != null) {
        setMaxGuestSlots(event.maxGuestSlots!);
      }

      // Late-joiner replay: show whatever the host already had active
      // instead of waiting for the next live:announcement broadcast.
      _announcementText = event.announcementText;
      _announcementEnabled = event.announcementEnabled;

      final snapshotStatus = _statusFromSocket(event.status);
      if (snapshotStatus.isTerminal) {
        unawaited(
          handleLiveEnded(
            liveId: event.liveId,
            reason: LiveEndReason.serverEnded,
          ),
        );
        return;
      }
      _sessionStatus = snapshotStatus;

      final duration = _parseDuration(event.duration);

      _sessionClock = LiveSessionClock(
        startedAt: event.startedAt,
        pausedAt: event.pausedAt,
        serverDuration: duration,
        synchronizedAt: DateTime.now(),
        isRunning: _sessionStatus == LiveSessionStatus.active,
      );

      _reconcileParticipants(event.participants);
      notifyListeners();
    });

    _guestLimitUpdatedSub = _socketService.guestLimitUpdated.listen((event) {
      final numericId = event.socialMediaLiveId?.toString();
      if (!_matchesActiveLiveId(event.liveId, alternateId: numericId)) return;
      debugPrint(
        '[LIVE_PROVIDER][GUEST_LIMIT_UPDATED] maxGuestSlots=${event.maxGuestSlots}',
      );
      setMaxGuestSlots(event.maxGuestSlots);
    });

    _guestRequestReceivedSub = _socketService.guestRequestReceived.listen((
      event,
    ) {
      if (!_matchesActiveLiveId(event.liveId)) {
        debugPrint(
          '[LIVE_PROVIDER][GUEST_REQUEST_IGNORED] liveId mismatch: event=${event.liveId} active=$_activeLiveId',
        );
        return;
      }
      debugPrint(
        '[LIVE_PROVIDER][GUEST_REQUEST_RECEIVED] from=${event.firstName} (${event.userId})',
      );
      getGuestRequests(liveId: event.liveId);
    });

    _guestRequestAcceptedSub = _socketService.guestRequestAccepted.listen((
      event,
    ) {
      debugPrint(
        '[LIVE_PROVIDER][GUEST_ACCEPTED_SOCKET] liveId=${event.liveId} userId=${event.userId} seat=${event.seatIndex}',
      );

      // Be flexible with ID matching - check numeric ID too if applicable
      final bool liveIdMatch =
          event.liveId == _activeLiveId ||
          event.socialMediaLiveId.toString() == _activeLiveId;

      if (liveIdMatch) {
        debugPrint(
          '[LIVE_PROVIDER][GUEST_ACCEPTED_DISPATCH] Dispatching to listeners',
        );
        _onAcceptedController.add(event);
      } else {
        debugPrint(
          '[LIVE_PROVIDER][GUEST_ACCEPTED_IGNORED] liveId mismatch: event=${event.liveId} active=$_activeLiveId',
        );
      }
    });

    _guestRequestRejectedSub = _socketService.guestRequestRejected.listen((
      event,
    ) {
      debugPrint(
        '[LIVE_PROVIDER][GUEST_REJECTED_SOCKET] liveId=${event.liveId} userId=${event.userId}',
      );

      if (_matchesActiveLiveId(event.liveId)) {
        debugPrint(
          '[LIVE_PROVIDER][GUEST_REJECTED_DISPATCH] Dispatching to listeners',
        );
        _onRejectedController.add(event);
      } else {
        debugPrint(
          '[LIVE_PROVIDER][GUEST_REJECTED_IGNORED] liveId mismatch: event=${event.liveId} active=$_activeLiveId',
        );
      }
    });

    _coHostJoinedSub = _socketService.coHostJoined.listen((event) {
      if (!_matchesActiveLiveId(event.liveId)) return;
      debugPrint(
        '[LIVE_PROVIDER][COHOST_JOINED] userId=${event.userId} uid=${event.agoraUid}',
      );
      _acceptedWaitingForGuest.remove(event.userId);
      _guestRequests.removeWhere((req) => req.userId == event.userId);
      _updateParticipantFromEvent(event);
    });

    _coHostLeftSub = _socketService.coHostLeft.listen((userId) {
      handleCoHostLeft(userId);
    });

    _coHostRemovedSub = _socketService.coHostRemoved.listen((userId) {
      handleCoHostRemoved(userId);
    });

    _coHostMediaStateSub = _socketService.coHostMediaState.listen((event) {
      if (!_matchesActiveLiveId(event.liveId)) return;
      _updateParticipantMediaState(event);
    });

    _participantsSnapshotSub = _socketService.participantsSnapshot.listen((
      snapshot,
    ) {
      debugPrint(
        '[LIVE_PROVIDER][PARTICIPANTS_SNAPSHOT] size=${snapshot.length}',
      );
      _reconcileParticipants(snapshot);
    });
  }

  void _updateParticipantFromEvent(LiveCoHostJoinedEvent event) {
    // agoraUid 0 is the reserved "local" sentinel (used as the map key for
    // whichever participant is this device's own host/co-host). A payload
    // missing agoraUid parses to 0 (see LiveCoHostJoinedEvent.fromJson), so
    // without this guard a malformed event would silently overwrite the
    // local participant's own tile with a remote co-host's data.
    if (event.agoraUid <= 0) {
      debugPrint(
        '[LIVE_PROVIDER][PARTICIPANT_UPDATE_IGNORED] invalid agoraUid=${event.agoraUid} '
        'userId=${event.userId}',
      );
      return;
    }
    debugPrint(
      '[LIVE_PROVIDER][PARTICIPANT_UPDATE] userId=${event.userId} role=${event.role} seat=${event.seatIndex}',
    );
    // This event is a backend-broadcast roster confirmation, not a media
    // toggle — it can arrive as a self-echo right after promoteToCoHost()
    // has already put the real (Agora-driven) camera/mic/local state on
    // this uid. Preserving that existing state, rather than always
    // overwriting from the event's (often stale-default) fields, is the
    // same guard `_reconcileParticipants` already applies below.
    final existing = _participants[event.agoraUid];
    _participants[event.agoraUid] = LiveParticipant(
      appUserId: event.userId,
      agoraUid: event.agoraUid,
      liveId: event.liveId,
      role: event.role == 'host'
          ? LiveParticipantRole.host
          : LiveParticipantRole.coHost,
      seatIndex: event.seatIndex,
      displayName: '${event.firstName} ${event.lastName}',
      avatarUrl: event.userImage,
      isMicrophoneMuted: existing?.isMicrophoneMuted ?? event.microphoneMuted,
      isCameraEnabled: existing?.isCameraEnabled ?? event.cameraEnabled,
      isVideoAvailable: existing?.isVideoAvailable ?? true,
      connectionState: LiveParticipantConnectionState.connected,
      joinedAt: existing?.joinedAt ?? DateTime.now(),
      source: LiveParticipantSource.socket,
      isLocal: existing?.isLocal ?? false,
    );
    notifyListeners();
  }

  void _removeParticipantByUserId(String userId) {
    final removedUids = _participants.entries
        .where((entry) => entry.value.appUserId == userId)
        .map((entry) => entry.key)
        .toList();
    for (final uid in removedUids) {
      _participantDisconnectTimers.remove(uid)?.cancel();
      _rtcOfflineParticipantUids.remove(uid);
      _participants.remove(uid);
    }
    notifyListeners();
  }

  @visibleForTesting
  void handleCoHostLeft(String userId) {
    debugPrint('[LIVE_PROVIDER][COHOST_LEFT] userId=$userId');
    _removeParticipantByUserId(userId);
  }

  @visibleForTesting
  void handleCoHostRemoved(String userId) {
    debugPrint('[LIVE_PROVIDER][COHOST_REMOVED] userId=$userId');
    _removeParticipantByUserId(userId);
    _onRemovedController.add(userId);
  }

  void _updateParticipantMediaState(LiveCoHostMediaStateEvent event) {
    final uid = _participants.keys.firstWhere(
      (k) => _participants[k]?.appUserId == event.userId,
      orElse: () => -1,
    );
    if (uid != -1) {
      var p = _participants[uid]!;
      if (event.microphoneMuted != null) {
        p = p.copyWith(isMicrophoneMuted: event.microphoneMuted);
      }
      if (event.cameraEnabled != null) {
        p = p.copyWith(isCameraEnabled: event.cameraEnabled);
      }
      _participants[uid] = p;
      notifyListeners();
    }
  }

  void _reconcileParticipants(List<LiveCoHostJoinedEvent> snapshot) {
    bool changed = false;
    // See _updateParticipantFromEvent: agoraUid 0 is the reserved "local"
    // sentinel, so a snapshot entry that parsed to 0 (missing/invalid
    // agoraUid in the payload) must never be treated as a real remote
    // participant — it would collide with and overwrite the local tile.
    final Set<int> snapshotUids = snapshot
        .where((e) => e.agoraUid > 0)
        .map((e) => e.agoraUid)
        .toSet();

    // 1. Remove participants that are NOT in the snapshot and NOT local
    final toRemove = _participants.keys
        .where(
          (uid) =>
              !snapshotUids.contains(uid) &&
              !(_participants[uid]?.isLocal ?? false) &&
              _participants[uid]?.connectionState !=
                  LiveParticipantConnectionState.connecting,
        )
        .toList();

    if (toRemove.isNotEmpty) {
      for (var uid in toRemove) {
        _participants.remove(uid);
      }
      changed = true;
    }

    // 2. Add or update participants from snapshot
    for (var event in snapshot) {
      if (event.agoraUid <= 0) {
        debugPrint(
          '[LIVE_PROVIDER][RECONCILE_SKIPPED] invalid agoraUid userId=${event.userId}',
        );
        continue;
      }
      final existing = _participants[event.agoraUid];
      if (_rtcOfflineParticipantUids.contains(event.agoraUid)) {
        // A delayed/stale socket snapshot must not turn an Agora-offline
        // participant back into a connected tile during the grace period.
        continue;
      }
      final role = event.role == 'host'
          ? LiveParticipantRole.host
          : LiveParticipantRole.coHost;

      final updated = LiveParticipant(
        appUserId: event.userId,
        agoraUid: event.agoraUid,
        liveId: event.liveId,
        role: role,
        seatIndex: event.seatIndex,
        displayName: '${event.firstName} ${event.lastName}',
        avatarUrl: event.userImage,
        // This periodic snapshot is a roster heartbeat (who's present, in
        // what seat), not the source of truth for live media state — that
        // comes from Agora's own callbacks (onRemoteVideoStateChanged /
        // onParticipantMediaChanged) and the dedicated coHostMediaState
        // event. Only seed these fields from the snapshot for a
        // participant we've never seen before; otherwise a stale/default
        // `cameraEnabled` in the snapshot payload would repeatedly stomp a
        // camera that is actually on (e.g. right after promoteToCoHost()),
        // flipping every tile back to the "no video" placeholder on every
        // reconcile tick.
        isMicrophoneMuted: existing?.isMicrophoneMuted ?? event.microphoneMuted,
        isCameraEnabled: existing?.isCameraEnabled ?? event.cameraEnabled,
        isVideoAvailable: existing?.isVideoAvailable ?? true,
        connectionState: LiveParticipantConnectionState.connected,
        joinedAt: existing?.joinedAt ?? DateTime.now(),
        source: LiveParticipantSource.socket,
        isLocal: existing?.isLocal ?? false,
      );

      if (existing != updated) {
        _participants[event.agoraUid] = updated;
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  void _cancelSocketSubscriptions() {
    _statsSub?.cancel();
    _viewerJoinedSub?.cancel();
    _viewerLeftSub?.cancel();
    _viewerMutedSub?.cancel();
    _announcementSub?.cancel();
    _liveEndedSub?.cancel();
    _liveStateChangedSub?.cancel();
    _sessionSnapshotSub?.cancel();
    _guestLimitUpdatedSub?.cancel();

    _guestRequestReceivedSub?.cancel();
    _guestRequestAcceptedSub?.cancel();
    _guestRequestRejectedSub?.cancel();
    _coHostJoinedSub?.cancel();
    _coHostLeftSub?.cancel();
    _coHostRemovedSub?.cancel();
    _coHostMediaStateSub?.cancel();
    _participantsSnapshotSub?.cancel();

    _statsSub = null;
    _viewerJoinedSub = null;
    _viewerLeftSub = null;
    _viewerMutedSub = null;
    _announcementSub = null;
    _liveEndedSub = null;
    _liveStateChangedSub = null;

    _guestRequestReceivedSub = null;
    _guestRequestAcceptedSub = null;
    _guestRequestRejectedSub = null;
    _coHostJoinedSub = null;
    _coHostLeftSub = null;
    _coHostRemovedSub = null;
    _coHostMediaStateSub = null;
    _participantsSnapshotSub = null;
  }

  Future<void> leaveLiveRoom({bool keepStatus = false}) async {
    debugPrint('[LIVE_PROVIDER] Leaving live room: $_activeLiveId');
    _sessionReconciliationTimer?.cancel();
    _sessionReconciliationTimer = null;
    _hostHeartbeatTimer?.cancel();
    _hostHeartbeatTimer = null;
    await _socketService.leaveLive();
    _activeLiveId = null;
    _activeLiveAliases.clear();
    _clearParticipantDisconnectTracking();
    _participants.clear();
    _acceptedWaitingForGuest.clear();
    _announcementText = null;
    _announcementEnabled = false;
    _accessDenied = false;
    _cancelSocketSubscriptions();
    if (!keepStatus) {
      _sessionStatus = LiveSessionStatus.preparing;
    }
    if (!_isDisposed) notifyListeners();
  }

  void _clearParticipantDisconnectTracking() {
    for (final timer in _participantDisconnectTimers.values) {
      timer.cancel();
    }
    _participantDisconnectTimers.clear();
    _rtcOfflineParticipantUids.clear();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _liveStreamingService.removeListener(_onStreamingServiceUpdate);
    _searchDebounce?.cancel();
    _sessionReconciliationTimer?.cancel();
    _hostHeartbeatTimer?.cancel();
    _clearParticipantDisconnectTracking();
    leaveLiveRoom();
    _connectionSub?.cancel();
    super.dispose();
  }

  Future<bool> pauseLive() async {
    if (_activeLiveId == null) return false;
    try {
      debugPrint('[LIVE_SESSION][PAUSE_REQUEST] liveId=$_activeLiveId');

      // Optimistic update
      _sessionStatus = LiveSessionStatus.paused;
      final now = DateTime.now();
      final currentDuration = _sessionClock?.currentDuration ?? Duration.zero;
      if (_sessionClock != null) {
        _sessionClock = _sessionClock!.copyWith(
          pausedAt: now,
          serverDuration: currentDuration,
          synchronizedAt: now,
          isRunning: false,
        );
      }
      notifyListeners();

      await _socketService.toggleLivePause(
        liveId: _activeLiveId!,
        isPaused: true,
      );
      debugPrint('[LIVE_SESSION][PAUSE_SUCCESS]');
      return true;
    } catch (e) {
      debugPrint('[LIVE_SESSION][PAUSE_FAILED] error=$e');
      // Rollback on error if needed, but usually socket events will correct it
      return false;
    }
  }

  Future<bool> resumeLive() async {
    if (_activeLiveId == null) return false;
    try {
      debugPrint('[LIVE_SESSION][RESUME_REQUEST] liveId=$_activeLiveId');

      // Optimistic update
      _sessionStatus = LiveSessionStatus.active;
      final now = DateTime.now();
      final frozenDuration = _sessionClock?.currentDuration ?? Duration.zero;
      if (_sessionClock != null) {
        _sessionClock = _sessionClock!.copyWith(
          clearPausedAt: true,
          serverDuration: frozenDuration,
          synchronizedAt: now,
          isRunning: true,
        );
      }
      notifyListeners();

      await _socketService.toggleLivePause(
        liveId: _activeLiveId!,
        isPaused: false,
      );
      debugPrint('[LIVE_SESSION][RESUME_SUCCESS]');
      return true;
    } catch (e) {
      debugPrint('[LIVE_SESSION][RESUME_FAILED] error=$e');
      return false;
    }
  }

  /// Starts periodic `live:host-heartbeat` emission for [liveId]. Call only
  /// when this client is certain it's the host of that Live (e.g. right
  /// after the host's own `joinLiveRoom` succeeds) — this is app-side
  /// infrastructure for the backend presence TTL described in
  /// LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md, not something that itself
  /// ends or protects the session. `sessionId` uses the same [liveId] as
  /// the heartbeat's session identifier — see that doc for why the Live's
  /// own id already serves this purpose without inventing a new one.
  void startHostHeartbeat(String liveId) {
    _hostHeartbeatTimer?.cancel();
    debugPrint(
      '[LIVE_SESSION][HEARTBEAT_START] liveId=$liveId interval=$hostHeartbeatInterval',
    );
    void tick() {
      final hostUserId = _currentUserId;
      if (hostUserId == null) {
        debugPrint('[LIVE_SESSION][HEARTBEAT_SKIP] no current user id yet');
        return;
      }
      unawaited(
        _socketService.sendHostHeartbeat(
          liveId: liveId,
          hostUserId: hostUserId,
          sessionId: liveId,
        ),
      );
    }

    tick();
    _hostHeartbeatTimer = Timer.periodic(hostHeartbeatInterval, (_) => tick());
  }

  /// Stops heartbeat emission started by [startHostHeartbeat]. Safe to
  /// call even if nothing was started.
  void stopHostHeartbeat() {
    if (_hostHeartbeatTimer == null) return;
    debugPrint('[LIVE_SESSION][HEARTBEAT_STOP]');
    _hostHeartbeatTimer?.cancel();
    _hostHeartbeatTimer = null;
  }

  Future<bool> leaveCohost() async {
    if (_activeLiveId == null) return false;
    try {
      debugPrint('[LIVE_SESSION][COHOST_LEAVE_REQUEST] liveId=$_activeLiveId');
      await _repository.leaveCohost(liveId: _activeLiveId!);
      return true;
    } catch (e) {
      debugPrint('[LIVE_SESSION][COHOST_LEAVE_FAILED] error=$e');
      return false;
    }
  }

  Future<bool> removeCohost(String userId) async {
    if (_activeLiveId == null) return false;
    final liveMongoId = <String>{_activeLiveId!, ..._activeLiveAliases}
        .firstWhere(
          (id) => RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(id),
          orElse: () => _activeLiveId!,
        );
    try {
      debugPrint(
        '[LIVE_SESSION][COHOST_REMOVE_REQUEST] liveId=$liveMongoId target=$userId',
      );
      await _repository.removeCohost(liveId: liveMongoId, userId: userId);
      // Don't wait for the backend's `live:cohost-removed` socket echo to
      // reach this same device before clearing the tile — some backend
      // configurations only broadcast that event to the *other* sockets in
      // the room, leaving the host's own grid/audio on a stale participant
      // until an unrelated snapshot happened to reconcile it away.
      _removeParticipantByUserId(userId);
      return true;
    } catch (e) {
      debugPrint('[LIVE_SESSION][COHOST_REMOVE_FAILED] error=$e');
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> handleLiveEnded({
    required String liveId,
    String? endedBy,
    DateTime? endedAt,
    Map<String, dynamic>? recording,
    LiveEndReason reason = LiveEndReason.serverEnded,
  }) async {
    debugPrint(
      '[LIVE_SESSION][HANDLE_ENDED] liveId=$liveId endedBy=$endedBy reason=$reason '
      'currentActive=$_activeLiveId status=$_sessionStatus recording=$recording',
    );

    // 1. Update status in list if present
    try {
      final index = _liveStreams.indexWhere(
        (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
      );
      if (index != -1) {
        _liveStreams[index] = _liveStreams[index].copyWith(status: false);
      }
    } catch (e) {
      debugPrint('[LIVE_SESSION][LIST_UPDATE_ERROR] error=$e');
    }

    if (_matchesActiveLiveId(liveId, allowWhenNoActiveLive: true)) {
      if (_sessionStatus.isTerminal) {
        debugPrint('[LIVE_SESSION][END_DUPLICATE_IGNORED]');
        return;
      }

      debugPrint('[LIVE_SESSION][END_HANDLED] Executing terminal cleanup');

      // 1. Force authoritative terminal state for media teardown
      _sessionStatus = LiveSessionStatus.ended;
      debugPrint(
        '[LIVE_SESSION][STATUS_TERMINAL] status=$_sessionStatus '
        'recordingStatus=${recording?['status']}',
      );

      _error = "Live has ended";

      if (_sessionClock != null) {
        _sessionClock = _sessionClock!.copyWith(isRunning: false);
      }

      // Stop all participants media publication and mark disconnected
      _participants.forEach((uid, p) {
        _participants[uid] = p.copyWith(
          isCameraEnabled: false,
          isMicrophoneMuted: true,
          connectionState: LiveParticipantConnectionState.disconnected,
        );
      });

      // 2. Notify listeners immediately so RTC controllers and UI can react to "ended"
      notifyListeners();

      // 3. Post-teardown: transition to "recordingProcessing" if applicable for the UI overlay
      if (recording != null && recording['status'] == 'processing') {
        debugPrint(
          '[LIVE_SESSION][RECORDING_DETECTED] Switching UI to processing',
        );
        _sessionStatus = LiveSessionStatus.recordingProcessing;
        notifyListeners();
      }

      // 4. Cleanup socket and room
      // We keep the activeLiveId briefly so matching works if more events arrive during cleanup
      await leaveLiveRoom(keepStatus: true);
      debugPrint('[LIVE_SESSION][END_COMPLETE]');
    } else {
      debugPrint('[LIVE_SESSION][END_IGNORED] liveId mismatch');
    }
  }

  //=====================================================
  // REPLAY / RECORDING METHODS
  //=====================================================

  Future<void> startRecordingFinalization() async {
    _sessionStatus = LiveSessionStatus.recordingFinalizing;
    notifyListeners();
  }

  Future<bool> publishReplay({
    String? liveId,
    String? localFilePath,
    String? title,
    String? description,
  }) async {
    final targetLiveId = liveId ?? _activeLiveId;
    if (targetLiveId == null) {
      debugPrint('[LIVE_REPLAY][PUBLISH_SKIP] no live ID provided or active');
      return false;
    }

    debugPrint(
      '[LIVE_REPLAY][PUBLISH_START] liveId=$targetLiveId path=$localFilePath',
    );
    _sessionStatus = LiveSessionStatus.recordingUploading;
    notifyListeners();

    try {
      final success = await _publishLiveReplay(
        liveId: targetLiveId,
        localFilePath: localFilePath,
        title: title,
        description: description,
      );

      debugPrint('[LIVE_REPLAY][PUBLISH_RESULT] success=$success');

      if (success) {
        _sessionStatus = LiveSessionStatus.replayPublished;
      } else {
        _sessionStatus = LiveSessionStatus.recordingFailed;
      }
      notifyListeners();
      return success;
    } catch (e) {
      debugPrint('[LIVE_REPLAY][PUBLISH_ERROR] error=$e');
      _sessionStatus = LiveSessionStatus.recordingFailed;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Duration _parseDuration(String durationStr) {
    final parts = durationStr.split(RegExp(r'[:.]'));
    if (parts.length == 3) {
      final hours = int.tryParse(parts[0]) ?? 0;
      final minutes = int.tryParse(parts[1]) ?? 0;
      final seconds = int.tryParse(parts[2]) ?? 0;
      return Duration(hours: hours, minutes: minutes, seconds: seconds);
    }
    return Duration.zero;
  }

  void _startSessionReconciliation() {
    _sessionReconciliationTimer?.cancel();
    _sessionReconciliationTimer = Timer.periodic(
      const Duration(seconds: 8),
      (_) => unawaited(_reconcileActiveSession()),
    );
  }

  /// Suspends the 8s REST reconciliation poll while the app is
  /// backgrounded, without resetting [_activeLiveId]/session state — this
  /// was previously one of the unconditional periodic loops contributing
  /// to elevated background CPU (it kept polling regardless of app
  /// visibility). Call [resumeReconciliation] to restart it.
  void pauseReconciliation() {
    _sessionReconciliationTimer?.cancel();
    _sessionReconciliationTimer = null;
  }

  /// Resumes polling paused by [pauseReconciliation]. No-op if a Live is
  /// no longer active, already terminal, or already polling (avoids
  /// stacking a second periodic timer across repeated background/
  /// foreground cycles).
  void resumeReconciliation() {
    if (_sessionReconciliationTimer != null) return;
    if (_activeLiveId == null || _sessionStatus.isTerminal) return;
    _startSessionReconciliation();
  }

  Future<void> _reconcileActiveSession() async {
    final liveId = _activeLiveId;
    if (liveId == null || _sessionStatus.isTerminal || _isReconcilingSession) {
      return;
    }

    _isReconcilingSession = true;
    try {
      final live = await _repository.getSocialMediaLive(liveId);
      _activeLiveAliases
        ..add(live.id)
        ..add(live.socialMediaLiveId.toString());
      if (live.maxGuestSlots != null) {
        setMaxGuestSlots(live.maxGuestSlots!);
      }
      if (!live.status) {
        debugPrint('[LIVE_SESSION][REST_TERMINAL_FALLBACK] liveId=$liveId');
        await handleLiveEnded(
          liveId: liveId,
          reason: LiveEndReason.sessionExpired,
        );
      }
    } catch (e) {
      final message = e.toString().toLowerCase();
      if (message.contains('live_ended') ||
          message.contains('has ended') ||
          message.contains('not found') ||
          message.contains('404')) {
        debugPrint(
          '[LIVE_SESSION][REST_TERMINAL_ERROR_FALLBACK] liveId=$liveId error=$e',
        );
        await handleLiveEnded(
          liveId: liveId,
          reason: LiveEndReason.sessionExpired,
        );
      } else {
        debugPrint('[LIVE_SESSION][REST_RECONCILE_FAILED] error=$e');
      }
    } finally {
      _isReconcilingSession = false;
    }
  }

  Future<bool> discardRecording({String? liveId}) async {
    final targetLiveId = liveId ?? _activeLiveId;
    if (targetLiveId == null) return false;

    try {
      final success = await _discardLiveRecording(liveId: targetLiveId);
      if (success && targetLiveId == _activeLiveId) {
        _sessionStatus = LiveSessionStatus.discarded;
      }
      notifyListeners();
      return success;
    } catch (e) {
      debugPrint('Error discarding recording: $e');
      return false;
    }
  }

  Future<String?> fetchLiveDownloadUrl(String liveId) async {
    try {
      return await _liveStreamingService.fetchLiveDownloadUrl(liveId);
    } catch (e) {
      debugPrint('Error fetching live download URL: $e');
      return null;
    }
  }

  /// Load live streams from the API
  Future<void> loadLiveStreams({
    int page = 1,
    int limit = 10,
    bool refresh = false,
  }) async {
    if (_isLoading) return;

    if (refresh) {
      _currentPage = 1;
      _liveStreams = [];
      _hasMore = true;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _repository.getAllSocialMediaLives(
        page: page,
        limit: limit,
      );

      for (final live in response.data) {
        final replayUrl = live.recording?.playbackUrl?.trim() ?? '';
        if (replayUrl.isEmpty) continue;
        final replayUri = Uri.tryParse(replayUrl);
        debugPrint(
          '[LIVE_REPLAY][GET_ALL] liveId=${live.socialMediaLiveId} '
          'contentType=${live.contentType.name} '
          'host=${replayUri?.host ?? 'invalid'} '
          'path=${replayUri?.path ?? replayUrl}',
        );
      }

      if (refresh || page == 1) {
        _liveStreams = List<SocialMediaLive>.from(response.data);
      } else {
        _liveStreams = List<SocialMediaLive>.from(_liveStreams)
          ..addAll(response.data);
      }

      _currentPage = response.currentPage;
      _hasMore = response.hasMore;
      _isLoading = false;

      debugPrint(
        'SocialMediaLiveProvider: Loaded ${response.data.length} live streams',
      );
      debugPrint('  - Total: ${_liveStreams.length}');
      debugPrint('  - Has more: $_hasMore');
    } catch (e) {
      debugPrint('SocialMediaLiveProvider: error - $e');
      _error = e.toString();
      _isLoading = false;
    }

    notifyListeners();
  }

  /// Load more live streams (pagination)
  Future<void> loadMore() async {
    if (!_hasMore || _isLoading) return;
    await loadLiveStreams(page: _currentPage + 1);
  }

  /// Refresh live streams
  Future<void> refresh() async {
    await loadLiveStreams(refresh: true);
  }

  Future<bool> inviteLiveGuests({
    required String liveId,
    required List<String> userIds,
  }) async {
    if (_isInviting) return false;

    _isInviting = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _repository.inviteLiveGuests(
        liveId: liveId,
        userIds: userIds,
        maxGuestSlots: _maxGuestSlots > 0 ? _maxGuestSlots : null,
      );

      _isInviting = false;
      notifyListeners();

      return success;
    } catch (e) {
      if (e is ServerException) {
        _error = e.message;
      } else if (e is NetworkException) {
        _error = e.message;
      } else {
        _error = e.toString();
      }
      _isInviting = false;
      notifyListeners();

      return false;
    }
  }

  Future<void> getLiveAudience(String liveId) async {
    _isViewerLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repository.getLiveAudience(liveId);

      _viewers = List.from(data);
      _filteredViewers = List.from(data);
    } catch (e) {
      _error = e.toString();
    }

    _isViewerLoading = false;
    notifyListeners();
  }

  void searchViewer(String keyword) {
    if (keyword.trim().isEmpty) {
      _filteredViewers = List.from(_viewers);
    } else {
      final search = keyword.toLowerCase();

      _filteredViewers = _viewers.where((viewer) {
        return viewer.user.fullName.toLowerCase().contains(search);
      }).toList();
    }

    notifyListeners();
  }

  Future<bool> removeLiveAudience({
    required String liveId,
    required String userId,
  }) async {
    _isRemovingViewer = true;
    _error = null; // Clear any previous error
    notifyListeners();

    try {
      try {
        await _repository.removeLiveAudience(liveId: liveId, userId: userId);
      } catch (e) {
        // If the user is already not in the live session, we ignore the error
        // because this is an expected disconnect during host shutdown.
        if (!e.toString().toLowerCase().contains(
          "user not found in this live session",
        )) {
          rethrow;
        }
      }

      _viewers.removeWhere((e) => e.userId == userId);

      _filteredViewers.removeWhere((e) => e.userId == userId);
      await Future.wait([getLiveAudience(liveId), getLiveStats(liveId)]);

      _isRemovingViewer = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
    }

    _isRemovingViewer = false;
    notifyListeners();

    return false;
  }

  void clearViewerList() {
    _viewers.clear();

    _filteredViewers.clear();
    _liveStats = null;
    _liveSummary = null;

    _inviteGuests.clear();

    _filteredInviteGuests.clear();

    _selectedGuestIds.clear();
    _moderatorControls = null;
    _maxGuestSlots = 0;

    notifyListeners();
  }

  Future<void> getLiveStats(String liveId) async {
    _isStatsLoading = true;
    notifyListeners();

    try {
      final data = await _repository.getLiveStats(liveId);

      debugPrint("========== LIVE STATS ==========");
      debugPrint("Old Count : ${_liveStats?.viewerCount}");
      debugPrint("New Count : ${data.viewerCount}");

      _liveStats = data;

      debugPrint("Provider Count : ${_liveStats?.viewerCount}");

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      // If we get an error fetching stats (like 404 or specific message),
      // it's highly likely the live has ended.
      if (e.toString().toLowerCase().contains('not found') ||
          e.toString().toLowerCase().contains('end')) {
        final index = _liveStreams.indexWhere(
          (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
        );
        if (index != -1) {
          _liveStreams[index] = _liveStreams[index].copyWith(status: false);
        }
      }
    }

    _isStatsLoading = false;
    notifyListeners();
  }

  Future<void> getSocialMediaLiveSummary(dynamic liveId) async {
    _isSummaryLoading = true;
    _error = null;
    notifyListeners();

    try {
      _liveSummary = await _repository.getSocialMediaLiveSummary(liveId);
    } catch (e) {
      _error = e.toString();
    }

    _isSummaryLoading = false;
    notifyListeners();
  }

  Future<void> getHighlightedLives({
    required String userId,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoadingHighlightedLives = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _repository.getHighlightedLives(
        userId: userId,
        page: page,
        limit: limit,
      );
      _highlightedLives = response;
    } catch (e) {
      _error = e.toString();
    }

    _isLoadingHighlightedLives = false;
    notifyListeners();
  }

  Future<void> getSavedLives({int page = 1, int limit = 10}) async {
    _isLoadingSavedLives = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _repository.getSavedLives(
        page: page,
        limit: limit,
      );
      _savedLives = response;
    } catch (e) {
      _error = e.toString();
    }

    _isLoadingSavedLives = false;
    notifyListeners();
  }

  Future<bool> saveSocialMediaLive(String liveId) async {
    try {
      final success = await _repository.saveSocialMediaLive(liveId);
      if (success && _liveSummary != null && _liveSummary!.liveId == liveId) {
        _liveSummary = _liveSummary!.copyWith(isSaved: !_liveSummary!.isSaved);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleHighlightLive(String liveId) async {
    try {
      final success = await _repository.toggleHighlightLive(liveId);
      if (success && _liveSummary != null && _liveSummary!.liveId == liveId) {
        _liveSummary = _liveSummary!.copyWith(
          isHighlighted: !_liveSummary!.isHighlighted,
        );
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<LiveShareData?> shareSocialMediaLive(String liveId) async {
    try {
      final data = await _repository.shareSocialMediaLive(liveId);
      return data;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<SocialMediaLive?> deleteSocialMediaLive(int liveId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dynamic repo = _repository;
      final SocialMediaLive? live = await repo.deleteSocialMediaLive(liveId);
      _isLoading = false;
      notifyListeners();
      return live;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void toggleGuestSelection(String userId) {
    if (_selectedGuestIds.contains(userId)) {
      _selectedGuestIds.remove(userId);
    } else {
      _selectedGuestIds.add(userId);
    }

    notifyListeners();
  }

  void selectAllGuests() {
    if (_selectedGuestIds.length == _inviteGuests.length) {
      _selectedGuestIds.clear();
    } else {
      _selectedGuestIds = _inviteGuests.map((e) => e.id).toSet();
    }

    notifyListeners();
  }

  bool isGuestSelected(String id) {
    return _selectedGuestIds.contains(id);
  }

  void clearGuestSelection() {
    _selectedGuestIds.clear();
    _moderatorControls = null;

    notifyListeners();
  }

  void searchModerator({required String liveId, required String keyword}) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      getModerators(liveId: liveId, search: keyword);
    });
  }

  Future<void> getInviteGuestList({required String liveId}) async {
    _inviteGuestLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _repository.getInviteGuestList(liveId: liveId);

      debugPrint("============= INVITE API =============");
      debugPrint("LiveId : $liveId");
      debugPrint("Total : ${response.length}");
      debugPrint(response.toString());

      _inviteGuests = List.from(response);
      _filteredInviteGuests = List.from(response);
    } catch (e) {
      debugPrint(e.toString());
    }

    _inviteGuestLoading = false;
    notifyListeners();
  }

  Future<bool> sendGuestInvites({required String liveId}) async {
    if (_selectedGuestIds.isEmpty) {
      return false;
    }

    _sendingInvite = true;
    notifyListeners();

    try {
      await _repository.inviteLiveGuests(
        liveId: liveId,
        userIds: _selectedGuestIds.toList(),
        maxGuestSlots: _maxGuestSlots > 0 ? _maxGuestSlots : null,
      );

      _selectedGuestIds.clear();

      await getInviteGuestList(liveId: liveId);

      _sendingInvite = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
    }

    _sendingInvite = false;
    notifyListeners();

    return false;
  }

  Future<bool> sendGuestInvite({
    required String liveId,
    required String userId,
  }) async {
    if (_sendingGuestInviteIds.contains(userId)) return false;
    _sendingGuestInviteIds.add(userId);
    _error = null;
    notifyListeners();

    try {
      await _repository.inviteLiveGuest(liveId: liveId, userId: userId);
      _updateGuestInviteStatus(userId, 'pending');
      return true;
    } catch (e) {
      _error = e is ServerException ? e.message : e.toString();
      return false;
    } finally {
      _sendingGuestInviteIds.remove(userId);
      notifyListeners();
    }
  }

  Future<GuestInviteAcceptResult?> acceptLiveGuestInvite({
    required String liveId,
  }) async {
    try {
      return await _repository.acceptLiveGuestInvite(liveId: liveId);
    } catch (e) {
      _error = e is ServerException ? e.message : e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> declineLiveGuestInvite({required String liveId}) async {
    try {
      await _repository.declineLiveGuestInvite(liveId: liveId);
      return true;
    } catch (e) {
      _error = e is ServerException ? e.message : e.toString();
      notifyListeners();
      return false;
    }
  }

  void _updateGuestInviteStatus(String userId, String status) {
    _inviteGuests = _inviteGuests
        .map(
          (guest) =>
              guest.id == userId ? guest.copyWith(inviteStatus: status) : guest,
        )
        .toList();
    _filteredInviteGuests = _filteredInviteGuests
        .map(
          (guest) =>
              guest.id == userId ? guest.copyWith(inviteStatus: status) : guest,
        )
        .toList();
  }

  void searchInviteGuest(String keyword) {
    if (keyword.trim().isEmpty) {
      _filteredInviteGuests = List.from(_inviteGuests);
    } else {
      final search = keyword.toLowerCase();

      _filteredInviteGuests = _inviteGuests.where((guest) {
        return guest.fullName.toLowerCase().contains(search) ||
            (guest.email ?? "").toLowerCase().contains(search);
      }).toList();
    }

    notifyListeners();
  }

  Future<void> getGuestRequests({required String liveId}) async {
    _requestLoading = true;
    notifyListeners();

    try {
      _guestRequests = await _repository.getGuestRequests(liveId: liveId);
    } catch (e) {
      _error = e.toString();
    }

    _requestLoading = false;
    notifyListeners();
  }

  bool _isRequestingToJoin = false;
  bool get isRequestingToJoin => _isRequestingToJoin;

  Future<bool> requestToJoinLive(String liveId) async {
    if (_isRequestingToJoin) return false;
    debugPrint(
      '[LIVE_PROVIDER][REQUEST_JOIN] Starting request for liveId: $liveId',
    );
    _isRequestingToJoin = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.requestToJoinLive(liveId: liveId);
      _requestedLiveIds.add(liveId);
      debugPrint('[LIVE_PROVIDER][REQUEST_JOIN] SUCCESS for liveId: $liveId');
      _isRequestingToJoin = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[LIVE_PROVIDER][REQUEST_JOIN] ERROR for liveId: $liveId: $e');
      _error = e.toString();
      _isRequestingToJoin = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> acceptGuestRequest({
    required String liveId,
    required String userId,
  }) async {
    debugPrint('[LIVE_ACCEPT][TAP] liveId=$liveId targetUserId=$userId');

    if (_participants.length >= _maxGuestSlots) {
      _error = "Maximum guest limit of $_maxGuestSlots reached";
      notifyListeners();
      return false;
    }

    _processingRequestUserId = userId;
    notifyListeners();

    try {
      debugPrint('[LIVE_ACCEPT][API_START] liveId=$liveId userId=$userId');
      await _repository.acceptGuestRequest(liveId: liveId, userId: userId);
      debugPrint(
        '[LIVE_ACCEPT][API_RESPONSE] success=true liveId=$liveId userId=$userId',
      );

      _acceptedWaitingForGuest.add(userId);
      _processingRequestUserId = null;

      // Refresh other data in background
      unawaited(getGuestRequests(liveId: liveId));
      unawaited(getLiveAudience(liveId));
      unawaited(getLiveStats(liveId));

      return true;
    } catch (e, stackTrace) {
      debugPrint('[LIVE_ACCEPT][API_ERROR] error=$e');
      debugPrint('[LIVE_ACCEPT][API_ERROR_STACK] $stackTrace');
      // The local `_participants.length >= _maxGuestSlots` check above is
      // only an optimistic fast-fail now that _maxGuestSlots is synced from
      // the backend — it can still be stale (e.g. two moderators accepting
      // near-simultaneously) or, in principle, bypassed by a tampered
      // client. The server is authoritative: surface its real message
      // (not the generic "ServerException: ..." toString()) whenever it
      // rejects with GUEST_LIMIT_REACHED, same as any other server error.
      _error = e is ServerException ? e.message : e.toString();
      _processingRequestUserId = null;
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectGuestRequest({
    required String liveId,
    required String userId,
  }) async {
    _processingRequestUserId = userId;
    notifyListeners();

    try {
      await _repository.rejectGuestRequest(liveId: liveId, userId: userId);

      // 1. Optimistically remove from local list
      _guestRequests = _guestRequests
          .where((req) => req.userId != userId)
          .toList();
      _processingRequestUserId = null;
      notifyListeners();

      // 2. Refresh other data in background
      unawaited(getLiveAudience(liveId));
      unawaited(getLiveStats(liveId));

      return true;
    } catch (e) {
      _error = e.toString();
      _processingRequestUserId = null;
      notifyListeners();
      return false;
    }
  }

  Future<bool> acceptModeratorInvite({required String liveId}) async {
    try {
      await _repository.acceptModeratorInvite(liveId: liveId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> declineModeratorInvite({required String liveId}) async {
    try {
      await _repository.declineModeratorInvite(liveId: liveId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> getModerators({
    required String liveId,
    String? search,
    bool showLoading = true,
  }) async {
    if (showLoading) {
      _moderatorLoading = true;
      notifyListeners();
    }

    try {
      final response = await _repository.getModerators(
        liveId: liveId,
        search: search,
      );

      _moderators = response.moderators;
      _addMoreModerators = response.addMore;
    } catch (e) {
      _error = e.toString();
    }

    _moderatorLoading = false;
    notifyListeners();
  }

  Future<bool> inviteModerator({
    required String liveId,
    required String userId,
  }) async {
    _moderatorActionUserId = userId;
    notifyListeners();

    try {
      await _repository.inviteModerator(liveId: liveId, userId: userId);

      await getModerators(liveId: liveId, showLoading: false);

      _moderatorActionUserId = null;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
    }

    _moderatorActionUserId = null;
    notifyListeners();

    return false;
  }

  Future<bool> removeModerator({
    required String liveId,
    required String userId,
  }) async {
    _moderatorActionUserId = userId;
    notifyListeners();

    try {
      await _repository.removeModerator(liveId: liveId, userId: userId);

      await getModerators(liveId: liveId, showLoading: false);

      _moderatorActionUserId = null;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
    }

    _moderatorActionUserId = null;
    notifyListeners();

    return false;
  }

  Future<void> getModeratorControls({
    required String liveId,
    required String userId,
  }) async {
    _controlsLoading = true;
    notifyListeners();

    try {
      _moderatorControls = await _repository.getModeratorControls(
        liveId: liveId,
        userId: userId,
      );
    } catch (e) {
      _error = e.toString();
    }

    _controlsLoading = false;
    notifyListeners();
  }

  Future<bool> updateModeratorControls({
    required String liveId,
    required String userId,
    required ModeratorControl controls,
  }) async {
    _updatingControls = true;
    notifyListeners();

    try {
      await _repository.updateModeratorControls(
        liveId: liveId,
        userId: userId,
        controls: controls,
      );

      _moderatorControls = controls;

      _updatingControls = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
    }

    _updatingControls = false;
    notifyListeners();

    return false;
  }

  Future<bool> updateLiveCommentSettings({
    required String liveId,
    required LiveCommentSettingsRequestModel request,
  }) async {
    if (_isUpdatingLiveSettings) {
      debugPrint("Already updating live settings...");
      return false;
    }

    _isUpdatingLiveSettings = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _repository.updateLiveCommentSettings(
        liveId: liveId,
        settings: LiveSettings(
          allowComments: request.allowComments,
          filterUnkind: request.filterComment.filterUnkind,
          filterCommunityFlagged: request.filterComment.filterCommunityFlagged,
          muteDuration: request.muteDuration,
          blockedKeywords: request.blockedKeywords,
          aboutDescription: request.about.description,
          showIntro: request.about.showIntro,
          allowLiveGift: request.allowLiveGift,
          ranking: request.ranking,
          privacy: request.privacy,
        ),
      );

      _isUpdatingLiveSettings = false;
      notifyListeners();

      return success;
    } catch (e) {
      _error = e.toString();
    }

    _isUpdatingLiveSettings = false;
    notifyListeners();

    return false;
  }

  Future<void> updateLocalMediaState({
    bool? isMicrophoneMuted,
    bool? isCameraEnabled,
  }) async {
    final liveId = _activeLiveId;
    if (liveId == null) return;

    final localUid = _participants.keys.firstWhere(
      (uid) => _participants[uid]?.isLocal ?? false,
      orElse: () => -1,
    );

    if (localUid != -1) {
      final p = _participants[localUid]!;
      _participants[localUid] = p.copyWith(
        isMicrophoneMuted: isMicrophoneMuted ?? p.isMicrophoneMuted,
        isCameraEnabled: isCameraEnabled ?? p.isCameraEnabled,
      );
      notifyListeners();

      // Notify socket
      await _socketService.updateCoHostMediaState(
        liveId: liveId,
        userId: p.appUserId,
        microphoneMuted: isMicrophoneMuted,
        cameraEnabled: isCameraEnabled,
      );
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all data
  void clear() {
    _liveStreams = [];
    _currentPage = 1;
    _hasMore = true;
    _error = null;
    _clearParticipantDisconnectTracking();
    _participants.clear();
    _acceptedWaitingForGuest.clear();
    notifyListeners();
  }
}
