import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_session_timer.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_comment_list.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_viewer.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'live_inline_emoji_picker.dart';
import 'bottom_sheets/live_sticker_bottom_sheet.dart';

/// Active live broadcast chrome (Figma): music pill, power end, comments, toolbar.
class ActiveLiveBroadcastOverlay extends StatefulWidget {
  const ActiveLiveBroadcastOverlay({
    super.key,
    required this.audienceCount,
    required this.liveStartTime,
    this.liveTimerEnd,
    required this.commentManager,
    required this.hostCommentController,
    required this.onSendComment,
    required this.onSendSticker,
    required this.onClose,
    required this.onEndLive,
    required this.onMicTap,
    required this.isMuted,
    this.isVideoOff = false,
    this.musicTitle,
    this.onMusicTap,
    this.onRemoveMusic,
    this.onEffectsTap,
    this.onVideoTap,
    this.onShareTap,
    this.onBringFriendsTap,
    this.onMoreTap,
    this.onPlayPauseTap,
    this.onFlipCameraTap,
    required this.isRecording,
    this.onPauseResumeTap,
    this.isLivePaused = false,
    this.onGoalTap,
    this.isAudioLive = false,
    required this.liveId,
  });

  final int audienceCount;
  final DateTime? liveStartTime;

  /// When set, the on-screen timer stops at this moment (after "End now").
  final DateTime? liveTimerEnd;
  final CommentManager commentManager;
  final TextEditingController hostCommentController;
  final Future<void> Function(String message) onSendComment;
  final Future<void> Function(String stickerUrl) onSendSticker;
  final Future<void> Function() onClose;
  final Future<void> Function() onEndLive;
  final VoidCallback onMicTap;
  final bool isMuted;
  final VoidCallback? onVideoTap;
  final bool isVideoOff;
  final String? musicTitle;
  final VoidCallback? onMusicTap;
  final VoidCallback? onRemoveMusic;
  final VoidCallback? onEffectsTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onBringFriendsTap;
  final VoidCallback? onMoreTap;

  final VoidCallback? onPlayPauseTap;
  final VoidCallback? onFlipCameraTap;
  final bool isRecording;

  final VoidCallback? onPauseResumeTap;
  final bool isLivePaused;
  final VoidCallback? onGoalTap;
  final bool isAudioLive;
  final String liveId;

  @override
  State<ActiveLiveBroadcastOverlay> createState() =>
      _ActiveLiveBroadcastOverlayState();
}

