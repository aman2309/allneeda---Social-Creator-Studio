import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/active_live_broadcast_overlay.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/live_reaction_effects_overlay.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_live_comment_list.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_mode_selector.dart';
// import 'package:mr_amani_customer_app/core/services/ant_media_service.dart';
import 'package:mr_amani_customer_app/core/services/live_streaming_service.dart';
import 'package:mr_amani_customer_app/core/services/restream_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart'
    show FriendItem;
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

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
    this.isStartingLive = false,
    required this.selectedModeIndex,
    required this.modeLabels,
    required this.onModeTap,
    this.cameraPreview,
    this.onCameraSwitchTap,
    this.onFlashTap,
    this.isTorchOn = false,
    this.comments = const [],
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
    this.onGoalTap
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

  // Camera preview widget (e.g., DeepARCameraWidget, AgoraCameraPreview)
  final Widget? cameraPreview;

  // Camera controls
  final VoidCallback? onCameraSwitchTap;
  final VoidCallback? onFlashTap;
  final bool isTorchOn;

  // Comments
  final List<LiveComment> comments;

  // Audience count
  final int audienceCount;

  /// When true, using Ant Media instead of Agora (mic/camera use Ant Media)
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

class _SocialLiveWithVideoViewState extends State<SocialLiveWithVideoView> with WidgetsBindingObserver {
  // Use shared RestreamService for status (OAuth is done in SocialCreatePage)
  final RestreamService _restreamService = RestreamService.instance;
  // Use shared LiveStreamingService to track live status
  final LiveStreamingService _liveStreamingService =
      LiveStreamingService.instance;
  // Ant Media service (when useAntMedia)
  // final AntMediaService _antMediaService = AntMediaService.instance;

  // Track when live streaming started for timer
  DateTime? _liveStartTime;
  /// Frozen when the host confirms "End now" so the timer stops immediately.
  DateTime? _liveFrozenAt;

  /// Controller for host to type and send comments (separate from live title).
  late final TextEditingController _hostCommentController;

