import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/multi_guest/adaptive_live_video_grid.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/active_live_broadcast_overlay.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_reaction_effects_overlay.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/core/services/restream_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart'
    show FriendItem;
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_sticker_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'live_inline_emoji_picker.dart';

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
  bool _showCommentInput = true;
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
        await provider.joinLiveRoom(widget.socialMediaLiveId.toString());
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
      _showCommentInput = false;
      _hostCommentController.clear();
    } else if (!oldWidget.isRecording && widget.isRecording) {
      WakelockPlus.enable();
      _showCommentInput = true;
    }

    if (widget.socialMediaLiveId != oldWidget.socialMediaLiveId) {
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
      await _liveStreamingService.engine?.muteLocalVideoStream(false);
    } else {
      await provider.pauseLive();
      await _liveStreamingService.engine?.muteLocalAudioStream(true);
      await _liveStreamingService.engine?.muteLocalVideoStream(true);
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
      for (final uid in _liveStreamingService.remoteUids) {
        provider.onAgoraUserJoined(uid);
      }

      if (_liveStreamingService.isStreaming) {
        _showCommentInput = true;
      } else if (!_liveStreamingService.isStreaming) {
        _showCommentInput = false;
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
    return Selector<SocialMediaLiveProvider, List<LiveParticipant>>(
      selector: (_, provider) => provider.participants,
      shouldRebuild: (prev, next) => !listEquals(prev, next),
      builder: (context, participants, _) {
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
          isHost: true,
          onRemoveGuest: (userId) {
            context.read<SocialMediaLiveProvider>().removeCohost(userId);
          },
        );
      },
    );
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

        debugPrint(
          '[STATIC_COHOST][BUILD] participantCount=${participants.length}',
        );
        // In host mode, we always want to use the adaptive grid if there's at least one participant (the host)
        // to ensure the transition to split-screen is seamless when a guest is added to the list.
        final isMultiHost =
            widget.isRecording &&
            (participants.isNotEmpty ||
                _liveStreamingService.remoteUids.isNotEmpty);

        return Scaffold(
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
              if (widget.isRecording) const _LiveVideoGridOverlay(),
              SafeArea(
                child: Stack(
                  children: [
                    if (widget.isRecording && !sessionStatus.isTerminal)
                      ActiveLiveBroadcastOverlay(
                        audienceCount: widget.audienceCount,
                        liveStartTime: null, // Now handled by provider/clock
                        commentManager: widget.commentManager,
                        hostCommentController: _hostCommentController,
                        onSendComment: _sendComment,
                        onClose: _handleCloseOrEndLive,
                        onEndLive: _handleCloseOrEndLive,
                        onMicTap: () async {
                          setState(() => _isMuted = !_isMuted);
                          await _liveStreamingService.toggleMute(_isMuted);
                        },
                        isMuted: _isMuted,
                        musicTitle: widget.selectedSongTitle,
                        onMusicTap: widget.onMusicTap,
                        onRemoveMusic: widget.onRemoveSong,
                        onEffectsTap: widget.onEffectsTap,
                        onShareTap: widget.onShareTap,
                        onChatTap: () {
                          setState(
                            () => _showCommentInput = !_showCommentInput,
                          );
                          if (_showCommentInput) {
                            _hostCommentFocusNode.requestFocus();
                          }
                        },
                        onBringFriendsTap: widget.onBringFriendsTap,
                        onMoreTap: widget.onMoreTap,
                        onFlipCameraTap: widget.onCameraSwitchTap,
                        isRecording: widget.isRecording,
                        onPauseResumeTap: _toggleLivePause,
                        isLivePaused: sessionStatus == LiveSessionStatus.paused,
                        onGoalTap: widget.onGoalTap,
                        isAudioLive: false,
                        liveId: _liveStreamingService.currentLiveMongoId ?? '',
                      ),
                    if (widget.isRecording &&
                        _showCommentInput &&
                        !sessionStatus.isTerminal)
                      Positioned(
                        left: 12.w,
                        right: 12.w,
                        bottom: 88.h,
                        child: _LiveVideoCommentInput(
                          commentController: _hostCommentController,
                          focusNode: _hostCommentFocusNode,
                          onSendComment: (message) async {
                            await _sendComment(message);
                          },
                          onSendSticker: (url) async {
                            await _sendSticker(url);
                          },
                          canInteract: sessionStatus.canInteract,
                        ),
                      ),
                    // Terminal Overlay for Host (optional, but good for consistency)
                    // if (sessionStatus.isTerminal)
                    //   Positioned.fill(
                    //     child: Container(
                    //       color: Colors.black.withOpacity(0.8),
                    //       child: Center(
                    //         child: Column(
                    //           mainAxisAlignment: MainAxisAlignment.center,
                    //           children: [
                    //             // Icon(
                    //             //   sessionStatus ==
                    //             //               LiveSessionStatus
                    //             //                   .recordingProcessing ||
                    //             //           sessionStatus ==
                    //             //               LiveSessionStatus
                    //             //                   .recordingUploading ||
                    //             //           sessionStatus ==
                    //             //               LiveSessionStatus
                    //             //                   .recordingFinalizing
                    //             //       ? Icons.timer_outlined
                    //             //       : (sessionStatus ==
                    //             //               LiveSessionStatus.recordingFailed
                    //             //           ? Icons.error_outline
                    //             //           : Icons.check_circle_outline),
                    //             //   color: sessionStatus ==
                    //             //               LiveSessionStatus
                    //             //                   .recordingProcessing ||
                    //             //           sessionStatus ==
                    //             //               LiveSessionStatus
                    //             //                   .recordingUploading ||
                    //             //           sessionStatus ==
                    //             //               LiveSessionStatus
                    //             //                   .recordingFinalizing
                    //             //       ? Colors.blue
                    //             //       : (sessionStatus ==
                    //             //               LiveSessionStatus.recordingFailed
                    //             //           ? Colors.red
                    //             //           : Colors.green),
                    //             //   size: 64,
                    //             // ),
                    //             // SizedBox(height: 16.h),
                    //             // Text(
                    //             //   sessionStatus ==
                    //             //           LiveSessionStatus.recordingUploading
                    //             //       ? 'Publishing replay...'
                    //             //       : (sessionStatus ==
                    //             //               LiveSessionStatus
                    //             //                   .recordingProcessing
                    //             //           ? 'Recording is being processed...'
                    //             //           : (sessionStatus ==
                    //             //                   LiveSessionStatus
                    //             //                       .recordingFailed
                    //             //               ? 'Failed to post replay'
                    //             //               : 'Live Session Ended')),
                    //             //   style: GoogleFonts.poppins(
                    //             //     color: Colors.white,
                    //             //     fontSize: 20.sp,
                    //             //     fontWeight: FontWeight.w600,
                    //             //   ),
                    //             // ),
                    //             if (sessionStatus ==
                    //                     LiveSessionStatus.recordingProcessing ||
                    //                 sessionStatus ==
                    //                     LiveSessionStatus.recordingUploading ||
                    //                 sessionStatus ==
                    //                     LiveSessionStatus.recordingFailed) ...[
                    //               SizedBox(height: 8.h),
                    //               // Text(
                    //               //   sessionStatus ==
                    //               //           LiveSessionStatus.recordingUploading
                    //               //       ? 'Please wait while we post your replay.'
                    //               //       : (sessionStatus ==
                    //               //               LiveSessionStatus.recordingFailed
                    //               //           ? 'Something went wrong while publishing.'
                    //               //           : 'Check back shortly for the replay.'),
                    //               //   style: GoogleFonts.poppins(
                    //               //     color: Colors.white70,
                    //               //     fontSize: 14.sp,
                    //               //   ),
                    //               // ),
                    //             ],
                    //             if (sessionStatus ==
                    //                     LiveSessionStatus.recordingUploading ||
                    //                 sessionStatus ==
                    //                     LiveSessionStatus.recordingFinalizing)
                    //               Padding(
                    //                 padding: EdgeInsets.only(top: 24.h),
                    //                 child: const CircularProgressIndicator(
                    //                   color: Colors.blue,
                    //                 ),
                    //               ),
                    //           ],
                    //         ),
                    //       ),
                    //     ),
                    //   ),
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
        );
      },
    );
  }
}