class _ActiveLiveBroadcastOverlayState
    extends State<ActiveLiveBroadcastOverlay> {
  bool _isTyping = false;
  bool _showEmojiPicker = false;
  final FocusNode _commentFocusNode = FocusNode();

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  String _fixUrl(String? url) => UrlUtil.fixDigitalOceanUrl(url);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SocialMediaLiveProvider>();
      provider.getLiveStats(widget.liveId);

      final profileProvider = context.read<ProfileProvider>();
      final currentUserId = profileProvider.userProfile?.id;
      provider.setCurrentUserId(currentUserId);
    });
    if (widget.isRecording) {
      WakelockPlus.enable();
    }

    widget.hostCommentController.addListener(_onCommentChanged);
  }

  @override
  void dispose() {
    widget.hostCommentController.removeListener(_onCommentChanged);
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _onCommentChanged() {
    final isTyping = widget.hostCommentController.text.trim().isNotEmpty;
    if (isTyping != _isTyping) {
      if (mounted) {
        setState(() {
          _isTyping = isTyping;
        });
      }
    }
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
        widget.onSendSticker(sticker.url);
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

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: MediaQuery.of(context).padding.top + 8.h,
          left: 12.w,
          right: 12.w,
          child: Consumer2<SocialMediaLiveProvider, ProfileProvider>(
            builder: (context, provider, profileProvider, _) {
              final hostName = profileProvider.profileName;
              final hostAvatar = profileProvider.profileImagePath;

              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Host Info (matches viewer side)
                  // Container(
                  //   width: 52.w,
                  //   height: 52.w,
                  //   decoration: BoxDecoration(
                  //     shape: BoxShape.circle,
                  //     border: Border.all(color: Colors.white, width: 1.5),
                  //   ),
                  //   child: hostAvatar.isNotEmpty
                  //       ? ClipOval(
                  //           child: AppCachedNetworkImage(
                  //             imageUrl: _fixUrl(hostAvatar),
                  //             fit: BoxFit.cover,
                  //             errorWidget: (context, url, error) =>
                  //                 _buildAvatarPlaceholder(size: 24.w),
                  //           ),
                  //         )
                  //       : _buildAvatarPlaceholder(size: 24.w),
                  // ),
                  // SizedBox(width: 12.w),
                  // Expanded(
                  //   child: Column(
                  //     mainAxisSize: MainAxisSize.min,
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         hostName,
                  //         maxLines: 1,
                  //         overflow: TextOverflow.ellipsis,
                  //         style: GoogleFonts.inter(
                  //           color: Colors.white,
                  //           fontSize: 16.sp,
                  //           fontWeight: FontWeight.w700,
                  //           height: 1.1,
                  //         ),
                  //       ),
                  //       Row(
                  //         children: [
                  //           Container(
                  //             width: 6.w,
                  //             height: 6.w,
                  //             decoration: const BoxDecoration(
                  //               color: Colors.red,
                  //               shape: BoxShape.circle,
                  //             ),
                  //           ),
                  //           SizedBox(width: 4.w),
                  //           Text(
                  //             'LIVE',
                  //             style: GoogleFonts.inter(
                  //               color: Colors.white,
                  //               fontSize: 12.sp,
                  //               fontWeight: FontWeight.w500,
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  // Gift Goal
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      height: 38.h,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${provider.giftGoal?.currentQuantity ?? 0}"
                            "/"
                            "${provider.giftGoal?.targetQuantity ?? 0}",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Image.asset(
                            'assets/icons/live/ic_gift_rocket.webp',
                            width: 20.w,
                            height: 20.w,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),

                  // Timer
                  Container(
                    height: 38.h,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    decoration: BoxDecoration(
                      // color: Colors.black.withOpacity(0.3),
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(30.r),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                    child: Center(
                      child: LiveSessionTimer(
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 8.w),

                  // Audience
                  GestureDetector(
                    onTap: () {
                      _showViewerBottomSheet(context, widget.liveId);
                    },
                    child: Container(
                      height: 38.h,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/icons/live/ic_eye.webp',
                            width: 16.w,
                            height: 16.w,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            _formatCount(
                              provider.hasRealtimeStats
                                  ? provider.viewerCount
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

                  SizedBox(width: 8.w),

                  // End Live
                  GestureDetector(
                    onTap: widget.onEndLive,
                    child: Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/live/ic_live_close.webp',
                          width: 28.w,
                          height: 28.w,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        // Power / end live
        // Positioned(
        //   top: 62.h,
        //   right: 16.w,
        //   child: _circleIconButton(
        //     icon: Icons.power_settings_new,
        //     onTap: onEndLive,
        //     size: 44.w,
        //   ),
        // ),
        // Comments — left
        Positioned(
          left: 12.w,
          bottom: 80.h,
          width: 0.58.sw,
          child: ListenableBuilder(
            listenable: widget.commentManager,
            builder: (context, _) {
              final comments = widget.commentManager.comments;
              if (comments.isEmpty) return const SizedBox.shrink();
              return SocialLiveCommentList(
                comments: comments,
                compact: true,
                scrollable: true,
              );
            },
          ),
        ),

        // Live Paused Overlay
        if (widget.isLivePaused)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.6),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 12.h,
                      ),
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
                      'Your stream is currently hidden from viewers',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom > 0
                  ? 17.h
                  : MediaQuery.of(context).padding.bottom + 17.h,
              top: 15.h,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.6), Colors.transparent],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Comment Input (matched to viewer)
                      Container(
                        width: 180.w,
                        constraints: BoxConstraints(
                          minHeight: 45.w,
                          maxHeight: 88.h,
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(23.r),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.12),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: widget.hostCommentController,
                                focusNode: _commentFocusNode,
                                enabled: !widget.isLivePaused,
                                minLines: 1,
                                maxLines: 3,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                onTap: () {
                                  if (_showEmojiPicker) {
                                    setState(() => _showEmojiPicker = false);
                                  }
                                },
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Comment',
                                  hintStyle: GoogleFonts.inter(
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
                              ),
                            ),
                            SizedBox(width: 8.w),
                            GestureDetector(
                              onTap: !widget.isLivePaused
                                  ? _toggleEmojiPicker
                                  : null,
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
                              onTap: !widget.isLivePaused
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
                      if (_isTyping) ...[
                        SizedBox(width: 10.w),
                        GestureDetector(
                          onTap: !widget.isLivePaused
                              ? () {
                                  final text =
                                      widget.hostCommentController.text;
                                  if (text.trim().isNotEmpty) {
                                    widget.onSendComment(text);
                                    widget.hostCommentController.clear();
                                    _commentFocusNode.unfocus();
                                    setState(() => _showEmojiPicker = false);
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
                      SizedBox(width: 14.w),
                      if (!widget.isAudioLive) ...[
                        _ActionColumn(
                          icon: Icons.auto_fix_high,
                          label: 'Effects',
                          onTap: widget.onEffectsTap,
                          enabled: !widget.isLivePaused,
                        ),
                        SizedBox(width: 12.w),
                        _ActionColumn(
                          iconAsset: "assets/icons/social/solar_camera_bold.webp",
                          label: widget.isVideoOff ? 'Cam On' : 'Cam Off',
                          onTap: widget.onVideoTap,
                          enabled: !widget.isLivePaused,
                          showSlash: widget.isVideoOff,
                        ),
                        SizedBox(width: 12.w),
                      ],
                      _ActionColumn(
                        icon: widget.isLivePaused
                            ? Icons.play_arrow
                            : Icons.pause,
                        label: widget.isLivePaused ? 'Resume' : 'Pause',
                        onTap: widget.onPauseResumeTap,
                      ),
                      SizedBox(width: 12.w),
                      _ActionColumn(
                        icon: widget.isMuted ? Icons.mic_off : Icons.mic,
                        label: widget.isMuted ? 'Unmute' : 'Mute',
                        onTap: widget.onMicTap,
                        enabled: !widget.isLivePaused,
                      ),
                      SizedBox(width: 12.w),
                      if (!widget.isAudioLive) ...[
                        _ActionColumn(
                          iconAsset: "assets/icons/live/flip.webp",
                          label: 'Flip',
                          onTap: widget.onFlipCameraTap,
                          enabled: !widget.isLivePaused,
                        ),
                        SizedBox(width: 12.w),
                      ],
                      _ActionColumn(
                        iconAsset: "assets/icons/live/goal.webp",
                        label: 'Goal',
                        onTap: widget.onGoalTap,
                        enabled: !widget.isLivePaused,
                      ),
                      SizedBox(width: 12.w),
                      _ActionColumn(
                        icon: Icons.people_outline,
                        label: 'Guests',
                        onTap: widget.onBringFriendsTap,
                        enabled: !widget.isLivePaused,
                      ),
                      SizedBox(width: 12.w),
                      _ActionColumn(
                        icon: Icons.send_rounded,
                        label: 'Share',
                        onTap: widget.onShareTap,
                        enabled: !widget.isLivePaused,
                      ),
                      SizedBox(width: 12.w),
                      _ActionColumn(
                        icon: Icons.more_horiz,
                        label: 'More',
                        onTap: widget.onMoreTap,
                        enabled: !widget.isLivePaused,
                      ),
                    ],
                  ),
                ),
                if (_showEmojiPicker) ...[
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: LiveInlineEmojiPicker(
                      controller: widget.hostCommentController,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required Future<void> Function() onTap,
    double? size,
  }) {
    final buttonSize = size ?? 40.w;
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: buttonSize,
        height: buttonSize,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: buttonSize * 0.5),
      ),
    );
  }

  Widget _toolbarButton(
    IconData icon,
    VoidCallback? onTap, {
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: enabled ? Colors.black : Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : Colors.white.withOpacity(0.3),
          size: 22.w,
        ),
      ),
    );
  }

  Widget _toolbarButtonImage(
    String image,
    VoidCallback? onTap, {
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: enabled ? Colors.black : Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Opacity(
            opacity: enabled ? 1.0 : 0.3,
            child: Image.asset(image, height: 22, width: 22),
          ),
        ),
      ),
    );
  }

  void _showViewerBottomSheet(BuildContext context, String liveId) {
    final provider = context.read<SocialMediaLiveProvider>();

    provider.getLiveAudience(liveId);

    final searchController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xff121212),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              top: false,
              child: SizedBox(
                height: MediaQuery.of(context).size.height * .82,
                child: Column(
                  children: [
                    SizedBox(height: 12.h),

                    Container(
                      width: 64.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade700,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),

                    SizedBox(height: 22.h),

                    Text(
                      "Viewers",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),

                    SizedBox(height: 18.h),

                    Divider(color: Colors.white.withOpacity(.12), height: 1),

                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          provider.searchViewer(value);
                        },
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Search viewer",
                          hintStyle: GoogleFonts.poppins(color: Colors.white54),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.white70,
                          ),
                          filled: true,
                          fillColor: const Color(0xff1B1B1B),
                          contentPadding: EdgeInsets.zero,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18.r),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(.12),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18.r),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(.20),
                            ),
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: Consumer2<SocialMediaLiveProvider, ProfileProvider>(
                        builder: (context, provider, profileProvider, _) {
                          final currentUserId = profileProvider.userProfile?.id;
                          final currentNumericUserId =
                              profileProvider.userProfile?.userId;

                          // Also check for professional profile ID if one is selected
                          final selectedProfilePageId =
                              profileProvider.selectedProfilePageId;
                          final selectedProfileMongoId =
                              selectedProfilePageId != null
                              ? profileProvider.profilePages
                                    .where(
                                      (p) =>
                                          p.profilePageId ==
                                          selectedProfilePageId,
                                    )
                                    .firstOrNull
                                    ?.mongoId
                              : null;

                          final viewers = provider.viewers.where((v) {
                            final isSameMongoId =
                                (currentUserId != null &&
                                    (v.userId == currentUserId ||
                                        v.user.id == currentUserId)) ||
                                (selectedProfileMongoId != null &&
                                    (v.userId == selectedProfileMongoId ||
                                        v.user.id == selectedProfileMongoId));

                            final isSameNumericId =
                                currentNumericUserId != null &&
                                v.user.userId == currentNumericUserId;

                            return !(isSameMongoId || isSameNumericId);
                          }).toList();

                          if (provider.isViewerLoading) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (viewers.isEmpty) {
                            return Center(
                              child: Text(
                                "No Viewers Found",
                                style: GoogleFonts.poppins(
                                  color: Colors.white70,
                                ),
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: EdgeInsets.only(
                              left: 20.w,
                              right: 20.w,
                              bottom: 25.h,
                            ),
                            itemCount: viewers.length,
                            itemBuilder: (context, index) {
                              final viewer = viewers[index];

                              return _viewerTile(viewer: viewer);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _viewerTile({required LiveViewer viewer}) {
    final provider = context.watch<SocialMediaLiveProvider>();
    final viewerIds = <String>{
      viewer.userId,
      viewer.user.id,
      viewer.user.userId.toString(),
    }..removeWhere((id) => id.isEmpty);
    LiveParticipant? cohost;
    for (final participant in provider.participants) {
      if (participant.role == LiveParticipantRole.coHost &&
          viewerIds.contains(participant.appUserId)) {
        cohost = participant;
        break;
      }
    }
    // The remove-guest endpoint expects the user's Mongo ObjectId. The
    // participant ID comes from the socket and may instead be the numeric app
    // user ID, so resolve the target from the populated viewer user first.
    final mongoUserId = <String>[viewer.user.id, viewer.userId].firstWhere(
      (id) => RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(id),
      orElse: () => '',
    );

    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            child: Text(
              viewer.user.firstName.isNotEmpty ? viewer.user.firstName[0] : "?",
            ),
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  viewer.user.fullName,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 2.h),

                Text(
                  viewer.joinedAt == null
                      ? ""
                      : viewer.joinedAt!.toLocal().toString().substring(0, 16),
                  style: GoogleFonts.poppins(
                    color: Colors.white60,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),

          if (cohost != null && mongoUserId.isNotEmpty)
            GestureDetector(
              onTap: () async {
                await provider.removeCohost(mongoUserId);
              },
              child: Container(
                width: 89.w,
                height: 36.h,
                decoration: BoxDecoration(
                  color: const Color(0xff4A1E1A),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Center(
                  child: Text(
                    "Remove",
                    style: GoogleFonts.poppins(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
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

class _ActionColumn extends StatelessWidget {
  final IconData? icon;
  final String? iconAsset;
  final String label;
  final VoidCallback? onTap;
  final Listenable? listenable;
  final Color iconColor;
  final bool enabled;
  final bool showSlash;

  const _ActionColumn({
    this.icon,
    this.iconAsset,
    required this.label,
    this.onTap,
    this.listenable,
    this.iconColor = Colors.white,
    this.enabled = true,
    this.showSlash = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: enabled
            ? Colors.black.withOpacity(0.7)
            : Colors.black.withOpacity(0.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (iconAsset != null)
            Opacity(
              opacity: enabled ? 1.0 : 0.3,
              child: Image.asset(
                iconAsset!,
                height: 22.w,
                width: 22.w,
                color: iconColor,
              ),
            )
          else
            Icon(
              icon,
              color: enabled ? iconColor : iconColor.withOpacity(0.3),
              size: 22.w,
            ),
          if (showSlash)
            Transform.rotate(
              angle: -0.785, // ~45 degrees
              child: Container(
                width: 2.w,
                height: 24.w,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
    if (listenable != null) {
      return GestureDetector(
        onTap: (enabled && onTap != null) ? onTap : null,
        child: ListenableBuilder(
          listenable: listenable!,
          builder: (context, _) => content,
        ),
      );
    }
    return GestureDetector(
      onTap: (enabled && onTap != null) ? onTap : null,
      child: content,
    );
  }
}
