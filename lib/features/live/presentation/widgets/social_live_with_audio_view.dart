import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/active_live_broadcast_overlay.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_reaction_effects_overlay.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart'
    show FriendItem;

import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/multi_guest/adaptive_live_audio_grid.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Live with Audio view - shown when Live with Audio mode is selected.
class SocialLiveWithAudioView extends StatefulWidget {
  const SocialLiveWithAudioView({
    super.key,
    required this.titleController,
    required this.isMicExpanded,
    required this.selectedFriends,
    required this.onRemoveFriend,
    this.onRemoveRemoteUser,
    required this.onToggleMic,
    required this.onMusicTap,
    required this.onClose,
    required this.onBringFriendsTap,
    required this.onRecordTap,
    required this.isRecording,
    required this.recordingDuration,
    required this.selectedModeIndex,
    required this.modeLabels,
    required this.onModeTap,
    required this.commentManager,
    this.socialMediaLiveId,
    this.liveMongoId,
    this.isStartingLive = false,
    this.profileImageUrl,
    this.audienceCount = 0,
    this.onGoalTap,
    this.onShareTap,
    this.onMoreTap,
    this.onPauseResumeTap,
    this.isLivePaused = false,
  });

  final TextEditingController titleController;
  final bool isMicExpanded;
  final List<FriendItem> selectedFriends;
  final ValueChanged<int> onRemoveFriend;
  final ValueChanged<int>? onRemoveRemoteUser;
  final VoidCallback onToggleMic;
  final VoidCallback onMusicTap;
  final Future<void> Function() onClose;

  final VoidCallback onBringFriendsTap;
  final VoidCallback onRecordTap;
  final bool isRecording;
  final Duration recordingDuration;
  final int selectedModeIndex;
  final List<String> modeLabels;
  final ValueChanged<int> onModeTap;
  final CommentManager commentManager;
  final int? socialMediaLiveId;
  final String? liveMongoId;
  final bool isStartingLive;
  final String? profileImageUrl;
  final int audienceCount;

  final VoidCallback? onGoalTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onMoreTap;

  final VoidCallback? onPauseResumeTap;
  final bool isLivePaused;

  @override
  State<SocialLiveWithAudioView> createState() =>
      _SocialLiveWithAudioViewState();
}

