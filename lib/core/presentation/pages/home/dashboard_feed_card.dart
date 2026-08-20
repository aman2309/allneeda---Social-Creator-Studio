part of 'dashboard_page.dart';

class DashboardFeedCard extends StatefulWidget {
  const DashboardFeedCard({
    super.key,
    required this.data,
    required this.localizations,
    required this.numberFormat,
    this.stories,
    this.allUserStories,
    this.isFirstPost = false,
    required this.selectedTabIndex,
    required this.isVideoPlayingNotifier,
    required this.currentVideoIndexNotifier,
    required this.preloadDepthNotifier,
    required this.cardIndex,
    this.playbackSource = FeedPlaybackSource.home,
    this.onEngagementChanged,
    this.followButtonKey,
    this.scrollHintKey,
    this.showScrollHint = false,
  });

  final DashboardFeedItemData data;
  final AppLocalizations localizations;
  final NumberFormat numberFormat;
  final List<_StoryData>? stories;
  final List<UserStoryGroup>? allUserStories;
  final bool isFirstPost;
  final int selectedTabIndex;
  final ValueNotifier<bool> isVideoPlayingNotifier;
  final ValueNotifier<int> currentVideoIndexNotifier;
  final ValueNotifier<int> preloadDepthNotifier;
  final int cardIndex;
  final FeedPlaybackSource playbackSource;
  final ValueChanged<DashboardFeedEngagementUpdate>? onEngagementChanged;

  /// Coach-mark targets (applied only when [isFirstPost] is true).
  final Key? followButtonKey;
  final Key? scrollHintKey;

  /// Whether the scroll-hint graphic should currently be visible (true only
  /// while the first-run home tour is actively showing).
  final bool showScrollHint;

  @override
  State<DashboardFeedCard> createState() => DashboardFeedCardState();
}

class DashboardFeedEngagementUpdate {
  const DashboardFeedEngagementUpdate({
    required this.realPostId,
    required this.likes,
    required this.comments,
    required this.saves,
    required this.isLiked,
    this.realPostLikeId,
  });

  final int realPostId;
  final int likes;
  final int comments;
  final int saves;
  final bool isLiked;
  final int? realPostLikeId;

  Map<String, dynamic> toMap() {
    return {
      'realPostId': realPostId,
      'likes': likes,
      'comments': comments,
      'saves': saves,
      'isLiked': isLiked,
      'realPostLikeId': realPostLikeId,
    };
  }
}

