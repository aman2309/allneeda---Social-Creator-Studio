import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_live_comment_list.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_music_pill.dart';
import 'package:mr_amani_customer_app/core/services/comment_manager.dart';

/// Active live broadcast chrome (Figma): music pill, power end, comments, toolbar.
class ActiveLiveBroadcastOverlay extends StatelessWidget {
  const ActiveLiveBroadcastOverlay({
    super.key,
    required this.audienceCount,
    required this.liveStartTime,
    this.liveTimerEnd,
    required this.commentManager,
    required this.hostCommentController,
    required this.onSendComment,
    required this.onClose,
    required this.onEndLive,
    required this.onMicTap,
    required this.isMuted,
    this.musicTitle,
    this.onMusicTap,
    this.onRemoveMusic,
    this.onEffectsTap,
    this.onShareTap,
    this.onChatTap,
    this.onBringFriendsTap,
    this.onMoreTap,
  });

  final int audienceCount;
  final DateTime? liveStartTime;
  /// When set, the on-screen timer stops at this moment (after "End now").
  final DateTime? liveTimerEnd;
  final CommentManager commentManager;
  final TextEditingController hostCommentController;
  final Future<void> Function(String message) onSendComment;
  final Future<void> Function() onClose;
  final Future<void> Function() onEndLive;
  final VoidCallback onMicTap;
  final bool isMuted;
  final String? musicTitle;
  final VoidCallback? onMusicTap;
  final VoidCallback? onRemoveMusic;
  final VoidCallback? onEffectsTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onChatTap;
  final VoidCallback? onBringFriendsTap;
  final VoidCallback? onMoreTap;

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = liveStartTime != null
        ? (liveTimerEnd ?? DateTime.now()).difference(liveStartTime!)
        : Duration.zero;

    return Stack(
      children: [
        // Top bar: close, music pill, audience, power
        Positioned(
          top: 10.h,
          left: 16.w,
          right: 16.w,
          child: Row(
            children: [
              _circleIconButton(icon: Icons.close, onTap: onClose),
              SizedBox(width: 8.w),
              Expanded(
                child: Center(
                  child: musicTitle != null && musicTitle!.isNotEmpty
                      ? SocialMusicPill(
                          title: musicTitle!,
                          onRemove: onRemoveMusic,
                        )
                      : GestureDetector(
                          onTap: onMusicTap,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.45),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.music_note,
                                  color: Colors.white,
                                  size: 16.w,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'Add music',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.people, color: Colors.white, size: 16.w),
                    SizedBox(width: 4.w),
                    Text(
                      '$audienceCount',
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Power / end live
        Positioned(
          top: 62.h,
          right: 16.w,
          child: _circleIconButton(
            icon: Icons.power_settings_new,
            onTap: onEndLive,
            size: 44.w,
          ),
        ),
        // Comments — left
        Positioned(
          left: 12.w,
          bottom: 110.h,
          width: 0.58.sw,
          top: 130.h,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ListenableBuilder(
                listenable: commentManager,
                builder: (context, _) {
                  final comments = commentManager.comments;
                  if (comments.isEmpty) return const SizedBox.shrink();
                  return SocialLiveCommentList(
                    comments: comments,
                    compact: true,
                    scrollable: true,
                  );
                },
              ),
            ],
          ),
        ),
        // Timer + mic — bottom right
        Positioned(
          right: 16.w,
          bottom: 100.h,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatDuration(elapsed),
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: onMicTap,
                child: Icon(
                  isMuted ? Icons.mic_off : Icons.mic,
                  color: Colors.white,
                  size: 22.w,
                ),
              ),
            ],
          ),
        ),
        // Bottom toolbar
        Positioned(
          left: 0,
          right: 0,
          bottom: 24.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _toolbarButton(Icons.auto_fix_high, onEffectsTap),
              _toolbarButton(Icons.near_me_outlined, onShareTap),
              _toolbarButton(Icons.chat_bubble_outline, onChatTap),
              _toolbarButton(Icons.people_outline, onBringFriendsTap),
              _toolbarButton(Icons.more_horiz, onMoreTap),
            ],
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

  Widget _toolbarButton(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22.w),
      ),
    );
  }
}
