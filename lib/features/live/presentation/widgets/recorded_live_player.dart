import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/services/global_video_controller.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/feed_video_surface.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/social_media_live.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_comment_list.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/navigation/route_observer.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';

class RecordedLivePlayer extends StatefulWidget {
  final SocialMediaLive liveStream;
  final bool isActive;
  final VoidCallback? onClose;

  const RecordedLivePlayer({
    super.key,
    required this.liveStream,
    this.isActive = false,
    this.onClose,
  });

  @override
  State<RecordedLivePlayer> createState() => _RecordedLivePlayerState();
}

class _RecordedLivePlayerState extends State<RecordedLivePlayer>
    with WidgetsBindingObserver, RouteAware {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String? _errorMessage;
  bool _wasPlayingBeforeBackground = false;
  bool _wasPlayingBeforeRouteChange = false;
  bool _isAppActive = true;
  bool _isRouteVisible = true;
  PageRoute<dynamic>? _subscribedRoute;
  late final CommentManager _commentManager;
  bool _isMuted = false;
  bool _lastKnownIsPlaying = false;
  int _lastKnownPositionSeconds = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _commentManager = sl<CommentManager>();
    _initializeController();
    _initializeComments();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        appRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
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
      if (widget.isActive && _isRouteVisible && _isAppActive) {
        unawaited(_controller?.play());
      } else {
        unawaited(_controller?.pause());
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _wasPlayingBeforeBackground = controller.value.isPlaying;
      unawaited(controller.pause());
    } else if (state == AppLifecycleState.resumed &&
        widget.isActive &&
        _isRouteVisible &&
        _wasPlayingBeforeBackground) {
      unawaited(controller.play());
    }
  }

  @override
  void didPushNext() {
    _isRouteVisible = false;
    final controller = _controller;
    _wasPlayingBeforeRouteChange =
        controller?.value.isInitialized == true && controller!.value.isPlaying;
    unawaited(controller?.pause());
  }

  @override
  void didPopNext() {
    _isRouteVisible = true;
    if (widget.isActive && _isAppActive && _wasPlayingBeforeRouteChange) {
      unawaited(_controller?.play());
    }
    _wasPlayingBeforeRouteChange = false;
  }

  Future<void> _initializeController() async {
    final rawUrl = widget.liveStream.recording?.playbackUrl;
    if (rawUrl == null || rawUrl.isEmpty) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Replay URL is unavailable';
        });
      }
      return;
    }

    final url = UrlUtil.fixDigitalOceanUrl(rawUrl);
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Replay URL is invalid';
        });
      }
      return;
    }

    debugPrint(
      '[LIVE_REPLAY][INIT] liveId=${widget.liveStream.id} '
      'host=${uri.host} path=${uri.path}',
    );

    try {
      final isHls = uri.path.toLowerCase().endsWith('.m3u8');
      final controller = VideoPlayerController.networkUrl(
        uri,
        formatHint: isHls ? VideoFormat.hls : null,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );
      _controller = controller;
      GlobalVideoController.register(controller);
      await controller.initialize().timeout(const Duration(seconds: 20));
      await controller.setLooping(true);
      await controller.setVolume(_isMuted ? 0 : 1);

      controller.addListener(_onControllerUpdate);
      if (!mounted) return;

      setState(() {
        _isInitialized = true;
        _hasError = false;
        _errorMessage = null;
      });
      if (widget.isActive && _isRouteVisible && _isAppActive) {
        await controller.play();
      }
      debugPrint(
        '[LIVE_REPLAY][READY] liveId=${widget.liveStream.id} '
        'duration=${controller.value.duration} size=${controller.value.size} '
        'playing=${controller.value.isPlaying}',
      );
    } catch (e) {
      debugPrint(
        '[LIVE_REPLAY][INIT_ERROR] liveId=${widget.liveStream.id} error=$e',
      );
      await _controller?.dispose();
      _controller = null;
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _hasError = true;
          _errorMessage = e is TimeoutException
              ? 'Replay took too long to load'
              : 'Replay could not be played';
        });
      }
    }
  }

  void _onControllerUpdate() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    if (controller.value.hasError && !_hasError) {
      debugPrint(
        '[LIVE_REPLAY][PLAYBACK_ERROR] liveId=${widget.liveStream.id} '
        'error=${controller.value.errorDescription}',
      );
      setState(() {
        _hasError = true;
        _errorMessage =
            controller.value.errorDescription ?? 'Replay playback failed';
      });
      return;
    }

    // The controller notifies on every internal value change (buffering
    // ranges, etc.), but the UI only displays play/pause state and a
    // seconds-granularity position. Only rebuild when one of those two
    // actually changes, instead of on every notification.
    final isPlaying = controller.value.isPlaying;
    final positionSeconds = controller.value.position.inSeconds;
    if (isPlaying != _lastKnownIsPlaying ||
        positionSeconds != _lastKnownPositionSeconds) {
      _lastKnownIsPlaying = isPlaying;
      _lastKnownPositionSeconds = positionSeconds;
      setState(() {});
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _controller?.setVolume(_isMuted ? 0 : 1);
  }

  void _navigateToProfile() {
    final hostUserId = widget.liveStream.createdBy?.userId;
    final hostMongoId = widget.liveStream.createdBy?.id;
    final hostIdStr = hostMongoId?.isNotEmpty == true
        ? hostMongoId
        : hostUserId?.toString();

    if (hostIdStr == null || hostIdStr.isEmpty) return;

    final profileProvider = context.read<ProfileProvider>();
    final myId =
        profileProvider.userProfile?.id ??
        profileProvider.userProfile?.userId.toString();
    final isOwnProfile = myId == hostIdStr;

    context.push(
      AppRoutes.socialUserProfile,
      extra: {
        'userId': hostIdStr,
        'userName': widget.liveStream.createdBy != null
            ? '${widget.liveStream.createdBy!.firstName} ${widget.liveStream.createdBy!.lastName}'
            : 'Host',
        'userAvatar': widget.liveStream.createdBy?.userImage ?? '',
        'isFollowed': widget.liveStream.isFollowedByMe ?? false,
        'isOwnProfile': isOwnProfile,
      },
    );
  }

  Future<void> _retry() async {
    final oldController = _controller;
    oldController?.removeListener(_onControllerUpdate);
    if (oldController != null) {
      GlobalVideoController.unregister(oldController);
    }
    await oldController?.dispose();
    if (!mounted) return;
    setState(() {
      _controller = null;
      _isInitialized = false;
      _hasError = false;
      _errorMessage = null;
    });
    await _initializeController();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    if (_controller != null) {
      GlobalVideoController.unregister(_controller!);
    }
    _controller?.removeListener(_onControllerUpdate);
    _controller?.dispose();
    _commentManager.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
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
                _errorMessage ?? 'Could not load replay',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
              SizedBox(height: 16.h),
              OutlinedButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      final thumb =
          widget.liveStream.recording?.thumbnailUrl ??
          widget.liveStream.profilePic;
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
          // Leave room on the right for the close button pinned in its own
          // corner below, so it never competes with this row for space.
          right: widget.onClose != null ? 56.w : 16.w,
          child: Row(
            children: [
              // Avatar
              GestureDetector(
                onTap: _navigateToProfile,
                child: Container(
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
              ),
              SizedBox(width: 12.w),
              // Name & Status
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: _navigateToProfile,
                      child: Text(
                        hostName,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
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
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(25.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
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
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: _toggleMute,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isMuted ? Icons.volume_off : Icons.volume_up,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Close button — pinned to its own corner (not inside the header
        // row above) so it's always reachable regardless of that row's
        // content.
        if (widget.onClose != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10.h,
            right: 16.w,
            // Match the header row's height (driven by the 52.w avatar) so
            // this centers on the same line as the volume/duration pills
            // instead of sitting flush with the row's top edge.
            child: SizedBox(
              height: 52.w,
              child: Center(
                child: GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Comments (Same as Live)
        Positioned(
          left: 12.w,
          bottom: 24.h,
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
              color: Colors.white.withValues(alpha: 0.5),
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
        color: Colors.white.withValues(alpha: 0.7),
        size: size ?? 20.w,
      ),
    );
  }
}
