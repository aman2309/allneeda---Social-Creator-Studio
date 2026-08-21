import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_background_effect.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/multi_guest/adaptive_live_video_grid.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/active_live_broadcast_overlay.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_background_effects_overlay.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_reaction_effects_overlay.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/core/services/restream_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart'
    show FriendItem;
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Live with Video view - shown when Live with Video mode is selected.
class SocialLiveWithVideoView extends StatefulWidget {
  const SocialLiveWithVideoView({
    super.key,
    required this.titleController,
    required this.selectedFriends,
    required this.onRemoveFriend,
    this.onRemoveRemoteUser,
    required this.onMusicTap,
    required this.onClose,
    required this.onBringFriendsTap,
    required this.onRecordTap,
    required this.isRecording,
    required this.recordingDuration,
    required this.commentManager,
    this.socialMediaLiveId,
    this.liveMongoId,
    this.isStartingLive = false,
    required this.selectedModeIndex,
    required this.modeLabels,
    required this.onModeTap,
    this.cameraPreview,
    this.onCameraSwitchTap,
    this.onFlashTap,
    this.isTorchOn = false,
    this.audienceCount = 0,
    this.useAntMedia = false,
    this.selectedSongTitle,
    this.onRemoveSong,
    this.onEndLive,
    this.onEffectsTap,
    this.onShareTap,
    this.onMoreTap,
    this.onPauseResumeTap,
    this.isLivePaused = false,
    this.onGoalTap,
  });

  final TextEditingController titleController;
  final List<FriendItem> selectedFriends;
  final ValueChanged<int> onRemoveFriend;
  final ValueChanged<int>? onRemoveRemoteUser;
  final VoidCallback onMusicTap;
  final Future<void> Function() onClose;
  final VoidCallback onBringFriendsTap;
  final VoidCallback onRecordTap;
  final bool isRecording;
  final bool isStartingLive;
  final Duration recordingDuration;
  final int selectedModeIndex;
  final List<String> modeLabels;
  final ValueChanged<int> onModeTap;
  final CommentManager commentManager;
  final int? socialMediaLiveId;
  final String? liveMongoId;

  // Camera preview widget
  final Widget? cameraPreview;

  // Camera controls
  final VoidCallback? onCameraSwitchTap;
  final VoidCallback? onFlashTap;
  final bool isTorchOn;

  // Audience count
  final int audienceCount;

  final bool useAntMedia;

  final String? selectedSongTitle;
  final VoidCallback? onRemoveSong;
  final Future<void> Function()? onEndLive;
  final VoidCallback? onEffectsTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onMoreTap;

  final VoidCallback? onPauseResumeTap;
  final bool isLivePaused;

  final VoidCallback? onGoalTap;

  @override
  State<SocialLiveWithVideoView> createState() =>
      _SocialLiveWithVideoViewState();
}

