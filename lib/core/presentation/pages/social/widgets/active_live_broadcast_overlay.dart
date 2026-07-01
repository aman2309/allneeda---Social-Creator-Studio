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
    this.onPlayPauseTap,
    this.onFlipCameraTap,
    required this.isRecording,
    this.onPauseResumeTap,
    this.isLivePaused = false,
    this.onGoalTap,
    this.isAudioLive = false,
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

        Positioned(
          top: MediaQuery.of(context).padding.top + 8.h,
          left: 12.w,
          right: 12.w,
          child: Row(
            children: [

              Spacer(),


              // Timer
              Container(
                height: 52.h,
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30.r),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                  ),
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
                  _showViewerBottomSheet(context);
                },
                child: Container(
                  height: 52.h,
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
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
                        "assets/icons/live/people.png",
                        width: 22.w,
                        height: 22.w,
                        color: Colors.white,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '$audienceCount',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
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
                onTap: onEndLive,
                child: Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                    ),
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
        if (!isAudioLive)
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
                if (!isAudioLive)...[
                  _toolbarButton(Icons.auto_fix_high, onEffectsTap),
                  SizedBox(width: 12.w),

                ],


                _toolbarButton(
                  isLivePaused ? Icons.play_arrow : Icons.pause,
                  onPauseResumeTap,
                ),
                SizedBox(width: 12.w),

                _toolbarButton(isMuted ? Icons.mic_off : Icons.mic, onMicTap),
                SizedBox(width: 12.w),

                if (!isAudioLive)...[
                  _toolbarButtonImage("assets/icons/live/flip.png", onFlipCameraTap),
                  SizedBox(width: 12.w),

                ],

                _toolbarButtonImage("assets/icons/live/goal.png",onGoalTap),
                SizedBox(width: 12.w),

                _toolbarButton(Icons.people_outline, onBringFriendsTap),
                SizedBox(width: 12.w),

                _toolbarButton(Icons.near_me_outlined, onShareTap),
                SizedBox(width: 12.w),

                // _toolbarButton(Icons.chat_bubble_outline, onChatTap),
                // SizedBox(width: 12.w),


                _toolbarButton(Icons.more_horiz, onMoreTap),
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
        decoration: BoxDecoration(
          color: Colors.black,

          shape: BoxShape.circle,
        ),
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
        decoration: BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset(image, height: 22,width: 22,),
        ),
      ),
    );
  }
  void _showViewerBottomSheet(BuildContext context) {
    final searchController = TextEditingController();

    List<DummyViewer> viewers = List.from(dummyViewers);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xff121212),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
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

                    Divider(
                      color: Colors.white.withOpacity(.12),
                      height: 1,
                    ),

                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {
                            viewers = dummyViewers
                                .where(
                                  (e) => e.name
                                  .toLowerCase()
                                  .contains(value.toLowerCase()),
                            )
                                .toList();
                          });
                        },
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Search viewer",
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.white54,
                          ),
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
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          left: 20.w,
                          right: 20.w,
                          bottom: 25.h,
                        ),
                        itemCount: viewers.length,
                        itemBuilder: (context, index) {

                          final viewer = viewers[index];

                          return _viewerTile(
                            viewer,
                                () {
                              setState(() {
                                viewers.removeAt(index);
                              });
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

  Widget _viewerTile(
      DummyViewer viewer,
      VoidCallback onRemove,
      ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: Row(
        children: [

          CircleAvatar(
            radius: 20.r,
            backgroundImage: NetworkImage(viewer.image),
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  viewer.name,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 2.h),

                Text(
                  viewer.joinedTime,
                  style: GoogleFonts.poppins(
                    color: Colors.white60,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: onRemove,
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

class DummyViewer {
  final String name;
  final String image;
  final String joinedTime;

  const DummyViewer({
    required this.name,
    required this.image,
    required this.joinedTime,
  });
}
final List<DummyViewer> dummyViewers = [
  DummyViewer(
    name: "Alice Smith",
    image: "https://i.pravatar.cc/150?img=1",
    joinedTime: "2 minutes ago",
  ),
  DummyViewer(
    name: "Sophia Martinez",
    image: "https://i.pravatar.cc/150?img=2",
    joinedTime: "3 minutes ago",
  ),
  DummyViewer(
    name: "James Wilson",
    image: "https://i.pravatar.cc/150?img=3",
    joinedTime: "10 minutes ago",
  ),
  DummyViewer(
    name: "Emma Johnson",
    image: "https://i.pravatar.cc/150?img=4",
    joinedTime: "10 minutes ago",
  ),
  DummyViewer(
    name: "Sophia Chen",
    image: "https://i.pravatar.cc/150?img=5",
    joinedTime: "2 minutes ago",
  ),
  DummyViewer(
    name: "Marcus Johnson",
    image: "https://i.pravatar.cc/150?img=6",
    joinedTime: "5 minutes ago",
  ),
  DummyViewer(
    name: "Aisha Patel",
    image: "https://i.pravatar.cc/150?img=7",
    joinedTime: "12 minutes ago",
  ),
  DummyViewer(
    name: "Liam O'Brien",
    image: "https://i.pravatar.cc/150?img=8",
    joinedTime: "18 minutes ago",
  ),
  DummyViewer(
    name: "Yuki Tanaka",
    image: "https://i.pravatar.cc/150?img=9",
    joinedTime: "25 minutes ago",
  ),
  DummyViewer(
    name: "Carlos Rivera",
    image: "https://i.pravatar.cc/150?img=10",
    joinedTime: "33 minutes ago",
  ),
  DummyViewer(
    name: "Olivia Brown",
    image: "https://i.pravatar.cc/150?img=11",
    joinedTime: "40 minutes ago",
  ),
  DummyViewer(
    name: "Noah Davis",
    image: "https://i.pravatar.cc/150?img=12",
    joinedTime: "1 hour ago",
  ),
];