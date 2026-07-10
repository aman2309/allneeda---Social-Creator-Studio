import 'dart:async';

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
import 'package:mr_amani_customer_app/core/services/live_streaming_service.dart';
import 'package:mr_amani_customer_app/core/services/restream_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart'
    show FriendItem;
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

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
    this.isStartingLive = false,
    this.profileImageUrl,
    this.comments = const [],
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
  // final VoidCallback onClose;
  final Future<void> Function() onClose;

  final VoidCallback onBringFriendsTap;
  final VoidCallback onRecordTap;
  final bool isRecording;
  final Duration recordingDuration;
  final int selectedModeIndex;
  final List<String> modeLabels;
  final ValueChanged<int> onModeTap;
  final bool isStartingLive;
  final String? profileImageUrl;
  final List<LiveComment> comments;
  final int audienceCount;

  final VoidCallback? onGoalTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onMoreTap;

  final VoidCallback? onPauseResumeTap;
  final bool isLivePaused;


  @override
  State<SocialLiveWithAudioView> createState() => _SocialLiveWithAudioViewState();
}

class _SocialLiveWithAudioViewState extends State<SocialLiveWithAudioView> with WidgetsBindingObserver {
  // Use shared LiveStreamingService to track live status
  final LiveStreamingService _liveStreamingService = LiveStreamingService.instance;
  // Use shared RestreamService for status
  final RestreamService _restreamService = RestreamService.instance;

  // Track when live streaming started for timer
  DateTime? _liveStartTime;
  DateTime? _liveFrozenAt;
  Timer? _durationTimer;

  bool _isMuted = false;
  bool _showCommentInput = false;
  bool _isLivePaused = false;

  late final TextEditingController _hostCommentController;

  TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // _commentController = TextEditingController();

    _hostCommentController = TextEditingController();

