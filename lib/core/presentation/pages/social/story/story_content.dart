import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/story_model.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:video_player/video_player.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class StoryContent extends StatefulWidget {
  const StoryContent({
    super.key,
    required this.story,
    this.onVideoInitialized,
    this.onVideoComplete,
    this.onMediaLoaded,
    this.isPaused = false,
  });

  final StoryModel story;
  final void Function(Duration duration)? onVideoInitialized;
  final VoidCallback? onVideoComplete;
  final VoidCallback? onMediaLoaded;
  final bool isPaused;

  @override
  State<StoryContent> createState() => _StoryContentState();
}

class _StoryContentState extends State<StoryContent> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _hasCalledComplete = false;

  @override
  void initState() {
    super.initState();
    _initializeMedia();
  }

  @override
  void didUpdateWidget(StoryContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    debugPrint(
      '_StoryContent.didUpdateWidget: isPaused=${widget.isPaused}, _isVideoInitialized=$_isVideoInitialized',
    );

    // Handle pause/resume
    if (widget.isPaused != oldWidget.isPaused && _videoController != null) {
      debugPrint('_StoryContent.didUpdateWidget: Pause state changed');
      if (widget.isPaused) {
        _videoController!.pause();
      } else {
        _videoController!.play();
      }
    }

    // Ensure video is muted if music is present
    if (_videoController != null && _isVideoInitialized) {
      if (widget.story.trackId != null && widget.story.trackId!.isNotEmpty) {
        _videoController!.setVolume(0.0);
      }
      // Ensure video is playing if it should be (audio session changes from music might pause it)
      final isPlaying = _videoController!.value.isPlaying;
      debugPrint(
        '_StoryContent.didUpdateWidget: Video isPlaying=$isPlaying, isPaused=${widget.isPaused}',
      );
      if (!widget.isPaused && !isPlaying) {
        debugPrint('_StoryContent.didUpdateWidget: Starting video playback');
        _videoController!.play();
      }
    }

    // Handle story change
    if (widget.story.id != oldWidget.story.id) {
      debugPrint(
        '_StoryContent.didUpdateWidget: Story changed, reinitializing',
      );
      _disposeVideo();
      _hasCalledComplete = false;
      _initializeMedia();
    }
  }

  void _initializeMedia() {
    if (_showAsAudioStory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onMediaLoaded?.call();
      });
      return;
    }
    if (widget.story.hasVideo && widget.story.videoUrl != null) {
      _initializeVideo();
    } else if (widget.story.displayImage.isNotEmpty) {
      // Image-only story — timer starts when image loads in build.
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onMediaLoaded?.call();
      });
    }
  }

  Future<void> _initializeVideo() async {
    final videoUrl = widget.story.videoUrl;
    if (videoUrl == null) return;

    // Check if music is present - if so, use mixWithOthers to prevent audio focus conflicts
    final hasMusic =
        widget.story.trackId != null && widget.story.trackId!.isNotEmpty;
    debugPrint(
      '_StoryContent: Initializing video: $videoUrl, hasMusic=$hasMusic',
    );

    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(UrlUtil.fixDigitalOceanUrl(videoUrl)),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: hasMusic),
    );

    try {
      await _videoController!.initialize();

      if (!mounted) return;

      setState(() {
        _isVideoInitialized = true;
      });

      // Notify parent about video duration
      final duration = _videoController!.value.duration;
      debugPrint('_StoryContent: Video initialized, duration: $duration');
      widget.onVideoInitialized?.call(duration);

      // Mute video audio if music is present
      if (hasMusic) {
        _videoController!.setVolume(0.0);
      }

      // Notify that media is loaded
      widget.onMediaLoaded?.call();

      // Add listener for video completion
      _videoController!.addListener(_onVideoProgress);

      // Start playing if not paused
      // With mixWithOthers, video won't be paused by audio focus changes
      debugPrint(
        '_StoryContent: isPaused=${widget.isPaused}, hasMusic=$hasMusic',
      );
      if (!widget.isPaused) {
        _videoController!.play();
      }
    } catch (e) {
      debugPrint('_StoryContent: Error initializing video: $e');
      // Notify that media loading is complete (even on error) so timer can start
      if (mounted) {
        widget.onMediaLoaded?.call();
      }
    }
  }

  void _onVideoProgress() {
    if (_videoController == null || _hasCalledComplete) return;

    final position = _videoController!.value.position;
    final duration = _videoController!.value.duration;

    // Check if video has finished - but don't auto-advance since we use 5-second timer for all stories
    if (position >= duration && duration.inMilliseconds > 0) {
      _hasCalledComplete = true;
      debugPrint(
        '_StoryContent: Video completed, but letting 5-second timer control story progression',
      );
      // widget.onVideoComplete?.call(); // Commented out to let timer control progression
    }
  }

  void _disposeVideo() {
    _videoController?.removeListener(_onVideoProgress);
    _videoController?.dispose();
    _videoController = null;
    _isVideoInitialized = false;
  }

  @override
  void deactivate() {
    _videoController?.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    _disposeVideo();
    super.dispose();
  }

  bool get _showAsAudioStory =>
      widget.story.isAudioStory ||
      AudioPostUtils.isAudioPost(
        songImage: widget.story.songImage,
        postType: widget.story.postType,
        songs: widget.story.songs,
        videoUrls: widget.story.videoUrls,
        imageUrls: widget.story.images,
      ) ||
      (widget.story.audioPlaybackUrl != null && !widget.story.hasVideo);

  @override
  Widget build(BuildContext context) {
    if (_showAsAudioStory) {
      return _buildAudioStoryContent();
    }

    // Check if this is a video story
    if (widget.story.hasVideo && widget.story.videoUrl != null) {
      return _buildVideoContent();
    }

    // Otherwise show image
    return _buildImageContent();
  }

  Widget _buildAudioStoryContent() {
    final bgColor = AudioPostUtils.parseBackgroundColor(widget.story.songImage);
    final textOverlayUrl = widget.story.images.isNotEmpty
        ? widget.story.images.first
        : null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onMediaLoaded?.call();
    });

    return Container(
      color: bgColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (textOverlayUrl != null && textOverlayUrl.isNotEmpty)
            Image.network(
              textOverlayUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(24.w),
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
                    final heights = [
                      12.0,
                      18.0,
                      10.0,
                      22.0,
                      14.0,
                      20.0,
                      16.0,
                      24.0,
                      12.0,
                      18.0,
                      10.0,
                      20.0,
                      14.0,
                      16.0,
                    ];
                    return Padding(
                      padding: EdgeInsets.only(right: index < 13 ? 4.w : 0),
                      child: Container(
                        width: 12.w,
                        height: heights[index].h,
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
    );
  }

  Widget _buildVideoContent() {
    if (!_isVideoInitialized || _videoController == null) {
      return Container(
        color: Colors.black,
        child: const Center(child: ThemedLoader(useLightColor: true)),
      );
    }

    return Container(
      color: Colors.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
      ),
    );
  }

  Widget _buildImageContent() {
    final imageUrl = widget.story.displayImage;

    if (imageUrl.isEmpty) {
      if (_showAsAudioStory) {
        return _buildAudioStoryContent();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onMediaLoaded?.call();
      });
      return Container(
        color: Colors.grey[900],
        child: Center(
          child: Icon(
            Icons.image_not_supported,
            color: Colors.grey[600],
            size: 64.w,
          ),
        ),
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          // Image loaded - notify parent
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onMediaLoaded?.call();
          });
          return child;
        }
        return Container(
          color: Colors.grey[900],
          child: const Center(child: ThemedLoader(useLightColor: true)),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        if (_showAsAudioStory || widget.story.audioPlaybackUrl != null) {
          return _buildAudioStoryContent();
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onMediaLoaded?.call();
        });
        return Container(
          color: Colors.grey[900],
          child: Center(
            child: Icon(
              Icons.error_outline,
              color: Colors.grey[600],
              size: 64.w,
            ),
          ),
        );
      },
    );
  }
}
