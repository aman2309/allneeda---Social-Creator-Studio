import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/active_live_broadcast_overlay.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_reaction_effects_overlay.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_comment.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_comment_list.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart'
    show FriendItem;

import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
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

  DateTime? _liveStartTime;
  DateTime? _liveFrozenAt;
  Timer? _durationTimer;

  bool _isMuted = false;
  bool _isLivePaused = false;
  bool _showCommentInput = true;

  late final TextEditingController _hostCommentController;
  final FocusNode _hostCommentFocusNode = FocusNode();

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
      debugPrint('SocialLiveWithAudioView: checkInitializeCommentManager '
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
      debugPrint('SocialLiveWithAudioView: Socket init error - $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isRecording) return;
    if (state == AppLifecycleState.paused) {
      if (!_isLivePaused) _toggleLivePause();
    } else if (state == AppLifecycleState.resumed) {
      if (_isLivePaused) _toggleLivePause();
    }
  }

  @override
  void didUpdateWidget(SocialLiveWithAudioView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRecording && !widget.isRecording) {
      _freezeLiveTimer();
      WakelockPlus.disable();
    } else if (!oldWidget.isRecording && widget.isRecording) {
      _liveFrozenAt = null;
      WakelockPlus.enable();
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _durationTimer?.cancel();
    _hostCommentController.dispose();
    _hostCommentFocusNode.dispose();
    _liveStreamingService.removeListener(_onLiveStreamingServiceChanged);
    super.dispose();
  }

  void _onLiveStreamingServiceChanged() {
    if (mounted) {
      if (_liveStreamingService.isStreaming && _liveStartTime == null) {
        _liveStartTime = DateTime.now();
        _liveFrozenAt = null;
        // Clear comments when audio live starts
        widget.commentManager.clearComments();
        _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() {});
        });
      } else if (!_liveStreamingService.isStreaming && _liveStartTime != null) {
        _freezeLiveTimer();
      }
      setState(() {});
    }
  }

  Widget _buildMultiHostAudioLayout(List<int> remoteUids) {
    return Column(
      children: [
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
                child: widget.profileImageUrl != null
                    ? Image.network(widget.profileImageUrl!, fit: BoxFit.cover)
                    : Container(color: Colors.grey),
              ),
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _buildAudioGuestTile(
                  remoteUids.isNotEmpty ? remoteUids[0] : null,
                  onRemove: remoteUids.isNotEmpty
                      ? () => widget.onRemoveRemoteUser?.call(remoteUids[0])
                      : null,
                ),
              ),
              if (remoteUids.length > 1) ...[
                Container(width: 2.w, color: Colors.black26),
                Expanded(
                  child: _buildAudioGuestTile(
                    remoteUids[1],
                    onRemove: () =>
                        widget.onRemoveRemoteUser?.call(remoteUids[1]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAudioGuestTile(int? remoteUid, {VoidCallback? onRemove}) {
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
            child: ClipOval(child: Container(color: Colors.grey)),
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

  Future<void> _handleCloseOrEndLive() async {
    if (mounted) {
      setState(() {
        _freezeLiveTimer();
      });
    }
    await widget.onClose();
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
      debugPrint('SocialLiveWithAudioView: Failed to send comment: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final remoteUids = _liveStreamingService.remoteUids;
    final isMultiHost = widget.isRecording && remoteUids.isNotEmpty;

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
                    onChatTap: () {
                      setState(() => _showCommentInput = !_showCommentInput);
                      if (_showCommentInput) {
                        _hostCommentFocusNode.requestFocus();
                      }
                    },
                    onShareTap: widget.onShareTap,
                    onBringFriendsTap: widget.onBringFriendsTap,
                    onMoreTap: widget.onMoreTap,
                    isRecording: widget.isRecording,
                    onPauseResumeTap: _toggleLivePause,
                    isLivePaused: _isLivePaused,
                    onGoalTap: widget.onGoalTap,
                    isAudioLive: true,
                    liveId: _liveStreamingService.currentLiveMongoId ?? "",
                  ),
                if (widget.isRecording && _showCommentInput)
                  Positioned(
                    bottom: 90.h,
                    left: 16.w,
                    right: 20.w,
                    child: ListenableBuilder(
                      listenable: widget.commentManager,
                      builder: (context, child) {
                        return _LiveAudioCommentInput(
                          commentController: _hostCommentController,
                          comments: widget.commentManager.comments,
                          onSendComment: (message) async {
                            await _sendComment(message);
                          },
                        );
                      },
                    ),
                  ),
                if (isMultiHost)
                  Positioned.fill(
                    bottom: 120.h,
                    child: _buildMultiHostAudioLayout(remoteUids),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (comments.isNotEmpty)
          Container(
            margin: EdgeInsets.only(bottom: 14.h),
            constraints: BoxConstraints(maxHeight: 200.h),
            child: SocialLiveCommentList(comments: comments),
          ),
        Container(
          height: 48.h,
          decoration: BoxDecoration(
            color: const Color(0xFF343434),
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: const Color(0xFF555555), width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: commentController,
                  style:
                      GoogleFonts.poppins(fontSize: 15.sp, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Add comment',
                    hintStyle: const TextStyle(color: Colors.white54),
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
                  child: const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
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
    return Text(
      '${_elapsed.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_elapsed.inSeconds.remainder(60).toString().padLeft(2, '0')}',
      style: const TextStyle(color: Colors.white),
    );
  }
}