class _LiveVideoGridOverlay extends StatelessWidget {
  const _LiveVideoGridOverlay();
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _LiveVideoGridPainter()),
    );
  }
}

class _LiveVideoGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.w
      ..style = PaintingStyle.stroke;
    final h1 = size.height * 0.294;
    final h2 = size.height * 0.646;
    final v1 = size.width * 0.2;
    final v2 = size.width * 0.6;
    canvas.drawLine(Offset(v1, 0), Offset(v1, size.height), paint);
    canvas.drawLine(Offset(v2, 0), Offset(v2, size.height), paint);
    canvas.drawLine(Offset(0, h1), Offset(size.width, h1), paint);
    canvas.drawLine(Offset(0, h2), Offset(size.width, h2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LiveVideoCommentInput extends StatefulWidget {
  const _LiveVideoCommentInput({
    required this.commentController,
    required this.onSendComment,
    required this.onSendSticker,
    required this.focusNode,
    this.canInteract = true,
  });

  final TextEditingController commentController;
  final Future<void> Function(String message) onSendComment;
  final Future<void> Function(String url) onSendSticker;
  final FocusNode focusNode;
  final bool canInteract;

  @override
  State<_LiveVideoCommentInput> createState() => _LiveVideoCommentInputState();
}

class _LiveVideoCommentInputState extends State<_LiveVideoCommentInput> {
  bool _isTyping = false;
  bool _showEmojiPicker = false;

  @override
  void initState() {
    super.initState();
    widget.commentController.addListener(_handleTyping);
  }

  @override
  void dispose() {
    widget.commentController.removeListener(_handleTyping);
    super.dispose();
  }

  void _handleTyping() {
    final isTyping = widget.commentController.text.trim().isNotEmpty;
    if (isTyping != _isTyping) {
      setState(() {
        _isTyping = isTyping;
      });
    }
  }

  void _toggleEmojiPicker() {
    setState(() => _showEmojiPicker = !_showEmojiPicker);
    if (_showEmojiPicker) {
      widget.focusNode.unfocus();
    } else {
      widget.focusNode.requestFocus();
    }
  }

  void _showStickerBottomSheet() {
    widget.focusNode.unfocus();
    LiveStickerBottomSheet.show(
      context,
      onStickerSelected: (sticker) {
        widget.onSendSticker(sticker.url);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            // Comment Input Container
            Expanded(
              child: Container(
                height: 48.h,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(23.r),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: widget.commentController,
                        focusNode: widget.focusNode,
                        enabled: widget.canInteract,
                        onTap: () {
                          if (_showEmojiPicker) {
                            setState(() => _showEmojiPicker = false);
                          }
                        },
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Comment',
                          hintStyle: AppTypography.bodySmall.copyWith(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 14.sp,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (val) {
                          if (widget.canInteract && val.trim().isNotEmpty) {
                            widget.commentController.clear();
                            widget.focusNode.unfocus();
                            widget.onSendComment(val);
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: widget.canInteract ? _toggleEmojiPicker : null,
                      child: Icon(
                        _showEmojiPicker
                            ? Icons.keyboard_rounded
                            : Icons.sentiment_satisfied_alt,
                        color: _showEmojiPicker
                            ? const Color(0xFFFF467E)
                            : Colors.white.withOpacity(0.8),
                        size: 20.w,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: widget.canInteract
                          ? _showStickerBottomSheet
                          : null,
                      child: Icon(
                        Icons.sticky_note_2_outlined,
                        color: Colors.white.withOpacity(0.8),
                        size: 20.w,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_isTyping) ...[
              SizedBox(width: 10.w),
              // Send Button with gradient
              GestureDetector(
                onTap: widget.canInteract
                    ? () {
                        final text = widget.commentController.text;
                        if (text.trim().isNotEmpty) {
                          widget.commentController.clear();
                          widget.focusNode.unfocus();
                          setState(() => _showEmojiPicker = false);
                          widget.onSendComment(text);
                        }
                      }
                    : null,
                child: Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF27A7FF), Color(0xFFFF2F7B)],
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
          ],
        ),
        if (_showEmojiPicker) ...[
          SizedBox(height: 8.h),
          LiveInlineEmojiPicker(controller: widget.commentController),
        ],
      ],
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

class _HostLiveTimer extends StatefulWidget {
  const _HostLiveTimer({required this.startTime});
  final DateTime? startTime;
  @override
  State<_HostLiveTimer> createState() => _HostLiveTimerState();
}

class _HostLiveTimerState extends State<_HostLiveTimer> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.startTime != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() {
            _elapsed = DateTime.now().difference(widget.startTime!);
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Text(
        '${_elapsed.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_elapsed.inSeconds.remainder(60).toString().padLeft(2, '0')}',
        style: TextStyle(color: Colors.white, fontSize: 12.sp),
      ),
    );
  }
}