class _SocialLiveWithAudioViewState extends State<SocialLiveWithAudioView>
    with WidgetsBindingObserver {
  final LiveStreamingRepository _liveStreamingService =
      sl<LiveStreamingRepository>();

  late final TextEditingController _hostCommentController;
  final FocusNode _hostCommentFocusNode = FocusNode();

  bool _isMuted = false;
  bool _isSocketInitializing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hostCommentController = TextEditingController();
    _liveStreamingService.addListener(_onLiveStreamingServiceChanged);

    // Clear comments when entering audio live
    widget.commentManager.clearComments();

    // Initial check for comment manager
    _checkInitializeCommentManager();

    if (widget.isRecording) {
      WakelockPlus.enable();
    }
  }

  void _checkInitializeCommentManager() {
    if (widget.socialMediaLiveId != null) {
      debugPrint(
        'SocialLiveWithAudioView: checkInitializeCommentManager '
        'liveId=${widget.socialMediaLiveId}',
      );
      widget.commentManager.initializeForLive(
        widget.socialMediaLiveId.toString(),
        socialMediaLiveId: widget.socialMediaLiveId!,
      );
      unawaited(_initSocket());
    }
  }

  Future<void> _initSocket() async {
    if (_isSocketInitializing) return;
    _isSocketInitializing = true;
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null && mounted && widget.socialMediaLiveId != null) {
        final provider = context.read<SocialMediaLiveProvider>();
        await provider.initSocket(
          baseUrl: AppConstants.baseUrl,
          accessToken: token,
        );
        if (mounted && widget.socialMediaLiveId != null) {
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
      }
    } catch (e) {
      debugPrint('SocialLiveWithAudioView: Socket init error - $e');
    } finally {
      _isSocketInitializing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isRecording) return;
    final provider = context.read<SocialMediaLiveProvider>();
    if (state == AppLifecycleState.paused) {
      if (provider.sessionStatus != LiveSessionStatus.paused)
        _toggleLivePause();
    } else if (state == AppLifecycleState.resumed) {
      if (provider.sessionStatus == LiveSessionStatus.paused)
        _toggleLivePause();
    }
  }

  @override
  void didUpdateWidget(SocialLiveWithAudioView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRecording && !widget.isRecording) {
      WakelockPlus.disable();
    } else if (!oldWidget.isRecording && widget.isRecording) {
      WakelockPlus.enable();
    }

    if (widget.socialMediaLiveId != oldWidget.socialMediaLiveId ||
        widget.liveMongoId != oldWidget.liveMongoId) {
      _checkInitializeCommentManager();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _hostCommentController.dispose();
    _hostCommentFocusNode.dispose();
    _liveStreamingService.removeListener(_onLiveStreamingServiceChanged);
    super.dispose();
  }

  void _onLiveStreamingServiceChanged() {
    if (mounted) {
      if (_liveStreamingService.isStreaming) {
        // Clear comments when audio live starts
        widget.commentManager.clearComments();
      }
      setState(() {});
    }
  }

  /// Mirrors `SocialLiveWithVideoView._buildMultiHostVideoLayout` — same
  /// Selector + synthetic-local-host pattern, just building
  /// `AdaptiveLiveAudioGrid` instead of the video grid.
  Widget _buildMultiHostAudioLayout(BuildContext context) {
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

        final List<LiveParticipant> allParticipants = List.from(participants);
        if (!allParticipants.any((p) => p.role == LiveParticipantRole.host)) {
          allParticipants.insert(
            0,
            LiveParticipant(
              appUserId: profileProvider.userProfile?.id ?? '',
              agoraUid: 0,
              liveId: _liveStreamingService.currentLiveMongoId ?? '',
              role: LiveParticipantRole.host,
              seatIndex: 0,
              displayName: profileProvider.profileName,
              avatarUrl: profileProvider.profileImagePath,
              isLocal: true,
              isCameraEnabled: false,
              isVideoAvailable: false,
              connectionState: LiveParticipantConnectionState.connected,
              joinedAt: DateTime.now(),
            ),
          );
        }

        return AdaptiveLiveAudioGrid(
          participants: allParticipants,
          maxGuestSlots: maxGuestSlots,
          showOpenSeats: false,
        );
      },
    );
  }

  Future<void> _handleCloseOrEndLive() async {
    await widget.onClose();
  }

  Future<void> _toggleLivePause() async {
    final provider = context.read<SocialMediaLiveProvider>();
    if (provider.sessionStatus == LiveSessionStatus.paused) {
      await provider.resumeLive();
      await _liveStreamingService.engine?.muteLocalAudioStream(_isMuted);
    } else {
      await provider.pauseLive();
      await _liveStreamingService.engine?.muteLocalAudioStream(true);
    }
  }

  Future<void> _sendComment(String message) async {
    if (message.trim().isEmpty) return;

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
        message: message.trim(),
        userAvatarUrl: profileProvider.profileImagePath,
        userId: userProfile?.userId.toString(),
      );
      _hostCommentController.clear();
    } catch (e) {
      debugPrint('SocialLiveWithAudioView: Failed to send comment: $e');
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
      debugPrint('SocialLiveWithAudioView: Failed to send sticker: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Selector<
      SocialMediaLiveProvider,
      (LiveSessionStatus, List<LiveParticipant>)
    >(
      selector: (_, provider) =>
          (provider.sessionStatus, provider.participants),
      shouldRebuild: (prev, next) =>
          prev.$1 != next.$1 || !listEquals(prev.$2, next.$2),
      builder: (context, data, _) {
        final sessionStatus = data.$1;
        final participants = data.$2;
        // Stay on the plain single-person mic preview until a guest has
        // actually joined — see the identical comment in
        // SocialLiveWithVideoView.build for why checking for any
        // participant (rather than a non-host one) is wrong here.
        final hasGuests =
            participants.any((p) => p.role != LiveParticipantRole.host) ||
            _liveStreamingService.remoteUids.isNotEmpty;
        final isMultiHost = widget.isRecording && hasGuests;

        return Scaffold(
          backgroundColor: const Color(0xFF111111),
          body: Stack(
            children: [
              Positioned.fill(child: Container(color: const Color(0xFF171717))),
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
                      ActiveLiveBroadcastOverlay(
                        audienceCount: widget.audienceCount,
                        liveStartTime: null,
                        commentManager: widget.commentManager,
                        hostCommentController: _hostCommentController,
                        onSendComment: _sendComment,
                        onSendSticker: _sendSticker,
                        onClose: _handleCloseOrEndLive,
                        onEndLive: _handleCloseOrEndLive,
                        onMicTap: () async {
                          setState(() => _isMuted = !_isMuted);
                          await _liveStreamingService.toggleMute(_isMuted);
                        },
                        isMuted: _isMuted,
                        onShareTap: widget.onShareTap,
                        onBringFriendsTap: widget.onBringFriendsTap,
                        onMoreTap: widget.onMoreTap,
                        isRecording: widget.isRecording,
                        onPauseResumeTap: _toggleLivePause,
                        isLivePaused: sessionStatus == LiveSessionStatus.paused,
                        onGoalTap: widget.onGoalTap,
                        isAudioLive: true,
                        liveId: _liveStreamingService.currentLiveMongoId ?? "",
                      ),
                    if (isMultiHost)
                      Positioned.fill(
                        bottom: 120.h,
                        child: _buildMultiHostAudioLayout(context),
                      )
                    else
                      Positioned.fill(
                        bottom: 120.h,
                        child: Center(
                          child: Container(
                            width: 130.w,
                            height: 130.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(.08),
                            ),
                            child: Center(
                              child: Container(
                                width: 104.w,
                                height: 104.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(.12),
                                ),
                                child: Center(
                                  child: Container(
                                    width: 78.w,
                                    height: 78.w,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(12.w),
                                      child: Image.asset(
                                        "assets/icons/live/mic.webp",
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (!widget.isRecording)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 10.h,
                        child: _SocialLiveWithAudioViewControls(
                          onRecordTap: widget.onRecordTap,
                          isStartingLive: widget.isStartingLive,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SocialLiveWithAudioViewControls extends StatelessWidget {
  const _SocialLiveWithAudioViewControls({
    required this.onRecordTap,
    required this.isStartingLive,
  });
  final VoidCallback onRecordTap;
  final bool isStartingLive;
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
                            Icons.play_arrow,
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