  bool _isMuted = false;
  bool _showCommentInput = false;
  bool _isLivePaused = false;
  Timer? _durationTimer;
  final FocusNode _hostCommentFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hostCommentController = TextEditingController();
    // Listen to RestreamService changes
    _restreamService.addListener(_onRestreamServiceChanged);
    // Listen to LiveStreamingService changes
    _liveStreamingService.addListener(_onLiveStreamingServiceChanged);
    debugPrint(
      'SocialLiveWithVideoView: ===== INIT STATE RESTREAM SNAPSHOT =====',
    );
    debugPrint(
      'SocialLiveWithVideoView: enabled=${_restreamService.isEnabled}',
    );
    debugPrint(
      'SocialLiveWithVideoView: connected=${_restreamService.isConnected}',
    );
    debugPrint('SocialLiveWithVideoView: rtmpUrl=${_restreamService.rtmpUrl}');
    debugPrint(
      'SocialLiveWithVideoView: streamKey=${_restreamService.streamKey}',
    );
    debugPrint(
      'SocialLiveWithVideoView: fullRtmpUrl=${_restreamService.getFullRtmpUrl()}',
    );
    debugPrint(
      'SocialLiveWithVideoView: enabledPlatformNames=${_restreamService.enabledPlatformNames}',
    );
    debugPrint('SocialLiveWithVideoView: ===== FULL PLATFORMS DATA =====');
    for (int i = 0; i < _restreamService.connectedPlatforms.length; i++) {
      debugPrint(
        'SocialLiveWithVideoView: Platform[$i]: ${_restreamService.connectedPlatforms[i]}',
      );
    }
    debugPrint(
      'SocialLiveWithVideoView: ================================================',
    );
  }

  @override
  void didUpdateWidget(SocialLiveWithVideoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRecording && !widget.isRecording) {
      _freezeLiveTimer();
    } else if (!oldWidget.isRecording && widget.isRecording) {
      _liveFrozenAt = null;
    }
  }

  void _freezeLiveTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
    if (_liveStartTime != null) {
      _liveFrozenAt = DateTime.now();
    }
  }

  Future<void> _handleCloseOrEndLive() async {
    final handler = widget.onEndLive ?? widget.onClose;
    await handler();
  }

  Future<void> _toggleLivePause() async {
    setState(() {
      _isLivePaused = !_isLivePaused;
    });

    if (_isLivePaused) {
      _durationTimer?.cancel();
      _durationTimer = null;

      if (_liveStartTime != null) {
        _liveFrozenAt = DateTime.now();
      }

      await _liveStreamingService.engine?.muteLocalAudioStream(true);
      await _liveStreamingService.engine?.muteLocalVideoStream(true);
    } else {
      if (_liveFrozenAt != null && _liveStartTime != null) {
        final pausedDuration = DateTime.now().difference(_liveFrozenAt!);
        _liveStartTime = _liveStartTime!.add(pausedDuration);
        _liveFrozenAt = null;
      }

      _durationTimer?.cancel();
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() {});
        }
      });

      await _liveStreamingService.engine?.muteLocalAudioStream(false);
      await _liveStreamingService.engine?.muteLocalVideoStream(false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isRecording) return;

    if (state == AppLifecycleState.paused) {
      // App minimized - pause live if not already paused
      if (!_isLivePaused) {
        _toggleLivePause();
      }
    } else if (state == AppLifecycleState.resumed) {
      // App resumed - resume live if it was paused
      if (_isLivePaused) {
        _toggleLivePause();
      }
      // Also ensure camera preview is restarted for the host
      _liveStreamingService.restartPreview();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _durationTimer?.cancel();
    _hostCommentController.dispose();
    _hostCommentFocusNode.dispose();
    _restreamService.removeListener(_onRestreamServiceChanged);
    _liveStreamingService.removeListener(_onLiveStreamingServiceChanged);
    super.dispose();
  }

  void _onRestreamServiceChanged() {
    if (mounted) {
      debugPrint(
        'SocialLiveWithVideoView: ===== RESTREAM SERVICE CHANGED =====',
      );
      debugPrint(
        'SocialLiveWithVideoView: enabled=${_restreamService.isEnabled}',
      );
      debugPrint(
        'SocialLiveWithVideoView: connected=${_restreamService.isConnected}',
      );
      debugPrint(
        'SocialLiveWithVideoView: rtmpUrl=${_restreamService.rtmpUrl}',
      );
      debugPrint(
        'SocialLiveWithVideoView: streamKey=${_restreamService.streamKey}',
      );
      debugPrint(
        'SocialLiveWithVideoView: fullRtmpUrl=${_restreamService.getFullRtmpUrl()}',
      );
      debugPrint(
        'SocialLiveWithVideoView: enabledPlatformNames=${_restreamService.enabledPlatformNames}',
      );
      debugPrint('SocialLiveWithVideoView: ===== FULL PLATFORMS DATA =====');
      for (int i = 0; i < _restreamService.connectedPlatforms.length; i++) {
        debugPrint(
          'SocialLiveWithVideoView: Platform[$i]: ${_restreamService.connectedPlatforms[i]}',
        );
      }
      debugPrint(
        'SocialLiveWithVideoView: ================================================',
      );
      setState(() {});
    }
  }

  void _onLiveStreamingServiceChanged() {
    if (mounted) {
      debugPrint(
        'SocialLiveWithVideoView: ===== LIVE STREAMING SERVICE CHANGED =====',
      );
      debugPrint(
        'SocialLiveWithVideoView: isStreaming=${_liveStreamingService.isStreaming}',
      );
      debugPrint(
        'SocialLiveWithVideoView: isInitialized=${_liveStreamingService.isInitialized}',
      );

      // Track live start time
      if (_liveStreamingService.isStreaming && _liveStartTime == null) {
        _liveStartTime = DateTime.now();
        _liveFrozenAt = null;
        _durationTimer?.cancel();
        _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() {});
        });
        debugPrint(
          'SocialLiveWithVideoView: Live streaming started at $_liveStartTime',
        );
      } else if (!_liveStreamingService.isStreaming && _liveStartTime != null) {
        _freezeLiveTimer();
        debugPrint('SocialLiveWithVideoView: Live streaming stopped');
        _liveStartTime = null;
        _liveFrozenAt = null;
      }

      setState(() {});
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  Widget _buildFriendAvatar(String imagePath) {
    if (imagePath.isEmpty) return _buildFriendAvatarPlaceholder();
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        width: 52.w,
        height: 52.w,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFriendAvatarPlaceholder(),
      );
    }
    return Image.asset(
      imagePath,
      width: 52.w,
      height: 52.w,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildFriendAvatarPlaceholder(),
    );
  }

  Widget _buildFriendAvatarPlaceholder() {
    return Container(
      width: 52.w,
      height: 52.w,
      decoration: const BoxDecoration(
        color: Color(0xFF2A2A2A),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, color: Colors.white, size: 26.w),
    );
  }

  /// Multi-host layout per Figma 52-38059: top half = main host, bottom half = 2 guests.
  Widget _buildMultiHostVideoLayout(
    BuildContext context,
    List<int> remoteUids,
    Widget localPreview,
  ) {
    final engine = _liveStreamingService.engine;
    final channelName = _liveStreamingService.isChannelJoined
        ? (_liveStreamingService.engine != null ? 'channel' : null)
        : null;
    // Use stored channel name from service - we need to get it. LiveStreamingService doesn't expose it. Let me check.
    // Actually the service has _currentChannelName but it's private. I need to add a getter.
    return Column(
      children: [
        // Title bar at top (Figma: "How cook properly")
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          color: Colors.black.withOpacity(0.5),
          child: Row(
            children: [
              GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, color: Colors.black, size: 18.w),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    widget.titleController.text.trim().isNotEmpty
                        ? widget.titleController.text.trim()
                        : 'Live',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Top half: main host (local)
        Expanded(child: localPreview),
        // Bottom half: 1 guest tile when 1 cohost, 2 guest tiles when 2 cohosts (Figma 1+2 grid)
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _buildRemoteVideoTile(
                  remoteUids.isNotEmpty ? remoteUids[0] : null,
                  engine,
                  onRemove: remoteUids.isNotEmpty
                      ? () => widget.onRemoveRemoteUser?.call(remoteUids[0])
                      : null,
                  showTimer: remoteUids.length == 1,
                ),
              ),
              if (remoteUids.length > 1) ...[
                Container(width: 2.w, color: Colors.black),
                Expanded(
                  child: _buildRemoteVideoTile(
                    remoteUids[1],
                    engine,
                    onRemove: () =>
                        widget.onRemoveRemoteUser?.call(remoteUids[1]),
                    showTimer: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRemoteVideoTile(
    int? remoteUid,
    RtcEngine? engine, {
    VoidCallback? onRemove,
    bool showTimer = false,
  }) {
    if (remoteUid == null || engine == null) {
      return Container(
        color: const Color(0xFF1A1A1A),
        child: Center(
          child: Icon(Icons.person, color: Colors.white38, size: 48.w),
        ),
      );
    }
    final channelName = _liveStreamingService.currentChannelName ?? '';
    return Stack(
      fit: StackFit.expand,
      children: [
        AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: engine,
            canvas: VideoCanvas(
              uid: remoteUid,
              renderMode: RenderModeType.renderModeHidden,
            ),
            connection: RtcConnection(channelId: channelName),
          ),
        ),
        // Remove X button - top left (Figma)
        if (onRemove != null)
          Positioned(
            top: 6.h,
            left: 6.w,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 24.w,
                height: 24.w,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.black, size: 14.w),
              ),
            ),
          ),
        // Live timer in bottom-right of tile (Figma - only bottom-right tile)
        if (showTimer &&
            widget.isRecording &&
            _liveStreamingService.isStreaming &&
            _liveStartTime != null)
          Positioned(
            bottom: 8.h,
            right: 8.w,
            child: _HostLiveTimer(startTime: _liveStartTime),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = 1.sh;
    final remoteUids = _liveStreamingService.remoteUids;
    final isMultiHost = widget.isRecording && remoteUids.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Stack(
        children: [
          // Video area: full screen for single host, 1+2 grid for multi-host (Figma 52-38059)
          Positioned.fill(
            child: isMultiHost
                ? _buildMultiHostVideoLayout(
                    context,
                    remoteUids,
                    widget.cameraPreview ??
                        Image.asset(
                          _liveVideoPreviewPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: const Color(0xFF111111)),
                        ),
                  )
                : (widget.cameraPreview ??
                      Image.asset(
                        _liveVideoPreviewPath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(color: const Color(0xFF111111));
                        },
                      )),
          ),

          // Live reaction effects (hearts, gifts) when viewers send
          if (widget.isRecording)
            Positioned.fill(
              child: LiveReactionEffectsOverlay(
                commentManager: _liveStreamingService.commentManager,
              ),
            ),

          if (widget.isRecording) const _LiveVideoGridOverlay(),

          SafeArea(
            child: Stack(
              children: [
                if (widget.isRecording)
                  ActiveLiveBroadcastOverlay(
                    audienceCount: widget.audienceCount,
                    liveStartTime: _liveStartTime,
                    liveTimerEnd: _liveFrozenAt,
                    commentManager: _liveStreamingService.commentManager,
                    hostCommentController: _hostCommentController,
                    onSendComment: (message) async {
                      try {
                        await _liveStreamingService.commentManager.addComment(
                          message: message,
                          userName: 'Host',
                        );
                        _hostCommentController.clear();
                      } catch (e) {
                        debugPrint('Failed to send comment: $e');
                      }
                    },
                    onClose: _handleCloseOrEndLive,
                    onEndLive: _handleCloseOrEndLive,
                    onMicTap: () async {
                      setState(() => _isMuted = !_isMuted);
                      if (widget.useAntMedia) {
                        // _antMediaService.muteMic(_isMuted);
                      } else {
                        await _liveStreamingService.toggleMute(_isMuted);
                      }
                    },
                    isMuted: _isMuted,
                    musicTitle: widget.selectedSongTitle,
                    onMusicTap: widget.onMusicTap,
                    onRemoveMusic: widget.onRemoveSong,
                    onEffectsTap: widget.onEffectsTap,
                    onShareTap: widget.onShareTap,
                    onChatTap: () {
                      setState(() => _showCommentInput = !_showCommentInput);
                      if (_showCommentInput) {
                        _hostCommentFocusNode.requestFocus();
                      }
                    },
                    onBringFriendsTap: widget.onBringFriendsTap,
                    onMoreTap: widget.onMoreTap,
                    // onPlayPauseTap: widget.onRecordTap,

                    onFlipCameraTap: widget.onCameraSwitchTap,
                    isRecording: widget.isRecording,
                    // onPauseResumeTap: widget.onPauseResumeTap,
                    // isLivePaused: widget.isLivePaused,
                    onPauseResumeTap: _toggleLivePause,
                    isLivePaused: _isLivePaused,
                    onGoalTap: widget.onGoalTap,
                    isAudioLive : false,
                    liveId:_liveStreamingService.currentLiveMongoId ??'',
                  ),

                if (widget.isRecording /*&& _showCommentInput*/)
                  Positioned(
                    left: 12.w,
                    right: 12.w,
                    bottom: 88.h,
                    child: ListenableBuilder(
                      listenable: _liveStreamingService.commentManager,
                      builder: (context, _) {
                        final profileProvider = context.mounted
                            ? Provider.of<ProfileProvider?>(
                                context,
                                listen: false,
                              )
                            : null;
                        final baseName =
                            (profileProvider?.profileName ?? '').trim();
                        final userProfile = profileProvider?.userProfile;
                        final displayName = baseName.isNotEmpty
                            ? baseName
                            : (userProfile != null
                                  ? '${userProfile.firstName} ${userProfile.lastName}'
                                        .trim()
                                  : 'Host');

                        return _LiveVideoCommentInput(
                          commentController: _hostCommentController,
                          comments: const [],
                          onSendComment: (message) async {
                            // Clear and hide input immediately
                            _hostCommentController.clear();
                            if (mounted) {
                              setState(() => _showCommentInput = false);
                            }
                            
                            try {
                              await _liveStreamingService.commentManager
                                  .addComment(
                                    userName: displayName.isNotEmpty
                                        ? displayName
                                        : 'Host',
                                    message: message,
                                    userAvatarUrl:
                                        profileProvider
                                                ?.profileImagePath
                                                .isNotEmpty ==
                                            true
                                        ? profileProvider!.profileImagePath
                                        : null,
                                    userId: profileProvider?.userProfile?.userId
                                        .toString(),
                                  );
                            } catch (e) {
                              debugPrint('Failed to send comment: $e');
                            }
                          },
                        );
                      },
                    ),
                  ),

                // if (!widget.isRecording)
                //   Positioned(
                //     top: 10.h,
                //     left: 0,
                //     right: 0,
                //     child: Padding(
                //       padding: EdgeInsets.symmetric(horizontal: 16.w),
                //       child: Row(
                //         children: [
                //           GestureDetector(
                //             onTap: widget.onClose,
                //             child: Container(
                //               width: 40.w,
                //               height: 40.w,
                //               decoration: BoxDecoration(
                //                 color: Colors.black.withOpacity(0.5),
                //                 shape: BoxShape.circle,
                //               ),
                //               child: Icon(
                //                 Icons.close,
                //                 color: Colors.white,
                //                 size: 22.w,
                //               ),
                //             ),
                //           ),
                //           SizedBox(width: 12.w),
                //           Expanded(
                //             child: Container(
                //               height: 40.h,
                //               padding: EdgeInsets.symmetric(horizontal: 16.w),
                //               decoration: BoxDecoration(
                //                 color: Colors.black.withOpacity(0.5),
                //                 borderRadius: BorderRadius.circular(20.r),
                //               ),
                //               child: TextField(
                //                 controller: widget.titleController,
                //                 style: GoogleFonts.poppins(
                //                   fontSize: 14.sp,
                //                   fontWeight: FontWeight.w500,
                //                   color: Colors.white,
                //                 ),
                //                 decoration: InputDecoration(
                //                   hintText: 'Live title...',
                //                   hintStyle: GoogleFonts.poppins(
                //                     fontSize: 14.sp,
                //                     color: Colors.white.withOpacity(0.6),
                //                   ),
                //                   contentPadding: EdgeInsets.symmetric(
                //                     vertical: 10.h,
                //                   ),
                //                   border: InputBorder.none,
                //                   isDense: true,
                //                 ),
                //               ),
                //             ),
                //           ),
                //           SizedBox(width: 12.w),
                //           Container(
                //             padding: EdgeInsets.symmetric(
                //               horizontal: 10.w,
                //               vertical: 6.h,
                //             ),
                //             decoration: BoxDecoration(
                //               color: Colors.black.withOpacity(0.5),
                //               borderRadius: BorderRadius.circular(20.r),
                //             ),
                //             child: Row(
                //               mainAxisSize: MainAxisSize.min,
                //               children: [
                //                 Icon(
                //                   Icons.people,
                //                   color: Colors.white,
                //                   size: 16.w,
                //                 ),
                //                 SizedBox(width: 4.w),
                //                 Text(
                //                   '${widget.audienceCount}',
                //                   style: GoogleFonts.poppins(
                //                     fontSize: 14.sp,
                //                     fontWeight: FontWeight.w600,
                //                     color: Colors.white,
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),

                // Selected friends - vertical column on RIGHT (Figma 52-37904 before live)
                // if (widget.selectedFriends.isNotEmpty && !widget.isRecording)
                //   Positioned(
                //     right: 20.w,
                //     top: 60.h,
                //     child: Column(
                //       mainAxisSize: MainAxisSize.min,
                //       children: List.generate(
                //         widget.selectedFriends.length,
                //         (index) => Padding(
                //           padding: EdgeInsets.only(
                //             bottom: index < widget.selectedFriends.length - 1
                //                 ? 12.h
                //                 : 0,
                //           ),
                //           child: GestureDetector(
                //             onTap: () => widget.onRemoveFriend(index),
                //             child: Stack(
                //               clipBehavior: Clip.none,
                //               children: [
                //                 // Friend profile picture
                //                 Container(
                //                   width: 52.w,
                //                   height: 52.w,
                //                   decoration: const BoxDecoration(
                //                     shape: BoxShape.circle,
                //                   ),
                //                   child: ClipOval(
                //                     child: _buildFriendAvatar(
                //                       widget.selectedFriends[index].imagePath,
                //                     ),
                //                   ),
                //                 ),
                //                 // Cross icon overlay on bottom-right
                //                 Positioned(
                //                   right: 0,
                //                   bottom: 0,
                //                   child: Container(
                //                     width: 18.w,
                //                     height: 18.w,
                //                     decoration: const BoxDecoration(
                //                       shape: BoxShape.circle,
                //                       color: Colors.white,
                //                     ),
                //                     child: Icon(
                //                       Icons.close,
                //                       color: Colors.black,
                //                       size: 12.w,
                //                     ),
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           ),
                //         ),
                //       ),
                //     ),
                //   ),
                // if (!widget.isRecording)
                //   Positioned(
                //     right: 20.w,
                //     top: 100.h,
                //     child: _VideoRightToolbar(
                //     onMusicTap: widget.onMusicTap,
                //     isRestreamEnabled:  _restreamService.isEnabled,
                //     onRestreamTap: () {
                //       if (widget.useAntMedia) {
                //         ScaffoldMessenger.of(context).showSnackBar(
                //           SnackBar(
                //             content: Text(
                //               'Live stream ready',
                //             ),
                //             backgroundColor: Colors.blue,
                //             duration: const Duration(seconds: 2),
                //           ),
                //         );
                //       } else if (_restreamService.isEnabled) {
                //         final platforms = _restreamService.enabledPlatformNames;
                //         final platformText = platforms.isNotEmpty
                //             ? platforms.join(', ')
                //             : 'your connected platforms';
                //         ScaffoldMessenger.of(context).showSnackBar(
                //           SnackBar(
                //             content: Text(
                //               _restreamService.isConnected
                //                   ? 'Broadcasting to: $platformText'
                //                   : 'Ready to broadcast to: $platformText',
                //             ),
                //             backgroundColor: _restreamService.isConnected
                //                 ? Colors.green
                //                 : Colors.blue,
                //             duration: const Duration(seconds: 2),
                //           ),
                //         );
                //       } else {
                //         ScaffoldMessenger.of(context).showSnackBar(
                //           const SnackBar(
                //             content: Text(
                //               'Select Agora or Ant Media when starting live mode.',
                //             ),
                //             backgroundColor: Colors.orange,
                //             duration: Duration(seconds: 3),
                //           ),
                //         );
                //       }
                //     },
                //     onCameraSwitchTap: widget.onCameraSwitchTap,
                //     onFlashTap: widget.onFlashTap,
                //     isTorchOn: widget.isTorchOn,
                //   ),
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
                    liveStartTime: _liveStartTime,
                    isMuted: _isMuted,
                    onMicTap: () async {
                      setState(() => _isMuted = !_isMuted);
                      if (widget.useAntMedia) {
                        // _antMediaService.muteMic(_isMuted);
                      } else {
                        await _liveStreamingService.toggleMute(_isMuted);
                      }
                    },
                  ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const String _liveVideoPreviewPath =
    'assets/images/social/live_video_preview.webp';
const String _liveVideoTopMainPath =
    'assets/images/social/live_video_top_main.webp';
const String _liveVideoBottomLeftPath =
    'assets/images/social/live_video_bottom_left.png';
const String _liveVideoBottomRightPath =
    'assets/images/social/live_video_bottom_right.png';
const String _bringFriendsButtonPath =
    'assets/images/social/live_record_button.png';
const String _liveRecordButtonPath =
    'assets/images/social/bring_friends_button.png';

/// Grid overlay for live video view - matches Figma design.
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

    final screenHeight = size.height;
    final screenWidth = size.width;

    // Vertical lines at 20% and 60% from left (matching Figma design)
    final verticalLine1 = screenWidth * 0.2;
    final verticalLine2 = screenWidth * 0.6;
    canvas.drawLine(
      Offset(verticalLine1, 0),
      Offset(verticalLine1, screenHeight),
      paint,
    );
    canvas.drawLine(
      Offset(verticalLine2, 0),
      Offset(verticalLine2, screenHeight),
      paint,
    );

    // Horizontal lines at approximately 30% and 65% (matching Figma design)
    final horizontalLine1 = screenHeight * 0.294; // ~247/839
    final horizontalLine2 = screenHeight * 0.646; // ~542/839
    canvas.drawLine(
      Offset(0, horizontalLine1),
      Offset(screenWidth, horizontalLine1),
      paint,
    );
    canvas.drawLine(
      Offset(0, horizontalLine2),
      Offset(screenWidth, horizontalLine2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Host comment input widget for live video screen
class _LiveVideoCommentInput extends StatelessWidget {
  const _LiveVideoCommentInput({
    required this.commentController,
    required this.comments,
    required this.onSendComment,
  });

  final TextEditingController commentController;
  final List<LiveComment> comments;
  final Future<void> Function(String message) onSendComment;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Container(
      height: 44.h,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: commentController,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText:
                    localizations.translate('socialLiveRoomAddComment') ??
                    'Add comment...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF696969),
                  height: 1.5,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
              ),
              onSubmitted: (_) {
                commentController.clear();
                FocusScope.of(context).unfocus();
              },
            ),
          ),
          GestureDetector(
            onTap: () async {
              final message = commentController.text.trim();
              if (message.isEmpty) return;

              // Clear FIRST for immediate feedback
              commentController.value = const TextEditingValue();

              if (context.mounted) {
                (context as Element).markNeedsBuild();
              }
              
              FocusScope.of(context).unfocus();

              // Then send comment
              await onSendComment(message);
            },
            child: Container(
              width: 44.w,
              height: 44.w,
              margin: EdgeInsets.only(right: 2.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFF467E),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.send, color: Colors.white, size: 20.w),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom controls per Figma 52-38389: Bring Friends, participant button, live duration, mic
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

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final elapsed = liveStartTime != null
        ? DateTime.now().difference(liveStartTime!)
        : Duration.zero;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      decoration: BoxDecoration(
        // color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Bring Friends (left)
          // GestureDetector(
          //   onTap: onBringFriendsTap,
          //   child: Column(
          //     mainAxisSize: MainAxisSize.min,
          //     children: [
          //       Container(
          //         width: 60.w,
          //         height: 60.h,
          //         decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(14.r),
          //         ),
          //         child: Image.asset(
          //           _bringFriendsButtonPath,
          //           width: 60.w,
          //           height: 60.h,
          //           fit: BoxFit.contain,
          //           errorBuilder: (context, error, stackTrace) => Container(
          //             width: 60.w,
          //             height: 60.h,
          //             decoration: BoxDecoration(
          //               color: const Color(0xFF2A2A2A),
          //               borderRadius: BorderRadius.circular(14.r),
          //             ),
          //             child: Icon(
          //               Icons.group_add,
          //               color: Colors.white,
          //               size: 24.w,
          //             ),
          //           ),
          //         ),
          //       ),
          //       SizedBox(height: 4.h),
          //       Text(
          //         localizations.translate('socialBringFriends') ??
          //             'Bring Friends',
          //         style: GoogleFonts.poppins(
          //           fontSize: 14.sp,
          //           fontWeight: FontWeight.w500,
          //           color: Colors.white,
          //           letterSpacing: 0.2,
          //           height: 1.4,
          //         ),
          //         textAlign: TextAlign.center,
          //       ),
          //     ],
          //   ),
          // ),
          // Participant / Record button (center)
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
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Image.asset(
                    _liveRecordButtonPath,
                    width: 60.w,
                    height: 60.w,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60.w,
                      height: 60.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,

                          colors: [
                            Color(0xFF299FF1),
                            Color(0xFFB33BC2),
                            Color(0xFFF9246B),
                          ],
                        ),
                      ),
                      child: Center(
                        child: isStartingLive
                            ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: const ThemedLoader(useLightColor: true, strokeWidth: 2.5),
                              )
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
            ),
          ),
          // Live duration + mic (right)
          // Column(
          //   mainAxisSize: MainAxisSize.min,
          //   crossAxisAlignment: CrossAxisAlignment.end,
          //   children: [
          //     if (isRecording && liveStartTime != null) ...[
          //       Row(
          //         mainAxisSize: MainAxisSize.min,
          //         children: [
          //           Container(
          //             width: 8.w,
          //             height: 8.w,
          //             decoration: const BoxDecoration(
          //               color: Colors.red,
          //               shape: BoxShape.circle,
          //             ),
          //           ),
          //           SizedBox(width: 6.w),
          //           Text(
          //             _formatDuration(elapsed),
          //             style: GoogleFonts.poppins(
          //               fontSize: 12.sp,
          //               fontWeight: FontWeight.w500,
          //               color: Colors.white,
          //             ),
          //           ),
          //         ],
          //       ),
          //       SizedBox(height: 8.h),
          //     ],
          //     if (onMicTap != null)
          //       GestureDetector(
          //         onTap: onMicTap,
          //         child: Icon(
          //           isMuted ? Icons.mic_off : Icons.mic,
          //           color: Colors.white,
          //           size: 28.w,
          //         ),
          //       ),
          //   ],
          // ),
        ],
      ),
    );
  }
}

/// Integrated comment section with input field and comment list for live video
class _LiveVideoCommentSection extends StatelessWidget {
  const _LiveVideoCommentSection({
    required this.titleController,
    required this.comments,
    required this.onRecordTap,
    required this.isRecording,
    required this.isStartingLive,
  });

  final TextEditingController titleController;
  final List<LiveComment> comments;
  final VoidCallback onRecordTap;
  final bool isRecording;
  final bool isStartingLive;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Comment list - only show when there are comments and recording
        if (comments.isNotEmpty && isRecording)
          Container(
            margin: EdgeInsets.only(bottom: 8.h),
            constraints: BoxConstraints(
              maxHeight: 120.h, // Limit height to prevent taking too much space
            ),
            child: SocialLiveCommentList(comments: comments),
          ),

        // Comment input and controls row
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Comment input field - only show when recording
              if (isRecording)
                Container(
                  margin: EdgeInsets.only(bottom: 10.h),
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(22.r),
                  ),
                  child: TextField(
                    controller: titleController,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          localizations.translate('socialLiveRoomAddComment') ??
                          'Add comment...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF696969),
                        height: 1.5,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      border: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),

              // Bottom row with Bring Friends button and Record button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(width: 10.w),
                  // Bring Friends button
                  GestureDetector(
                    onTap: () {
                      // TODO: Implement bring friends functionality
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50.w,
                          height: 50.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Image.asset(
                            _bringFriendsButtonPath,
                            width: 50.w,
                            height: 50.h,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 50.w,
                                  height: 50.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Icon(
                                    Icons.group_add,
                                    color: Colors.white,
                                    size: 24.w,
                                  ),
                                ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          localizations.translate('socialBringFriends') ??
                              'Friends',
                          style: GoogleFonts.poppins(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 20.w),
                  // Record/Go Live button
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
                          ),
                          child: Image.asset(
                            _liveRecordButtonPath,
                            width: 60.w,
                            height: 60.w,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 60.w,
                                  height: 60.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFFFF467E),
                                        Color(0xFFFF9557),
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: isStartingLive
                                        ? SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child:
                                                const ThemedLoader(useLightColor: true, strokeWidth: 2.5),
                                          )
                                        : Icon(
                                            isRecording
                                                ? Icons.stop
                                                : Icons.play_arrow,
                                            color: Colors.white,
                                            size: 28.w,
                                          ),
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Spacer(),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Live with Video controls - shows title input, Bring Friends button, and record button.
class _LiveWithVideoControls extends StatelessWidget {
  const _LiveWithVideoControls({
    required this.titleController,
    required this.onRecordTap,
    required this.isRecording,
    required this.isStartingLive,
  });

  final TextEditingController titleController;
  final VoidCallback onRecordTap;
  final bool isRecording;
  final bool isStartingLive;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Add title input field
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: TextField(
              controller: titleController,
              readOnly: isRecording || isStartingLive,
              enableInteractiveSelection: !(isRecording || isStartingLive),
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText:
                    localizations.translate('socialLiveRoomAddComment') ??
                    'Add comment...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF696969),
                  height: 1.5,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 23.w,
                  vertical: 13.h,
                ),
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
              ),
            ),
          ),
        ),

        SizedBox(height: 50.h),
        // Bottom row with Bring Friends button and Record button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(width: 10.w),
            // Bring Friends button (unused legacy controls widget)
            GestureDetector(
              onTap: () {},
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60.w,
                    height: 60.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Image.asset(
                      _bringFriendsButtonPath,
                      width: 60.w,
                      height: 60.h,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 60.w,
                        height: 60.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Icon(
                          Icons.group_add,
                          color: Colors.white,
                          size: 24.w,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    localizations.translate('socialBringFriends') ??
                        'Bring Friends',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(width: 50.w),
            // Record/Go Live button
            GestureDetector(
              onTap: isStartingLive ? null : onRecordTap,
              child: Container(
                width: 82.w,
                height: 82.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.w),
                ),
                child: Center(
                  child: Container(
                    width: 70.w,
                    height: 70.h,
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: Image.asset(
                      _liveRecordButtonPath,
                      width: 70.w,
                      height: 70.h,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 70.w,
                        height: 70.h,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                          ),
                        ),
                        child: Center(
                          child: isStartingLive
                              ? SizedBox(
                                  width: 24.w,
                                  height: 24.w,
                                  child: const ThemedLoader(useLightColor: true, strokeWidth: 2.5),
                                )
                              : Icon(
                                  isRecording ? Icons.stop : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 32.w,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Spacer(),
          ],
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}

/// Right toolbar for video view - camera switch, flash, text, music, restream, more options.
class _VideoRightToolbar extends StatelessWidget {
  const _VideoRightToolbar({
    required this.onMusicTap,
    this.isRestreamEnabled = false,
    this.onRestreamTap,
    this.onCameraSwitchTap,
    this.onFlashTap,
    this.isTorchOn = false,
  });

  final VoidCallback onMusicTap;
  final bool isRestreamEnabled;
  final VoidCallback? onRestreamTap;
  final VoidCallback? onCameraSwitchTap;
  final VoidCallback? onFlashTap;
  final bool isTorchOn;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _VideoToolbarIconButton(
          icon: Icons.flip_camera_ios,
          onTap: onCameraSwitchTap,
        ),
        SizedBox(height: 16.h),
        _VideoToolbarIconButton(
          icon: isTorchOn ? Icons.flash_on : Icons.flash_off,
          onTap: onFlashTap,
        ),
        // SizedBox(height: 16.h),
        // const _VideoToolbarIconButton(icon: Icons.text_fields),
        // SizedBox(height: 16.h),
        // _VideoToolbarIconButton(icon: Icons.music_note, onTap: onMusicTap),
        // SizedBox(height: 16.h),
        // // Restream button with visual indicator
        // _VideoToolbarIconButton(
        //   icon: Icons.share,
        //   onTap: onRestreamTap,
        //   isActive: isRestreamEnabled,
        //   showBadge: isRestreamEnabled,
        // ),
        // SizedBox(height: 16.h),
        // const _VideoToolbarIconButton(icon: Icons.expand_more),
      ],
    );
  }
}

/// Circular toolbar icon button for video view - matches Figma design.
class _VideoToolbarIconButton extends StatelessWidget {
  const _VideoToolbarIconButton({
    this.icon,
    this.onTap,
    this.isActive = false,
    this.showBadge = false,
  });

  final IconData? icon;
  final VoidCallback? onTap;
  final bool isActive;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          onTap ??
          () {
            // Handle icon tap
          },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 51.w,
            height: 51.w,
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.blue.withOpacity(0.5)
                  : Colors.white.withOpacity(0.23),
              borderRadius: BorderRadius.circular(14.r),
              border: isActive
                  ? Border.all(color: Colors.blue, width: 2)
                  : null,
            ),
            child: Center(
              child: Icon(
                icon ?? Icons.help_outline,
                color: Colors.white,
                size: 24.w,
              ),
            ),
          ),
          // Active badge indicator
          if (showBadge)
            Positioned(
              right: -2.w,
              top: -2.h,
              child: Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Live timer widget that shows real-time duration for host live streaming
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

  @override
  void didUpdateWidget(_HostLiveTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.startTime != widget.startTime) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.startTime != null) {
      _elapsed = DateTime.now().difference(widget.startTime!);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() {
            _elapsed = DateTime.now().difference(widget.startTime!);
          });
        }
      });
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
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
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Live indicator dot
          Container(
            width: 6.w,
            height: 6.w,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4.w),
          // Timer text
          Text(
            _formatDuration(_elapsed),
            style: GoogleFonts.poppins(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