    // Listen to LiveStreamingService changes
    _liveStreamingService.addListener(_onLiveStreamingServiceChanged);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isRecording) return;

    if (state == AppLifecycleState.paused) {
      if (!_isLivePaused) {
        _toggleLivePause();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_isLivePaused) {
        _toggleLivePause();
      }
    }
  }

  @override
  void didUpdateWidget(SocialLiveWithAudioView oldWidget) {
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hostCommentController.dispose();
    _commentController.dispose();

    _liveStreamingService.removeListener(_onLiveStreamingServiceChanged);
    super.dispose();
  }

  void _onLiveStreamingServiceChanged() {
    if (mounted) {
      debugPrint(
        'SocialLiveWithAudioView: ===== LIVE STREAMING SERVICE CHANGED =====',
      );
      debugPrint(
        'SocialLiveWithAudioView: isStreaming=${_liveStreamingService.isStreaming}',
      );

      // Track live start time
      if (_liveStreamingService.isStreaming && _liveStartTime == null) {
        // Streaming just started
        _liveStartTime = DateTime.now();
        debugPrint('SocialLiveWithAudioView: Live streaming started at $_liveStartTime');
      } else if (!_liveStreamingService.isStreaming && _liveStartTime != null) {
        // Streaming just stopped
        debugPrint('SocialLiveWithAudioView: Live streaming stopped after ${_liveStartTime!.difference(DateTime.now()).abs()}');
        _liveStartTime = null;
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

  Widget _buildProfilePlaceholder(bool isRecording) {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Icon(
        Icons.person,
        color: Colors.white,
        size: isRecording ? 45.w : 84.w,
      ),
    );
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

  /// Multi-host audio layout per Figma: 1 main on top, 2 guests on bottom.
  Widget _buildMultiHostAudioLayout(List<int> remoteUids) {
    return Column(
      children: [
        // Title bar (matches video layout)
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          color: Colors.black.withOpacity(0.4),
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
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    widget.titleController.text.trim().isNotEmpty
                        ? widget.titleController.text.trim()
                        : 'Audio Live',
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
        // Top half: main host avatar
        Expanded(
          child: Center(
            child: Container(
              width: 140.w,
              height: 140.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3.w),
              ),
              child: ClipOval(
                child: widget.profileImageUrl != null &&
                        widget.profileImageUrl!.isNotEmpty
                    ? Image.network(
                        widget.profileImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildProfilePlaceholder(true),
                      )
                    : _buildProfilePlaceholder(true),
              ),
            ),
          ),
        ),
        // Bottom half: 1 guest when 1 cohost, 2 guests when 2 cohosts
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _buildAudioGuestTile(
                  remoteUids.isNotEmpty ? remoteUids[0] : null,
                  onRemove: remoteUids.isNotEmpty
                      ? () => widget.onRemoveRemoteUser?.call(remoteUids[0])
                      : null,
                  showTimer: remoteUids.length == 1,
                ),
              ),
              if (remoteUids.length > 1) ...[
                Container(width: 2.w, color: Colors.black26),
                Expanded(
                  child: _buildAudioGuestTile(
                    remoteUids[1],
                    onRemove: () => widget.onRemoveRemoteUser?.call(remoteUids[1]),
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

  Widget _buildAudioGuestTile(
    int? remoteUid, {
    VoidCallback? onRemove,
    bool showTimer = false,
  }) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.w),
            ),
            child: ClipOval(
              child: remoteUid != null
                  ? _buildProfilePlaceholder(true)
                  : Container(
                      color: const Color(0xFF2A2A2A),
                      child: Icon(
                        Icons.person,
                        color: Colors.white38,
                        size: 40.w,
                      ),
                    ),
            ),
          ),
        ),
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



  Future<void> _handleCloseOrEndLive() async {
    final handler =  widget.onClose;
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
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final screenHeight = 1.sh;
    final remoteUids = _liveStreamingService.remoteUids;
    final isMultiHost = widget.isRecording && remoteUids.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Container(
        color: const Color(0xFF111111),
        child: Stack(
          children: [
            // Background gradient - keep full screen even when recording
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              child: Container(
                color: Color(0xFF171717),
                // decoration: BoxDecoration(
                //   gradient: LinearGradient(
                //     begin: Alignment.topCenter,
                //     end: Alignment.bottomCenter,
                //     colors: [
                //       const Color(0xFFFF7F7F),
                //       const Color(0xFFFF7F7F).withOpacity(0.9),
                //     ],
                //   ),
                // ),
              ),
            ),

            // Live reaction effects (hearts, gifts) when viewers send
            if (widget.isRecording)
              Positioned.fill(
                child: LiveReactionEffectsOverlay(
                  commentManager: _liveStreamingService.commentManager,
                ),
              ),


            SafeArea(
              child: Stack(
                children: [
                  // Dismiss button (X) - top left
                  // Positioned(
                  //   left: 16.w,
                  //   top: 10.h,
                  //   child: GestureDetector(
                  //     onTap: widget.onClose,
                  //     child: Image.asset(
                  //       'assets/icons/social/dismiss_button.png',
                  //       width: 41.w,
                  //       height: 41.w,
                  //       fit: BoxFit.contain,
                  //       errorBuilder: (context, error, stackTrace) => Container(
                  //         width: 41.w,
                  //         height: 41.w,
                  //         decoration: BoxDecoration(
                  //           color: Colors.white.withOpacity(0.23),
                  //           borderRadius: BorderRadius.circular(100.r),
                  //         ),
                  //         child: Icon(
                  //           Icons.close,
                  //           color: Colors.white,
                  //           size: 20.w,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),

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
                        // setState(() => _isMuted = !_isMuted);
                        // if (widget.useAntMedia) {
                        //   // _antMediaService.muteMic(_isMuted);
                        // } else {
                        //   await _liveStreamingService.toggleMute(_isMuted);
                        // }
                      },
                      isMuted: _isMuted,

                      onShareTap: widget.onShareTap,

                      onBringFriendsTap: widget.onBringFriendsTap,
                      onMoreTap: widget.onMoreTap,

                      isRecording: widget.isRecording,
                      onPauseResumeTap: _toggleLivePause,
                      isLivePaused: _isLivePaused,
                      onGoalTap: widget.onGoalTap,
                      isAudioLive : true,

                      liveId:_liveStreamingService.currentLiveMongoId??"",
                    ),

                  // Comment section positioned above channel names but below other controls (only show when recording)
                  if (widget.isRecording)
                    Positioned(
                      bottom: 90.h,
                      left: 16.w,
                      right: 20.w, // Leave space for right toolbar
                      child: ListenableBuilder(
                        listenable: _liveStreamingService.commentManager,
                        builder: (context, child) {
                          // Get current user name from ProfileProvider if available
                          final profileProvider =
                          context.mounted ? Provider.of<ProfileProvider?>(context, listen: false) : null;
                          final baseName = (profileProvider?.profileName ?? '').trim();
                          final userProfile = profileProvider?.userProfile;
                          final displayName = baseName.isNotEmpty
                              ? baseName
                              : (userProfile != null
                              ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
                              : 'Host');
                          final effectiveName = displayName.isNotEmpty ? displayName : 'Host';

                          return _LiveAudioCommentInput(
                            commentController: _commentController,
                            comments: _liveStreamingService.commentManager.comments,
                            onSendComment: (message) async {
                              try {
                                await _liveStreamingService.commentManager.addComment(
                                  userName: effectiveName,
                                  message: message,
                                  userAvatarUrl: profileProvider?.profileImagePath.isNotEmpty == true
                                      ? profileProvider!.profileImagePath
                                      : null,
                                  userId: profileProvider?.userProfile?.userId.toString(),
                                );
                              } catch (e) {
                                debugPrint('Failed to send comment: $e');
                                // TODO: Show error message to user
                              }
                            },
                          );
                        },
                      ),
                    ),

                  // Live timer and audience count in top right (single host only; multi-host shows timer in bottom tile)
                  // if (_liveStreamingService.isStreaming &&
                  //     _liveStartTime != null &&
                  //     !isMultiHost)
                  //   Positioned(
                  //     top: 10.h,
                  //     right: 16.w,
                  //     child: Column(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         _HostLiveTimer(startTime: _liveStartTime),
                  //         SizedBox(height: 8.h),
                  //         // Audience count display
                  //         Container(
                  //           padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  //           decoration: BoxDecoration(
                  //             color: Colors.black.withOpacity(0.7),
                  //             borderRadius: BorderRadius.circular(16.r),
                  //             border: Border.all(
                  //               color: Colors.white.withOpacity(0.3),
                  //               width: 1,
                  //             ),
                  //           ),
                  //           child: Row(
                  //             mainAxisSize: MainAxisSize.min,
                  //             children: [
                  //               Icon(
                  //                 Icons.people,
                  //                 color: Colors.white,
                  //                 size: 14.w,
                  //               ),
                  //               SizedBox(width: 4.w),
                  //               Text(
                  //                 '${widget.audienceCount}',
                  //                 style: GoogleFonts.poppins(
                  //                   fontSize: 12.sp,
                  //                   fontWeight: FontWeight.w600,
                  //                   color: Colors.white,
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),

                  // Selected friends - vertical column on RIGHT (Figma 52-37904 before live)
                  if (widget.selectedFriends.isNotEmpty && !widget.isRecording)
                    Positioned(
                      right: 20.w,
                      top: 60.h,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          widget.selectedFriends.length,
                          (index) => Padding(
                            padding: EdgeInsets.only(
                              bottom: index < widget.selectedFriends.length - 1
                                  ? 12.h
                                  : 0,
                            ),
                            child: GestureDetector(
                              onTap: () => widget.onRemoveFriend(index),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 52.w,
                                    height: 52.w,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                    ),
                                    child: ClipOval(
                                      child: _buildFriendAvatar(
                                        widget.selectedFriends[index].imagePath,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 18.w,
                                      height: 18.w,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.black,
                                        size: 12.w,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Main content: single host (centered avatar) or multi-host (1+2 grid per Figma)
                  if (isMultiHost)
                    Positioned.fill(
                      bottom: 120.h,
                      child: _buildMultiHostAudioLayout(remoteUids),
                    )
                  else
                    // Positioned.fill(
                    //   bottom: 120.h,
                    //   child: Center(
                    //     child: Container(
                    //       width: 168.w,
                    //       height: 168.w,
                    //       decoration: BoxDecoration(
                    //         shape: BoxShape.circle,
                    //         border: Border.all(color: Colors.white, width: 3.w),
                    //       ),
                    //       child: ClipOval(
                    //         child:
                    //             widget.profileImageUrl != null &&
                    //                 widget.profileImageUrl!.isNotEmpty
                    //             ? Image.network(
                    //                 widget.profileImageUrl!,
                    //                 fit: BoxFit.cover,
                    //                 errorBuilder: (context, error, stackTrace) =>
                    //                     _buildProfilePlaceholder(widget.isRecording),
                    //                 loadingBuilder:
                    //                     (context, child, loadingProgress) {
                    //                       if (loadingProgress == null)
                    //                         return child;
                    //                       return _buildProfilePlaceholder(
                    //                         widget.isRecording,
                    //                       );
                    //                     },
                    //               )
                    //             : _buildProfilePlaceholder(widget.isRecording),
                    //       ),
                    //     ),
                    //   ),
                    // ),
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
                                      "assets/icons/live/mic.png",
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

                  // Record controls at bottom
                  // Positioned(
                  //   left: 0,
                  //   right: 0,
                  //   bottom: 10.h,
                  //   child: _LiveAudioControls(
                  //     onRecordTap: widget.onRecordTap,
                  //     isRecording: widget.isRecording,
                  //     isStartingLive: widget.isStartingLive,
                  //   ),
                  // ),
                  // Mode selector tabs - horizontal scrollable
                  // Positioned(
                  //   right: 20.w,
                  //   bottom: 110.h,
                  //   width: 368.w,
                  //   child: SizedBox(
                  //     height: 46.h,
                  //     child: SocialModeSelector(
                  //       labels: widget.modeLabels,
                  //       selectedIndex: widget.selectedModeIndex,
                  //       onModeTap: widget.onModeTap,
                  //     ),
                  //   ),
                  // ),
                  // Bring Friends button - left side
                  // Positioned(
                  //   left: 20.w,
                  //   bottom: 10.h,
                  //   child: GestureDetector(
                  //     onTap: widget.onBringFriendsTap,
                  //     child: Column(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         Container(
                  //           width: 60.w,
                  //           height: 60.h,
                  //           decoration: BoxDecoration(
                  //             borderRadius: BorderRadius.circular(14.r),
                  //           ),
                  //           child: Image.asset(
                  //             _bringFriendsLiveAudioPath,
                  //             width: 60.w,
                  //             height: 60.h,
                  //             fit: BoxFit.contain,
                  //             errorBuilder: (context, error, stackTrace) =>
                  //                 Container(
                  //                   color: const Color(0xFF2A2A2A),
                  //                   child: Icon(
                  //                     Icons.group,
                  //                     color: Colors.white,
                  //                     size: 30.w,
                  //                   ),
                  //                 ),
                  //           ),
                  //         ),
                  //         SizedBox(height: 4.h),
                  //         Text(
                  //           localizations.translate('socialBringFriends') ??
                  //               'Bring Friends',
                  //           style: GoogleFonts.poppins(
                  //             fontSize: 14.sp,
                  //             fontWeight: FontWeight.w500,
                  //             color: Colors.white,
                  //             letterSpacing: 0.2,
                  //             height: 1.4,
                  //           ),
                  //           textAlign: TextAlign.center,
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  // Record button - centered at bottom (82px)
                  // Shows play icon before recording, stop icon during recording
                  // Positioned(
                  //   left: 0,
                  //   right: 0,
                  //   bottom: 20.h,
                  //   child: Center(
                  //     child: GestureDetector(
                  //       onTap: widget.isStartingLive ? null : widget.onRecordTap,
                  //       child: SizedBox(
                  //         width: 82.w,
                  //         height: 82.w,
                  //         child: widget.isStartingLive
                  //             ? Container(
                  //                 width: 82.w,
                  //                 height: 82.w,
                  //                 decoration: BoxDecoration(
                  //                   shape: BoxShape.circle,
                  //                   border: Border.all(
                  //                     color: Colors.white,
                  //                     width: 2.w,
                  //                   ),
                  //                   gradient: const LinearGradient(
                  //                     begin: Alignment.topLeft,
                  //                     end: Alignment.bottomRight,
                  //                     colors: [
                  //                       Color(0xFFFF467E),
                  //                       Color(0xFFFF9557),
                  //                     ],
                  //                   ),
                  //                 ),
                  //                 child: Center(
                  //                   child: SizedBox(
                  //                     width: 30.w,
                  //                     height: 30.w,
                  //                     child: const ThemedLoader(useLightColor: true, strokeWidth: 3),
                  //                   ),
                  //                 ),
                  //               )
                  //             : Container(
                  //                 width: 82.w,
                  //                 height: 82.w,
                  //                 decoration: BoxDecoration(
                  //                   shape: BoxShape.circle,
                  //                   border: Border.all(
                  //                     color: Colors.white,
                  //                     width: 2.w,
                  //                   ),
                  //                   gradient: const LinearGradient(
                  //                     begin: Alignment.topLeft,
                  //                     end: Alignment.bottomRight,
                  //                     colors: [
                  //                       Color(0xFFFF467E),
                  //                       Color(0xFFFF9557),
                  //                     ],
                  //                   ),
                  //                 ),
                  //                 child: Center(
                  //                   child: Icon(
                  //                     widget.isRecording
                  //                         ? Icons.stop
                  //                         : Icons.play_arrow,
                  //                     color: Colors.white,
                  //                     size: 40.w,
                  //                   ),
                  //                 ),
                  //               ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  // Bottom indicator bar
                  // Positioned(
                  //   bottom: 3.h,
                  //   left: 0,
                  //   right: 0,
                  //   child: Center(
                  //     child: Container(
                  //       width: 124.w,
                  //       height: 6.h,
                  //       decoration: BoxDecoration(
                  //         color: const Color(0xFF2A2A2A),
                  //         borderRadius: BorderRadius.circular(100.r),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const String _liveAudioProfilePath =
    'assets/images/social/live_audio_profile.png';
const String _bringFriendsLiveAudioPath =
    'assets/images/social/bring_friends_live_audio.png';
const String _liveAudioRecordButtonBeforePath =
    'assets/icons/social/live_audio_record_button_before.svg';
const String _liveAudioRecordButtonDuringPath =
    'assets/icons/social/live_audio_record_button_during.svg';

/// Grid overlay for live audio view - matches Figma design.
class _LiveAudioGridOverlay extends StatelessWidget {
  const _LiveAudioGridOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _LiveAudioGridPainter()),
    );
  }
}

class _LiveAudioGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.w
      ..style = PaintingStyle.stroke;

    final screenHeight = size.height;
    final screenWidth = size.width;

    // Vertical lines at 20% and 60% from left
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

    // Horizontal line at 50% (dividing top and bottom sections)
    final horizontalLine = screenHeight * 0.5;
    canvas.drawLine(
      Offset(0, horizontalLine),
      Offset(screenWidth, horizontalLine),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Right toolbar with square icon buttons for audio live view.
class _RightToolbar extends StatelessWidget {
  const _RightToolbar({
    required this.isMicExpanded,
    required this.onToggleMic,
    required this.onMusicTap,
  });

  final bool isMicExpanded;
  final VoidCallback onToggleMic;
  final VoidCallback onMusicTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _ToolbarIconButton(icon: Icons.flip_camera_ios),
        SizedBox(height: 16.h),
        const _ToolbarIconButton(icon: Icons.flash_on),
        SizedBox(height: 16.h),
        const _ToolbarIconButton(icon: Icons.text_fields),
        SizedBox(height: 16.h),
        _ToolbarIconButton(icon: Icons.music_note, onTap: onMusicTap),
        if (isMicExpanded) ...[
          SizedBox(height: 16.h),
          _ToolbarIconButton(
            icon: Icons.mic,
            onTap: () {
              // Navigate to audio record page handled by parent.
            },
          ),
        ],
        _MicSliderControl(isExpanded: isMicExpanded, onToggle: onToggleMic),
      ],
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
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
          width: 1,
        ),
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

/// Square toolbar icon button.
class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({this.icon, this.onTap});

  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          onTap ??
          () {
            // Handle icon tap
          },
      child: Container(
        width: 41.w,
        height: 41.w,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.23),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: Icon(
            icon ?? Icons.help_outline,
            color: Colors.white,
            size: 24.w,
          ),
        ),
      ),
    );
  }
}

/// Mic slider control widget for expanding/collapsing mic options.
class _MicSliderControl extends StatelessWidget {
  const _MicSliderControl({required this.isExpanded, required this.onToggle});

  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        margin: EdgeInsets.only(top: 16.h),
        width: 41.w,
        height: isExpanded ? 120.h : 60.h,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
              color: Colors.white,
              size: 24.w,
            ),
            if (isExpanded) ...[
              SizedBox(height: 4.h),
              Container(
                width: 3.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Integrated comment section with input field and comment list for live audio
class _LiveAudioCommentSection extends StatelessWidget {
  const _LiveAudioCommentSection({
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
                      hintText: localizations.translate('socialLiveRoomAddComment') ?? 'Add comment...',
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
                  // Bring Friends button (unused legacy comment section widget)
                  GestureDetector(
                    onTap: () {},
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
                            _bringFriendsLiveAudioPath,
                            width: 50.w,
                            height: 50.h,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Container(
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
                          localizations.translate('socialBringFriends') ?? 'Friends',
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
                          decoration: const BoxDecoration(shape: BoxShape.circle),
                          child: Image.asset(
                            _liveAudioRecordButtonBeforePath,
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
                                  colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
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

/// Comment input widget for top of live audio screen
class _LiveAudioCommentInput extends StatelessWidget {
  const _LiveAudioCommentInput({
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Comment list - show when there are comments
        if (comments.isNotEmpty)
          Container(
            margin: EdgeInsets.only(bottom: 8.h),
            constraints: BoxConstraints(
              maxHeight: 200.h, // Smaller height for top position
            ),
            child: SocialLiveCommentList(comments: comments),
          ),

        // Comment input field with send button
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            color: const Color(0xFF343434),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: const Color(0xFF555555),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF3B3B3B),
                Color(0xFF2E2E2E),
              ],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: commentController,
                  cursorColor: Colors.white,
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: localizations.translate(
                      'socialLiveRoomAddComment',
                    ) ??
                        'Add comment',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.75),
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.only(
                      left: 18.w,
                      right: 12.w,
                      top: 14.h,
                      bottom: 14.h,
                    ),
                  ),
                  onSubmitted: (_) {
                    commentController.clear();
                  },
                ),
              ),

              GestureDetector(

                onTap: () async {
                  final message = commentController.text.trim();

                  if (message.isEmpty) return;

                  // Clear FIRST
                  commentController.value = const TextEditingValue();

                  if (context.mounted) {
                    (context as Element).markNeedsBuild();
                  }

                  FocusScope.of(context).unfocus();

                  // Then send comment
                  await onSendComment(message);
                },
                child: Container(
                  width: 48.w,
                  height: 48.w,
                  margin: EdgeInsets.only(right: 6.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF299FF1),
                        Color(0xFFB33BC2),
                        Color(0xFFF9246B),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),

                  ),
                  child: Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 22.w,
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}

/// Simplified controls for bottom of live audio screen
class _LiveAudioControls extends StatelessWidget {
  const _LiveAudioControls({
    required this.onRecordTap,
    required this.isRecording,
    required this.isStartingLive,
  });

  final VoidCallback onRecordTap;
  final bool isRecording;
  final bool isStartingLive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Image.asset(
                    _liveAudioRecordButtonBeforePath,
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
                          colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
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
        ],
      ),
    );
  }
}
