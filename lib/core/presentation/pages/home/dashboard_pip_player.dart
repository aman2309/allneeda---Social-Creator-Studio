part of 'dashboard_page.dart';

/// Floating mini-player for Picture-in-Picture reels.
/// Supports video, image, and slideshow (shows first image for slideshow).
class _PictureInPictureReelPlayer extends StatefulWidget {
  const _PictureInPictureReelPlayer({
    required this.reel,
    required this.onClose,
  });

  final Reel reel;
  final VoidCallback onClose;

  @override
  State<_PictureInPictureReelPlayer> createState() =>
      _PictureInPictureReelPlayerState();
}

class _PictureInPictureReelPlayerState
    extends State<_PictureInPictureReelPlayer>
    with WidgetsBindingObserver, RouteAware {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;
  bool _isVideo = false;
  bool _isRouteVisible = true;
  bool _isAppActive = true;
  bool _wasPlayingBeforeRouteChange = false;
  PageRoute<dynamic>? _subscribedRoute;

  /// Image URL for image/slideshow posts (first image or coverImage)
  String? get _imageUrl {
    final reel = widget.reel;
    if (reel.image.isNotEmpty) return reel.image.first;
    if (reel.coverImage.isNotEmpty) return reel.coverImage;
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initMedia();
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

  @override
  void didPushNext() {
    _isRouteVisible = false;
    _wasPlayingBeforeRouteChange = _controller?.value.isPlaying ?? false;
    _controller?.pause();
  }

  @override
  void didPopNext() {
    _isRouteVisible = true;
    if (_isAppActive && _wasPlayingBeforeRouteChange) {
      _controller?.play();
    }
    _wasPlayingBeforeRouteChange = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
    if (!_isAppActive) {
      _controller?.pause();
    } else if (_isRouteVisible && _isVideoInitialized) {
      _controller?.play();
    }
  }

  Future<void> _initMedia() async {
    final reel = widget.reel;
    if (reel.videoUrl.isNotEmpty) {
      _isVideo = true;
      await _initVideoController();
    }
    // For image/slideshow, no async init needed - _imageUrl is used directly
  }

  Future<void> _initVideoController() async {
    final urls = widget.reel.videoUrl;
    if (urls.isEmpty) return;

    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(_fixMediaUrl(urls.first)),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _controller = controller;
      GlobalVideoController.register(controller);
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _isVideoInitialized = true;
      });
      controller
        ..setLooping(true)
        ..setVolume(1.0);
      controller.play();
    } catch (e) {
      debugPrint(
        '_PictureInPictureReelPlayer: Error initializing controller: $e',
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    if (_controller != null) {
      GlobalVideoController.unregister(_controller!);
      _controller!.dispose();
      _controller = null;
    }
    super.dispose();
  }

  void _togglePlayPause() {
    final controller = _controller;
    if (controller == null || !_isVideoInitialized) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    setState(() {});
  }

  Widget _buildMediaContent() {
    if (_isVideo) {
      final controller = _controller;
      if (_isVideoInitialized && controller != null) {
        return FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.size.width,
            height: controller.value.size.height,
            child: VideoPlayer(controller),
          ),
        );
      }
      return DashboardFeedShimmer();
    }

    // Image or slideshow - show first image
    final imageUrl = _imageUrl;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return AppCachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: 140.w,
        height: 200.h,
      );
    }

    // Fallback: placeholder if no media found
    return Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 32.w,
        color: Colors.white54,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        // onTap: widget.onClose,
        onTap: () {
          final reelProvider = context.read<SocialReelProvider>();
          final reel = widget.reel;

          // 🔥 Step 1: Stop PiP
          reelProvider.stopPictureInPicture();

          // 🔥 Step 2: Dashboard state access
          final dashboardState = context
              .findAncestorStateOfType<_DashboardPageState>();

          if (dashboardState != null) {
            final reels = reelProvider.reels;

            // 🔥 Step 3: Find same reel index
            final index = reels.indexWhere(
              (r) => r.realPostId == reel.realPostId,
            );

            if (index != -1) {
              // 🔥 Step 4: Jump to that reel
              dashboardState._pageController.jumpToPage(index);

              // 🔥 Step 5: Resume video properly
              dashboardState._currentVideoIndexNotifier.value = index;
              dashboardState._isVideoPlayingNotifier.value = true;
            }
          }
        },
        child: Container(
          width: 140.w,
          height: 200.h,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: SizedBox.expand(child: _buildMediaContent()),
              ),
              Positioned(
                top: 6.h,
                right: 6.w,
                child: GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 16.w, color: Colors.white),
                  ),
                ),
              ),
              // Play/pause only for video
              if (_isVideo)
                Positioned(
                  bottom: 6.h,
                  left: 6.w,
                  child: GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        controller != null && controller.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                        size: 18.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
