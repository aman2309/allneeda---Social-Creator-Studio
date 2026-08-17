import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_gift_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_sticker_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/share/live_share_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_v2_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_viewer.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_stats.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/moderator_control.dart';
import 'package:mr_amani_customer_app/core/navigation/route_observer.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/live_viewer_rtc_controller.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/multi_guest/adaptive_live_video_grid.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/multi_guest/adaptive_live_audio_grid.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_session_timer.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import '../../../../core/widgets/app_cached_network_image.dart';
import 'social_live_comment_list.dart';
import 'live_reaction_effects_overlay.dart';
import 'live_inline_emoji_picker.dart';
import '../../domain/entities/guest_invite_accept_result.dart';

/// Live viewer widget for users watching live streams
class LiveViewerWidget extends StatefulWidget {
  const LiveViewerWidget({
    super.key,
    required this.liveId,
    required this.liveMongoId,
    this.reelId,
    this.socialMediaLiveId,
    required this.liveTitle,
    required this.hostName,
    required this.audienceCount,
    required this.channelName,
    required this.token,
    required this.remoteUid,
    required this.appId,
    this.isAudioOnly = false,
    this.hostAvatarUrl,
    this.liveThumbnailUrl,
    this.onHostOffline,
    this.hostId,
    this.isEnded = false,
    this.useAntMediaStream = false,
    this.antMediaStreamId,
    this.externalIsPaused,
    this.showUI = true,
    this.onClose,
    this.onLiveEnded,
    this.showCloseButton = true,
    this.topOffset,
    this.startTime,
    this.endTime,
    this.onAvatarTap,
    this.onFollowTap,
    this.isFollowed = false,
    this.invitedCohostCredentials,
    this.moderatorControls,
    this.announcementText,
  });

  final String liveId;
  final String liveMongoId;
  final int? reelId;
  final int? socialMediaLiveId;
  final String liveTitle;
  final String hostName;
  final int audienceCount;
  final String channelName;
  final String token;
  final int remoteUid;
  final String appId;
  final bool isAudioOnly;
  final String? hostAvatarUrl;
  final String? liveThumbnailUrl;
  final VoidCallback? onHostOffline;
  final String? hostId;
  final bool isEnded;
  final bool useAntMediaStream;
  final String? antMediaStreamId;

  /// Externally controlled pause state (for previews)
  final bool? externalIsPaused;

  /// Whether to show the full interactive UI (comments, input, etc.)
  final bool showUI;

  /// Callback when the close/exit button is tapped
  final VoidCallback? onClose;

  /// Callback when the active session reaches a terminal state.
  final VoidCallback? onLiveEnded;

  /// Whether to show the close/exit button in the top bar
  final bool showCloseButton;

  /// Custom top offset for the header overlay. If null, uses safe area + 10.h
  final double? topOffset;

  /// Real start time of the live session to calculate elapsed duration
  final DateTime? startTime;

  /// End time of the live session (if ended)
  final DateTime? endTime;

  final void Function(String? userId)? onAvatarTap;
  final VoidCallback? onFollowTap;
  final bool isFollowed;
  final GuestInviteAcceptResult? invitedCohostCredentials;
  final ModeratorControl? moderatorControls;

  /// Static fallback shown under the stats pills row when the host hasn't
  /// pushed a live announcement (SocialMediaLiveProvider.announcementText
  /// takes priority — see the Selector in _buildLiveContent). Null/empty
  /// (the default) hides the banner.
  final String? announcementText;

  bool get isModerator => moderatorControls != null;

  @override
  State<LiveViewerWidget> createState() => _LiveViewerWidgetState();
}

