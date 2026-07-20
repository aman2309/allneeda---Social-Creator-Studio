import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/feed_video_surface.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/social_media_live.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_comment_list.dart';

class RecordedLivePlayer extends StatefulWidget {
  final SocialMediaLive liveStream;
  final bool isActive;

  const RecordedLivePlayer({
    super.key,
    required this.liveStream,
    this.isActive = false,
  });

  @override
  State<RecordedLivePlayer> createState() => _RecordedLivePlayerState();
}

class _RecordedLivePlayerState extends State<RecordedLivePlayer> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  late final CommentManager _commentManager;

  @override
  void initState() {
    super.initState();
    _commentManager = sl<CommentManager>();
    _initializeController();
    _initializeComments();
  }

  Future<void> _initializeComments() async {
    await _commentManager.initializeForLive(
      widget.liveStream.id,
      socialMediaLiveId: widget.liveStream.socialMediaLiveId,
    );
  }

  @override
  void didUpdateWidget(RecordedLivePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller?.play();
      } else {
        _controller?.pause();
      }
    }
  }

  Future<void> _initializeController() async {
    final rawUrl = widget.liveStream.recording?.playbackUrl;
    if (rawUrl == null || rawUrl.isEmpty) {
      setState(() => _hasError = true);
      return;
    }

    final url = UrlUtil.fixDigitalOceanUrl(rawUrl);

    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(url));
      await _controller!.initialize();
      _controller!.setLooping(true);

      _controller!.addListener(_onControllerUpdate);
      
      if (mounted) {
        setState(() => _isInitialized = true);
        if (widget.isActive) {
          _controller!.play();
        }
      }
    } catch (e) {
      debugPrint('Error initializing video player: $e');
      if (mounted) {
        setState(() => _hasError = true);
      }
    }
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerUpdate);
    _controller?.dispose();
    _commentManager.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.white54, size: 48),
              SizedBox(height: 16.h),
              Text(
                'Could not load replay',
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      final thumb = widget.liveStream.recording?.thumbnailUrl ?? widget.liveStream.profilePic;
      return Container(
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (thumb != null && thumb.isNotEmpty)
              Positioned.fill(
                child: AppCachedNetworkImage(
                  imageUrl: UrlUtil.fixDigitalOceanUrl(thumb),
                  fit: BoxFit.cover,
                ),
              ),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      );
    }

    final hostName = widget.liveStream.createdBy != null
        ? '${widget.liveStream.createdBy!.firstName} ${widget.liveStream.createdBy!.lastName}'
        : 'Host';
    final avatarUrl = widget.liveStream.createdBy?.userImage;

    return Stack(
      children: [
        Positioned.fill(
          child: FeedVideoSurface(
            controller: _controller!,
            onTap: () {
              if (_controller!.value.isPlaying) {
                _controller!.pause();
              } else {
                _controller!.play();
              }
              setState(() {});
            },
          ),
        ),

        // Header (Same as Live)
        Positioned(
          top: MediaQuery.of(context).padding.top + 10.h,
          left: 16.w,
          right: 16.w,
          child: Row(
            children: [
              // Avatar
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: ClipOval(
                  child: avatarUrl != null && avatarUrl.isNotEmpty
                      ? AppCachedNetworkImage(
                          imageUrl: UrlUtil.fixDigitalOceanUrl(avatarUrl),
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) =>
                              _buildAvatarPlaceholder(size: 24.w),
                        )
                      : _buildAvatarPlaceholder(size: 24.w),
                ),
              ),
              SizedBox(width: 12.w),
              // Name & Status
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hostName,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: const BoxDecoration(
                            color: Colors.white54,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'REPLAY',
                          style: GoogleFonts.inter(
                            color: Colors.white70,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Duration
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 6.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(25.r),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Text(
                  _formatDuration(_controller!.value.position),
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Comments (Same as Live)
        Positioned(
          left: 12.w,
          bottom: 84.h,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.60,
                child: ListenableBuilder(
                  listenable: _commentManager,
                  builder: (context, _) {
                    return SocialLiveCommentList(
                      comments: _commentManager.comments,
                      compact: true,
                      visibleItemCount: 6,
                      isLoading: _commentManager.isLoadingPreviousComments,
                      error: _commentManager.commentError,
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Play/Pause icon overlay
        if (!_controller!.value.isPlaying)
          Center(
            child: Icon(
              Icons.play_arrow,
              size: 64.sp,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
        
        // Video Progress
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: VideoProgressIndicator(
            _controller!,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              playedColor: Color(0xFFFF453A),
              bufferedColor: Colors.white24,
              backgroundColor: Colors.transparent,
            ),
          ),
        ),
      ],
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
}