class DashboardFeedCardState extends State<DashboardFeedCard>
    with SingleTickerProviderStateMixin {
  bool get _isHomeFeedCard => widget.playbackSource == FeedPlaybackSource.home;

  bool get _isCurrentCard =>
      widget.currentVideoIndexNotifier.value == widget.cardIndex;

  bool get _shouldRetainVideoPlayer {
    if (_isCurrentCard) return true;
    final current = widget.currentVideoIndexNotifier.value;
    // Always retain the previous controller for a fast reverse swipe. Preload
    // the next controller only when the network policy allows it.
    if (widget.cardIndex == current - 1) return true;
    return widget.cardIndex == current + 1 &&
        widget.preloadDepthNotifier.value > 0;
  }

  bool get _isInPreloadWindow {
    if (_isCurrentCard) return true;
    final distance = (widget.cardIndex - widget.currentVideoIndexNotifier.value)
        .abs();
    return distance <= widget.preloadDepthNotifier.value;
  }

  bool get _feedPlaybackEnabled {
    if (!widget.isVideoPlayingNotifier.value) return false;
    if (_isHomeFeedCard && !GlobalFeedPlayback.isHomeFeedActive) {
      return false;
    }
    return true;
  }

  bool get _canPlayMedia => _feedPlaybackEnabled && _isCurrentCard;

  /// Recorded voice post or Audius overlay — same visibility rules as video.
  bool get _needsFeedAudio =>
      _showAudioPostUi ||
      (widget.data.trackId != null && widget.data.trackId!.isNotEmpty);

  String? get _recordedAudioUrl =>
      widget.data.audioUrl ??
      AudioPostUtils.resolveAudioPlaybackUrl(widget.data.songLabelKey);

  bool _isEmojiPickerOpen = false;
  bool _showHeartAnimation = false;
  bool _showDoubleTapHeartOverlay = false;
  // ✅ ADD THIS
  bool _isExpanded = false; // ✅ only ONE

  bool _isSoundEnabled = true;

  bool _showRepostOverlay = false;

  bool _isReposted = false;

  bool _isDragging = false;
  double _dragProgress = 0.0;
  bool _showSeekUI = false;

  Stopwatch? _visibleFirstFrameStopwatch;
  bool _firstFrameMetricSent = false;
  bool _hasRenderedFirstFrame = false;
  Timer? _progressUpdateTimer;
  bool _isVideoInitInProgress = false;
  bool _videoInitFailed = false;
  int _videoInitGeneration = 0;
  int _videoInitAutoRetryCount = 0;
  static const int _maxVideoInitAutoRetries = 2;
  Timer? _videoInitRetryDebounce;
  bool _isAudioInitInProgress = false;
  int _audioInitGeneration = 0;
  StreamSubscription? _connectivitySub;

  List<ReelVoteOption> get _quickVoteOptions {
    return widget.data.options ?? const [];
  }

  Future<void> _openQuickVoteSheet() async {
    if (_quickVoteOptions.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),

      builder: (_) {
        return QuickVoteBottomSheet(
          question: widget.data.question ?? "",
          options: _quickVoteOptions,
          onSubmit: (index) async {
            final controller = Get.isRegistered<ChallengeController>()
                ? Get.find<ChallengeController>()
                : Get.put(ChallengeController());

            final success = await controller.voteChallenge(
              challengeId: widget.data.realPostId ?? 0,
              optionIndex: index,
            );

            if (success) {
              await context.read<SocialReelProvider>().loadReels(
                page: 1,
                limit: 10,
                search: '',
                status: true,
                sortBy: 'created_at',
                sortOrder: 'desc',
              );
            }

            return success;
          },
        );
      },
    );
  }

  void showVsBottomSheet(
    BuildContext context,
    DashboardFeedItemData reel,
  ) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => VsChallengeBottomSheet(
        item1: reel.vsItem1!,
        item2: reel.vsItem2!,
        onSubmit: (index) async {
          final ChallengeController controller =
              Get.isRegistered<ChallengeController>()
              ? Get.find<ChallengeController>()
              : Get.put(ChallengeController());

          return await controller.voteVsChallenge(
            challengeId: widget.data.realPostId ?? 0,
            selectedIndex: index,
          );
        },
      ),
    );

    if (result == true && mounted) {
      await context.read<SocialReelProvider>().loadReels(
        page: 1,
        limit: 10,
        search: '',
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );
    }
  }

  Future<void> _submitRating(int rating) async {
    final controller = Get.isRegistered<ChallengeController>()
        ? Get.find<ChallengeController>()
        : Get.put(ChallengeController());

    await controller.voteRatingChallenge(
      challengeId: widget.data.realPostId ?? 0,
      starRating: rating,
    );

    if (!mounted) return;

    await context.read<SocialReelProvider>().loadReels(
      page: 1,
      limit: 10,
      search: '',
      status: true,
      sortBy: 'created_at',
      sortOrder: 'desc',
    );
  }

  void _showReplyOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return ReplyOptionsBottomSheet(
          onTextReply: () {
            _showTextReplySheet();
          },
          onMediaReply: () {
            _showMediaReplySheet();
          },
        );
      },
    );
  }

  void _showTextReplySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return TextReplyBottomSheet(
          onSubmit: (text) async {
            final controller = Get.isRegistered<ChallengeController>()
                ? Get.find<ChallengeController>()
                : Get.put(ChallengeController());

            final success = await controller.replyChallenge(
              challengeId: widget.data.realPostId ?? 0,
              replyType: "text",
              textContent: text,
            );

            if (!success) return;

            await context.read<SocialReelProvider>().loadReels(
              page: 1,
              limit: 10,
              search: "",
              status: true,
              sortBy: "created_at",
              sortOrder: "desc",
            );
          },
        );
      },
    );
  }

  void _showMediaReplySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return MediaReplyBottomSheet(
          onSubmit: (file, type) async {
            final controller = Get.isRegistered<ChallengeController>()
                ? Get.find<ChallengeController>()
                : Get.put(ChallengeController());

            final mediaUrl = await controller.uploadImage(file);

            if (mediaUrl == null) return;

            final success = await controller.replyChallenge(
              challengeId: widget.data.realPostId ?? 0,
              replyType: type, // image or video
              mediaUrl: mediaUrl,
            );

            if (!success) return;
          },
        );
      },
    );
  }

  void forceStopAudio() {
    try {
      if (_isMusicInitialized) {
        _audioPlayer.stop(); // 🔥 HARD STOP
        _musicRotationController?.stop();
      }
    } catch (e) {
      debugPrint("forceStopAudio error: $e");
    }
  }

  void forceMute() {
    if (_isSoundEnabled) {
      _toggleSound(); // 🔥 SAME LOGIC USE
    }

    // 🔥 HARD STOP (extra safety)
    if (_isMusicInitialized) {
      _audioPlayer.pause();
    }
  }

  void muteAllFeedAudio() {
    try {
      context.findAncestorRenderObjectOfType<RenderObject>();
      // 🔴 simpler approach below instead
    } catch (_) {}
  }

  void _seekToRelativePosition(double relative) {
    if (_videoController == null || !_isVideoInitialized) return;

    final duration = effectiveVideoDuration(
      _videoController!,
      _resolvedVideoDuration,
    );
    if (duration.inMilliseconds <= 0) return;

    final newPosition = duration * relative;
    _videoController!.seekTo(newPosition);
  }

  Duration _effectiveDuration(
    VideoPlayerController controller, {
    int? carouselIndex,
  }) {
    if (carouselIndex != null) {
      return effectiveVideoDuration(
        controller,
        _resolvedCarouselDurations[carouselIndex],
      );
    }
    return effectiveVideoDuration(controller, _resolvedVideoDuration);
  }

  Duration _effectivePosition(VideoPlayerController controller) {
    final reported = controller.value.position;
    if (reported.inMilliseconds > 0) return reported;
    return effectiveVideoPosition(
      controller: controller,
      playbackStartedAt: _playbackStartedAt,
      playbackStartPosition: _playbackStartPosition,
    );
  }

  void _syncPlaybackClock(VideoPlayerValue value) {
    if (value.isPlaying && value.position.inMilliseconds <= 0) {
      _playbackStartedAt ??= DateTime.now();
      _playbackStartPosition = Duration.zero;
    } else if (!value.isPlaying) {
      _playbackStartedAt = null;
      _playbackStartPosition = Duration.zero;
    }
  }

  void _startProgressTimer() {
    _progressUpdateTimer?.cancel();
    _progressUpdateTimer = Timer.periodic(const Duration(milliseconds: 200), (
      _,
    ) {
      if (!mounted) return;
      _onVideoProgress();
    });
  }

  void _stopProgressTimer() {
    _progressUpdateTimer?.cancel();
    _progressUpdateTimer = null;
  }

  Widget _buildSeekBar() {
    if (!widget.data.isVideo) return const SizedBox();

    return Positioned(
      // top: 0.h,
      // left: 12.w,
      // right: 12.w,
      left: 0,
      right: 0,
      bottom: 0,

      child: GestureDetector(
        behavior: HitTestBehavior.translucent,

        onTapDown: (details) {
          final box = context.findRenderObject() as RenderBox;
          final local = box.globalToLocal(details.globalPosition);
          final relative = (local.dx / box.size.width).clamp(0.0, 1.0);

          _seekToRelativePosition(relative);

          setState(() {
            _showSeekUI = true;
          });

          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) {
              setState(() => _showSeekUI = false);
            }
          });
        },

        onHorizontalDragStart: (_) {
          setState(() {
            _isDragging = true;
            _showSeekUI = true;
          });
        },

        onHorizontalDragUpdate: (details) {
          final box = context.findRenderObject() as RenderBox;
          final local = box.globalToLocal(details.globalPosition);
          final relative = (local.dx / box.size.width).clamp(0.0, 1.0);

          setState(() {
            _dragProgress = relative;
          });
        },

        onHorizontalDragEnd: (_) {
          _seekToRelativePosition(_dragProgress);

          setState(() {
            _isDragging = false;
          });

          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) {
              setState(() => _showSeekUI = false);
            }
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _showSeekUI ? 8.h : 3.h,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ValueListenableBuilder<double>(
                valueListenable: _videoProgressNotifier,
                builder: (context, videoProgress, _) {
                  final progress = _isDragging ? _dragProgress : videoProgress;

                  return Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        width: constraints.maxWidth * progress,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              // Color(0xFFFF467E),
                              // Color(0xFFFF9557),
                              Color(0xFF51A2FF), // blue
                              Color(0xFFAD46FF), // purple
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),

                      /// Thumb (TikTok style zoom)
                      if (_showSeekUI)
                        Positioned(
                          left: (constraints.maxWidth * progress) - 6.w,
                          top: -4.h,
                          child: Container(
                            width: 12.w,
                            height: 12.w,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  Widget _buildTimeLabels() {
    if (_videoController == null || !_isVideoInitialized) {
      return const SizedBox.shrink();
    }

    return ValueListenableBuilder<double>(
      valueListenable: _videoProgressNotifier,
      builder: (context, _, __) {
        final controller = _videoController;
        if (controller == null || !controller.value.isInitialized) {
          return const SizedBox.shrink();
        }

        final position = _effectivePosition(controller);
        final duration = _effectiveDuration(controller);

        return Positioned(
          left: 12,
          right: 12,
          bottom: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(position),
                style: TextStyle(color: Colors.white, fontSize: 11.sp),
              ),
              Text(
                _formatDuration(duration),
                style: TextStyle(color: Colors.white, fontSize: 11.sp),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Check if text overflows when limited to maxLines at given width
  bool _doesTextOverflow(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth,
    int maxLines,
  ) {
    if (text.trim().isEmpty) return false;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: Directionality.of(context),
    );
    painter.layout(maxWidth: maxWidth);
    return painter.didExceedMaxLines;
  }

  bool _isLiked = false;
  bool _isSaved = false;
  int? _currentLikes;
  int? _currentComments;
  int? _currentShares;
  int? _currentSaves;
  int? _currentRemix;
  int? _realPostLikeId;
  double _currentVideoSpeed = 1.0; // Track current video speed

  int _nonNegativeCount(int value) => value < 0 ? 0 : value;

  void _notifyEngagementChanged() {
    final reelId = widget.data.reelId;
    if (reelId == null) return;

    widget.onEngagementChanged?.call(
      DashboardFeedEngagementUpdate(
        realPostId: reelId,
        likes: _nonNegativeCount(_currentLikes ?? widget.data.likes),
        comments: _nonNegativeCount(_currentComments ?? widget.data.comments),
        saves: _nonNegativeCount(_currentSaves ?? widget.data.saves),
        isLiked: _isLiked,
        realPostLikeId: _realPostLikeId,
      ),
    );
  }

  // Video players for carousel (key = media index)
  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, bool> _videoInitialized = {};
  final Map<int, Duration?> _resolvedCarouselDurations = {};
  final ValueNotifier<double> _videoProgressNotifier = ValueNotifier(0);

  // Legacy single video controller (for video-only posts without carousel)
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  Duration? _resolvedVideoDuration;
  DateTime? _playbackStartedAt;
  Duration _playbackStartPosition = Duration.zero;

  /// Waveform bar levels for audio posts (14 bars, 0–1)
  List<double> _audioWaveformLevels = List.filled(14, 0.2);
  StreamSubscription<Duration>? _audioPositionSub;

  // Media carousel for multiple images/videos
  final PageController _mediaPageController = PageController();
  int _currentMediaIndex = 0;

  // Auto-slideshow timer for template image posts (e.g. 4-image fade-in)
  Timer? _templateSlideshowTimer;

  // Music playback
  // final AudioPlayer _audioPlayer = AudioPlayer();

  late AudioPlayer _audioPlayer;

  final AudiusService _audiusService = AudiusService.instance;
  bool _isMusicInitialized = false;
  AnimationController? _musicRotationController;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // 🔥 REGISTER
    GlobalAudioController.register(_audioPlayer);

    _currentLikes = widget.data.likes;
    _currentComments = widget.data.comments;
    _currentShares = widget.data.shares;
    _currentSaves = widget.data.saves;
    _currentRemix = widget.data.remix;
    _isSaved = widget.data.savedByMe;
    _isLiked = widget.data.isLiked ?? (widget.data.realPostLikeId != null);
    _realPostLikeId = widget.data.realPostLikeId;

    _musicRotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );
    if (_isCurrentCard) {
      _visibleFirstFrameStopwatch = Stopwatch()..start();
    }
    if (widget.data.trackId != null &&
        widget.data.trackId!.isNotEmpty &&
        _musicRotationController != null) {
      _musicRotationController!.repeat();
    }

    _maybeInitializeVideosIfNeeded();
    _maybeInitializeAudioIfNeeded();
    _maybeStartTemplateSlideshow();

    // Same notifiers drive video + audio (lazy init when card is current).
    widget.isVideoPlayingNotifier.addListener(_onVideoPlayingChanged);
    widget.currentVideoIndexNotifier.addListener(_onVideoPlayingChanged);
    widget.preloadDepthNotifier.addListener(_onVideoPlayingChanged);
    _connectivitySub = Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(covariant DashboardFeedCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.data.shares != widget.data.shares) {
      _currentShares = widget.data.shares;
    }

    if (!_feedPlaybackEnabled) {
      _forceStopHomeMedia();
    } else if (_isCurrentCard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _onVideoPlayingChanged();
      });
    }
  }

  /// Whether this reel should be treated as a template-style image post
  /// (no videos, multiple images, and an applied effect).
  bool get _isTemplateImagePost {
    final data = widget.data;
    final hasEffect =
        (data.isEffectApplied ?? false) && (data.effectName != null);
    final hasOnlyImages =
        (data.videoUrl == null || data.videoUrl!.isEmpty) &&
        data.imageAssets.length > 1;
    return hasEffect && hasOnlyImages;
  }

  void _maybeStartTemplateSlideshow() {
    _templateSlideshowTimer?.cancel();

    if (!_isTemplateImagePost) return;

    // Fixed duration: each photo is shown for 2 seconds regardless of effect.
    _templateSlideshowTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      final total = widget.data.imageAssets.length;
      if (total <= 1) return;
      setState(() {
        _currentMediaIndex = (_currentMediaIndex + 1) % total;
      });
    });
  }

  /// Handle video speed changes from more options bottom sheet
  void _onVideoSpeedChanged(double speed) {
    // Store current speed
    _currentVideoSpeed = speed;

    // Apply speed to current video controller
    if (_videoController != null && _isVideoInitialized) {
      _videoController!.setPlaybackSpeed(speed);
    }

    // Apply speed to carousel video controllers
    for (final entry in _videoControllers.entries) {
      final controller = entry.value;
      final isInitialized = _videoInitialized[entry.key] ?? false;
      if (isInitialized) {
        controller.setPlaybackSpeed(speed);
      }
    }

    // Apply speed to audio/music player when music is playing
    if (_isMusicInitialized) {
      unawaited(_audioPlayer.setSpeed(speed));
    }
  }

  void _maybeInitializeAudioIfNeeded() {
    if (!_needsFeedAudio || !_isCurrentCard) return;
    if (_isMusicInitialized || _isAudioInitInProgress) return;
    unawaited(_initializeAudio());
  }

  Future<void> _configureFeedAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        avAudioSessionRouteSharingPolicy:
            AVAudioSessionRouteSharingPolicy.defaultPolicy,
        avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ),
    );
  }

  void _bindAudioPositionStream() {
    _audioPositionSub?.cancel();
    if (!_showAudioPostUi) return;
    _audioPositionSub = _audioPlayer.positionStream.listen((position) {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < 14; i++) {
          _audioWaveformLevels[i] =
              (0.3 +
                      0.5 *
                          (0.5 +
                              0.5 *
                                  math.sin(
                                    2 *
                                            math.pi *
                                            position.inMilliseconds /
                                            600 +
                                        i * 0.5,
                                  )))
                  .clamp(0.1, 1.0);
        }
      });
    });
  }

  /// Load audio source when this card is current (mirrors [_initializeVideos]).
  Future<void> _initializeAudio() async {
    if (!_needsFeedAudio || !_isCurrentCard) return;

    final hasAudiusTrack =
        widget.data.trackId != null && widget.data.trackId!.isNotEmpty;
    final recordedUrl = _recordedAudioUrl;
    if (!hasAudiusTrack && (recordedUrl == null || recordedUrl.isEmpty)) {
      return;
    }

    final generation = ++_audioInitGeneration;
    _isAudioInitInProgress = true;
    _isMusicInitialized = false;

    try {
      await _configureFeedAudioSession();
      await _audioPlayer.stop();

      if (hasAudiusTrack) {
        final streamUrl = _audiusService.getStreamUrl(widget.data.trackId!);
        await _audioPlayer.setUrl(streamUrl);
      } else {
        final url = recordedUrl!;
        if (url.startsWith('/') || url.startsWith('file://')) {
          final path = url.startsWith('file://') ? Uri.parse(url).path : url;
          await _audioPlayer.setFilePath(path);
        } else {
          await _audioPlayer.setUrl(url);
        }
      }

      await _audioPlayer.setLoopMode(LoopMode.one);

      await _audioPlayer.playerStateStream
          .firstWhere(
            (state) =>
                state.processingState == ProcessingState.ready ||
                state.processingState == ProcessingState.completed,
          )
          .timeout(
            const Duration(seconds: 12),
            onTimeout: () => _audioPlayer.playerState,
          );

      if (!mounted || generation != _audioInitGeneration) return;

      _isMusicInitialized = true;
      _bindAudioPositionStream();

      if (hasAudiusTrack && _musicRotationController != null) {
        _musicRotationController!.repeat();
      }

      if (_canPlayMedia && _isSoundEnabled) {
        await _startAudioPlayback();
      }
    } catch (e) {
      debugPrint('Feed audio init failed (card ${widget.cardIndex}): $e');
      if (mounted && generation == _audioInitGeneration) {
        _isMusicInitialized = false;
      }
    } finally {
      if (mounted && generation == _audioInitGeneration) {
        _isAudioInitInProgress = false;
      }
    }
  }

  Future<void> _startAudioPlayback() async {
    if (!_isMusicInitialized || !_canPlayMedia || !_isSoundEnabled) return;

    try {
      if (_audioPlayer.processingState == ProcessingState.idle) {
        _isMusicInitialized = false;
        await _initializeAudio();
        return;
      }
      if (!_audioPlayer.playing) {
        await _audioPlayer.play();
      }
      _musicRotationController?.repeat();
    } catch (e) {
      debugPrint('_startAudioPlayback error: $e');
      _isMusicInitialized = false;
      if (_isCurrentCard) {
        await _initializeAudio();
      }
    }
  }

  Future<void> _pauseAudioPlayback() async {
    try {
      await _audioPlayer.stop();
      _musicRotationController?.stop();
    } catch (_) {}
    _isMusicInitialized = false;
    if (mounted && _showAudioPostUi) {
      setState(() {
        _audioWaveformLevels = List.filled(14, 0.2);
      });
    }
  }

  Future<void> _releaseAudioResources() async {
    if (!_isMusicInitialized && !_isAudioInitInProgress) return;
    _audioInitGeneration++;
    _isAudioInitInProgress = false;
    await _pauseAudioPlayback();
    await _audioPositionSub?.cancel();
    _audioPositionSub = null;
  }

  /// Applies the correct volume for feed video based on music overlay and mute state.
  void _applyFeedVideoVolume(VideoPlayerController controller) {
    final hasMusic =
        widget.data.trackId != null && widget.data.trackId!.isNotEmpty;
    if (hasMusic || !_isSoundEnabled) {
      controller.setVolume(0.0);
    } else {
      controller.setVolume(1.0);
    }
  }

  /// Toggle sound on/off for both video and music
  void _toggleSound() {
    setState(() {
      _isSoundEnabled = !_isSoundEnabled;
    });

    // Update video volume
    if (_videoController != null && _isVideoInitialized) {
      _applyFeedVideoVolume(_videoController!);
    }

    // Update carousel video volumes
    for (final entry in _videoControllers.entries) {
      final controller = entry.value;
      final isInitialized = _videoInitialized[entry.key] ?? false;
      if (isInitialized) {
        _applyFeedVideoVolume(controller);
      }
    }

    unawaited(_startAudioPlayback());
  }

  /// Handle like tap from action rail or double-tap on video
  void _handleLikeTap() {
    if (widget.data.reelId != null) {
      final reelProvider = Provider.of<SocialReelProvider>(
        context,
        listen: false,
      );
      final wasLiked = _isLiked;
      final previousLikes = _currentLikes ?? widget.data.likes;
      final previousLikeId = _realPostLikeId;
      setState(() {
        _isLiked = !wasLiked;
        _currentLikes = wasLiked ? previousLikes - 1 : previousLikes + 1;
        _realPostLikeId = wasLiked ? null : (_realPostLikeId ?? 0);
        _isEmojiPickerOpen = false;
        if (!wasLiked) _showHeartAnimation = true;
      });
      _notifyEngagementChanged();
      reelProvider.updateReelLikeStatus(
        widget.data.reelId!,
        !wasLiked,
        likeId: wasLiked ? null : (_realPostLikeId ?? 0),
      );
      if (wasLiked) {
        reelProvider
            .unlikeReel(realPostId: widget.data.reelId!)
            .then((success) {
              if (!success && mounted) {
                setState(() {
                  _isLiked = true;
                  _realPostLikeId = previousLikeId;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  true,
                  likeId: previousLikeId,
                );
              }
            })
            .catchError((error, stackTrace) {
              if (mounted) {
                setState(() {
                  _isLiked = true;
                  _realPostLikeId = previousLikeId;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  true,
                  likeId: previousLikeId,
                );
              }
            });
      } else {
        reelProvider
            .likeReel(realPostId: widget.data.reelId!, status: true)
            .then((realPostLikeId) {
              if (realPostLikeId != null && mounted) {
                setState(() => _realPostLikeId = realPostLikeId);
                _notifyEngagementChanged();
                reelProvider.applyReelEngagementUpdates({
                  widget.data.reelId!: {
                    'likes': _nonNegativeCount(
                      _currentLikes ?? widget.data.likes,
                    ),
                    'comments': _nonNegativeCount(
                      _currentComments ?? widget.data.comments,
                    ),
                    'saves': _nonNegativeCount(
                      _currentSaves ?? widget.data.saves,
                    ),
                    'isLiked': _isLiked,
                    'realPostLikeId': realPostLikeId,
                  },
                });
              } else if (mounted) {
                setState(() {
                  _isLiked = false;
                  _realPostLikeId = null;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  false,
                  likeId: null,
                );
              }
            })
            .catchError((error, stackTrace) {
              if (mounted) {
                setState(() {
                  _isLiked = false;
                  _realPostLikeId = null;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  false,
                  likeId: null,
                );
              }
            });
      }
    } else {
      setState(() {
        _isLiked = !_isLiked;
        final current = _currentLikes ?? widget.data.likes;
        _currentLikes = _isLiked ? current + 1 : current - 1;
        _isEmojiPickerOpen = false;
        if (_isLiked) _showHeartAnimation = true;
      });
      _notifyEngagementChanged();
    }
  }

  /// Handle double-tap on video: like + show large heart overlay
  void _handleDoubleTapLike() {
    _handleLikeTap();
    setState(() => _showDoubleTapHeartOverlay = true);
  }

  void _maybeInitializeVideosIfNeeded() {
    if (!widget.data.isVideo && !widget.data.hasVideo) return;
    // Avoid native player init on optimistic local files while upload runs.
    if (widget.data.isPendingUpload) return;

    if (_isInPreloadWindow) {
      if (widget.data.hasMultipleMedia) {
        final mediaItems = widget.data.mediaItems;
        if (_currentMediaIndex >= mediaItems.length ||
            !mediaItems[_currentMediaIndex].isVideo) {
          return;
        }
        if (_videoInitialized[_currentMediaIndex] ?? false) return;
      } else {
        if (_isVideoInitialized || _isVideoInitInProgress) return;
      }
      unawaited(_initializeVideos(preloadOnly: !_isCurrentCard));
      return;
    }
  }

  void _onVideoPlayingChanged() {
    if (_isCurrentCard && _visibleFirstFrameStopwatch == null) {
      _visibleFirstFrameStopwatch = Stopwatch()..start();
      _firstFrameMetricSent = false;
    } else if (!_isCurrentCard) {
      _visibleFirstFrameStopwatch = null;
      _firstFrameMetricSent = false;
    }
    if (widget.data.isVideo || widget.data.hasVideo) {
      if (!_shouldRetainVideoPlayer) {
        unawaited(_releaseVideoResources());
      } else if (_isInPreloadWindow) {
        _maybeInitializeVideosIfNeeded();
        if (_canPlayMedia && widget.data.isVideo) {
          _maybeRetryVideoInitWhenVisible();
        }
      }
    }

    if (_needsFeedAudio) {
      if (!_isCurrentCard) {
        unawaited(_releaseAudioResources());
      } else {
        _maybeInitializeAudioIfNeeded();
        if (_isMusicInitialized) {
          if (_canPlayMedia && _isSoundEnabled) {
            unawaited(_startAudioPlayback());
          } else {
            unawaited(_pauseAudioPlayback());
          }
        }
      }
    }

    if (_isHomeFeedCard && !GlobalFeedPlayback.isHomeFeedActive) {
      _forceStopHomeMedia();
      return;
    }

    if (_videoController != null && _isVideoInitialized) {
      if (_canPlayMedia) {
        final value = _videoController!.value;
        if (!value.isPlaying && !value.isBuffering) {
          unawaited(_startVideoPlayback());
        }
      } else {
        _videoController!.pause();
        if (widget.data.isAudioPost && mounted) {
          setState(() {
            _audioWaveformLevels = List.filled(14, 0.2);
          });
        }
      }
    }

    // Handle carousel video controllers
    for (final entry in _videoControllers.entries) {
      final mediaIndex = entry.key;
      final controller = entry.value;
      final isInitialized = _videoInitialized[mediaIndex] ?? false;

      if (isInitialized) {
        final isCurrentMedia = _currentMediaIndex == mediaIndex;
        if (_canPlayMedia && isCurrentMedia) {
          _applyFeedVideoVolume(controller);
          unawaited(controller.play());
        } else {
          controller.pause();
        }
      }
    }
  }

  void _forceStopHomeMedia() {
    _videoController?.pause();
    for (final controller in _videoControllers.values) {
      controller.pause();
    }
    unawaited(_pauseAudioPlayback());
  }

  bool get _shouldResumeAfterOverlay =>
      _isCurrentCard &&
      _feedPlaybackEnabled &&
      (widget.data.isVideo || widget.data.hasVideo || _needsFeedAudio);

  Future<void> _resumePlaybackAfterOverlay(bool shouldResume) async {
    if (!shouldResume || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;

    if (_isHomeFeedCard) {
      GlobalFeedPlayback.resumeHomeFeed();
    }
    widget.isVideoPlayingNotifier.value = true;
    widget.currentVideoIndexNotifier.value = widget.cardIndex;
    _onVideoPlayingChanged();

    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _onVideoPlayingChanged();
  }

  Future<void> _showMoreOptionsSheet() async {
    final shouldResume = _shouldResumeAfterOverlay;
    final reelProvider = Provider.of<SocialReelProvider>(
      context,
      listen: false,
    );

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) =>
          ChangeNotifierProvider<SocialReelProvider>.value(
            value: reelProvider,
            child: SocialMoreOptionsBottomSheet(
              realPostId: widget.data.reelId,
              currentSpeed: _currentVideoSpeed,
              onSpeedChanged: _onVideoSpeedChanged,
              qrCode: widget.data.qrCode,
              isVideoPost: widget.data.isVideo,
            ),
          ),
    );

    await _resumePlaybackAfterOverlay(shouldResume);
  }

  /// Start playback when this card is visible and feed playback is enabled.
  Future<void> _startVideoPlayback() async {
    final controller = _videoController;
    if (controller == null || !_isVideoInitialized) return;

    if (!_canPlayMedia) return;

    try {
      _applyFeedVideoVolume(controller);
      if (!controller.value.isPlaying) {
        await controller.play();
      }
    } catch (e) {
      debugPrint('_startVideoPlayback error: $e');
    }
  }

  void _onVideoControllerUpdate() {
    if (!mounted || _videoController == null) return;

    final value = _videoController!.value;
    if (!_firstFrameMetricSent &&
        _isCurrentCard &&
        value.isPlaying &&
        value.position > Duration.zero) {
      _firstFrameMetricSent = true;
      if (!_hasRenderedFirstFrame) {
        setState(() => _hasRenderedFirstFrame = true);
      }
      final elapsed = _visibleFirstFrameStopwatch?.elapsed;
      if (elapsed != null) {
        FeedVideoMetrics.event('first_frame', widget.data.videoUrl!.first, {
          'elapsedMs': elapsed.inMilliseconds,
          'cardIndex': widget.cardIndex,
        });
      }
    }

    if (value.duration.inMilliseconds > 0) {
      _resolvedVideoDuration = value.duration;
    }
    _syncPlaybackClock(value);

    final shouldTrackProgress =
        value.isInitialized &&
        _canPlayMedia &&
        (value.isPlaying || value.isBuffering);

    if (shouldTrackProgress) {
      if (_progressUpdateTimer == null) {
        _startProgressTimer();
      }
      _onVideoProgress();
    } else {
      _stopProgressTimer();
      if (value.isInitialized) {
        _onVideoProgress();
      }
    }

    if (_isHomeFeedCard &&
        !GlobalFeedPlayback.isHomeFeedActive &&
        value.isPlaying) {
      _videoController?.pause();
    }
  }

  void _retryVideoInitialization({bool manual = false}) {
    if (_isVideoInitInProgress || !mounted) return;
    if (manual) {
      _videoInitAutoRetryCount = 0;
    }
    unawaited(_initializeVideos());
  }

  void _maybeRetryVideoInitWhenVisible() {
    if (!widget.data.isVideo ||
        _isVideoInitialized ||
        _isVideoInitInProgress ||
        _videoInitAutoRetryCount >= _maxVideoInitAutoRetries) {
      return;
    }

    if (!_canPlayMedia) {
      return;
    }

    _videoInitRetryDebounce?.cancel();
    _videoInitRetryDebounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted ||
          _isVideoInitialized ||
          _isVideoInitInProgress ||
          _videoInitAutoRetryCount >= _maxVideoInitAutoRetries) {
        return;
      }
      if (!_canPlayMedia) {
        return;
      }
      _videoInitAutoRetryCount++;
      _retryVideoInitialization();
    });
  }

  Future<void> _resolveVideoDurationAfterInit(
    String videoUrl,
    int generation,
  ) async {
    final controller = _videoController;
    if (controller == null) return;

    final reported = controller.value.duration;
    if (reported.inMilliseconds > 0) {
      if (mounted && generation == _videoInitGeneration) {
        _resolvedVideoDuration = reported;
      }
      return;
    }

    try {
      final duration = await resolveFeedVideoDuration(
        controller: controller,
        videoUrl: videoUrl,
      );
      if (!mounted || generation != _videoInitGeneration) return;
      if (duration != null && duration.inMilliseconds > 0) {
        _resolvedVideoDuration = duration;
        _onVideoProgress();
      }
    } catch (_) {}
  }

  Future<void> _releaseVideoResources() async {
    if (_videoController == null &&
        _videoControllers.isEmpty &&
        !_isVideoInitInProgress) {
      return;
    }

    _videoInitGeneration++;
    _videoInitRetryDebounce?.cancel();
    _stopProgressTimer();

    // Capture controllers to dispose after the UI has been updated
    final controllerToDispose = _videoController;
    final otherControllers = _videoControllers.values.toList();

    // Nullify references before calling setState to ensure VideoPlayer widgets are removed
    _videoController = null;
    _videoControllers.clear();
    _videoInitialized.clear();
    _resolvedCarouselDurations.clear();
    _playbackStartedAt = null;
    _playbackStartPosition = Duration.zero;
    _videoProgressNotifier.value = 0;

    if (mounted) {
      setState(() {
        _isVideoInitialized = false;
        _isVideoInitInProgress = false;
        _videoInitFailed = false;
        _hasRenderedFirstFrame = false;
        _resolvedVideoDuration = null;
      });
      // Wait for the frame to render so VideoPlayer widgets are removed
      await Future.delayed(Duration.zero);
    }

    if (controllerToDispose != null) {
      final networkUrl = widget.data.videoUrl?.isNotEmpty == true
          ? widget.data.videoUrl!.first
          : null;
      if (networkUrl != null) {
        FeedVideoSourceCache.markPlaybackInactive(networkUrl);
      }
      GlobalVideoController.unregister(controllerToDispose);
      controllerToDispose.removeListener(_onVideoControllerUpdate);
      final shouldCacheAfterDispose =
          networkUrl != null && widget.preloadDepthNotifier.value > 0;
      unawaited(() async {
        await controllerToDispose.dispose();
        if (shouldCacheAfterDispose) {
          FeedVideoSourceCache.warmNetworkSource(networkUrl);
        }
      }());
    }

    for (final controller in otherControllers) {
      GlobalVideoController.unregister(controller);
      unawaited(controller.dispose());
    }
  }

  void _disposeCarouselVideoAt(int index) {
    final controller = _videoControllers.remove(index);
    if (controller == null) return;
    GlobalVideoController.unregister(controller);
    _videoInitialized.remove(index);
    _resolvedCarouselDurations.remove(index);
    // Dispose after the current frame to avoid "Bad state: No active player" error
    // if the VideoPlayer widget is still being built or rendered.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });
  }

  Future<void> _initializeVideos({bool preloadOnly = false}) async {
    if (!_isInPreloadWindow) return;

    final mediaItems = widget.data.mediaItems;
    final generation = ++_videoInitGeneration;

    /// RESET STATES (IMPORTANT)
    _isVideoInitInProgress = true;
    _videoInitFailed = false;
    _isVideoInitialized = false;
    _hasRenderedFirstFrame = false;
    _resolvedVideoDuration = null;
    _resolvedCarouselDurations.clear();
    _playbackStartedAt = null;
    _playbackStartPosition = Duration.zero;

    /// ===============================
    /// 🎬 SINGLE VIDEO CASE
    /// ===============================
    if (widget.data.isVideo && mediaItems.length == 1) {
      final videoUrl = widget.data.videoUrl!.first;

      final hasMusic =
          widget.data.trackId != null && widget.data.trackId!.isNotEmpty;

      Object? lastError;
      var playbackSource = videoUrl;
      final initializationStopwatch = Stopwatch()..start();

      try {
        if (isNetworkVideoUrl(videoUrl)) {
          playbackSource = await FeedVideoSourceCache.prepareNetworkSource(
            videoUrl,
          );
        }
        if (!mounted || generation != _videoInitGeneration) return;

        for (var attempt = 0; attempt < 2; attempt++) {
          if (!mounted || generation != _videoInitGeneration) return;

          try {
            if (_videoController != null) {
              GlobalVideoController.unregister(_videoController!);
              _videoController!.removeListener(_onVideoControllerUpdate);
              await _videoController?.dispose();
              _videoController = null;
            }

            _videoController = _createFeedVideoController(
              playbackSource,
              mixWithOthers: hasMusic,
            );
            GlobalVideoController.register(_videoController!);
            if (playbackSource == videoUrl && isNetworkVideoUrl(videoUrl)) {
              FeedVideoSourceCache.markPlaybackActive(videoUrl);
            }

            await _videoController!.initialize().timeout(
              const Duration(seconds: 12),
              onTimeout: () =>
                  throw TimeoutException('Video initialization timed out'),
            );

            if (!mounted || generation != _videoInitGeneration) return;

            _videoController!.setLooping(true);

            if (hasMusic || !_isSoundEnabled) {
              _videoController!.setVolume(0.0);
            } else {
              _videoController!.setVolume(1.0);
            }

            _videoController!.removeListener(_onVideoControllerUpdate);
            _videoController!.addListener(_onVideoControllerUpdate);

            if (!mounted || generation != _videoInitGeneration) return;

            _videoProgressNotifier.value = 0;
            _playbackStartedAt = null;
            _playbackStartPosition = Duration.zero;

            setState(() {
              _isVideoInitialized = true;
              _videoInitFailed = false;
              _videoInitAutoRetryCount = 0;
            });
            FeedVideoMetrics.event(
              preloadOnly ? 'preload_ready' : 'controller_ready',
              videoUrl,
              {
                'elapsedMs': initializationStopwatch.elapsedMilliseconds,
                'cacheHit': playbackSource != videoUrl,
                'cardIndex': widget.cardIndex,
              },
            );

            _startProgressTimer();
            unawaited(_resolveVideoDurationAfterInit(videoUrl, generation));
            await _startVideoPlayback();
            return;
          } catch (e) {
            lastError = e;

            if (attempt == 0 && isNetworkVideoUrl(videoUrl)) {
              final cached = await FeedVideoSourceCache.prepareNetworkSource(
                videoUrl,
              );
              if (cached != videoUrl && cached != playbackSource) {
                playbackSource = cached;
                continue;
              }
            }
          }
        }

        if (lastError != null) {
          debugPrint('Video init failed for $videoUrl: $lastError');
        }
      } finally {
        if (!mounted || generation != _videoInitGeneration) return;

        _isVideoInitInProgress = false;
        if (!_isVideoInitialized) {
          // Both attempts failed — don't leave a dead controller (and its
          // native decoder) registered until the next retry happens to
          // clean it up via the loop's own dispose-before-create check.
          final failed = _videoController;
          if (failed != null) {
            GlobalVideoController.unregister(failed);
            failed.removeListener(_onVideoControllerUpdate);
            _videoController = null;
            unawaited(failed.dispose());
          }
          setState(() {
            _videoInitFailed = true;
          });
          _maybeRetryVideoInitWhenVisible();
        } else {
          _isVideoInitInProgress = false;
        }
      }

      return;
    }

    _isVideoInitInProgress = false;

    /// ===============================
    /// 🎞️ CAROUSEL VIDEO CASE — only the visible slide
    /// ===============================
    if (_currentMediaIndex < mediaItems.length &&
        mediaItems[_currentMediaIndex].isVideo &&
        !(_videoInitialized[_currentMediaIndex] ?? false)) {
      unawaited(
        _initializeCarouselVideo(
          _currentMediaIndex,
          mediaItems[_currentMediaIndex].url,
        ),
      );
    }
  }

  /// Initialize a video controller for a specific carousel index
  Future<void> _initializeCarouselVideo(int index, String videoUrl) async {
    if (!_isInPreloadWindow || !mounted) return;
    if (_videoInitialized[index] == true) return;
    final initializationStopwatch = Stopwatch()..start();

    // Check if music is present - if so, use mixWithOthers to prevent audio focus conflicts
    final hasMusic =
        widget.data.trackId != null && widget.data.trackId!.isNotEmpty;

    VideoPlayerController? controller;

    try {
      var playbackSource = videoUrl;
      if (isNetworkVideoUrl(videoUrl)) {
        playbackSource = await FeedVideoSourceCache.prepareNetworkSource(
          videoUrl,
        );
      }

      // The card may have been disposed (or scrolled out of the preload
      // window) while awaiting the source above. Bail out before creating
      // a controller that nothing would be left to clean up.
      if (!mounted || !_isInPreloadWindow) return;

      controller = _createFeedVideoController(
        playbackSource,
        mixWithOthers: hasMusic,
      );
      _videoControllers[index] = controller;
      GlobalVideoController.register(controller);
      FeedVideoMetrics.event('controller_created', videoUrl, {
        'cardIndex': widget.cardIndex,
        'mediaIndex': index,
      });

      await controller.initialize().timeout(
        const Duration(seconds: 12),
        onTimeout: () =>
            throw TimeoutException('Video initialization timed out'),
      );

      if (mounted) {
        final videoController = controller;
        setState(() {
          _videoInitialized[index] = true;
        });
        FeedVideoMetrics.event(
          _isCurrentCard ? 'controller_ready' : 'preload_ready',
          videoUrl,
          {
            'elapsedMs': initializationStopwatch.elapsedMilliseconds,
            'cacheHit': playbackSource != videoUrl,
            'cardIndex': widget.cardIndex,
            'mediaIndex': index,
          },
        );
        unawaited(() async {
          final resolvedDuration = await resolveFeedVideoDuration(
            controller: videoController,
            videoUrl: videoUrl,
          );
          if (!mounted) return;
          setState(() {
            _resolvedCarouselDurations[index] = resolvedDuration;
          });
        }());
        videoController.setLooping(true);

        // Mute video audio if music is present or if sound is disabled
        if (hasMusic || !_isSoundEnabled) {
          videoController.setVolume(0.0);
        } else {
          videoController.setVolume(1.0);
        }

        final isCurrentMedia = _currentMediaIndex == index;

        if (_canPlayMedia && isCurrentMedia) {
          unawaited(videoController.play());
        }

        videoController.addListener(() => _onCarouselVideoProgress(index));
      }
    } catch (e) {
      debugPrint('Error initializing carousel video at index $index: $e');
      // Init failed/timed out after the controller was created and
      // registered — clean it up now, otherwise it's orphaned in
      // GlobalVideoController forever (a retry would overwrite the map
      // entry without ever disposing this one).
      final failed = controller;
      if (failed != null) {
        if (identical(_videoControllers[index], failed)) {
          _videoControllers.remove(index);
        }
        GlobalVideoController.unregister(failed);
        FeedVideoMetrics.event('controller_disposed', videoUrl, {
          'reason': 'init_failed',
          'cardIndex': widget.cardIndex,
          'mediaIndex': index,
        });
        unawaited(failed.dispose());
      }
    }
  }

  void _onVideoProgress() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;

    final duration = _effectiveDuration(controller);
    if (duration.inMilliseconds <= 0) return;

    final position = _effectivePosition(controller);
    final progress = (position.inMilliseconds / duration.inMilliseconds).clamp(
      0.0,
      1.0,
    );

    if ((progress - _videoProgressNotifier.value).abs() >= 0.001) {
      _videoProgressNotifier.value = progress;
    }

    if (widget.data.isAudioPost && mounted) {
      setState(() {
        for (int i = 0; i < 14; i++) {
          _audioWaveformLevels[i] =
              (0.3 +
                      0.5 *
                          (0.5 +
                              0.5 *
                                  math.sin(
                                    2 *
                                            math.pi *
                                            position.inMilliseconds /
                                            600 +
                                        i * 0.5,
                                  )))
                  .clamp(0.1, 1.0);
        }
      });
    }
  }

  void _onCarouselVideoProgress(int index) {
    final controller = _videoControllers[index];
    if (controller != null &&
        controller.value.isInitialized &&
        _currentMediaIndex == index) {
      final duration = _effectiveDuration(controller, carouselIndex: index);
      final position = effectiveVideoPosition(controller: controller);
      if (!_firstFrameMetricSent &&
          _isCurrentCard &&
          controller.value.isPlaying &&
          position > Duration.zero) {
        _firstFrameMetricSent = true;
        final elapsed = _visibleFirstFrameStopwatch?.elapsed;
        final mediaItems = widget.data.mediaItems;
        if (elapsed != null && index < mediaItems.length) {
          FeedVideoMetrics.event('first_frame', mediaItems[index].url, {
            'elapsedMs': elapsed.inMilliseconds,
            'cardIndex': widget.cardIndex,
            'mediaIndex': index,
          });
        }
      }
      if (duration.inMilliseconds > 0) {
        if (controller.value.duration.inMilliseconds > 0) {
          _resolvedCarouselDurations[index] = controller.value.duration;
        }
        final progress = (position.inMilliseconds / duration.inMilliseconds)
            .clamp(0.0, 1.0);
        if ((progress - _videoProgressNotifier.value).abs() > 0.008) {
          _videoProgressNotifier.value = progress;
        }
      }
    }
  }

  /// Called when carousel page changes - pause old video, play new video
  void _onMediaPageChanged(int newIndex) {
    final oldIndex = _currentMediaIndex;
    setState(() {
      _currentMediaIndex = newIndex;
    });

    // Release the previous slide's decoder — keep one carousel player at a time.
    if (oldIndex != newIndex) {
      _disposeCarouselVideoAt(oldIndex);
    }

    final mediaItems = widget.data.mediaItems;
    if (newIndex < mediaItems.length &&
        mediaItems[newIndex].isVideo &&
        !(_videoInitialized[newIndex] ?? false)) {
      unawaited(_initializeCarouselVideo(newIndex, mediaItems[newIndex].url));
    }

    // Play video at new index if conditions are met
    final newController = _videoControllers[newIndex];
    if (newController != null && (_videoInitialized[newIndex] ?? false)) {
      // Mute video audio if music is present or if sound is disabled
      final hasMusic =
          widget.data.trackId != null && widget.data.trackId!.isNotEmpty;
      if (hasMusic || !_isSoundEnabled) {
        newController.setVolume(0.0);
      } else {
        newController.setVolume(1.0);
      }

      if (_canPlayMedia) {
        newController.play();
        if (_needsFeedAudio) {
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted && _canPlayMedia) {
              unawaited(_startAudioPlayback());
            }
          });
        }
      }
    }

    if (_needsFeedAudio && _canPlayMedia) {
      unawaited(_startAudioPlayback());
    }
  }

  @override
  void dispose() {
    widget.isVideoPlayingNotifier.removeListener(_onVideoPlayingChanged);
    widget.currentVideoIndexNotifier.removeListener(_onVideoPlayingChanged);
    widget.preloadDepthNotifier.removeListener(_onVideoPlayingChanged);
    if (_videoController != null) {
      final networkUrl = widget.data.videoUrl?.isNotEmpty == true
          ? widget.data.videoUrl!.first
          : null;
      if (networkUrl != null) {
        FeedVideoSourceCache.markPlaybackInactive(networkUrl);
      }
      GlobalVideoController.unregister(_videoController!);
      _videoController!.removeListener(_onVideoControllerUpdate);
      _videoController!.dispose();
      _videoController = null;
    }

    for (final controller in _videoControllers.values) {
      GlobalVideoController.unregister(controller);
      controller.dispose();
    }
    _videoControllers.clear();

    // Dispose audio player
    // _audioPlayer.dispose();
    _audioPlayer.stop();
    _musicRotationController?.stop();

    _mediaPageController.dispose();
    _musicRotationController?.dispose();
    _templateSlideshowTimer?.cancel();
    _videoInitRetryDebounce?.cancel();
    _stopProgressTimer();
    _videoProgressNotifier.dispose();
    _videoInitGeneration++;

    GlobalAudioController.unregister(_audioPlayer);
    _audioPlayer.dispose();

    _connectivitySub?.cancel();
    _audioPositionSub?.cancel();

    super.dispose();
  }

  /// Toggle music playback when tapping on an image card.
  Future<void> _toggleMusicPlayback() async {
    if (!_isMusicInitialized) {
      await _initializeAudio();
      return;
    }
    try {
      if (_audioPlayer.playing) {
        await _audioPlayer.pause();
        _musicRotationController?.stop();
      } else {
        await _startAudioPlayback();
      }
    } catch (e) {
      debugPrint('Error toggling music playback: $e');
    }
  }

  /// Helper method to build image widget (handles both network and asset images).
  /// [useAdaptiveFit] picks cover / fitWidth / contain from image aspect ratio.
  Widget _buildImageWidget(
    String imagePath, {
    BoxFit fit = BoxFit.cover,
    bool useAdaptiveFit = false,
    bool isTextPost = false,
  }) {
    if (useAdaptiveFit) {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _toggleMusicPlayback,
        onDoubleTap: _handleDoubleTapLike,
        child: FeedAdaptiveImage(imagePath: imagePath, isTextPost: isTextPost),
      );
    }

    Widget inner;

    if (imagePath.isEmpty) {
      inner = Container(
        color: Colors.grey[900],
        child: Center(
          child: Icon(
            Icons.image_not_supported,
            color: Colors.grey[600],
            size: 48.w,
          ),
        ),
      );
    } else {
      if (_isNetworkMediaUrl(imagePath)) {
        inner = AppCachedNetworkImage(imageUrl: imagePath, fit: fit);
      } else if (_isLocalMediaPath(imagePath)) {
        inner = Image.file(
          File(_resolveLocalMediaPath(imagePath)),
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[900],
              child: Center(
                child: Icon(
                  Icons.image_not_supported,
                  color: Colors.grey[600],
                  size: 48.w,
                ),
              ),
            );
          },
        );
      } else {
        inner = Image.asset(
          imagePath,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[900],
              child: Center(
                child: Icon(
                  Icons.image_not_supported,
                  color: Colors.grey[600],
                  size: 48.w,
                ),
              ),
            );
          },
        );
      }
    }

    // Allow tapping on image posts to toggle music playback; double-tap to like
    final content = SizedBox.expand(child: inner);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        _toggleMusicPlayback();
      },
      onDoubleTap: _handleDoubleTapLike,
      child: fit == BoxFit.contain
          ? ColoredBox(color: Colors.black, child: content)
          : content,
    );
  }

  /// Helper method to build video player widget
  ///
  /// IMPORTANT: The [GestureDetector] is placed *inside* the [LayoutBuilder]
  /// so that hit testing only happens on a render box that has already
  /// been laid out.
  Widget _buildVideoWidget() {
    if (!_isVideoInitialized || _videoController == null) {
      if (_videoInitFailed) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _retryVideoInitialization(manual: true),
          child: ColoredBox(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh, color: Colors.white, size: 40.w),
                  SizedBox(height: 8.h),
                  Text(
                    'Tap to retry',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return _buildVideoPosterLayer();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        _buildVideoPosterLayer(),
        IgnorePointer(
          ignoring: !_hasRenderedFirstFrame,
          child: AnimatedOpacity(
            opacity: _hasRenderedFirstFrame ? 1 : 0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: FeedVideoSurface(
              key: ValueKey(_videoController),
              controller: _videoController!,
              onTap: () {
                if (_videoController == null || !_isVideoInitialized) return;

                if (_videoController!.value.isPlaying) {
                  _videoController!.pause();
                  widget.isVideoPlayingNotifier.value = false;
                } else {
                  _videoController!.play();
                  widget.isVideoPlayingNotifier.value = true;
                  widget.currentVideoIndexNotifier.value = widget.cardIndex;
                }
              },
              onDoubleTap: _handleDoubleTapLike,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoPosterLayer() {
    final poster = widget.data.imageAsset;
    if (poster.isEmpty) {
      return _buildPendingUploadFallbackSurface();
    }
    if (_isLocalMediaPath(poster)) {
      return Image.file(
        File(_resolveLocalMediaPath(poster)),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildPendingUploadFallbackSurface(),
      );
    }
    return AppCachedNetworkImage(
      imageUrl: _fixMediaUrl(poster),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }

  /// Preview while upload is in progress (image or video).
  Widget _buildPendingUploadFallbackSurface() {
    if (widget.data.imageAsset.isNotEmpty &&
        _isLocalMediaPath(widget.data.imageAsset)) {
      return Image.file(
        File(_resolveLocalMediaPath(widget.data.imageAsset)),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black),
      );
    }
    return const ColoredBox(color: Colors.black);
  }

  /// Build audio post widget: uploaded color cover image (or hex fallback), mic + waveform.
  Widget _buildAudioPostWidget() {
    final bgColor = AudioPostUtils.parseBackgroundColor(widget.data.songImage);
    final coverUrl = AudioPostUtils.resolveAudioCoverImageUrl(
      imageUrls: widget.data.imageAssets,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              if (_needsFeedAudio) {
                if (_audioPlayer.playing) {
                  unawaited(_audioPlayer.pause());
                  _musicRotationController?.stop();
                  widget.isVideoPlayingNotifier.value = false;
                } else {
                  widget.isVideoPlayingNotifier.value = true;
                  widget.currentVideoIndexNotifier.value = widget.cardIndex;
                  unawaited(_startAudioPlayback());
                }
              } else if (_videoController != null) {
                if (_videoController!.value.isPlaying) {
                  _videoController!.pause();
                } else {
                  _videoController!.play();
                }
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (coverUrl != null)
                  Positioned.fill(child: _buildAudioTextOverlayLayer(coverUrl))
                else
                  ColoredBox(color: bgColor),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(24.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.mic_rounded,
                        size: 64.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(14, (index) {
                          final level = index < _audioWaveformLevels.length
                              ? _audioWaveformLevels[index]
                              : 0.2;
                          final barHeight = (level * 24).clamp(4.0, 24.0);
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index < 13 ? 4.w : 0,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 80),
                              width: 12.w,
                              height: barHeight.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(3.r),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAudioTextOverlayLayer(String url) {
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    final file = File(url);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    return const SizedBox.shrink();
  }

  bool get _showAudioPostUi =>
      widget.data.isAudioPost ||
      AudioPostUtils.isAudioPost(
        songImage: widget.data.songImage,
        postType: widget.data.postType,
        songs: widget.data.songLabelKey,
        videoUrls: widget.data.videoUrl ?? const [],
        imageUrls: widget.data.imageAssets,
      );

  /// Build content widget (video or image based on post type)
  Widget _buildContentWidget() {
    // Text posts are sent as images - show the image (cover) in the feed

    // Handle audio posts: show rounded audio icon on colored background (no thumbnail)
    if (_showAudioPostUi) {
      return _buildAudioPostWidget();
    }

    if (widget.data.isPendingUpload && !widget.data.isVideo) {
      return _buildPendingUploadFallbackSurface();
    }

    // Handle video-only posts (single video, no images)
    if (widget.data.isVideo) {
      return _buildVideoWidget();
    }

    // Handle posts with multiple media items (images and/or videos)
    if (widget.data.hasMultipleMedia) {
      return _buildMediaCarousel();
    }

    // Single image post (including text posts - they are sent as generated covers)
    return _buildImageWidget(
      widget.data.imageAsset,
      useAdaptiveFit: widget.data.isImagePost,
      isTextPost: widget.data.isTextPost,
      fit: widget.data.isTextPost ? BoxFit.fill : BoxFit.cover,
    );
  }

  /// Build a carousel video widget for a specific media index
  ///
  /// Same pattern as [_buildVideoWidget]: gesture handling happens on
  /// a laid-out child inside the [LayoutBuilder].
  Widget _buildCarouselVideoWidget(int mediaIndex, String videoUrl) {
    final controller = _videoControllers[mediaIndex];
    final isInitialized = _videoInitialized[mediaIndex] ?? false;

    if (!isInitialized || controller == null) {
      return DashboardFeedShimmer();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Get video dimensions
        final videoWidth = controller.value.size.width;
        final videoHeight = controller.value.size.height;

        if (videoWidth > 0 && videoHeight > 0) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              // Toggle play/pause on tap
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
            },
            onDoubleTap: _handleDoubleTapLike,
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.center,
              child: SizedBox(
                width: videoWidth,
                height: videoHeight,
                child: VideoPlayer(controller),
              ),
            ),
          );
        }

        // Fallback: just fill the space
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (controller.value.isPlaying) {
              controller.pause();
            } else {
              controller.play();
            }
          },
          onDoubleTap: _handleDoubleTapLike,
          child: SizedBox.expand(child: VideoPlayer(controller)),
        );
      },
    );
  }

  /// Build media carousel for posts with multiple images/videos
  Widget _buildMediaCarousel() {
    // For template posts with multiple images and an applied effect, use an
    // auto-advancing slideshow instead of a swipeable carousel.
    if (_isTemplateImagePost) {
      return _buildTemplateFadeInCarousel();
    }

    final mediaItems = widget.data.mediaItems;
    final currentMedia =
        mediaItems.isNotEmpty && _currentMediaIndex < mediaItems.length
        ? mediaItems[_currentMediaIndex]
        : null;

    return Stack(
      children: [
        // PageView for sliding media (horizontal) - use NeverScrollableScrollPhysics
        // when only 1 item so vertical scroll passes through to parent reel PageView
        PageView.builder(
          controller: _mediaPageController,
          physics: mediaItems.length <= 1
              ? const NeverScrollableScrollPhysics()
              : const PageScrollPhysics(),
          itemCount: mediaItems.length,
          onPageChanged: _onMediaPageChanged,
          itemBuilder: (context, index) {
            final media = mediaItems[index];
            return SizedBox.expand(
              child: media.isVideo
                  ? _buildCarouselVideoWidget(index, media.url)
                  : _buildImageWidget(
                      media.url,
                      useAdaptiveFit: widget.data.isImagePost,
                      isTextPost: widget.data.isTextPost,
                      fit: widget.data.isTextPost ? BoxFit.fill : BoxFit.cover,
                    ),
            );
          },
        ),
        // Media counter (e.g., "1/3") with video indicator
        Positioned(
          top: 16.h,
          right: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentMedia?.isVideo == true) ...[
                  Icon(Icons.videocam, size: 14.sp, color: Colors.white),
                  SizedBox(width: 4.w),
                ],
                Text(
                  '${_currentMediaIndex + 1}/${mediaItems.length}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Progress bar for video
        if (currentMedia?.isVideo == true)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final progressWidth =
                    constraints.maxWidth * _videoProgressNotifier.value;
                return Container(
                  height: 3.h,
                  width: double.infinity,
                  color: Colors.white.withValues(alpha: 0.3),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 3.h,
                    width: progressWidth,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// Slideshow for template image posts.
  /// All effects show each photo for 2 seconds, but use different transitions
  /// based on [effectName] to make them visually distinct.
  Widget _buildTemplateFadeInCarousel() {
    final images = widget.data.imageAssets;
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    final index = _currentMediaIndex.clamp(0, images.length - 1);
    final imageUrl = images[index];

    final effect = (widget.data.effectName ?? '').toLowerCase();
    final bool isFadeEffect = effect.contains('fade');
    final bool isSoftZoomEffect =
        effect.contains('soft') || effect.contains('zoom');
    final bool isFastCutEffect = effect.contains('fast');
    final bool isBurstEffect = effect.contains('burst');
    final bool isEpicEffect = effect.contains('epic');

    final baseImage = _buildImageWidget(
      imageUrl,
      useAdaptiveFit: widget.data.isImagePost,
      isTextPost: widget.data.isTextPost,
      fit: widget.data.isTextPost ? BoxFit.fill : BoxFit.cover,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: Builder(
            builder: (context) {
              // 1) Fade-style effects: classic cross-fade between images.
              if (isFadeEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  switchInCurve: Curves.easeIn,
                  switchOutCurve: Curves.easeOut,
                  child: KeyedSubtree(
                    key: ValueKey<String>('fade_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 2) Soft Zoom: gentle zoom in over the 2-second display time.
              if (isSoftZoomEffect) {
                return TweenAnimationBuilder<double>(
                  key: ValueKey<String>('softzoom_$imageUrl'),
                  tween: Tween<double>(begin: 0.9, end: 1.1),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeInOut,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: baseImage,
                );
              }

              // 3) Fast Cut: quick horizontal slide-in to feel snappy.
              if (isFastCutEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  transitionBuilder: (child, animation) {
                    final offsetAnimation =
                        Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        );
                    return SlideTransition(
                      position: offsetAnimation,
                      child: child,
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<String>('fast_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 4) Burst Flash: small pop + brief white flash overlay.
              if (isBurstEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, animation) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    );
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.85,
                            end: 1.0,
                          ).animate(curved),
                          child: child,
                        ),
                        FadeTransition(
                          opacity: Tween<double>(
                            begin: 0.4,
                            end: 0.0,
                          ).animate(curved),
                          child: Container(color: Colors.white),
                        ),
                      ],
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<String>('burst_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 5) Epic Cuts: slight rotation + scale for a cinematic feel.
              if (isEpicEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  transitionBuilder: (child, animation) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOut,
                    );
                    return RotationTransition(
                      turns: Tween<double>(
                        begin: -0.02,
                        end: 0.0,
                      ).animate(curved),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.9,
                          end: 1.0,
                        ).animate(curved),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<String>('epic_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 6) Default: simple hard cut between images.
              return KeyedSubtree(
                key: ValueKey<String>('cut_$imageUrl'),
                child: baseImage,
              );
            },
          ),
        ),
        Positioned(
          top: 16.h,
          right: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '${index + 1}/${images.length}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasStories = widget.stories != null && widget.stories!.isNotEmpty;
    final double storiesBandHeight = hasStories ? 100.h : 0;
    final creatorName =
        widget.localizations.translate(widget.data.creatorNameKey) ??
        widget.data.creatorNameKey;
    final creatorSubtitle =
        widget.localizations.translate(widget.data.creatorSubtitleKey) ??
        widget.data.creatorSubtitleKey;
    final songLabel =
        widget.localizations.translate(widget.data.songLabelKey) ??
        widget.data.songLabelKey;

    final socialReelProvider = context.watch<SocialReelProvider>();
    final isClearDisplay = socialReelProvider.isClearDisplayMode;
    final captionsTranslationEnabled =
        socialReelProvider.isReelCaptionsTranslationEnabled;

    String localizeReelLine(String raw) {
      if (raw.trim().isEmpty) return '';
      return widget.localizations.translate(raw) ?? raw.trim();
    }

    final reelTitleResolved = localizeReelLine(widget.data.titleKey);
    final caption = localizeReelLine(widget.data.captionKey);
    final hashtags = localizeReelLine(widget.data.hashtagKey);
    final businessTagsLine = formatBusinessTagsLine(
      widget.data.businessTagNames,
    );

    /// Bottom-left title/caption/business-tags block: only visible when toggle is ON.
    final reelTitleShown = captionsTranslationEnabled ? reelTitleResolved : '';
    final captionShown = captionsTranslationEnabled ? caption : '';
    final businessTagsShown = captionsTranslationEnabled
        ? businessTagsLine
        : '';

    // Determine if this post belongs to the current user
    final profileProvider = context.read<ProfileProvider>();
    final reelProvider = context.watch<SocialReelProvider>();
    final friendProvider = context.watch<FriendRequestProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final bool isOwnPost =
        currentUserId != null &&
        widget.data.creatorId != null &&
        widget.data.creatorId == currentUserId;

    final creatorId = widget.data.creatorId ?? '';
    final reelFollowedFromProvider =
        creatorId.isNotEmpty &&
        reelProvider.reels.any(
          (r) =>
              r.createdBy?.toString() == creatorId && r.isFollowedByMe == true,
        );
    final isCreatorFollowed =
        creatorId.isNotEmpty &&
        (widget.data.isFollowedByMe == true ||
            reelProvider.isCreatorFollowed(creatorId) ||
            reelFollowedFromProvider ||
            friendProvider.friends.any(
              (f) =>
                  f.userId.toString() == creatorId ||
                  f.userMongoId == creatorId,
            ));

    final hashtagsShown = captionsTranslationEnabled ? hashtags : '';

    final hasCaptionOrTitle =
        reelTitleShown.trim().isNotEmpty ||
        captionShown.trim().isNotEmpty ||
        hashtagsShown.trim().isNotEmpty ||
        businessTagsShown.trim().isNotEmpty;
    // final creatorChipBottom = hasCaptionOrTitle ? 120.h : 80.h;
    final creatorChipBottom = hasCaptionOrTitle ? 0.h : 0.h;

    final bool isQuickVote =
        (widget.data.challengeType?.toLowerCase() == 'quickvote');

    final bool isVsChallenge =
        (widget.data.challengeType?.toLowerCase() == 'vschallenge');
    final bool isRating =
        (widget.data.challengeType?.toLowerCase() == 'rating');
    final bool isOpinion =
        (widget.data.challengeType?.toLowerCase() == 'opinion');
    final bool isLocal = (widget.data.challengeType?.toLowerCase() == 'local');
    final bool isBusiness =
        (widget.data.challengeType?.toLowerCase() == 'business');

    return Padding(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.zero,
        child: Stack(
          children: [
            Positioned(
              top: isClearDisplay ? 0 : storiesBandHeight,
              left: 0,
              right: 0,
              bottom: creatorChipBottom,
              child: ClipRect(child: _buildContentWidget()),
            ),

            if (widget.data.isPendingUpload)
              Positioned(
                top: (isClearDisplay ? 0 : storiesBandHeight) + 12.h,
                left: 12.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 14.w,
                        height: 14.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Posting...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Clear display: only mobile icon to restore overlays
            if (isClearDisplay)
              Positioned(
                left: 0,
                right: 0,
                bottom: 48.h,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      context.read<SocialReelProvider>().setClearDisplayMode(
                        false,
                      );
                    },
                    child: Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 2,
                        ),
                        color: Colors.black.withValues(alpha: 0.3),
                      ),
                      padding: EdgeInsets.all(12.w),
                      child: Image.asset(
                        'assets/icons/social/fa7-solid_mobile.webp',
                        fit: BoxFit.contain,
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.phone_android,
                          color: Colors.white,
                          size: 28.w,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Location chip - top left (opens Google Maps on tap)
            if (!isClearDisplay && widget.data.hasLocation)
              Positioned(
                top: storiesBandHeight + 16.h,
                left: 16.w,
                child: _LocationChip(
                  label: widget.data.locationAddress!,
                  lat: widget.data.locationLat!,
                  lng: widget.data.locationLng!,
                ),
              ),

            // Emotion tag chip (if post is emotion type and has emotionTag)
            if (!isClearDisplay &&
                widget.data.isEmotion &&
                widget.data.emotionTag != null &&
                widget.data.emotionTag!.isNotEmpty)
              Positioned(
                left: 16.w,
                bottom: widget.isFirstPost ? 100.h : 170.h,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0xFFFF467E).withValues(alpha: 0.8),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Feeling ${widget.data.emotionTag!.length > 1 ? widget.data.emotionTag![0].toUpperCase() + widget.data.emotionTag!.substring(1) : widget.data.emotionTag!.toUpperCase()} ${widget.data.emotionEmoji ?? emotionTagToEmoji[widget.data.emotionTag] ?? ''}'
                        .trim(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            // Vote Overlay (if post is a vote post)
            if (!isClearDisplay && widget.data.isVote)
              Positioned(
                left: 40.w,
                bottom: widget.isFirstPost ? 150.h : 260.h,
                child: SocialVoteOverlay(
                  realPostId: widget.data.reelId ?? 0,
                  // Show the reel title as the vote question; fall back to caption/description if empty
                  question: reelTitleResolved.trim().isNotEmpty
                      ? reelTitleResolved
                      : caption,
                  options: widget.data.voteOptions ?? [],
                  voteCount:
                      widget.data.totalVote ?? widget.data.voteCount ?? 0,
                  votedByMe: widget.data.votedByMe ?? false,
                  voteExpiry: widget.data.voteExpiry,
                  myVote: widget.data.myVote,
                  voteSummary: widget.data.voteSummary,
                ),
              ),

            // -------------------- QUICK VOTE --------------------
            if (!isClearDisplay && isQuickVote)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: QuickVoteOverlay(
                  reel: widget.data,
                  onVoteTap: _openQuickVoteSheet,
                ),
              ),
            // -------------------- Vs Challenge --------------------
            if (!isClearDisplay && isVsChallenge)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: VsChallengeOverlay(
                  reel: widget.data,
                  onVoteTap: () {
                    showVsBottomSheet(context, widget.data);
                  },
                ),
              ),

            // -------------------- Rating --------------------
            if (!isClearDisplay && isRating)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 100.h,
                child: RatingOverlay(
                  reel: widget.data,
                  onStarTap: (rating) async {
                    await _submitRating(rating);
                  },
                ),
              ),

            // -------------------- Opinion --------------------
            if (!isClearDisplay && isOpinion)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 100.h,
                child: OpinionOverlay(
                  reel: widget.data,
                  onReplyTap: () {
                    _showReplyOptions();
                  },
                ),
              ),

            // -------------------- Local --------------------
            if (!isClearDisplay && isLocal)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: LocalChallengeOverlay(
                  data: widget.data,
                  // onReplyTap: () {
                  //   _showReplyOptions();
                  // },
                ),
              ),
            // -------------------- Business --------------------
            if (!isClearDisplay && isBusiness)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: BusinessChallengeOverlay(data: widget.data),
              ),

            if (!isClearDisplay && hasStories)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: storiesBandHeight,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.85),
                        Colors.black.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),

            if (!isClearDisplay && hasStories)
              Positioned(
                top: 24.h,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: _StoriesBar(
                    stories: widget.stories!,
                    allUserStories: widget.allUserStories ?? [],
                  ),
                ),
              ),
            // Black bar at bottom (above bottom nav) with profile chip + text
            if (!isClearDisplay)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Container(
                  padding: EdgeInsets.fromLTRB(12.w, 8.h, 85.w, 12.h),

                  ///Black background
                  // decoration: BoxDecoration(
                  //   color: Colors.black.withOpacity(0.75),
                  // ),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child:
                        (captionShown.trim().isNotEmpty ||
                            reelTitleShown.trim().isNotEmpty ||
                            hashtagsShown.trim().isNotEmpty ||
                            businessTagsShown.trim().isNotEmpty)
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CreatorChip(
                                avatarAsset: widget.data.creatorAvatar,
                                creatorName: creatorName,
                                creatorSubtitle: creatorSubtitle,
                                followLabel:
                                    widget.localizations.translate(
                                      'dashboardFollow',
                                    ) ??
                                    'Follow',
                                creatorId: widget.data.creatorId,
                                creatorMongoId: widget.data.creatorMongoId,
                                createdAt: widget.data.createdAt,
                                initialFollowed: isCreatorFollowed,
                                reelId: widget.data.reelId,
                                isCompact: true,
                                followButtonKey: widget.isFirstPost
                                    ? widget.followButtonKey
                                    : null,
                                onTap: () {
                                  widget.isVideoPlayingNotifier.value = false;
                                  widget.currentVideoIndexNotifier.value = -1;
                                  unawaited(
                                    GlobalFeedPlayback.suspendHomeFeed(),
                                  );
                                  context.push(
                                    AppRoutes.socialUserProfile,
                                    extra: {
                                      'userId': widget.data.creatorId ?? '',
                                      'creatorId': widget.data.creatorId,
                                      'userName': creatorName,
                                      'userAvatar': widget.data.creatorAvatar,
                                      'userBio': creatorSubtitle,
                                      'isFollowed': isCreatorFollowed,
                                      'isOwnProfile': isOwnPost,
                                    },
                                  );
                                },
                              ),
                              SizedBox(height: 6.h),
                              Builder(
                                builder: (context) {
                                  final titleText = reelTitleShown;
                                  final captionText = captionShown;
                                  final businessTagsText = businessTagsShown;
                                  final hashtagsText = hashtagsShown;
                                  final textStyle = AppTypography.bodyMedium
                                      .copyWith(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        height: 1.4,
                                      );
                                  final titleStyle = AppTypography.bodyMedium
                                      .copyWith(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      );
                                  final maxWidth = 1.sw - 16.w - 85.w - 24.w;
                                  final titleOverflows =
                                      reelTitleShown.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          titleText,
                                          titleStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final captionOverflows =
                                      captionText.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          captionText,
                                          textStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final businessTagsOverflows =
                                      businessTagsText.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          businessTagsText,
                                          textStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final hashtagsOverflows =
                                      hashtagsText.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          hashtagsText,
                                          textStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final hasOverflow =
                                      titleOverflows ||
                                      captionOverflows ||
                                      businessTagsOverflows ||
                                      hashtagsOverflows;

                                  return GestureDetector(
                                    onTap: hasOverflow
                                        ? () {
                                            setState(
                                              () => _isExpanded = !_isExpanded,
                                            );
                                          }
                                        : null,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        /// COMBINED TEXT
                                        _buildExpandableText(
                                          title: titleText,
                                          caption: captionText,
                                          businessTags: businessTagsText,
                                          hashtags: hashtagsText,
                                          isExpanded: _isExpanded,
                                          styleTitle: titleStyle,
                                          styleCaption: textStyle,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        : _CreatorChip(
                            avatarAsset: widget.data.creatorAvatar,
                            creatorName: creatorName,
                            creatorSubtitle: creatorSubtitle,
                            followLabel:
                                widget.localizations.translate(
                                  'dashboardFollow',
                                ) ??
                                'Follow',
                            creatorId: widget.data.creatorId,
                            creatorMongoId: widget.data.creatorMongoId,
                            createdAt: widget.data.createdAt,
                            initialFollowed: isCreatorFollowed,
                            reelId: widget.data.reelId,
                            isCompact: true,
                            followButtonKey: widget.isFirstPost
                                ? widget.followButtonKey
                                : null,
                            onTap: () {
                              widget.isVideoPlayingNotifier.value = false;
                              widget.currentVideoIndexNotifier.value = -1;
                              unawaited(GlobalFeedPlayback.suspendHomeFeed());
                              context.push(
                                AppRoutes.socialUserProfile,
                                extra: {
                                  'userId': widget.data.creatorId ?? '',
                                  'creatorId': widget.data.creatorId,
                                  'userName': creatorName,
                                  'userAvatar': widget.data.creatorAvatar,
                                  'userBio': creatorSubtitle,
                                  'isFollowed': isCreatorFollowed,
                                  'isOwnProfile': isOwnPost,
                                },
                              );
                            },
                          ),
                  ),
                ),
              ),
            // Backdrop to close emoji picker when tapping outside
            if (!isClearDisplay && _isEmojiPickerOpen)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isEmojiPickerOpen = false;
                    });
                  },
                  behavior: HitTestBehavior.translucent,
                  child: Container(color: Colors.transparent),
                ),
              ),

            // Seek bar and time labels - video posts only
            if (!isClearDisplay && widget.data.isVideo) ...[
              _buildSeekBar(),
              _buildTimeLabels(),
            ],
            // Centered play icon - video and audio posts (same pause/feed state as video)
            if (!isClearDisplay && (widget.data.isVideo || _showAudioPostUi))
              ValueListenableBuilder(
                valueListenable: widget.isVideoPlayingNotifier,
                builder: (_, __, ___) {
                  return ValueListenableBuilder(
                    valueListenable: widget.currentVideoIndexNotifier,
                    builder: (_, __, ___) {
                      final isCurrent =
                          widget.currentVideoIndexNotifier.value ==
                          widget.cardIndex;
                      final showIcon =
                          !widget.isVideoPlayingNotifier.value || !isCurrent;

                      return IgnorePointer(
                        ignoring: true,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: showIcon ? 1 : 0,
                          child: Center(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.4),
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(14),
                              child: const Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 45,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

            // Emoji Picker Bottom Sheet
            if (!isClearDisplay && _isEmojiPickerOpen)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: EmojiPickerWidget(
                  onEmojiSelected: (emoji) {
                    setState(() {
                      _isEmojiPickerOpen = false;
                      _showHeartAnimation = true;
                    });
                  },
                  onSoundToggle: () {
                    _toggleSound();
                  },
                  isSoundEnabled: _isSoundEnabled,
                ),
              ),
            // Heart Animation Overlay
            if (!isClearDisplay && _showHeartAnimation)
              Positioned.fill(
                child: HeartAnimationWidget(
                  onComplete: () {
                    setState(() {
                      _showHeartAnimation = false;
                    });
                  },
                ),
              ),
            // Double-tap heart overlay (large 120.w heart, fade in 200ms, fade out 400ms)
            if (!isClearDisplay && _showDoubleTapHeartOverlay)
              Positioned.fill(
                child: _DoubleTapHeartOverlay(
                  onComplete: () {
                    setState(() {
                      _showDoubleTapHeartOverlay = false;
                    });
                  },
                ),
              ),
            // First-run coach-mark anchor: hints that the feed scrolls
            // vertically for more content. Kept mounted (just invisible)
            // once shown rather than removed from the tree - the coach
            // mark package re-resolves this GlobalKey on every rebuild
            // while it's still the active/pending target, and unmounting
            // it out from under a still-animating step throws and silently
            // ends the whole tour.
            if (!isClearDisplay && widget.isFirstPost)
              Positioned(
                left: 0,
                right: 0,
                top: 0.46.sh,
                child: Center(
                  child: Visibility(
                    visible: widget.showScrollHint,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: KeyedSubtree(
                      key: widget.scrollHintKey,
                      child: const _ScrollHintIndicator(),
                    ),
                  ),
                ),
              ),
            // Action rail (like, comment, share, etc.) - stick to bottom, compact
            if (!isClearDisplay)
              Positioned(
                right: 12.w,
                bottom: 20.h,
                child: _ActionRail(
                  data: widget.data,
                  numberFormat: widget.numberFormat,
                  musicRotation: _musicRotationController,
                  isLiked: _isLiked,
                  currentLikes: _currentLikes,
                  currentComments: _currentComments,
                  currentShares: _currentShares,
                  currentSaves: _currentSaves,
                  currentRemix: _currentRemix,
                  isSaved: _isSaved,
                  isReposted: _isReposted, // ✅ IMPORTANT
                  onRemakeTap: () {
                    setState(() {
                      _isEmojiPickerOpen = false;
                    });
                    context.push(
                      AppRoutes.socialRemakeStyle,
                      extra: <String, dynamic>{
                        'reelId': widget.data.reelId,
                        'videoUrl': widget.data.videoUrl,
                        'imageAsset': widget.data.imageAsset,
                        'creatorId': widget.data.creatorId,
                      },
                    );
                  },
                  onLikeTap: _handleLikeTap,
                  onSaveTap: () async {
                    if (widget.data.reelId == null) {
                      return;
                    }

                    final reelProvider = Provider.of<SocialReelProvider>(
                      context,
                      listen: false,
                    );

                    final previousSaves = _currentSaves ?? widget.data.saves;
                    final wasSaved = _isSaved;

                    setState(() {
                      _isSaved = !wasSaved;
                      final current = _currentSaves ?? widget.data.saves;
                      final newCount = _isSaved ? current + 1 : current - 1;
                      _currentSaves = newCount < 0 ? 0 : newCount;
                    });
                    _notifyEngagementChanged();

                    final success = await reelProvider.saveOrUnsaveUserPost(
                      realPostId: widget.data.reelId!,
                    );

                    if (success && mounted) {
                      final profileProvider = Provider.of<ProfileProvider>(
                        context,
                        listen: false,
                      );
                      final currentUserId = profileProvider.userProfile?.userId;
                      reelProvider.updateReelSaveStatus(
                        widget.data.reelId!,
                        _isSaved,
                        currentUserId: currentUserId,
                      );
                    } else if (!success && mounted) {
                      setState(() {
                        _isSaved = wasSaved;
                        _currentSaves = previousSaves;
                      });
                      _notifyEngagementChanged();
                    }
                  },
                  onShareTap: () async {
                    final shouldResume = _shouldResumeAfterOverlay;
                    final title = reelTitleResolved.trim();
                    final String shareText;
                    if (widget.data.reelId != null) {
                      shareText = AppConstants.buildReelShareText(
                        widget.data.reelId!,
                        title: title.isNotEmpty ? title : null,
                      );
                    } else if (widget.data.imageAssets.isNotEmpty) {
                      shareText = widget.data.imageAssets.first;
                    } else if (widget.data.videoUrl != null &&
                        widget.data.videoUrl!.isNotEmpty) {
                      shareText = widget.data.videoUrl!.first;
                    } else {
                      shareText = 'Check out this reel';
                    }
                    await ShareReelBottomSheet.show(
                      context,
                      shareText: shareText,
                      realPostId: widget.data.reelId,
                      thumbnailUrl: widget.data.imageAsset.isNotEmpty
                          ? widget.data.imageAsset
                          : null,
                      title: title.isNotEmpty ? title : 'Social Post',
                    );
                    await _resumePlaybackAfterOverlay(shouldResume);
                  },
                  onCommentTap: () async {
                    final shouldResume = _shouldResumeAfterOverlay;
                    final resumeAfterComments =
                        await showModalBottomSheet<bool>(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(36.r),
                            ),
                          ),
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (bottomSheetContext) =>
                              SocialCommentsBottomSheet(
                                realPostId: widget.data.reelId,
                                onCommentAdded: () {
                                  if (!mounted) return;
                                  setState(() {
                                    _currentComments =
                                        (_currentComments ??
                                            widget.data.comments) +
                                        1;
                                  });
                                  _notifyEngagementChanged();
                                  final reelId = widget.data.reelId;
                                  if (reelId != null) {
                                    context
                                        .read<SocialReelProvider>()
                                        .incrementReelCommentCount(reelId);
                                  }
                                },
                              ),
                        );
                    if (resumeAfterComments != false) {
                      await _resumePlaybackAfterOverlay(shouldResume);
                    }
                  },
                  onMoreTap: _showMoreOptionsSheet,
                  onMusicTap:
                      ((widget.data.trackId != null &&
                              widget.data.trackId!.isNotEmpty) ||
                          songLabel.trim().isNotEmpty)
                      ? () {
                          GlobalAudioController.stopAll();

                          final song = Song(
                            title: songLabel,
                            albumArtPath: widget.data.songImage ?? '',
                            albumArtOverlayPath: '',
                            albumArtUrl: widget.data.songImage,
                            trackId: widget.data.trackId,
                            streamUrl: widget.data.trackId != null
                                ? AudiusService.instance.getStreamUrl(
                                    widget.data.trackId!,
                                  )
                                : null,
                          );
                          context.push(
                            AppRoutes.socialCreate,
                            extra: {'selectedSong': song},
                          );
                        }
                      : null,
                  onRemixTap: () async {
                    if (_isReposted) return; // ✅ already reposted

                    if (widget.data.reelId != null) {
                      final profileProvider = context.read<ProfileProvider>();
                      final currentUserId = profileProvider.userProfile?.userId
                          .toString();

                      if (currentUserId != null &&
                          widget.data.creatorId != null &&
                          widget.data.creatorId == currentUserId) {
                        return;
                      }

                      final reelProvider = Provider.of<SocialReelProvider>(
                        context,
                        listen: false,
                      );

                      Reel? originalReel;

                      try {
                        originalReel = reelProvider.reels.firstWhere(
                          (reel) => reel.realPostId == widget.data.reelId,
                        );
                      } catch (e) {
                        return; // ❌ no toast (as per requirement)
                      }

                      final previousRemix = _currentRemix ?? widget.data.remix;

                      // ✅ 1. Instant UI update (icon + count)
                      setState(() {
                        _isReposted = true;
                        _currentRemix = previousRemix + 1;
                        _showRepostOverlay = true;
                      });

                      Future.delayed(const Duration(seconds: 1), () {
                        if (mounted) {
                          setState(() {
                            _showRepostOverlay = false;
                          });
                        }
                      });

                      try {
                        // ✅ Background API call (no UI block)
                        await reelProvider.createReShareReel(
                          sharePostId: originalReel.id,
                          title: originalReel.title,
                          description: originalReel.description,
                          image: const [],
                          emoji: originalReel.emoji,
                          videoUrl: originalReel.videoUrl.isNotEmpty
                              ? originalReel.videoUrl
                              : [],
                          coverImage: '',
                          status: originalReel.status,
                          reelType: originalReel.reelType,
                          shoppingDealsItemId: null,
                          trackId: originalReel.trackId,
                          tagged: null,
                          songs: originalReel.songs,
                          hashtag: originalReel.hashtag,
                          caption: originalReel.caption,
                        );
                      } catch (_) {
                        if (!mounted) return;
                        setState(() {
                          _isReposted = false;
                          _currentRemix = previousRemix;
                        });
                      }
                    }
                  },
                ),
              ),
            if (_showRepostOverlay)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _showRepostOverlay ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.repeat,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "Reposted",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableText({
    required String title,
    required String caption,
    required String businessTags,
    required String hashtags,
    required bool isExpanded,
    required TextStyle styleTitle,
    required TextStyle styleCaption,
  }) {
    const int maxChars = 25;

    final bool hasTitle = title.trim().isNotEmpty;
    final bool hasCaption = caption.trim().isNotEmpty;
    final bool hasBusinessTags = businessTags.trim().isNotEmpty;
    final bool hasHashtags = hashtags.trim().isNotEmpty;

    if (!hasTitle && !hasCaption && !hasBusinessTags && !hasHashtags) {
      return const SizedBox();
    }

    final bodyParts = <String>[
      if (hasCaption) caption.trim(),
      if (hasBusinessTags) businessTags.trim(),
      if (hasHashtags) hashtags.trim(),
    ];
    final String fullText = [
      if (hasTitle) title.trim(),
      ...bodyParts,
    ].join('\n');

    final bool isLong = fullText.length > maxChars;

    final String collapsedTitle = hasTitle
        ? (title.length > maxChars ? title.substring(0, maxChars) : title)
        : '';

    String expandedBody = '';
    if (hasCaption) {
      expandedBody += '${caption.trim()}${bodyParts.length > 1 ? '\n' : ''}';
    }
    if (hasBusinessTags) {
      expandedBody += '${businessTags.trim()}${hasHashtags ? '\n' : ''}';
    }
    if (hasHashtags) {
      expandedBody += hashtags.trim();
    }

    final bool showBusinessTagsCollapsed = hasBusinessTags && !isExpanded;
    final bool showHashtagsCollapsed =
        hasHashtags && !isExpanded && !hasCaption;

    return RichText(
      text: TextSpan(
        children: [
          if (hasTitle)
            TextSpan(
              text: isExpanded || !isLong
                  ? '${title.trim()}${bodyParts.isNotEmpty ? '\n' : ''}'
                  : collapsedTitle,
              style: styleTitle,
            ),
          if (isExpanded && expandedBody.isNotEmpty)
            TextSpan(text: expandedBody, style: styleCaption),
          if (showBusinessTagsCollapsed)
            TextSpan(
              text:
                  '${hasTitle && !isExpanded ? '\n' : ''}'
                  '${businessTags.trim()}'
                  '${showHashtagsCollapsed ? '\n' : ''}',
              style: styleCaption,
            ),
          if (showHashtagsCollapsed)
            TextSpan(text: hashtags.trim(), style: styleCaption),
          if (isLong && !isExpanded) const TextSpan(text: '... '),
          if (isLong)
            TextSpan(
              text: isExpanded ? 'Show less' : 'See more',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}