class _LiveViewerWidgetState extends State<LiveViewerWidget>
    with WidgetsBindingObserver, RouteAware {
  final TextEditingController _commentController = TextEditingController();
  late final CommentManager _commentManager;
  late final LiveViewerRtcController _rtcController;
  SocialMediaLiveProvider? _liveProvider;
  bool _showEmojiPicker = false;
  final FocusNode _commentFocusNode = FocusNode();

  bool _isJoined = false;
  bool _isInitializingAgora = false;
  String? _joinedChannelName;
  bool _internalIsPaused = false;

  bool _isMuted = false;
  bool _isRouteVisible = true;
  bool _isAppActive = true;
  bool _wasPlayingBeforeRouteChange = false;
  PageRoute<dynamic>? _subscribedRoute;

  int get effectiveRemoteUid => widget.remoteUid;

  /// Stored for removeUser API on leave (tab change, refresh, etc.)
  String? _userMongoId;

  // For design-match timer
  bool _isTyping = false;

  /// Normalizes DigitalOcean Spaces URLs coming back from the API
  String _fixUrl(String? url) => UrlUtil.fixDigitalOceanUrl(url);

  StreamSubscription? _onAcceptedSub;
  StreamSubscription? _onRemovedSub;
  Timer? _moderatorControlsRefreshTimer;
  bool _invitedCohostPromotionStarted = false;
  bool _resumeCoHostSeatAttempted = false;
  bool _terminalExitRequested = false;
  bool _currentSessionInitialized = false;
  late final Future<void> _socketInitialization;

  /// Local Follow/Following state for `widget.hostId`, seeded from
  /// `widget.isFollowed` and then owned here so a tap can flip it
  /// optimistically without waiting on the parent to rebuild with a fresh
  /// value from the live list API.
  late bool _isFollowed;
  bool _followActionInFlight = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _isFollowed = widget.isFollowed;
    _commentManager = sl<CommentManager>();
    _rtcController = LiveViewerRtcController(sl<LiveSocketService>());
    _rtcController.addListener(_onRtcUpdate);

    _userMongoId = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    )?.userProfile?.id;

    _initializeComments();
    _socketInitialization = _initSocket();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _liveProvider = context.read<SocialMediaLiveProvider>();
        _liveProvider?.setCurrentUserId(_userMongoId);
        _liveProvider?.addListener(_onLiveProviderUpdate);
        if (widget.isModerator) {
          _moderatorControlsRefreshTimer = Timer.periodic(
            const Duration(seconds: 15),
            (_) => _refreshModeratorControls(),
          );
        }
        _tryStartInvitedCohost();

        _onAcceptedSub = _liveProvider?.onAccepted.listen((event) {
          if (!mounted) return;
          final profile = Provider.of<ProfileProvider?>(context, listen: false);
          final String selfMongoId = profile?.userProfile?.id ?? '';
          final String selfNumericId =
              profile?.userProfile?.userId.toString() ?? '';

          if (event.userId == selfMongoId || event.userId == selfNumericId) {
            _rtcController.promoteToCoHost(
              liveId: widget.liveMongoId,
              userId: selfMongoId,
              userName: profile?.profileName ?? 'Me',
              userAvatar: profile?.profileImagePath,
              seatIndex: event.seatIndex,
              provider: _liveProvider!,
            );
          }
        });

        _onRemovedSub = _liveProvider?.onRemoved.listen((removedUserId) {
          if (!mounted) return;
          final profile = Provider.of<ProfileProvider?>(context, listen: false);
          final selfIds = <String>{
            if (_userMongoId?.isNotEmpty == true) _userMongoId!,
            if (profile?.userProfile?.id.isNotEmpty == true)
              profile!.userProfile!.id,
            if (profile?.userProfile != null)
              profile!.userProfile!.userId.toString(),
          };
          if (_rtcController.currentRole == LiveParticipantRole.coHost &&
              selfIds.contains(removedUserId)) {
            // The backend already completed the removal. Only stop local
            // publication; do not send a second leave mutation.
            unawaited(_rtcController.demoteToAudience(notifyBackend: false));
          }
        });
      }
    });

    if (!widget.isEnded) {
      WakelockPlus.enable();
      if (!widget.useAntMediaStream) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _initializeAgoraViewer();
        });
      } else {
        _isJoined = true;
        _registerViewerJoin();
      }
    }

    _commentController.addListener(() {
      final isTyping = _commentController.text.trim().isNotEmpty;
      if (isTyping != _isTyping) {
        if (mounted) {
          setState(() {
            _isTyping = isTyping;
          });
        }
      }
    });
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  bool _isHostCameraEnabled(List<LiveParticipant> participants) {
    for (final participant in participants) {
      if (participant.role == LiveParticipantRole.host) {
        return participant.isCameraEnabled;
      }
    }

    // A participant snapshot can briefly contain only co-hosts. Do not treat a
    // co-host with their camera off as the host, otherwise the viewer UI is
    // covered by the live-paused overlay and the co-host cannot turn it on.
    return true;
  }

  // Forwards provider updates to the RTC controller and watches for the
  // terminal session state. No setState here: every part of build() that
  // depends on SocialMediaLiveProvider already rebuilds on its own via a
  // Consumer/Selector subscribed to the same notifyListeners() call, so a
  // blanket setState on top of that would just re-run the whole 700+ line
  // build() redundantly on every provider notification (viewer-count polls,
  // speaking-state toggles, etc).
  void _onLiveProviderUpdate() {
    if (_liveProvider == null) return;

    final status = _liveProvider!.sessionStatus;
    _rtcController.onSessionStatusChanged(status);

    // A terminal update can be emitted more than once while the provider tears
    // down the socket/room. Exit only once so a second update cannot pop the
    // route underneath the live screen and expose a blank page.
    if (status.isTerminal &&
        _currentSessionInitialized &&
        !_terminalExitRequested &&
        mounted &&
        (widget.onLiveEnded != null || widget.onClose != null)) {
      _terminalExitRequested = true;
      (widget.onLiveEnded ?? widget.onClose)?.call();
    }

    // The participant roster (where an existing co-host seat would show up)
    // arrives via this same provider notification stream, not the RTC
    // controller's — re-check here too so resuming a standing seat isn't
    // stuck waiting on an unrelated RTC event to happen to fire first.
    unawaited(_tryResumeExistingCoHostSeat());
  }

  Future<void> _refreshModeratorControls() async {
    final provider = _liveProvider;
    final userId = _userMongoId;
    if (!mounted ||
        provider == null ||
        userId == null ||
        userId.isEmpty ||
        provider.controlsLoading) {
      return;
    }
    await provider.getModeratorControls(
      liveId: widget.liveMongoId,
      userId: userId,
    );
  }

  Future<void> _initSocket() async {
    try {
      final token = await TokenStorage.getAccessToken();
      final roomId =
          (widget.socialMediaLiveId != null && widget.socialMediaLiveId! > 0)
          ? widget.socialMediaLiveId.toString()
          : widget.liveMongoId;

      if (token != null && mounted) {
        final provider = context.read<SocialMediaLiveProvider>();
        provider.getLiveStats(widget.liveMongoId);
        await provider.initSocket(
          baseUrl: AppConstants.baseUrl,
          accessToken: token,
        );
        if (widget.externalIsPaused == false ||
            widget.externalIsPaused == null) {
          await provider.joinLiveRoom(
            roomId,
            aliases: <String>[
              widget.liveMongoId,
              if (widget.socialMediaLiveId != null)
                widget.socialMediaLiveId.toString(),
            ],
          );
          _currentSessionInitialized = true;
          _onLiveProviderUpdate();
        }
      }
    } catch (e) {
      debugPrint('LiveViewerWidget: Socket init error - $e');
    }
  }

  Future<void> _initializeComments() async {
    try {
      if (widget.socialMediaLiveId != null) {
        await _commentManager.initializeForLive(
          widget.liveId,
          socialMediaLiveId: widget.socialMediaLiveId!,
        );
      } else {
        await _commentManager.initializeForLive(
          widget.liveId,
          socialMediaLiveId: 0,
        );
      }
    } catch (e) {
      debugPrint('Failed to initialize comments: $e');
    }
  }

  void _registerViewerJoin() {
    if (widget.liveMongoId.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        final profileProvider = Provider.of<ProfileProvider?>(
          context,
          listen: false,
        );
        final userMongoId = profileProvider?.userProfile?.id ?? _userMongoId;
        if (userMongoId == null || userMongoId.isEmpty) return;
        _userMongoId = userMongoId;
        await ApiClient.instance.post(
          ApiEndpoints.addUserToSocialMediaLive(widget.liveMongoId),
          data: {'userId': userMongoId},
        );
      } catch (e) {
        debugPrint('LiveViewerWidget: Failed to register viewer join: $e');
      }
    });
  }

  void _onRtcUpdate() {
    if (mounted) {
      setState(() {
        _isJoined = _isJoined || _rtcController.isJoined;
      });

      // joinChannel() returns before Agora emits onJoinChannelSuccess. For an
      // accepted host invitation, promotion must be retried from that event;
      // otherwise the co-host tile is shown but the camera is never published.
      if (_rtcController.isJoined && widget.invitedCohostCredentials != null) {
        unawaited(_tryStartInvitedCohost());
      } else if (_rtcController.isJoined) {
        unawaited(_tryResumeExistingCoHostSeat());
      }
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _rtcController.engine?.muteAllRemoteAudioStreams(_isMuted);
  }

  Future<void> _initializeAgoraViewer() async {
    if (widget.channelName.isEmpty || widget.isEnded) {
      return;
    }
    if (_isInitializingAgora) return;
    _isInitializingAgora = true;

    try {
      // Do not inspect the shared provider's status until it has joined this
      // live. It may still contain the terminal state of a previous session.
      await _socketInitialization;
      if (!mounted) return;

      if (mounted) {
        setState(() {
          _isJoined = false;
        });
      }

      final inviteCredentials = widget.invitedCohostCredentials;
      final String channelName = widget.channelName.trim().replaceAll(
        RegExp(r'[^a-zA-Z0-9!#\$%&()+;:\-\?=@\[\]\^_\{\}\|~,.]'),
        '',
      );

      if (channelName.isEmpty) return;
      _joinedChannelName = channelName;

      String? viewerToken;
      int viewerUid = 0;

      // Always fetch audience token for the main live channel first
      try {
        final tokenResponse = await ApiClient.instance
            .get(
              ApiEndpoints.generateAgoraToken,
              queryParameters: {'channelName': channelName},
            )
            .timeout(const Duration(seconds: 4));

        if (tokenResponse.statusCode == 200 && tokenResponse.data != null) {
          final data = tokenResponse.data as Map<String, dynamic>;
          viewerToken = (data['token']?.toString() ?? '').trim();
          final rawUid = data['uid'];
          if (rawUid is int) {
            viewerUid = rawUid;
          } else if (rawUid is String) {
            viewerUid = int.tryParse(rawUid) ?? 0;
          }
        }
      } catch (e) {
        debugPrint('Fallback token fetch error: $e');
      }

      if (viewerToken == null || viewerToken.isEmpty) {
        viewerToken = widget.token.trim();
        viewerUid = 0;
      }

      if (viewerToken.isEmpty) {
        return;
      }

      if (mounted) {
        final provider = context.read<SocialMediaLiveProvider>();
        if (provider.sessionStatus.isTerminal) return;

        await _rtcController.initializeAsAudience(
          appId: inviteCredentials?.appId ?? widget.appId,
          channelName: _joinedChannelName ?? channelName,
          token: viewerToken,
          uid: viewerUid,
          hostAgoraUid: widget.remoteUid,
          provider: provider,
          isAudioOnly: widget.isAudioOnly,
        );

        // Agora's join request has been accepted. Keep the RTC controller's
        // stricter callback-driven state for role promotion, but do not leave
        // the viewing UI blocked if onJoinChannelSuccess is delayed.
        if (mounted) {
          setState(() {
            _isJoined = true;
          });
        }

        _registerViewerJoin();
        await _tryStartInvitedCohost();
      }
    } catch (e) {
      debugPrint('LiveViewerWidget: Agora viewer initialization error: $e');
    } finally {
      _isInitializingAgora = false;
    }
  }

  Future<void> _tryStartInvitedCohost() async {
    final credentials = widget.invitedCohostCredentials;
    if (credentials == null ||
        _invitedCohostPromotionStarted ||
        !mounted ||
        !_rtcController.isJoined ||
        _liveProvider == null) {
      return;
    }

    final profile = Provider.of<ProfileProvider?>(context, listen: false);
    final userMongoId = profile?.userProfile?.id.trim();
    if (userMongoId == null || userMongoId.isEmpty) return;

    _invitedCohostPromotionStarted = true;
    await _rtcController.promoteToCoHost(
      liveId: widget.liveMongoId,
      userId: userMongoId,
      userName: profile?.profileName ?? 'Me',
      userAvatar: profile?.profileImagePath,
      seatIndex: credentials.seatIndex,
      provider: _liveProvider!,
      credentials: credentials,
    );
  }

  /// Re-joining a live you're already a co-host in (e.g. you backed out of
  /// the live screen without tapping "Leave", then came back) lands a
  /// brand-new [LiveViewerRtcController] that starts life as a plain
  /// audience member — it has no memory of the previous session's role.
  /// Meanwhile the backend/participant registry may still list this user
  /// as a co-host, so their own camera keeps showing (as a stray remote
  /// tile), but the mute/camera/flip/leave controls stay hidden because
  /// those are gated on this fresh controller's `currentRole`, which is
  /// still `audience`. Detect that standing seat and resume it, the same
  /// way an accepted invite resumes one via `_tryStartInvitedCohost`.
  Future<void> _tryResumeExistingCoHostSeat() async {
    if (_resumeCoHostSeatAttempted ||
        widget.invitedCohostCredentials != null ||
        !mounted ||
        !_rtcController.isJoined ||
        _rtcController.currentRole == LiveParticipantRole.coHost ||
        _liveProvider == null) {
      return;
    }

    final profile = Provider.of<ProfileProvider?>(context, listen: false);
    final userMongoId = profile?.userProfile?.id.trim();
    final userNumericId = profile?.userProfile?.userId.toString();
    if (userMongoId == null || userMongoId.isEmpty) return;

    LiveParticipant? existingSeat;
    for (final p in _liveProvider!.participants) {
      if (p.role == LiveParticipantRole.coHost &&
          (p.appUserId == userMongoId || p.appUserId == userNumericId)) {
        existingSeat = p;
        break;
      }
    }
    if (existingSeat == null) return;

    debugPrint(
      '[LIVE_COHOST][RESUME_EXISTING_SEAT] userId=$userMongoId '
      'seatIndex=${existingSeat.seatIndex}',
    );
    _resumeCoHostSeatAttempted = true;
    await _rtcController.promoteToCoHost(
      liveId: widget.liveMongoId,
      userId: userMongoId,
      userName: profile?.profileName ?? 'Me',
      userAvatar: profile?.profileImagePath,
      seatIndex: existingSeat.seatIndex,
      provider: _liveProvider!,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        appRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() {
    _isRouteVisible = false;
    _wasPlayingBeforeRouteChange = _isJoined && !_internalIsPaused;
    _applyPauseState(true);
  }

  @override
  void didPopNext() {
    _isRouteVisible = true;
    if (widget.externalIsPaused != true &&
        _isAppActive &&
        _wasPlayingBeforeRouteChange) {
      _applyPauseState(false);
    }
    _wasPlayingBeforeRouteChange = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.isEnded) return;
    _isAppActive = state == AppLifecycleState.resumed;

    if (state == AppLifecycleState.detached) {
      // Best-effort graceful departure. A hard process kill may not deliver
      // this callback, so the backend must still expire presence from
      // Socket/Agora disconnects.
      unawaited(_rtcController.leaveSession());
    } else if (state == AppLifecycleState.paused) {
      // Suspend non-essential background polling while backgrounded -
      // targets the previously-profiled elevated background CPU (these
      // timers used to run unconditionally regardless of app visibility).
      _moderatorControlsRefreshTimer?.cancel();
      _moderatorControlsRefreshTimer = null;
      _liveProvider?.pauseReconciliation();

      if (!_internalIsPaused) {
        if (mounted) {
          setState(() {
            _internalIsPaused = true;
          });
          _applyPauseState(true);
        }
      }
    } else if (state == AppLifecycleState.resumed) {
      if (widget.isModerator && _moderatorControlsRefreshTimer == null) {
        _moderatorControlsRefreshTimer = Timer.periodic(
          const Duration(seconds: 15),
          (_) => _refreshModeratorControls(),
        );
      }
      _liveProvider?.resumeReconciliation();

      if (_internalIsPaused && _isRouteVisible) {
        if (mounted) {
          setState(() {
            _internalIsPaused = false;
          });
          _applyPauseState(false);
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    WakelockPlus.disable();
    _liveProvider?.removeListener(_onLiveProviderUpdate);
    _onAcceptedSub?.cancel();
    _onRemovedSub?.cancel();
    _moderatorControlsRefreshTimer?.cancel();
    _rtcController.removeListener(_onRtcUpdate);
    _rtcController.dispose();
    try {
      context.read<SocialMediaLiveProvider>().leaveLiveRoom();
    } catch (e) {}
    _commentController.dispose();
    _commentManager.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LiveViewerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Adopt a fresh follow status from the parent (e.g. a live-list refresh)
    // as long as we're not mid-toggle ourselves — otherwise a rebuild racing
    // our own optimistic update would stomp it back to the stale value.
    if (!_followActionInFlight &&
        widget.isFollowed != oldWidget.isFollowed &&
        widget.isFollowed != _isFollowed) {
      _isFollowed = widget.isFollowed;
    }
    if (widget.externalIsPaused != oldWidget.externalIsPaused) {
      if (widget.externalIsPaused != null) {
        _applyPauseState(widget.externalIsPaused!);
        if (mounted) {
          final provider = context.read<SocialMediaLiveProvider>();
          final roomId =
              (widget.socialMediaLiveId != null &&
                  widget.socialMediaLiveId! > 0)
              ? widget.socialMediaLiveId.toString()
              : widget.liveMongoId;
          if (widget.externalIsPaused == false) {
            provider.joinLiveRoom(
              roomId,
              aliases: <String>[
                widget.liveMongoId,
                if (widget.socialMediaLiveId != null)
                  widget.socialMediaLiveId.toString(),
              ],
            );
          }
        }
      }
    }
  }

  Future<void> _applyPauseState(bool value) async {
    if (!_isJoined) return;
    try {
      await _rtcController.engine?.muteAllRemoteAudioStreams(value || _isMuted);
      await _rtcController.engine?.muteAllRemoteVideoStreams(value);

      if (_rtcController.currentRole == LiveParticipantRole.coHost) {
        await _rtcController.engine?.muteLocalAudioStream(
          value || _rtcController.isMicrophoneMuted,
        );
        await _rtcController.engine?.enableLocalVideo(
          !(value || !_rtcController.isCameraEnabled),
        );
      }
    } catch (_) {}
  }

  void _toggleEmojiPicker() {
    setState(() => _showEmojiPicker = !_showEmojiPicker);
    if (_showEmojiPicker) {
      _commentFocusNode.unfocus();
    } else {
      _commentFocusNode.requestFocus();
    }
  }

  void _showStickerBottomSheet() {
    _commentFocusNode.unfocus();
    LiveStickerBottomSheet.show(
      context,
      onStickerSelected: (sticker) {
        _sendSticker(sticker.url, context);
      },
    );
  }

  Future<void> _sendComment(String message, BuildContext context) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    _commentController.clear();
    if (mounted) {
      setState(() {
        _isTyping = false;
        _showEmojiPicker = false;
      });
    }
    // FocusScope.unfocus() alone only clears logical focus — the platform
    // IME connection can stay attached and the software keyboard can pop
    // back up on its own right after. Explicitly telling the platform to
    // hide the keyboard marks the input as "done" so it doesn't reopen.
    FocusScope.of(context).unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    try {
      final profileProvider = Provider.of<ProfileProvider?>(
        context,
        listen: false,
      );
      final baseName = (profileProvider?.profileName ?? '').trim();
      final userProfile = profileProvider?.userProfile;
      final displayName = baseName.isNotEmpty
          ? baseName
          : (userProfile != null
                ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
                : 'User');
      final effectiveName = displayName.isNotEmpty ? displayName : 'User';
      await _commentManager.addComment(
        userName: effectiveName,
        message: trimmed,
        userAvatarUrl: profileProvider?.profileImagePath.isNotEmpty == true
            ? profileProvider!.profileImagePath
            : null,
        userId: profileProvider?.userProfile?.id,
      );
    } catch (e) {}
  }

  Future<void> _sendSticker(String stickerUrl, BuildContext context) async {
    try {
      final profileProvider = Provider.of<ProfileProvider?>(
        context,
        listen: false,
      );
      final baseName = (profileProvider?.profileName ?? '').trim();
      final userProfile = profileProvider?.userProfile;
      final displayName = baseName.isNotEmpty
          ? baseName
          : (userProfile != null
                ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
                : 'User');
      final effectiveName = displayName.isNotEmpty ? displayName : 'User';
      await _commentManager.sendSticker(
        userName: effectiveName,
        stickerUrl: stickerUrl,
        userAvatarUrl: profileProvider?.profileImagePath.isNotEmpty == true
            ? profileProvider!.profileImagePath
            : null,
        userId: profileProvider?.userProfile?.id,
      );
    } catch (e) {}
  }

  Future<void> _sendHeart(BuildContext context) async {
    try {
      final profileProvider = Provider.of<ProfileProvider?>(
        context,
        listen: false,
      );
      final baseName = (profileProvider?.profileName ?? '').trim();
      final userProfile = profileProvider?.userProfile;
      final displayName = baseName.isNotEmpty
          ? baseName
          : (userProfile != null
                ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
                : 'User');
      final effectiveName = displayName.isNotEmpty ? displayName : 'User';
      await _commentManager.sendHeart(
        userName: effectiveName,
        userAvatarUrl: profileProvider?.profileImagePath.isNotEmpty == true
            ? profileProvider!.profileImagePath
            : null,
        userId: profileProvider?.userProfile?.id,
      );
    } catch (e) {}
  }

  void _showGiftPicker(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    );
    final balance = profileProvider?.userProfile?.virtualCoin ?? 0;
    LiveGiftBottomSheet.show(
      context,
      reelId: widget.reelId,
      socialMediaLiveId: widget.socialMediaLiveId,
      liveMongoId: widget.liveMongoId,
      userBalance: balance,
      onGiftSent: (gift) {
        if (!context.mounted) return;
        LiveGiftBottomSheet.showGiftSentOverlay(context, gift);
      },
    );
  }

  Future<void> _showShareSheet(BuildContext context) async {
    final provider = context.read<SocialMediaLiveProvider>();
    final shareData = await provider.shareSocialMediaLive(widget.liveMongoId);

    if (!context.mounted) return;

    if (shareData != null) {
      LiveShareBottomSheet.show(
        context,
        shareText: shareData.shareMessage,
        liveId: widget.liveMongoId,
        title: shareData.shareTitle,
      );
    }
  }

  Future<void> _handleFollowTap(BuildContext context) async {
    if (_followActionInFlight) return;
    final hostId = widget.hostId;
    if (hostId == null || hostId.isEmpty) return;

    final shouldFollow = !_isFollowed;
    final previous = _isFollowed;
    setState(() {
      _isFollowed = shouldFollow;
      _followActionInFlight = true;
    });

    final friendProvider = context.read<FriendRequestProvider>();
    final success = shouldFollow
        ? await friendProvider.followUser(hostId)
        : await friendProvider.unfollowUser(hostId);

    if (!mounted) return;
    setState(() {
      _followActionInFlight = false;
      if (!success) {
        // Roll back the optimistic flip — the backend relationship never
        // actually changed.
        _isFollowed = previous;
      }
    });

    if (success) {
      // Preserve the follow-side effects other screens already wire through
      // this callback (e.g. syncing the reel feed's own "followed" cache).
      // There's no equivalent unfollow hook today, so it's only fired here.
      if (shouldFollow) {
        widget.onFollowTap?.call();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            shouldFollow
                ? 'Failed to follow. Please try again.'
                : 'Failed to unfollow. Please try again.',
          ),
        ),
      );
    }
  }

  void _showRequestJoinSheet(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    );
    final userAvatar = profileProvider?.profileImagePath;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => _RequestJoinBottomSheet(
        hostAvatar: widget.hostAvatarUrl,
        userAvatar: userAvatar,
        liveId: widget.liveMongoId,
        onTapRequest: () async {
          final provider = context.read<SocialMediaLiveProvider>();
          final selfUserId = profileProvider?.userProfile?.id;
          if (selfUserId == null) return;
          final sent = await provider.requestToJoinLive(widget.liveMongoId);
          if (sent && sheetContext.mounted) {
            Navigator.of(sheetContext).pop();
          }
        },
      ),
    );
  }

  void _showModeratorGuestControls(BuildContext context) {
    final controls =
        context.read<SocialMediaLiveProvider>().moderatorControls ??
        widget.moderatorControls;
    if (controls == null) return;
    BringFriendsV2BottomSheet.show(
      context,
      liveId: widget.liveMongoId,
      provider: context.read<SocialMediaLiveProvider>(),
      moderatorControls: controls,
    );
  }

  void _showModeratorViewers(BuildContext context) {
    final controls = widget.moderatorControls;
    if (controls?.canRemoveViewers != true) return;
    final provider = context.read<SocialMediaLiveProvider>();
    provider.getLiveAudience(widget.liveMongoId);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * .72,
          child: Column(
            children: [
              SizedBox(height: 12.h),
              Container(
                width: 58.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  'Viewers',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Divider(color: Colors.white12, height: 1),
              Expanded(
                child: Consumer<SocialMediaLiveProvider>(
                  builder: (_, liveProvider, __) {
                    if (liveProvider.isViewerLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final viewers = liveProvider.viewers;
                    if (viewers.isEmpty) {
                      return const Center(
                        child: Text(
                          'No viewers found',
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: EdgeInsets.all(20.w),
                      itemCount: viewers.length,
                      separatorBuilder: (_, __) => SizedBox(height: 14.h),
                      itemBuilder: (_, index) => _moderatorViewerTile(
                        sheetContext,
                        viewers[index],
                        liveProvider,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moderatorViewerTile(
    BuildContext context,
    LiveViewer viewer,
    SocialMediaLiveProvider provider,
  ) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20.r,
          child: Text(
            viewer.user.firstName.isEmpty ? '?' : viewer.user.firstName[0],
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            viewer.user.fullName,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          onPressed: provider.isRemovingViewer
              ? null
              : () async {
                  await provider.removeLiveAudience(
                    liveId: widget.liveMongoId,
                    userId: viewer.userId,
                  );
                },
          child: const Text(
            'Remove',
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      ],
    );
  }

  Widget _buildModeratorToolbar(
    BuildContext context, {
    required LiveSessionStatus sessionStatus,
    required List<LiveParticipant> participants,
    required ModeratorControl? moderatorControls,
  }) {
    final controls = moderatorControls ?? widget.moderatorControls!;
    final isHostCameraEnabled = _isHostCameraEnabled(participants);

    final canManageGuests =
        controls.canInviteGuests ||
        controls.canAcceptGuestRequests ||
        controls.canAddModerator;
    final enabled = sessionStatus.canInteract && isHostCameraEnabled;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (controls.canAddEffects) ...[
          _ActionColumn(
            icon: Icons.auto_fix_high,
            label: 'Effects',
            onTap: _showStickerBottomSheet,
            enabled: enabled,
          ),
          SizedBox(width: 18.w),
        ],
        _ActionColumn(
          icon: _isMuted ? Icons.volume_off : Icons.volume_up,
          label: 'Sound',
          onTap: _toggleMute,
          enabled: enabled,
        ),
        if (canManageGuests) ...[
          SizedBox(width: 18.w),
          _ActionColumn(
            icon: Icons.people_outline,
            label: 'Guests',
            onTap: () => _showModeratorGuestControls(context),
            enabled: enabled,
          ),
        ],
        if (controls.canShareLive) ...[
          SizedBox(width: 18.w),
          _ActionColumn(
            icon: Icons.send_rounded,
            label: 'Share',
            onTap: () => _showShareSheet(context),
            enabled: enabled,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEnded) {
      WakelockPlus.enable();
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.onClose != null) {
          widget.onClose!();
        }
      },
      child: ChangeNotifierProvider.value(
        value: _commentManager,
        child: Scaffold(
          backgroundColor: Colors.black,
          // This widget is always embedded under an ancestor Scaffold that
          // already resizes for the keyboard (either the dashboard's Live
          // tab or this feature's own standalone viewing-page Scaffold), so
          // that ancestor has already shrunk the space available to this
          // whole widget by the keyboard's height. Leaving this inner
          // Scaffold's own resize on top of that double-subtracts the same
          // inset, opening a gap at the bottom of this page that the next
          // live's video (the adjacent PageView page) briefly shows through
          // while the keyboard animates.
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Positioned.fill(child: _buildLiveContent()),
              Positioned.fill(
                child: Consumer<SocialMediaLiveProvider>(
                  builder: (context, provider, _) {
                    if (provider.sessionStatus.isTerminal) {
                      return const SizedBox.shrink();
                    }
                    return LiveReactionEffectsOverlay(
                      commentManager: _commentManager,
                    );
                  },
                ),
              ),
              if (widget.showUI) ...[
                Positioned(
                  top:
                      widget.topOffset ??
                      (MediaQuery.of(context).padding.top + 10.h),
                  left: 16.w,
                  // The pills row and announcement banner sit below the
                  // close button, so they use the standard 15dp margin;
                  // only the name/Follow row (padded separately below)
                  // needs extra room to dodge the button.
                  right: 15.w,
                  child:
                      Selector<
                        SocialMediaLiveProvider,
                        (
                          LiveSessionStatus,
                          List<LiveParticipant>,
                          GiftGoal?,
                          ModeratorControl?,
                          int,
                          String?,
                        )
                      >(
                        selector: (_, provider) => (
                          provider.sessionStatus,
                          provider.participants,
                          provider.giftGoal,
                          provider.moderatorControls,
                          provider.viewerCount,
                          provider.announcementText,
                        ),
                        shouldRebuild: (prev, next) =>
                            prev.$1 != next.$1 ||
                            !listEquals(prev.$2, next.$2) ||
                            prev.$3 != next.$3 ||
                            prev.$4 != next.$4 ||
                            prev.$5 != next.$5 ||
                            prev.$6 != next.$6,
                        builder: (context, data, _) {
                          final sessionStatus = data.$1;
                          final participants = data.$2;
                          final giftGoal = data.$3;
                          final moderatorControls = data.$4;
                          final viewerCount = data.$5;
                          final liveAnnouncementText = data.$6;

                          final isTerminal = sessionStatus.isTerminal;
                          final isHostCameraEnabled = _isHostCameraEnabled(
                            participants,
                          );
                          final canInteract =
                              sessionStatus.canInteract && isHostCameraEnabled;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                // Reserve room so the name/Follow row never
                                // slides under the close button, which is
                                // pinned in its own corner at right: 16.w.
                                padding: EdgeInsets.only(
                                  right:
                                      (widget.showCloseButton &&
                                          widget.onClose != null)
                                      ? 40.w
                                      : 0,
                                ),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: canInteract
                                          ? () => widget.onAvatarTap?.call(
                                              widget.hostId,
                                            )
                                          : null,
                                      child: Container(
                                        width: 52.w,
                                        height: 52.w,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              canInteract ? 1.0 : 0.5,
                                            ),
                                            width: 1.5,
                                          ),
                                        ),
                                        child:
                                            widget.hostAvatarUrl != null &&
                                                widget.hostAvatarUrl!.isNotEmpty
                                            ? ClipOval(
                                                child: Opacity(
                                                  opacity: canInteract
                                                      ? 1.0
                                                      : 0.5,
                                                  child: AppCachedNetworkImage(
                                                    imageUrl: _fixUrl(
                                                      widget.hostAvatarUrl!,
                                                    ),
                                                    fit: BoxFit.cover,
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            _buildAvatarPlaceholder(
                                                              size: 24.w,
                                                            ),
                                                  ),
                                                ),
                                              )
                                            : _buildAvatarPlaceholder(
                                                size: 24.w,
                                              ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          GestureDetector(
                                            onTap: canInteract
                                                ? () => widget.onAvatarTap
                                                      ?.call(widget.hostId)
                                                : null,
                                            child: Opacity(
                                              opacity: canInteract ? 1.0 : 0.5,
                                              child: Text(
                                                widget.hostName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.inter(
                                                  color: Colors.white,
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight.w700,
                                                  height: 1.1,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (!isTerminal) ...[
                                            Opacity(
                                              opacity: canInteract ? 1.0 : 0.5,
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 6.w,
                                                    height: 6.w,
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: Colors.red,
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                  ),
                                                  SizedBox(width: 4.w),
                                                  Text(
                                                    'Join LIVE',
                                                    style: GoogleFonts.inter(
                                                      color: Colors.white,
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (widget.hostId != null &&
                                        widget.hostId!.isNotEmpty) ...[
                                      GestureDetector(
                                        onTap:
                                            canInteract &&
                                                !_followActionInFlight
                                            ? () => _handleFollowTap(context)
                                            : null,
                                        child: Opacity(
                                          opacity: canInteract ? 1.0 : 0.5,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 14.w,
                                              vertical: 6.h,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(20.r),
                                              color: _isFollowed
                                                  ? Colors.white.withOpacity(
                                                      0.15,
                                                    )
                                                  : null,
                                              border: _isFollowed
                                                  ? null
                                                  : Border.all(
                                                      color: Colors.white,
                                                      width: 1,
                                                    ),
                                            ),
                                            child: _followActionInFlight
                                                ? SizedBox(
                                                    width: 12.w,
                                                    height: 12.w,
                                                    child:
                                                        const CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Colors.white,
                                                        ),
                                                  )
                                                : Text(
                                                    _isFollowed
                                                        ? 'Following'
                                                        : 'Follow',
                                                    style: GoogleFonts.inter(
                                                      color: Colors.white,
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                    ],
                                  ],
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                // Pin the pills to the right edge (15dp
                                // margin from the outer Positioned) instead
                                // of left-packing them, so the row doesn't
                                // float in the middle when few pills show.
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (!isTerminal) ...[
                                    if (giftGoal != null &&
                                        giftGoal.isActive) ...[
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 6.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(
                                            25.r,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              0.1,
                                            ),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              "${giftGoal.currentQuantity}/${giftGoal.targetQuantity}",
                                              style: GoogleFonts.inter(
                                                color: Colors.white,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            SizedBox(width: 4.w),
                                            _buildGiftGoalIcon(giftGoal),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                    ],
                                    Opacity(
                                      opacity: canInteract ? 1.0 : 0.5,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 6.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(
                                            25.r,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              0.1,
                                            ),
                                            width: 1,
                                          ),
                                        ),
                                        child: LiveSessionTimer(
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    GestureDetector(
                                      onTap:
                                          canInteract &&
                                              (moderatorControls ??
                                                          widget
                                                              .moderatorControls)
                                                      ?.canRemoveViewers ==
                                                  true
                                          ? () => _showModeratorViewers(context)
                                          : null,
                                      child: Opacity(
                                        opacity: canInteract ? 1.0 : 0.5,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 6.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.15,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              25.r,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(
                                                0.1,
                                              ),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.remove_red_eye_outlined,
                                                color: Colors.white,
                                                size: 14.w,
                                              ),
                                              SizedBox(width: 6.w),
                                              Text(
                                                _formatCount(
                                                  viewerCount > 0
                                                      ? viewerCount
                                                      : widget.audienceCount,
                                                ),
                                                style: GoogleFonts.inter(
                                                  color: Colors.white,
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (!widget.isModerator) ...[
                                    SizedBox(width: 8.w),
                                    GestureDetector(
                                      onTap: canInteract ? _toggleMute : null,
                                      child: Opacity(
                                        opacity: canInteract ? 1.0 : 0.5,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.15,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            _isMuted
                                                ? Icons.volume_off
                                                : Icons.volume_up,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (!isTerminal &&
                                  (liveAnnouncementText ??
                                          widget.announcementText) !=
                                      null &&
                                  (liveAnnouncementText ??
                                          widget.announcementText)!
                                      .trim()
                                      .isNotEmpty) ...[
                                SizedBox(height: 10.h),
                                _buildAnnouncementBanner(
                                  (liveAnnouncementText ??
                                      widget.announcementText)!,
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                ),
                // Close button — pinned to its own corner (not inside the
                // header pills row above) so it's always reachable no
                // matter how many pills that row is showing.
                if (widget.showCloseButton && widget.onClose != null)
                  Positioned(
                    top:
                        widget.topOffset ??
                        (MediaQuery.of(context).padding.top + 10.h),
                    right: 16.w,
                    // Match the header row's height (driven by the 52.w
                    // avatar) so this centers on the same line as the
                    // other pills instead of sitting flush with the row's
                    // top edge.
                    child: SizedBox(
                      height: 52.w,
                      child: Center(
                        child: GestureDetector(
                          onTap: widget.onClose,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Consumer<SocialMediaLiveProvider>(
                  builder: (context, provider, _) {
                    if (provider.sessionStatus.isTerminal)
                      return const SizedBox.shrink();
                    // Keeps the same gap above the input bar even though the
                    // bar now lifts above the keyboard on its own (see the
                    // comment on the AnimatedPositioned input bar below) —
                    // otherwise the rising bar would cover this list once a
                    // keyboard is up.
                    final baseOffset = widget.showCloseButton ? 54.h : 44.h;
                    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
                    return AnimatedPositioned(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      left: 12.w,
                      right: 12.w,
                      bottom: baseOffset + bottomInset,
                      child: ListenableBuilder(
                        listenable: _commentManager,
                        builder: (context, _) {
                          return SocialLiveCommentList(
                            comments: _commentManager.comments,
                            compact: true,
                            visibleItemCount: 6,
                            isLoading:
                                _commentManager.isLoadingPreviousComments,
                            error: _commentManager.commentError,
                          );
                        },
                      ),
                    );
                  },
                ),
                Selector<
                  SocialMediaLiveProvider,
                  (LiveSessionStatus, List<LiveParticipant>, ModeratorControl?)
                >(
                  selector: (_, provider) => (
                    provider.sessionStatus,
                    provider.participants,
                    provider.moderatorControls,
                  ),
                  shouldRebuild: (prev, next) =>
                      prev.$1 != next.$1 ||
                      !listEquals(prev.$2, next.$2) ||
                      prev.$3 != next.$3,
                  builder: (context, data, _) {
                    final sessionStatus = data.$1;
                    final participants = data.$2;
                    final moderatorControls = data.$3;

                    if (sessionStatus.isTerminal) {
                      if (_commentFocusNode.hasFocus)
                        _commentFocusNode.unfocus();
                      return const SizedBox.shrink();
                    }

                    final isHostCameraEnabled = _isHostCameraEnabled(
                      participants,
                    );
                    final canInteract =
                        sessionStatus.canInteract && isHostCameraEnabled;

                    // This whole widget's Scaffold never resizes for the
                    // keyboard (see resizeToAvoidBottomInset above) so the
                    // video area behind this bar stays perfectly still while
                    // typing — only this bar itself lifts, by animating its
                    // own bottom offset to the real keyboard inset. The
                    // animation also absorbs the small per-keystroke height
                    // jitter some keyboards' suggestion strips produce,
                    // instead of that jitter snapping the bar (and anything
                    // relying on a resize) every keystroke.
                    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
                    return AnimatedPositioned(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      left: 0,
                      right: 0,
                      bottom: bottomInset,
                      child: Container(
                        padding: EdgeInsets.only(
                          bottom: bottomInset > 0
                              ? 12.h
                              : (widget.showCloseButton
                                    ? MediaQuery.of(context).padding.bottom +
                                          12.h
                                    : 12.h),
                          top: 10.h,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            widget.isModerator
                                ? _buildModeratorToolbar(
                                    context,
                                    sessionStatus: sessionStatus,
                                    participants: participants,
                                    moderatorControls: moderatorControls,
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                    ),
                                    physics: const BouncingScrollPhysics(),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 180.w,
                                          constraints: BoxConstraints(
                                            minHeight: 48.h,
                                            maxHeight: 88.h,
                                          ),
                                          margin: EdgeInsets.only(bottom: 6.h),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 14.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(
                                              0.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              23.r,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(
                                                0.12,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  controller:
                                                      _commentController,
                                                  focusNode: _commentFocusNode,
                                                  enabled: canInteract,
                                                  minLines: 1,
                                                  maxLines: 3,
                                                  keyboardType:
                                                      TextInputType.multiline,
                                                  textInputAction:
                                                      TextInputAction.newline,
                                                  onTap: () {
                                                    if (_showEmojiPicker) {
                                                      setState(
                                                        () => _showEmojiPicker =
                                                            false,
                                                      );
                                                    }
                                                  },
                                                  style: AppTypography.bodySmall
                                                      .copyWith(
                                                        color: Colors.white,
                                                        fontSize: 14.sp,
                                                      ),
                                                  decoration: InputDecoration(
                                                    hintText: 'Comment',
                                                    hintStyle: AppTypography
                                                        .bodySmall
                                                        .copyWith(
                                                          color: Colors.white
                                                              .withOpacity(0.5),
                                                          fontSize: 14.sp,
                                                        ),
                                                    border: InputBorder.none,
                                                    enabledBorder:
                                                        InputBorder.none,
                                                    focusedBorder:
                                                        InputBorder.none,
                                                    errorBorder:
                                                        InputBorder.none,
                                                    disabledBorder:
                                                        InputBorder.none,
                                                    isDense: true,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              GestureDetector(
                                                onTap: canInteract
                                                    ? _toggleEmojiPicker
                                                    : null,
                                                child: Icon(
                                                  _showEmojiPicker
                                                      ? Icons.keyboard_rounded
                                                      : Icons
                                                            .sentiment_satisfied_alt,
                                                  color: _showEmojiPicker
                                                      ? const Color(0xFFFF467E)
                                                      : Colors.white
                                                            .withOpacity(0.8),
                                                  size: 20.w,
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              GestureDetector(
                                                onTap: canInteract
                                                    ? _showStickerBottomSheet
                                                    : null,
                                                child: Icon(
                                                  Icons.sticky_note_2_outlined,
                                                  color: Colors.white
                                                      .withOpacity(0.8),
                                                  size: 20.w,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (_isTyping) ...[
                                          SizedBox(width: 10.w),
                                          GestureDetector(
                                            onTap: canInteract
                                                ? () => _sendComment(
                                                    _commentController.text,
                                                    context,
                                                  )
                                                : null,
                                            child: Container(
                                              width: 44.w,
                                              height: 44.w,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: LinearGradient(
                                                  colors: [
                                                    Color(0xFF27A7FF),
                                                    Color(0xFFFF2F7B),
                                                  ],
                                                  begin: Alignment.bottomLeft,
                                                  end: Alignment.topRight,
                                                ),
                                              ),
                                              child: Icon(
                                                Icons.arrow_upward,
                                                color: Colors.white,
                                                size: 22.w,
                                              ),
                                            ),
                                          ),
                                        ],
                                        SizedBox(width: 14.w),
                                        if (_rtcController.currentRole ==
                                            LiveParticipantRole.coHost) ...[
                                          _ActionColumn(
                                            icon:
                                                _rtcController.isMicrophoneMuted
                                                ? Icons.mic_off
                                                : Icons.mic,
                                            label: 'Mute',
                                            onTap: () => _rtcController
                                                .toggleLocalMicrophone(),
                                            enabled: canInteract,
                                          ),
                                          SizedBox(width: 16.w),
                                          _ActionColumn(
                                            icon: _rtcController.isCameraEnabled
                                                ? Icons.videocam
                                                : Icons.videocam_off,
                                            label: 'Camera',
                                            onTap: () => _rtcController
                                                .toggleLocalCamera(),
                                            enabled: canInteract,
                                          ),
                                          SizedBox(width: 16.w),
                                          _ActionColumn(
                                            icon: Icons.cameraswitch,
                                            label: 'Flip',
                                            onTap: () =>
                                                _rtcController.switchCamera(),
                                            enabled: canInteract,
                                          ),
                                          SizedBox(width: 16.w),
                                          _ActionColumn(
                                            icon: Icons.logout,
                                            label: 'Leave',
                                            onTap: () => _rtcController
                                                .demoteToAudience(),
                                            enabled: canInteract,
                                          ),
                                        ] else ...[
                                          _ActionColumn(
                                            icon: _commentManager.isLikedByMe
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            iconColor:
                                                _commentManager.isLikedByMe
                                                ? const Color(0xFFFF467E)
                                                : Colors.white,
                                            label: _formatCount(
                                              _commentManager.heartCount > 0
                                                  ? _commentManager.heartCount
                                                  : 0,
                                            ),
                                            onTap: () => _sendHeart(context),
                                            listenable: _commentManager,
                                            enabled: canInteract,
                                          ),
                                        ],
                                        SizedBox(width: 16.w),
                                        _ActionColumn(
                                          icon: Icons.card_giftcard,
                                          label: 'Gifts',
                                          onTap: () => _showGiftPicker(context),
                                          enabled: canInteract,
                                        ),
                                        SizedBox(width: 16.w),
                                        _ActionColumn(
                                          icon: Icons.send_rounded,
                                          label: 'Share',
                                          onTap: () => _showShareSheet(context),
                                          enabled: canInteract,
                                        ),
                                      ],
                                    ),
                                  ),
                            if (_showEmojiPicker) ...[
                              SizedBox(height: 8.h),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                child: LiveInlineEmojiPicker(
                                  controller: _commentController,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
              Positioned.fill(
                child: Selector<SocialMediaLiveProvider, bool>(
                  selector: (_, provider) =>
                      provider.sessionStatus == LiveSessionStatus.paused ||
                      !_isHostCameraEnabled(provider.participants),
                  builder: (context, isLivePaused, _) {
                    if (!isLivePaused) {
                      return const SizedBox.shrink();
                    }
                    return const AbsorbPointer(child: _LivePausedOverlay());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveContent() {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, _) {
        final joined = _isJoined || _rtcController.isJoined;
        final isHostOnline = !provider.sessionStatus.isTerminal;
        if (widget.isAudioOnly) {
          // Mirrors the video branch below (participant list + synthetic
          // host + grid + request-seat wiring), kept as its own separate
          // copy rather than sharing code with the video branch so audio
          // changes can never affect video rendering.
          final List<LiveParticipant> audioParticipants = List.from(
            provider.participants,
          );
          final bool hasAudioHost = audioParticipants.any(
            (p) =>
                p.role == LiveParticipantRole.host ||
                p.agoraUid == widget.remoteUid,
          );
          if (!hasAudioHost && isHostOnline) {
            audioParticipants.insert(
              0,
              LiveParticipant(
                appUserId: widget.hostId ?? '',
                agoraUid: widget.remoteUid,
                liveId: widget.liveMongoId,
                role: LiveParticipantRole.host,
                seatIndex: 0,
                displayName: widget.hostName,
                connectionState: LiveParticipantConnectionState.connected,
                joinedAt: DateTime.now(),
                avatarUrl: widget.hostAvatarUrl,
                source: LiveParticipantSource.hostLocal,
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 140.h),
            child: AdaptiveLiveAudioGrid(
              participants: audioParticipants,
              maxGuestSlots: provider.maxGuestSlots,
              onRequestSeatTap: () {
                if (widget.isModerator) {
                  _showModeratorGuestControls(context);
                } else if (_rtcController.currentRole !=
                    LiveParticipantRole.coHost) {
                  _showRequestJoinSheet(context);
                }
              },
            ),
          );
        }
        final List<LiveParticipant> participants = List.from(
          provider.participants,
        );
        final bool hasHost = participants.any(
          (p) =>
              p.role == LiveParticipantRole.host ||
              p.agoraUid == widget.remoteUid,
        );
        if (!hasHost && isHostOnline) {
          participants.insert(
            0,
            LiveParticipant(
              appUserId: widget.hostId ?? '',
              agoraUid: widget.remoteUid,
              liveId: widget.liveMongoId,
              role: LiveParticipantRole.host,
              seatIndex: 0,
              displayName: widget.hostName,
              connectionState: LiveParticipantConnectionState.connected,
              joinedAt: DateTime.now(),
              avatarUrl: widget.hostAvatarUrl,
              source: LiveParticipantSource.hostLocal,
            ),
          );
        }
        final isHostCameraEnabled = _isHostCameraEnabled(provider.participants);

        final isLivePaused =
            provider.sessionStatus == LiveSessionStatus.paused ||
            !isHostCameraEnabled;

        return Stack(
          children: [
            if (_rtcController.engine != null)
              Padding(
                padding: EdgeInsets.only(bottom: 67.h),
                child: AdaptiveLiveVideoGrid(
                  participants: participants,
                  engine: _rtcController.engine!,
                  channelName:
                      _rtcController.currentChannelName ??
                      _joinedChannelName ??
                      widget.channelName,
                  localUid: _rtcController.localAgoraUid ?? 0,
                  // The host's guest limit is now synced from the backend
                  // (REST getById + live:session-snapshot + live:guest-limit-updated,
                  // seeded in SocialMediaLiveProvider), so provider.maxGuestSlots
                  // reflects the host's real setting here, not a local guess.
                  maxGuestSlots: provider.maxGuestSlots,
                  onRequestSeatTap: () {
                    if (widget.isModerator) {
                      _showModeratorGuestControls(context);
                    } else if (_rtcController.currentRole !=
                        LiveParticipantRole.coHost) {
                      _showRequestJoinSheet(context);
                    }
                  },
                ),
              )
            else
              Container(color: Colors.black),
            if (isLivePaused)
              const Positioned.fill(child: _LivePausedOverlay()),
            if (!joined && isHostOnline)
              Container(
                color: Colors.black45,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            if (!isHostOnline)
              Container(
                color: Colors.black.withOpacity(0.8),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.live_tv,
                        color: Colors.white54,
                        size: 64,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        '${widget.hostName} ended this live',
                        style: AppTypography.h6.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 18.sp,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAvatarPlaceholder({double? size}) {
    return Center(
      child: Icon(
        Icons.person,
        color: Colors.white.withOpacity(0.7),
        size: size ?? 20.w,
      ),
    );
  }

  Widget _buildAnnouncementBanner(String text) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.campaign_outlined, color: Colors.white, size: 16.w),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftGoalIcon(GiftGoal? giftGoal) {
    if (giftGoal == null) {
      return Image.asset(
        'assets/icons/live/ic_gift_rocket.webp',
        width: 16.w,
        height: 16.w,
      );
    }

    if (giftGoal.imageUrl != null && giftGoal.imageUrl!.isNotEmpty) {
      return AppCachedNetworkImage(
        imageUrl: _fixUrl(giftGoal.imageUrl),
        width: 16.w,
        height: 16.w,
        fit: BoxFit.contain,
        errorWidget: (context, url, error) => _buildEmojiIcon(giftGoal.emoji),
      );
    }

    return _buildEmojiIcon(giftGoal.emoji);
  }

  Widget _buildEmojiIcon(String? emoji) {
    if (emoji == null || emoji.isEmpty) {
      return Image.asset(
        'assets/icons/live/ic_gift_rocket.webp',
        width: 16.w,
        height: 16.w,
      );
    }
    return Text(emoji, style: TextStyle(fontSize: 14.sp));
  }
}

/// "Live Paused" overlay shown to viewers when the host's camera is off or
/// the session is explicitly paused. Shared by the two places in this file
/// that need it (the loading/joining state and the post-join video state)
/// so the markup isn't duplicated.
class _LivePausedOverlay extends StatelessWidget {
  const _LivePausedOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(30.r),
                border: Border.all(color: Colors.white30, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.pause_circle_filled,
                    color: Colors.white,
                    size: 28.w,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Live Paused',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'This live is paused',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionColumn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Listenable? listenable;
  final Color iconColor;
  final bool enabled;

  const _ActionColumn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.listenable,
    this.iconColor = Colors.white,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 33.w,
          height: 33.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled
                ? Colors.white.withOpacity(0.12)
                : Colors.white.withOpacity(0.05),
          ),
          child: Icon(
            icon,
            color: enabled ? iconColor : iconColor.withOpacity(0.3),
            size: 18.w,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: AppTypography.overline.copyWith(
            color: enabled ? Colors.white : Colors.white.withOpacity(0.3),
            fontSize: 11.sp,
          ),
        ),
      ],
    );
    if (listenable != null) {
      return GestureDetector(
        onTap: enabled ? onTap : null,
        child: ListenableBuilder(
          listenable: listenable!,
          builder: (context, _) => content,
        ),
      );
    }
    return GestureDetector(onTap: enabled ? onTap : null, child: content);
  }
}

class _RequestJoinBottomSheet extends StatelessWidget {
  final String? hostAvatar;
  final String? userAvatar;
  final String liveId;
  final VoidCallback onTapRequest;

  const _RequestJoinBottomSheet({
    this.hostAvatar,
    this.userAvatar,
    required this.liveId,
    required this.onTapRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 30.h),
            SizedBox(
              height: 60.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 50.w,
                    child: _buildAvatar(userAvatar),
                  ),
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 10.w,
                    child: _buildAvatar(hostAvatar),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'Request to join as a guest',
              style: AppTypography.h4.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Grab the chance to be the next guest!',
              style: AppTypography.bodyMedium.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            Consumer<SocialMediaLiveProvider>(
              builder: (context, provider, child) {
                final isLoading = provider.isRequestingToJoin;
                final isRequested = provider.hasRequested(liveId);
                return GestureDetector(
                  onTap: (isLoading || isRequested) ? null : onTapRequest,
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25.r),
                      gradient: (isLoading || isRequested)
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF27A7FF), Color(0xFFFF2F7B)],
                            ),
                      color: (isLoading || isRequested)
                          ? Colors.grey.withOpacity(0.3)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? SizedBox(
                            height: 20.h,
                            width: 20.h,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isRequested ? 'Requested' : 'Request',
                            style: AppTypography.h6.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                );
              },
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String? url) {
    return Container(
      width: 60.w,
      height: 60.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: url != null && url.isNotEmpty
          ? ClipOval(child: Image.network(url, fit: BoxFit.cover))
          : const CircleAvatar(
              backgroundColor: Color(0xFF2A2A2A),
              child: Icon(Icons.person, color: Colors.white70),
            ),
    );
  }
}
