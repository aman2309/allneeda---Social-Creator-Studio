import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/active_live_broadcast_overlay.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_reaction_effects_overlay.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_comment.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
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

  DateTime? _liveStartTime;
  DateTime? _liveFrozenAt;
  late final TextEditingController _hostCommentController;

  bool _isMuted = false;
  bool _showCommentInput = true;
  bool _isLivePaused = false;
  Timer? _durationTimer;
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
    }
  }

  void _checkInitializeCommentManager() {
    if (widget.socialMediaLiveId != null) {
      debugPrint('SocialLiveWithVideoView: checkInitializeCommentManager '
          'liveId=${widget.socialMediaLiveId}');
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
      _freezeLiveTimer();
      WakelockPlus.disable();
      _showCommentInput = false;
      _hostCommentController.clear();
    } else if (!oldWidget.isRecording && widget.isRecording) {
      _liveFrozenAt = null;
      WakelockPlus.enable();
      _showCommentInput = true;
    }

    if (widget.socialMediaLiveId != oldWidget.socialMediaLiveId) {
      _checkInitializeCommentManager();
    }
  }

  void _freezeLiveTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
    if (_liveStartTime != null && _liveFrozenAt == null) {
      _liveFrozenAt = DateTime.now();
    }
  }

  Future<void> _handleCloseOrEndLive() async {
    if (mounted) {
      setState(() {
        _freezeLiveTimer();
      });
    }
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
      if (_liveStartTime != null) _liveFrozenAt = DateTime.now();
      await _liveStreamingService.engine?.muteLocalAudioStream(true);
      await _liveStreamingService.engine?.muteLocalVideoStream(true);
    } else {
      if (_liveFrozenAt != null && _liveStartTime != null) {
        final pausedDuration = DateTime.now().difference(_liveFrozenAt!);
        _liveStartTime = _liveStartTime!.add(pausedDuration);
        _liveFrozenAt = null;
      }

      _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });

      await _liveStreamingService.engine?.muteLocalAudioStream(false);
      await _liveStreamingService.engine?.muteLocalVideoStream(false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isRecording) return;
    if (state == AppLifecycleState.paused) {
      if (!_isLivePaused) _toggleLivePause();
    } else if (state == AppLifecycleState.resumed) {
      if (_isLivePaused) _toggleLivePause();
      _liveStreamingService.restartPreview();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _durationTimer?.cancel();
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
      if (_liveStreamingService.isStreaming && _liveStartTime == null) {
        _liveStartTime = DateTime.now();
        _liveFrozenAt = null;
        _showCommentInput = true;
        _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() {});
        });
      } else if (!_liveStreamingService.isStreaming && _liveStartTime != null) {
        _freezeLiveTimer();
        _showCommentInput = false;
        _hostCommentController.clear();
      }
      setState(() {});
    }
  }

  Future<void> _sendComment(String message) async {
    if (message.trim().isEmpty) return;

    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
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
      debugPrint('SocialLiveWithVideoView: Failed to send comment: $e');
    }
  }

  Widget _buildMultiHostVideoLayout(
      BuildContext context, List<int> remoteUids, Widget localPreview) {
    final engine = _liveStreamingService.engine;
    return Column(
      children: [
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
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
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
        Expanded(child: localPreview),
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

  Widget _buildRemoteVideoTile(int? remoteUid, RtcEngine? engine,
      {VoidCallback? onRemove, bool showTimer = false}) {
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
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final remoteUids = _liveStreamingService.remoteUids;
    final isMultiHost = widget.isRecording && remoteUids.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Stack(
        children: [
          Positioned.fill(
            child: isMultiHost
                ? _buildMultiHostVideoLayout(
                    context,
                    remoteUids,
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
                if (widget.isRecording)
                  ActiveLiveBroadcastOverlay(
                    audienceCount: widget.audienceCount,
                    liveStartTime: _liveStartTime,
                    liveTimerEnd: _liveFrozenAt,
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
                      setState(() => _showCommentInput = !_showCommentInput);
                      if (_showCommentInput) {
                        _hostCommentFocusNode.requestFocus();
                      }
                    },
                    onBringFriendsTap: widget.onBringFriendsTap,
                    onMoreTap: widget.onMoreTap,
                    onFlipCameraTap: widget.onCameraSwitchTap,
                    isRecording: widget.isRecording,
                    onPauseResumeTap: _toggleLivePause,
                    isLivePaused: _isLivePaused,
                    onGoalTap: widget.onGoalTap,
                    isAudioLive: false,
                    liveId: _liveStreamingService.currentLiveMongoId ?? '',
                  ),
                if (widget.isRecording && _showCommentInput)
                  Positioned(
                    left: 12.w,
                    right: 12.w,
                    bottom: 88.h,
                    child: ListenableBuilder(
                      listenable: widget.commentManager,
                      builder: (context, _) {
                        return _LiveVideoCommentInput(
                          commentController: _hostCommentController,
                          comments: widget.commentManager.comments,
                          onSendComment: (message) async {
                            await _sendComment(message);
                          },
                        );
                      },
                    ),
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
                      liveStartTime: _liveStartTime,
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
  }
}

class _LiveVideoGridOverlay extends StatelessWidget {
  const _LiveVideoGridOverlay();
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
        child: CustomPaint(painter: _LiveVideoGridPainter()));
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
    return Container(
      height: 48.h,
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
              style: GoogleFonts.poppins(fontSize: 14.sp, color: Colors.white),

              decoration: InputDecoration(
                hintText: 'Add comment...',
                hintStyle: const TextStyle(color: Color(0xFF696969)),
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.only(left: 18.w, bottom: 5.h),
              ),


            ),
          ),
          GestureDetector(
            onTap: () async {
              final message = commentController.text.trim();
              if (message.isEmpty) return;
              FocusScope.of(context).unfocus();
              await onSendComment(message);
            },
            child: Container(
              width: 40.w,
              height: 40.w,
              margin: EdgeInsets.only(right: 4.w),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF299FF1), Color(0xFFF9246B)],
                ),
              ),
              child: Icon(Icons.send, color: Colors.white, size: 20.w),
            ),
          ),
        ],
      ),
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
