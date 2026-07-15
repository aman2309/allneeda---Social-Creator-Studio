import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_comment_list.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_viewer.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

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
  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SocialMediaLiveProvider>().getLiveStats(widget.liveId);
    });
    if (widget.isRecording) {
      WakelockPlus.enable();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isRecording) {
      WakelockPlus.enable();
    }
    final elapsed = widget.liveStartTime != null
        ? (widget.liveTimerEnd ?? DateTime.now()).difference(
            widget.liveStartTime!,
          )
        : Duration.zero;

    return Stack(
      children: [
        Positioned(
          top: MediaQuery.of(context).padding.top + 8.h,
          left: 12.w,
          right: 12.w,
          child: Row(
            children: [
              Spacer(),
              GestureDetector(
                onTap: () {},
                child: Container(
                  height: 52.h,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Consumer<SocialMediaLiveProvider>(
                        builder: (context, provider, _) {
                          debugPrint(
                            "Gift Goal : "
                            "${provider.giftGoal?.currentQuantity ?? 0}"
                            "/"
                            "${provider.giftGoal?.targetQuantity ?? 0}",
                          );

                          return Text(
                            "${provider.giftGoal?.currentQuantity ?? 0}"
                            "/"
                            "${provider.giftGoal?.targetQuantity ?? 0}",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                      SizedBox(width: 5.w),
                      Icon(Icons.card_giftcard, color: Colors.white),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),

              // Timer
              Container(
                height: 52.h,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30.r),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Center(
                  child: Text(
                    _formatDuration(elapsed),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18.sp,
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
                  height: 52.h,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        "assets/icons/live/people.png",
                        width: 22.w,
                        height: 22.w,
                        color: Colors.white,
                      ),
                      SizedBox(width: 6.w),

                      Consumer<SocialMediaLiveProvider>(
                        builder: (context, provider, _) {
                          debugPrint(
                            "UI Rebuild Count : ${provider.viewerCount}",
                          );

                          final count = provider.viewerCount > 0
                              ? provider.viewerCount
                              : widget.audienceCount;

                          return Text(
                            count.toString(),
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              // End Live
              GestureDetector(
                // onTap: () {
                //   _showEndLiveDialog(context);
                // },
                onTap: widget.onEndLive,
                child: Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Center(
                    child: Image.asset(
                      "assets/icons/live/logout.png",
                      width: 26.w,
                      height: 26.w,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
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
        if (!widget.isAudioLive)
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
              ],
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
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(color: Colors.white30, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pause_circle_filled, color: Colors.white, size: 28.w),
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
          bottom: 24.h,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                if (!widget.isAudioLive) ...[
                  _toolbarButton(Icons.auto_fix_high, widget.onEffectsTap),
                  SizedBox(width: 12.w),
                ],

                _toolbarButton(
                  widget.isLivePaused ? Icons.play_arrow : Icons.pause,
                  widget.onPauseResumeTap,
                ),
                SizedBox(width: 12.w),

                _toolbarButton(
                  widget.isMuted ? Icons.mic_off : Icons.mic,
                  widget.onMicTap,
                ),
                SizedBox(width: 12.w),

                if (!widget.isAudioLive) ...[
                  _toolbarButtonImage(
                    "assets/icons/live/flip.png",
                    widget.onFlipCameraTap,
                  ),
                  SizedBox(width: 12.w),
                ],

                _toolbarButtonImage(
                  "assets/icons/live/goal.png",
                  widget.onGoalTap,
                ),
                SizedBox(width: 12.w),

                _toolbarButton(Icons.people_outline, widget.onBringFriendsTap),
                SizedBox(width: 12.w),

                _toolbarButton(Icons.near_me_outlined, widget.onShareTap),
                SizedBox(width: 12.w),

                _toolbarButton(Icons.chat_bubble_outline, widget.onChatTap),
                SizedBox(width: 12.w),

                _toolbarButton(Icons.more_horiz, widget.onMoreTap),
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

  Widget _toolbarButton(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 22.w),
      ),
    );
  }

  Widget _toolbarButtonImage(String image, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset(image, height: 22, width: 22),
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
                          final currentNumericUserId = profileProvider.userProfile?.userId;

                          // Also check for professional profile ID if one is selected
                          final selectedProfilePageId = profileProvider.selectedProfilePageId;
                          final selectedProfileMongoId = selectedProfilePageId != null 
                              ? profileProvider.profilePages
                                  .where((p) => p.profilePageId == selectedProfilePageId)
                                  .firstOrNull?.mongoId
                              : null;

                          final viewers = provider.viewers.where((v) {
                            final isSameMongoId = (currentUserId != null &&
                                (v.userId == currentUserId ||
                                    v.user.id == currentUserId)) ||
                                (selectedProfileMongoId != null &&
                                    (v.userId == selectedProfileMongoId ||
                                        v.user.id == selectedProfileMongoId));

                            final isSameNumericId = currentNumericUserId != null &&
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

                              return _viewerTile(
                                viewer: viewer,
                                liveId: liveId,
                              );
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

  Widget _viewerTile({required LiveViewer viewer, required String liveId}) {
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

          GestureDetector(
            // onTap: onRemove,
            onTap: () async {
              final provider = context.read<SocialMediaLiveProvider>();

              final success = await provider.removeLiveAudience(
                liveId: liveId,
                userId: viewer.userId,
              );

              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Viewer removed successfully")),
                );
              }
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