class _SocialLiveWithVideoViewState extends State<SocialLiveWithVideoView>
    with WidgetsBindingObserver {
  final RestreamService _restreamService = RestreamService.instance;
  final LiveStreamingRepository _liveStreamingService =
      sl<LiveStreamingRepository>();

  late final TextEditingController _hostCommentController;

  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _showBackgroundEffects = false;
  final FocusNode _hostCommentFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hostCommentController = TextEditingController();
    _restreamService.addListener(_onRestreamServiceChanged);
    _liveStreamingService.addListener(_onLiveStreamingServiceChanged);

    // Initial check for comment manager
    _checkInitializeCommentManager();

    if (widget.isRecording) {
      WakelockPlus.enable();
      // Ensure host is registered in registry
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onLiveStreamingServiceChanged();
      });
    }
  }

  void _checkInitializeCommentManager() {
    if (widget.socialMediaLiveId != null) {
      debugPrint(
        'SocialLiveWithVideoView: checkInitializeCommentManager '
        'liveId=${widget.socialMediaLiveId}',
      );
      widget.commentManager.initializeForLive(
        widget.socialMediaLiveId.toString(),
        socialMediaLiveId: widget.socialMediaLiveId!,
      );
      _initSocket();
    }
  }

  Future<void> _initSocket() async {
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null && mounted && widget.socialMediaLiveId != null) {
        final provider = context.read<SocialMediaLiveProvider>();
        await provider.initSocket(
          baseUrl: AppConstants.baseUrl,
          accessToken: token,
        );
        await provider.joinLiveRoom(
          widget.socialMediaLiveId.toString(),
          aliases: [
            if (widget.liveMongoId != null && widget.liveMongoId!.isNotEmpty)
              widget.liveMongoId!,
          ],
        );
        // App-side infra for the backend presence TTL — see
        // LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md. Started here because
        // this is the one place that knows this client just joined its
        // own room as the host.
        provider.startHostHeartbeat(widget.socialMediaLiveId.toString());
      }
    } catch (e) {
      debugPrint('SocialLiveWithVideoView: Socket init error - $e');
    }
  }

  @override
  void didUpdateWidget(SocialLiveWithVideoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRecording && !widget.isRecording) {
      WakelockPlus.disable();
      _hostCommentController.clear();
    } else if (!oldWidget.isRecording && widget.isRecording) {
      WakelockPlus.enable();
    }

    if (widget.socialMediaLiveId != oldWidget.socialMediaLiveId ||
        widget.liveMongoId != oldWidget.liveMongoId) {
      _checkInitializeCommentManager();
    }
  }

  Future<void> _handleCloseOrEndLive() async {
    final handler = widget.onEndLive ?? widget.onClose;
    await handler();
  }

  Future<void> _toggleLivePause() async {
    final provider = context.read<SocialMediaLiveProvider>();
    if (provider.sessionStatus == LiveSessionStatus.paused) {
      await provider.resumeLive();
      await _liveStreamingService.engine?.muteLocalAudioStream(_isMuted);
      await _liveStreamingService.engine?.enableLocalVideo(true);
      await _liveStreamingService.engine?.muteLocalVideoStream(false);
      // Agora's segmentation pipeline can need re-priming after a full
      // capture stop/restart, same as after a camera switch (see
      // AgoraLiveService.switchCamera()'s identical defensive re-apply) -
      // without this, a host using virtual background/blur could resume
      // with a plain camera feed while the UI still shows the effect as
      // on. Order relative to restartPreview() (called separately by
      // didChangeAppLifecycleState's resumed branch) doesn't matter here -
      // enableVirtualBackground is an independent engine call, not
      // preview-state-dependent.
      final effect = _liveStreamingService.currentBackgroundEffect;
      if (effect.type != LiveBackgroundEffectType.none) {
        unawaited(_liveStreamingService.setBackgroundEffect(effect));
      }
    } else {
      await provider.pauseLive();
      await _liveStreamingService.engine?.muteLocalAudioStream(true);
      await _liveStreamingService.engine?.muteLocalVideoStream(true);
      // Actually stop capture/encode instead of only unpublishing -
      // muteLocalVideoStream alone leaves the camera capturing and the
      // encoder running the whole time backgrounded (confirmed via the
      // Agora SDK's own doc comment on muteLocalVideoStream). Safe: the
      // co-host controller (LiveViewerRtcController.onSessionStatusChanged)
      // already ships this exact enableLocalVideo(false)/(true) pattern,
      // and camera-switch is UI-disabled while paused so there's no
      // interaction risk with switchCamera().
      await _liveStreamingService.engine?.enableLocalVideo(false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isRecording) return;
    final provider = context.read<SocialMediaLiveProvider>();
    if (state == AppLifecycleState.paused) {
      if (provider.sessionStatus != LiveSessionStatus.paused) {
        _toggleLivePause();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (provider.sessionStatus == LiveSessionStatus.paused) {
        _toggleLivePause();
      }
      _liveStreamingService.restartPreview();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _hostCommentController.dispose();
    _hostCommentFocusNode.dispose();
    _restreamService.removeListener(_onRestreamServiceChanged);
    _liveStreamingService.removeListener(_onLiveStreamingServiceChanged);
    super.dispose();
  }

  void _onRestreamServiceChanged() {
    if (mounted) setState(() {});
  }

  void _onLiveStreamingServiceChanged() {
    if (mounted) {
      final provider = context.read<SocialMediaLiveProvider>();
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );

      // Register host in the participant registry
      if (_liveStreamingService.isStreaming) {
        provider.setHostParticipant(
          userId: profileProvider.userProfile?.id ?? '',
          agoraUid: 0, // 0 for local video
          displayName: profileProvider.profileName,
          avatarUrl: profileProvider.profileImagePath,
        );
      }

      // Sync Agora UIDs with provider participant registry
      final currentRemoteUids = _liveStreamingService.remoteUids.toSet();
      for (final uid in currentRemoteUids) {
        provider.onAgoraUserJoined(uid);
      }

      // Agora's own onUserOffline already drops a departed co-host from
      // remoteUids, but nothing forwarded that to the participant registry
      // on the host's device — it relied solely on the backend's
      // cohost-removed/left socket echo, which left a stale tile (and
      // audible audio) whenever that echo was lost or delayed.
      final staleCoHostUids = provider.participants
          .where((p) => p.role == LiveParticipantRole.coHost && p.agoraUid != 0)
          .map((p) => p.agoraUid)
          .where((uid) => !currentRemoteUids.contains(uid))
          .toList();
      for (final uid in staleCoHostUids) {
        provider.onAgoraUserOffline(uid);
      }

      if (!_liveStreamingService.isStreaming) {
        _hostCommentController.clear();
      }
      setState(() {});
    }
  }

  Future<void> _sendComment(String message) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final userProfile = profileProvider.userProfile;
    final baseName = (profileProvider.profileName).trim();
    final displayName = baseName.isNotEmpty
        ? baseName
        : (userProfile != null
              ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
              : 'Host');

    try {
      await widget.commentManager.addComment(
        userName: displayName,
        message: trimmed,
        userAvatarUrl: profileProvider.profileImagePath,
        userId: userProfile?.userId.toString(),
      );
    } catch (e) {
      debugPrint('SocialLiveWithVideoView: Failed to send comment: $e');
    }
  }

  Future<void> _sendSticker(String stickerUrl) async {
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final userProfile = profileProvider.userProfile;
    final baseName = (profileProvider.profileName).trim();
    final displayName = baseName.isNotEmpty
        ? baseName
        : (userProfile != null
              ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
              : 'Host');

    try {
      await widget.commentManager.sendSticker(
        userName: displayName,
        stickerUrl: stickerUrl,
        userAvatarUrl: profileProvider.profileImagePath,
        userId: userProfile?.userId.toString(),
      );
    } catch (e) {
      debugPrint('SocialLiveWithVideoView: Failed to send sticker: $e');
    }
  }

  Widget _buildMultiHostVideoLayout(
    BuildContext context,
    List<int> remoteUids,
    Widget localPreview,
  ) {
    return Selector<SocialMediaLiveProvider, (List<LiveParticipant>, int)>(
      selector: (_, provider) =>
          (provider.participants, provider.maxGuestSlots),
      shouldRebuild: (prev, next) =>
          !listEquals(prev.$1, next.$1) || prev.$2 != next.$2,
      builder: (context, data, _) {
        final participants = data.$1;
        final maxGuestSlots = data.$2;
        final profileProvider = Provider.of<ProfileProvider>(
          context,
          listen: false,
        );

        // Reconstruct local host as a participant if needed
        final List<LiveParticipant> allParticipants = List.from(participants);
        if (!allParticipants.any((p) => p.role == LiveParticipantRole.host)) {
          // Add local host
          allParticipants.insert(
            0,
            LiveParticipant(
              appUserId: profileProvider.userProfile?.id ?? '',
              agoraUid: 0, // 0 for local video in AgoraVideoView
              liveId: _liveStreamingService.currentLiveMongoId ?? '',
              role: LiveParticipantRole.host,
              seatIndex: 0,
              displayName: profileProvider.profileName,
              avatarUrl: profileProvider.profileImagePath,
              isLocal: true,
              connectionState: LiveParticipantConnectionState.connected,
              joinedAt: DateTime.now(),
            ),
          );
        }

        return AdaptiveLiveVideoGrid(
          participants: allParticipants,
          engine: _liveStreamingService.engine!,
          channelName: _liveStreamingService.currentChannelName ?? '',
          localUid: 0,
          maxGuestSlots: maxGuestSlots,
          showOpenSeats: false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Selector<
      SocialMediaLiveProvider,
      (LiveSessionStatus, List<LiveParticipant>, int)
    >(
      // The third tuple element mirrors _liveStreamingService.remoteUids
      // (read directly below, since that's a separate ChangeNotifier this
      // Selector doesn't otherwise watch) into the value Selector compares
      // via shouldRebuild. Without it, a provider notification that leaves
      // sessionStatus/participants unchanged (e.g. onAgoraUserJoined's
      // "already present, same state" no-op) skips rebuilding `builder`
      // entirely, so `hasGuests`/`isMultiHost` below would keep reusing a
      // stale cached widget instead of picking up the current remoteUids —
      // the host's screen not switching to the multi-host grid.
      selector: (_, provider) => (
        provider.sessionStatus,
        provider.participants,
        _liveStreamingService.remoteUids.length,
      ),
      shouldRebuild: (prev, next) =>
          prev.$1 != next.$1 ||
          !listEquals(prev.$2, next.$2) ||
          prev.$3 != next.$3,
      builder: (context, data, _) {
        final sessionStatus = data.$1;
        final participants = data.$2;

        debugPrint(
          '[STATIC_COHOST][BUILD] participantCount=${participants.length}',
        );
        // Stay on the plain single-person camera preview until a guest has
        // actually joined — the host itself is always present in
        // `participants` once recording starts, so checking for any
        // participant (rather than a non-host one) would switch to the
        // grid immediately on go-live, before anyone else is on stream.
        final hasGuests =
            participants.any((p) => p.role != LiveParticipantRole.host) ||
            _liveStreamingService.remoteUids.isNotEmpty;
        final isMultiHost = widget.isRecording && hasGuests;

        return PopScope(
          canPop: !_showBackgroundEffects,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            setState(() => _showBackgroundEffects = false);
          },
          child: Scaffold(
            backgroundColor: const Color(0xFF111111),
            body: Stack(
              children: [
                Positioned.fill(
                  child: isMultiHost
                      ? _buildMultiHostVideoLayout(
                          context,
                          _liveStreamingService.remoteUids,
                          widget.cameraPreview ??
                              Container(color: const Color(0xFF111111)),
                        )
                      : (widget.cameraPreview ??
                            Container(color: const Color(0xFF111111))),
                ),

                if (widget.isRecording)
                  Positioned.fill(
                    child: LiveReactionEffectsOverlay(
                      commentManager: widget.commentManager,
                    ),
                  ),
                SafeArea(
                  child: Stack(
                    children: [
                      if (widget.isRecording && !sessionStatus.isTerminal)
                        if (_showBackgroundEffects)
                          LiveBackgroundEffectsOverlay(
                            liveStreamingService: _liveStreamingService,
                            onClose: () =>
                                setState(() => _showBackgroundEffects = false),
                          )
                        else
                          ActiveLiveBroadcastOverlay(
                            audienceCount: widget.audienceCount,
                            liveStartTime:
                                null, // Now handled by provider/clock
                            commentManager: widget.commentManager,
                            hostCommentController: _hostCommentController,
                            onSendComment: _sendComment,
                            onSendSticker: _sendSticker,
                            onClose: _handleCloseOrEndLive,
                            onEndLive: _handleCloseOrEndLive,
                            onMicTap: () async {
                              final newMuted = !_isMuted;
                              setState(() => _isMuted = newMuted);
                              await _liveStreamingService.toggleMute(_isMuted);
                              if (mounted) {
                                context
                                    .read<SocialMediaLiveProvider>()
                                    .updateLocalMediaState(
                                      isMicrophoneMuted: newMuted,
                                    );
                              }
                            },
                            isMuted: _isMuted,
                            onVideoTap: () async {
                              final newVideoOff = !_isVideoOff;
                              setState(() => _isVideoOff = newVideoOff);
                              await _liveStreamingService.engine
                                  ?.muteLocalVideoStream(newVideoOff);
                              if (mounted) {
                                context
                                    .read<SocialMediaLiveProvider>()
                                    .updateLocalMediaState(
                                      isCameraEnabled: !newVideoOff,
                                    );
                              }
                            },
                            isVideoOff: _isVideoOff,
                            musicTitle: widget.selectedSongTitle,
                            onMusicTap: widget.onMusicTap,
                            onRemoveMusic: widget.onRemoveSong,
                            onEffectsTap: widget.onEffectsTap,
                            onBackgroundEffectsTap: () =>
                                setState(() => _showBackgroundEffects = true),
                            onShareTap: widget.onShareTap,
                            onBringFriendsTap: widget.onBringFriendsTap,
                            onMoreTap: widget.onMoreTap,
                            onFlipCameraTap: widget.onCameraSwitchTap,
                            isRecording: widget.isRecording,
                            onPauseResumeTap: _toggleLivePause,
                            isLivePaused:
                                sessionStatus == LiveSessionStatus.paused,
                            onGoalTap: widget.onGoalTap,
                            isAudioLive: false,
                            liveId:
                                _liveStreamingService.currentLiveMongoId ?? '',
                          ),
                      if (!widget.isRecording)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 10.h,
                          child: _LiveVideoControls(
                            onRecordTap: widget.onRecordTap,
                            onBringFriendsTap: widget.onBringFriendsTap,
                            isRecording: widget.isRecording,
                            isStartingLive: widget.isStartingLive,
                            liveStartTime: null,
                            isMuted: _isMuted,
                            onMicTap: () async {
                              setState(() => _isMuted = !_isMuted);
                              await _liveStreamingService.toggleMute(_isMuted);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LiveVideoControls extends StatelessWidget {
  const _LiveVideoControls({
    required this.onRecordTap,
    required this.onBringFriendsTap,
    required this.isRecording,
    required this.isStartingLive,
    this.liveStartTime,
    this.isMuted = false,
    this.onMicTap,
  });
  final VoidCallback onRecordTap;
  final VoidCallback onBringFriendsTap;
  final bool isRecording;
  final bool isStartingLive;
  final DateTime? liveStartTime;
  final bool isMuted;
  final VoidCallback? onMicTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: isStartingLive ? null : onRecordTap,
            child: Container(
              width: 70.w,
              height: 70.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.w),
              ),
              child: Center(
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF299FF1), Color(0xFFF9246B)],
                    ),
                  ),
                  child: Center(
                    child: isStartingLive
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Icon(
                            isRecording ? Icons.stop : Icons.play_arrow,
                            color: Colors.white,
                            size: 28.w,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
