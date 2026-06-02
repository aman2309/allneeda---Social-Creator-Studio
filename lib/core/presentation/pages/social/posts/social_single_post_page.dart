import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_comments_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_more_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/heart_animation_widget.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/services/audius_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart'
    show Song;
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/social_vote_overlay.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/live_gift_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/share_reel_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';

/// Builds caption with hashtag appended when present.
String _buildCaptionWithHashtag(String base, String? hashtag) {
  if (hashtag == null || hashtag.isEmpty) return base;
  return base.trim().isEmpty ? hashtag : '$base $hashtag';
}

/// Page to display a single post in detail
class SocialSinglePostPage extends StatefulWidget {
  const SocialSinglePostPage({
    super.key,
    required this.postId,
    this.initialReel,
  });

  final int postId;
  /// When provided (e.g. from profile scroll), use directly without loading.
  final Reel? initialReel;

  @override
  State<SocialSinglePostPage> createState() => _SocialSinglePostPageState();
}

class _SocialSinglePostPageState extends State<SocialSinglePostPage> {
  bool _isGiftDropdownOpen = false;
  bool _isEmojiPickerOpen = false;
  bool _showHeartAnimation = false;
  bool _isCaptionExpanded = false;
  bool _isSoundEnabled = true;
  bool _isLiked = false;
  bool _isSaved = false;
  int? _currentLikes;
  int? _currentComments;
  int? _currentSaves;
  Reel? _post;
  double _videoProgress = 0.0;

  // Video players for carousel (key = media index)
  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, bool> _videoInitialized = {};

  // Legacy single video controller (for video-only posts without carousel)
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  /// Waveform bar levels for audio posts (14 bars, 0–1)
  List<double> _audioWaveformLevels = List.filled(14, 0.2);

  // Media carousel for multiple images/videos
  final PageController _mediaPageController = PageController();
  int _currentMediaIndex = 0;

  // Music playback
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudiusService _audiusService = AudiusService.instance;
  bool _isMusicInitialized = false;

  // Helper to determine if post has video
  bool get _isVideo =>
      _post?.postType == 'Video' || (_post?.videoUrl.isNotEmpty ?? false);

  bool get _isAudioPost =>
      _post?.songImage != null &&
      _post!.songImage!.startsWith('#') &&
      _post!.songImage!.length >= 7;

  // Helper to get media items
  List<_MediaItem> get _mediaItems {
    if (_post == null) return [];

    final items = <_MediaItem>[];

    // Add images
    for (final img in _post!.image) {
      if (img.isNotEmpty) {
        items.add(_MediaItem(url: img, isVideo: false));
      }
    }

    // Add videos
    for (final video in _post!.videoUrl) {
      if (video.isNotEmpty) {
        items.add(_MediaItem(url: video, isVideo: true));
      }
    }

    return items;
  }

  bool get _hasMultipleMedia => _mediaItems.length > 1;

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

  // Convert Reel to _FeedItemData format
  _FeedItemData? get _feedData {
    if (_post == null) return null;

    return _FeedItemData(
      imageAssets: _post!.image.isNotEmpty
          ? _post!.image
          : (_post!.coverImage.isNotEmpty ? [_post!.coverImage] : []),
      creatorAvatar: _post!.senderLogo ?? '',
      creatorNameKey: _post!.senderName ?? '',
      creatorSubtitleKey: _post!.senderBio ?? '',
      overlayWordKey: _post!.emoji,
      captionKey: _buildCaptionWithHashtag(
        _post!.caption ?? _post!.description,
        _post!.hashtag,
      ),
      productLabelKey: '',
      songLabelKey: _post!.songs ?? '',
      likes: _currentLikes ?? _post!.totalLike ?? 0,
      shares: _post!.totalShare ?? 0,
      comments: _currentComments ?? _post!.totalComment ?? 0,
      gifts: _post!.totalGifts ?? 0,
      saves: _currentSaves ?? _post!.totalSaves ?? 0,
      remix: _post!.totalRemix ?? 0,
      reelId: _post!.realPostId,
      videoUrl: _post!.videoUrl.isNotEmpty ? _post!.videoUrl : null,
      creatorId: _post!.createdBy?.toString(),
      trackId: _post!.trackId,
      songImage: _post!.songImage,
      createdAt: _post!.createdAt,
      reShare: _post!.reShare,
      roseCount: _post!.roseCount,
      diamondCount: _post!.diamondCount,
      voteEnabled: _post!.voteEnabled,
      voteOptions: _post!.voteOptions,
      voteExpiry: _post!.voteExpiry,
      voteCount: _post!.voteCount,
      votedByMe: _post!.votedByMe,
      totalVote: _post!.totalVote,
      contentType: _post!.contentType,
      myVote: _post!.myVote,
      voteSummary: _post!.voteSummary,
      allowComments: _post!.allowComments ?? true,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  Future<void> _loadPost() async {
    if (widget.initialReel != null) {
      if (mounted) {
        setState(() {
          _post = widget.initialReel;
        });
        if (_post != null) {
          _currentLikes = _post!.totalLike ?? 0;
          _currentComments = _post!.totalComment ?? 0;
          _currentSaves = _post!.totalSaves ?? 0;
          final profileProvider = context.read<ProfileProvider>();
          final currentUserId = profileProvider.userProfile?.userId;
          _isSaved = currentUserId != null &&
              (_post!.savedUser?.contains(currentUserId) ?? false);
          _initializeVideos();
          _initializeMusic();
        }
      }
      return;
    }

    final reelProvider = context.read<SocialReelProvider>();
    await reelProvider.loadReelById(widget.postId);

    if (mounted) {
      setState(() {
        _post = reelProvider.singleReel;
        if (_post != null) {
          _currentLikes = _post!.totalLike ?? 0;
          _currentComments = _post!.totalComment ?? 0;
          _currentSaves = _post!.totalSaves ?? 0;
          final profileProvider = context.read<ProfileProvider>();
          final currentUserId = profileProvider.userProfile?.userId;
          _isSaved = currentUserId != null &&
              (_post!.savedUser?.contains(currentUserId) ?? false);
          _initializeVideos();
          _initializeMusic();
        }
      });
    }
  }

  Future<void> _initializeMusic() async {
    if (_post == null || _post!.trackId == null || _post!.trackId!.isEmpty) {
      return;
    }

    try {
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

      final streamUrl = _audiusService.getStreamUrl(_post!.trackId!);
      await _audioPlayer.setUrl(streamUrl);
      _audioPlayer.setLoopMode(LoopMode.one);
      _isMusicInitialized = true;

      if (_isSoundEnabled) {
        await _audioPlayer.play();
      }
    } catch (e) {
      debugPrint('Error initializing music: $e');
      _isMusicInitialized = false;
    }
  }

  Future<void> _initializeVideos() async {
    if (_post == null) return;

    final mediaItems = _mediaItems;

    if (_isVideo && mediaItems.length == 1 && mediaItems.first.isVideo) {
      // Single video post
      final videoUrl = mediaItems.first.url;
      final hasMusic = _post!.trackId != null && _post!.trackId!.isNotEmpty;

      try {
        _videoController =
            VideoPlayerController.networkUrl(
                Uri.parse(videoUrl),
                videoPlayerOptions: VideoPlayerOptions(mixWithOthers: hasMusic),
              )
              ..initialize().then((_) {
                if (mounted) {
                  setState(() {
                    _isVideoInitialized = true;
                  });
                  _videoController!.setLooping(true);

                  if (hasMusic || !_isSoundEnabled) {
                    _videoController!.setVolume(0.0);
                  } else {
                    _videoController!.setVolume(1.0);
                  }

                  if (_isSoundEnabled) {
                    _videoController!.play();
                  }

                  _videoController!.addListener(_onVideoProgress);
                }
              });
      } catch (e) {
        debugPrint('Error initializing video: $e');
      }
    } else if (_hasMultipleMedia) {
      // Multiple media items - initialize video controllers for videos
      for (int i = 0; i < mediaItems.length; i++) {
        if (mediaItems[i].isVideo) {
          try {
            final controller = VideoPlayerController.networkUrl(
              Uri.parse(mediaItems[i].url),
              videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
            );

            await controller.initialize();
            controller.setLooping(true);
            controller.setVolume(0.0); // Always mute for carousel

            if (mounted) {
              _videoControllers[i] = controller;
              _videoInitialized[i] = true;

              // Play first video if it's the current one
              if (i == _currentMediaIndex && _isSoundEnabled) {
                controller.play();
              }

              controller.addListener(() => _onCarouselVideoProgress(i));
            }
          } catch (e) {
            debugPrint('Error initializing video at index $i: $e');
          }
        }
      }
    }
  }

  void _toggleSound() {
    setState(() {
      _isSoundEnabled = !_isSoundEnabled;
    });

    if (_videoController != null && _isVideoInitialized) {
      final hasMusic = _post?.trackId != null && _post!.trackId!.isNotEmpty;
      if (hasMusic) {
        _videoController!.setVolume(0.0);
      } else {
        _videoController!.setVolume(_isSoundEnabled ? 1.0 : 0.0);
      }
    }

    for (final entry in _videoControllers.entries) {
      final hasMusic = _post?.trackId != null && _post!.trackId!.isNotEmpty;
      if (hasMusic) {
        entry.value.setVolume(0.0);
      } else {
        entry.value.setVolume(_isSoundEnabled ? 1.0 : 0.0);
      }
    }

    if (_isMusicInitialized) {
      if (_isSoundEnabled) {
        _audioPlayer.play();
      } else {
        _audioPlayer.pause();
      }
    }
  }

  void _onVideoProgress() {
    if (_videoController?.value.isInitialized ?? false) {
      final duration = _videoController!.value.duration;
      final position = _videoController!.value.position;
      if (duration.inMilliseconds > 0) {
        final progress = position.inMilliseconds / duration.inMilliseconds;
        if (mounted && progress != _videoProgress) {
          setState(() {
            _videoProgress = progress;
            if (_isAudioPost) {
              for (int i = 0; i < 14; i++) {
                _audioWaveformLevels[i] = (0.3 +
                        0.5 *
                            (0.5 +
                                0.5 *
                                    math.sin(2 *
                                            math.pi *
                                            position.inMilliseconds /
                                            600 +
                                        i * 0.5)))
                    .clamp(0.1, 1.0);
              }
            }
          });
        }
      }
    }
  }

  void _onCarouselVideoProgress(int index) {
    final controller = _videoControllers[index];
    if (controller != null &&
        controller.value.isInitialized &&
        _currentMediaIndex == index) {
      final duration = controller.value.duration;
      final position = controller.value.position;
      if (duration.inMilliseconds > 0) {
        final progress = position.inMilliseconds / duration.inMilliseconds;
        if (mounted && progress != _videoProgress) {
          setState(() {
            _videoProgress = progress;
          });
        }
      }
    }
  }

  void _onMediaPageChanged(int index) {
    final oldIndex = _currentMediaIndex;
    setState(() {
      _currentMediaIndex = index;
    });

    // Pause video at old index
    final oldController = _videoControllers[oldIndex];
    if (oldController != null && (_videoInitialized[oldIndex] ?? false)) {
      oldController.pause();
    }

    // Play video at new index if conditions are met
    final newController = _videoControllers[index];
    if (newController != null && (_videoInitialized[index] ?? false)) {
      final hasMusic = _post?.trackId != null && _post!.trackId!.isNotEmpty;
      if (hasMusic || !_isSoundEnabled) {
        newController.setVolume(0.0);
      } else {
        newController.setVolume(_isSoundEnabled ? 1.0 : 0.0);
      }

      if (_isSoundEnabled) {
        newController.play();
      }

      // Ensure music continues playing after video starts
      if (_isMusicInitialized &&
          _post?.trackId != null &&
          _post!.trackId!.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && _isMusicInitialized) {
            _audioPlayer.play();
          }
        });
      }
    }

    // Ensure music continues playing when switching media (if music is present)
    if (_isMusicInitialized &&
        _post?.trackId != null &&
        _post!.trackId!.isNotEmpty) {
      if (_isSoundEnabled) {
        _audioPlayer.play();
      }
    }
  }

  Future<void> _handleLike() async {
    final reelProvider = context.read<SocialReelProvider>();

    // If already liked, unlike it
    if (_isLiked) {
      reelProvider.unlikeReel(realPostId: widget.postId).then((success) {
        if (success && mounted) {
          setState(() {
            _isLiked = false;
            _currentLikes = (_currentLikes ?? (_post?.totalLike ?? 0)) - 1;
            _isEmojiPickerOpen = false;
            _isGiftDropdownOpen = false;
          });
        }
      });
    } else {
      // Like the reel - show heart animation
      setState(() => _showHeartAnimation = true);
      reelProvider.likeReel(realPostId: widget.postId, status: true).then((
        realPostLikeId,
      ) {
        if (realPostLikeId != null && mounted) {
          setState(() {
            _isLiked = true;
            _currentLikes = (_currentLikes ?? (_post?.totalLike ?? 0)) + 1;
            _isEmojiPickerOpen = false;
            _isGiftDropdownOpen = false;
          });
        }
      });
    }
  }

  Future<void> _handleComment() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SocialCommentsBottomSheet(
        realPostId: widget.postId,
        onCommentAdded: () {
          setState(() {
            _currentComments = (_currentComments ?? 0) + 1;
          });
        },
      ),
    );
  }

  Future<void> _handleShare() async {
    if (_post == null) return;

    final shareText = AppConstants.buildReelShareText(
      widget.postId,
      title: _post!.title.isNotEmpty ? _post!.title : null,
    );
    final title = _post!.title.isNotEmpty ? _post!.title : 'Social Post';
    final coverImage = _post!.coverImage.isNotEmpty
        ? _post!.coverImage
        : (_post!.image.isNotEmpty ? _post!.image.first : null);

    await ShareReelBottomSheet.show(
      context,
      shareText: shareText,
      realPostId: widget.postId,
      thumbnailUrl: coverImage,
      title: title,
    );
  }

  Future<void> _handleSave() async {
    final reelProvider = context.read<SocialReelProvider>();
    final wasSaved = _isSaved;
    final prevSaves = _currentSaves ?? 0;
    setState(() {
      _isSaved = !wasSaved;
      _currentSaves = wasSaved ? prevSaves - 1 : prevSaves + 1;
      if (_currentSaves! < 0) _currentSaves = 0;
    });
    final success = await reelProvider.saveOrUnsaveUserPost(
      realPostId: widget.postId,
    );
    if (!success && mounted) {
      setState(() {
        _isSaved = wasSaved;
        _currentSaves = prevSaves;
      });
    }
  }

  Widget _buildImageWidget(String imagePath) {
    if (imagePath.isEmpty) {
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
    }

    final isNetworkImage =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');

    if (isNetworkImage) {
      // return AppCachedNetworkImage(imageUrl: imagePath, fit: BoxFit.contain);
      return AppCachedNetworkImage(imageUrl: imagePath, fit: BoxFit.fill);
    } else {
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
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

  Widget _buildVideoWidget() {
    if (!_isVideoInitialized || _videoController == null) {
      return Container(
        color: Colors.black,
        // child: const Center(
        //   child: ThemedLoader(useLightColor: true),
        // ),
        child: const DashboardFeedShimmer(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final videoWidth = _videoController!.value.size.width;
        final videoHeight = _videoController!.value.size.height;

        if (videoWidth > 0 && videoHeight > 0) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              if (_videoController!.value.isPlaying) {
                _videoController!.pause();
              } else {
                _videoController!.play();
              }
            },
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.center,
              child: SizedBox(
                width: videoWidth,
                height: videoHeight,
                child: VideoPlayer(_videoController!),
              ),
            ),
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (_videoController!.value.isPlaying) {
              _videoController!.pause();
            } else {
              _videoController!.play();
            }
          },
          child: SizedBox.expand(child: VideoPlayer(_videoController!)),
        );
      },
    );
  }

  Widget _buildAudioPostWidget() {
    final bgColor = _parseHexColor(_post?.songImage) ?? Colors.grey.shade800;

    return Stack(
      children: [
        if (_isVideoInitialized && _videoController != null)
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0,
                child: _buildVideoWidget(),
              ),
            ),
          ),
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              if (_videoController != null) {
                if (_videoController!.value.isPlaying) {
                  _videoController!.pause();
                  setState(() {
                    _audioWaveformLevels = List.filled(14, 0.2);
                  });
                } else {
                  _videoController!.play();
                }
              }
            },
            child: Container(
              color: bgColor,
              child: Column(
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
                      children: List.generate(
                        14,
                        (index) {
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
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color? _parseHexColor(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return null;
    }
  }

  Widget _buildCarouselVideoWidget(int mediaIndex, String videoUrl) {
    final controller = _videoControllers[mediaIndex];
    final isInitialized = _videoInitialized[mediaIndex] ?? false;

    if (!isInitialized || controller == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: ThemedLoader(useLightColor: true),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final videoWidth = controller.value.size.width;
        final videoHeight = controller.value.size.height;

        if (videoWidth > 0 && videoHeight > 0) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
            },
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.center,
              child: SizedBox(
                width: videoWidth,
                height: videoHeight,
                child: VideoPlayer(controller),
              ),
            ),
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (controller.value.isPlaying) {
              controller.pause();
            } else {
              controller.play();
            }
          },
          child: SizedBox.expand(child: VideoPlayer(controller)),
        );
      },
    );
  }

  Widget _buildMediaCarousel() {
    final mediaItems = _mediaItems;
    final currentMedia = _currentMediaIndex < mediaItems.length
        ? mediaItems[_currentMediaIndex]
        : null;

    return Stack(
      children: [
        PageView.builder(
          controller: _mediaPageController,
          itemCount: mediaItems.length,
          onPageChanged: _onMediaPageChanged,
          itemBuilder: (context, index) {
            final media = mediaItems[index];
            if (media.isVideo) {
              return _buildCarouselVideoWidget(index, media.url);
            } else {
              return _buildImageWidget(media.url);
            }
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
                final progressWidth = constraints.maxWidth * _videoProgress;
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

  Widget _buildContentWidget() {
    if (_isVideo && !_hasMultipleMedia) {
      if (_isAudioPost) {
        return _buildAudioPostWidget();
      }
      return _buildVideoWidget();
    }

    if (_hasMultipleMedia) {
      return _buildMediaCarousel();
    }

    // Single image post
    if (_post == null) return const SizedBox.shrink();
    final imageUrl = _post!.image.isNotEmpty
        ? _post!.image.first
        : _post!.coverImage;
    return _buildImageWidget(imageUrl);
  }

  /// Check if mute/unmute button should be shown
  /// Show for any video including original sound (no added music)
  bool _shouldShowMuteButton() {
    if (_post == null) return false;

    // Single video post (no images) - includes original sound
    if (_isVideo && !_hasMultipleMedia) {
      return true;
    }

    // Multiple media items - show when current media is a video
    if (_hasMultipleMedia) {
      final mediaItems = _mediaItems;
      if (mediaItems.isNotEmpty && _currentMediaIndex < mediaItems.length) {
        return mediaItems[_currentMediaIndex].isVideo;
      }
    }

    return false;
  }

  @override
  void deactivate() {
    // Stop audio/video when navigating away (e.g. push user profile, comments)
    _audioPlayer.stop();
    _videoController?.pause();
    for (final c in _videoControllers.values) {
      c.pause();
    }
    super.deactivate();
  }

  @override
  void dispose() {
    _videoController?.removeListener(_onVideoProgress);
    _videoController?.dispose();

    for (final controller in _videoControllers.values) {
      controller.dispose();
    }
    _videoControllers.clear();

    _audioPlayer.dispose();
    _mediaPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final numberFormat = NumberFormat.compact();
    final reelProvider = context.watch<SocialReelProvider>();

    // Show loading state (full screen like dashboard, back overlay)
    if (reelProvider.isLoadingSingleReel || _post == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          top: false,
          bottom: false,

          child: Stack(
            children: [
              // const Center(
              //   child: ThemedLoader(useLightColor: true),
              // ),
              const DashboardFeedShimmer(), // ✅ FIXED

              Positioned(
                top: MediaQuery.of(context).padding.top + 8.h,
                left: 16.w,
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Show error state
    if (reelProvider.singleReelError != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 48.sp),
              SizedBox(height: 16.h),
              Text(
                reelProvider.singleReelError?.message ?? 'Failed to load post',
                style: AppTypography.bodyMedium.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              ElevatedButton(onPressed: _loadPost, child: const Text('Retry')),
            ],
          ),
        ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10.h,
              left: 16.w,
              child: GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_feedData == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // const Center(
            //   child: ThemedLoader(useLightColor: true),
            // ),
            const DashboardFeedShimmer(), // ✅ FIXED

            Positioned(
              top: MediaQuery.of(context).padding.top + 8.h,
              left: 16.w,
              child: GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final creatorName = _post?.senderName ?? '';
    final creatorSubtitle = _post?.senderBio ?? '';
    final caption = _buildCaptionWithHashtag(
      _post?.caption ?? _post?.description ?? '',
      _post?.hashtag,
    );
    final songLabel = _post?.songs ?? '';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
              // Main content
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildContentWidget(),
              ),

              // Vote Overlay (if post is a vote post) - same position as dashboard
              if (_post != null &&
                  (_post!.voteEnabled == true || _post!.contentType == 'Vote'))
                Positioned(
                  left: 40.w,
                  bottom: 260.h,
                  child: SocialVoteOverlay(
                    realPostId: _post!.realPostId ?? 0,
                    question: _post!.title,
                    options: _post!.voteOptions ?? [],
                    voteCount: _post!.totalVote ?? _post!.voteCount ?? 0,
                    votedByMe: _post!.votedByMe ?? false,
                    voteExpiry: _post!.voteExpiry,
                    myVote: _post!.myVote,
                    voteSummary: _post!.voteSummary,
                  ),
                ),

              // Back button overlay (dashboard-style, no AppBar)
              Positioned(
                top: MediaQuery.of(context).padding.top + 15.h,
                left: 10.w,
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
              // Backdrop to close dropdowns/pickers when tapping outside
              if (_isGiftDropdownOpen || _isEmojiPickerOpen)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isGiftDropdownOpen = false;
                        _isEmojiPickerOpen = false;
                      });
                    },
                    behavior: HitTestBehavior.translucent,
                    child: Container(color: Colors.transparent),
                  ),
                ),

              // Gift Options Dropdown
              if (_isGiftDropdownOpen)
                Positioned(
                  right: 82.w,
                  bottom: 190.h,
                  child: Material(
                    color: Colors.transparent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rose Gift Option
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isGiftDropdownOpen = false;
                            });
                            final reelProvider =
                                Provider.of<SocialReelProvider>(
                                  context,
                                  listen: false,
                                );
                            reelProvider
                                .giveReelRoseCountLike(
                                  realPostId: widget.postId,
                                )
                                .then((success) {
                                  if (success && mounted) {
                                    debugPrint('Rose gift sent successfully');
                                  }
                                });
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38.w,
                                height: 41.h,
                                padding: EdgeInsets.symmetric(horizontal: 0.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.23),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Center(
                                  child: Text(
                                    '🌹',
                                    style: TextStyle(
                                      fontSize: 24.sp,
                                      color: Colors.white,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                numberFormat.format(_feedData!.roseCount ?? 0),
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 10.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 5.h),
                        // Diamond Gift Option
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isGiftDropdownOpen = false;
                            });
                            final reelProvider =
                                Provider.of<SocialReelProvider>(
                                  context,
                                  listen: false,
                                );
                            reelProvider
                                .giveReelDiamondCountLike(
                                  realPostId: widget.postId,
                                )
                                .then((success) {
                                  if (success && mounted) {
                                    debugPrint(
                                      'Diamond gift sent successfully',
                                    );
                                  }
                                });
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38.w,
                                height: 41.h,
                                padding: EdgeInsets.symmetric(horizontal: 0.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.23),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Center(
                                  child: Text(
                                    '💎',
                                    style: TextStyle(
                                      fontSize: 24.sp,
                                      color: Colors.white,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                numberFormat.format(
                                  _feedData!.diamondCount ?? 0,
                                ),
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 10.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Action rail (right side buttons) - same position as dashboard reel
              Positioned(
                right: 10.w,
                bottom: 100.h,
                child: _ActionRail(
                  data: _feedData!,
                  numberFormat: numberFormat,
                  isLiked: _isLiked,
                  isSaved: _isSaved,
                  currentLikes: _currentLikes,
                  currentComments: _currentComments,
                  currentSaves: _currentSaves,
                  onSaveTap: _handleSave,
                  onGiftTap: () {
                    setState(() {
                      _isGiftDropdownOpen = false;
                      _isEmojiPickerOpen = false;
                    });
                    final reelId = _post?.realPostId ?? widget.postId;
                    final profileProvider = context.read<ProfileProvider>();
                    final balance = profileProvider.userProfile?.virtualCoin ?? 0;
                    LiveGiftBottomSheet.show(
                      context,
                      reelId: reelId,
                      userBalance: balance,
                      onGiftSent: (gift) {
                        if (!context.mounted) return;
                        LiveGiftBottomSheet.showGiftSentOverlay(context, gift);
                        final reelProvider = Provider.of<SocialReelProvider>(
                          context,
                          listen: false,
                        );
                        reelProvider.incrementReelGiftCount(reelId);
                      },
                    );
                  },
                  onLikeTap: _handleLike,
                  onShareTap: _handleShare,
                  onRemixTap: () async {
                    if (_post != null) {
                      // Do not allow reshare on own posts
                      final profileProvider = context.read<ProfileProvider>();
                      final currentUserId = profileProvider.userProfile?.userId
                          .toString();
                      final postCreatorId = _post!.createdBy?.toString();
                      if (currentUserId != null &&
                          postCreatorId != null &&
                          currentUserId == postCreatorId) {
                        return;
                      }

                      final reelProvider = Provider.of<SocialReelProvider>(
                        context,
                        listen: false,
                      );
                      await reelProvider.createReShareReel(
                        sharePostId: _post!.id,
                        title: _post!.title,
                        description: _post!.description,
                        image: const [], // Reshare: no extra thumbnail, only video and text
                        emoji: _post!.emoji,
                        videoUrl: _post!.videoUrl.isNotEmpty
                            ? _post!.videoUrl
                            : [],
                        coverImage: '', // Reshare: no cover/thumbnail
                        status: _post!.status,
                        reelType: _post!.reelType,
                        shoppingDealsItemId: null,
                        trackId: _post!.trackId,
                        tagged: null,
                        songs: _post!.songs,
                        hashtag: _post!.hashtag,
                        caption: _post!.caption,
                      );
                    }
                  },
                  onCommentTap: _handleComment,
                  onMusicTap:
                      (_feedData!.trackId != null &&
                              _feedData!.trackId!.isNotEmpty)
                          ? () {
                              final song = Song(
                                title: songLabel.isNotEmpty
                                    ? songLabel
                                    : (_feedData!.songLabelKey),
                                albumArtPath: _feedData!.songImage ?? '',
                                albumArtOverlayPath: '',
                                albumArtUrl: _feedData!.songImage,
                                trackId: _feedData!.trackId,
                                streamUrl: _feedData!.trackId != null
                                    ? AudiusService.instance
                                        .getStreamUrl(_feedData!.trackId!)
                                    : null,
                              );
                              context.push(
                                AppRoutes.socialCreate,
                                extra: {'selectedSong': song},
                              );
                            }
                          : null,
                ),
              ),

              // Bottom bar with creator chip + caption (dashboard-style layout)
              Positioned(
                left: 0,
                right: 10,
                bottom: 90,
                child: Container(
                  padding: EdgeInsets.fromLTRB(10.w, 12.h, 85.w, 16.h),
                  // decoration: BoxDecoration(
                  //   color: Colors.black.withOpacity(0.75),
                  // ),

                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Builder(
                      builder: (context) {
                        final reelProvider =
                            context.watch<SocialReelProvider>();
                        final friendProvider =
                            context.watch<FriendRequestProvider>();
                        final creatorId = _feedData!.creatorId;
                        final initialFollowed = _post?.isFollowedByMe == true ||
                            (creatorId != null &&
                                creatorId.isNotEmpty &&
                                (reelProvider.isCreatorFollowed(creatorId) ||
                                    friendProvider.friends.any((f) =>
                                        f.userId.toString() == creatorId ||
                                        f.userMongoId == creatorId)));
                        final titleText = _post?.title ?? '';
                        final hasCaption = caption.trim().isNotEmpty ||
                            titleText.trim().isNotEmpty;
                        final maxWidth = 1.sw - 16.w - 85.w - 24.w;
                        final titleOverflows = titleText.trim().isNotEmpty &&
                            _doesTextOverflow(
                              context,
                              titleText,
                              AppTypography.bodyMedium.copyWith(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1.4,
                              ),
                              maxWidth,
                              2,
                            );
                        final captionOverflows = caption.trim().isNotEmpty &&
                            _doesTextOverflow(
                              context,
                              caption,
                              AppTypography.bodyMedium.copyWith(
                                fontSize: 13.sp,
                                color: Colors.white,
                                height: 1.4,
                              ),
                              maxWidth,
                              2,
                            );
                        final hasOverflow = titleOverflows || captionOverflows;

                        return hasCaption
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _CreatorChip(
                                    avatarAsset: _feedData!.creatorAvatar,
                                    creatorName: creatorName,
                                    creatorSubtitle: creatorSubtitle,
                                    followLabel: localizations.translate(
                                          'dashboardFollow',
                                        ) ??
                                        'Follow',
                                    creatorId: creatorId,
                                    createdAt: _feedData!.createdAt,
                                    initialFollowed: initialFollowed,
                                    onTap: () {
                                      final cId =
                                          _post?.createdBy?.toString() ?? '';
                                      final profileProvider =
                                          context.read<ProfileProvider>();
                                      final isOwnProfile = cId.isNotEmpty &&
                                          profileProvider.userProfile?.userId
                                                  .toString() ==
                                              cId;
                                      context.push(
                                        AppRoutes.socialUserProfile,
                                        extra: {
                                          'userId': cId,
                                          'creatorId': cId,
                                          'userName': creatorName,
                                          'userAvatar': _feedData!.creatorAvatar,
                                          'userBio': creatorSubtitle,
                                          'isFollowed': initialFollowed,
                                          'isOwnProfile': isOwnProfile,
                                        },
                                      );
                                    },
                                  ),
                                  SizedBox(height: 8.h),
                                  // GestureDetector(
                                  //   onTap: hasOverflow
                                  //       ? () {
                                  //           setState(() {
                                  //             _isCaptionExpanded =
                                  //                 !_isCaptionExpanded;
                                  //           });
                                  //         }
                                  //       : null,
                                  //   child: Column(
                                  //     mainAxisSize: MainAxisSize.min,
                                  //     crossAxisAlignment:
                                  //         CrossAxisAlignment.start,
                                  //     children: [
                                  //       if (titleText.trim().isNotEmpty)
                                  //         Padding(
                                  //           padding: const EdgeInsets.only(left: 8.0),
                                  //           child: Text(
                                  //             titleText,
                                  //             style: AppTypography.bodyMedium
                                  //                 .copyWith(
                                  //               fontSize: 13.sp,
                                  //               color: Colors.white,
                                  //               fontWeight: FontWeight.w600,
                                  //               height: 1.4,
                                  //             ),
                                  //             maxLines:
                                  //                 _isCaptionExpanded ? null : 2,
                                  //             overflow: _isCaptionExpanded
                                  //                 ? null
                                  //                 : TextOverflow.ellipsis,
                                  //           ),
                                  //         ),
                                  //       if (titleText.trim().isNotEmpty &&
                                  //           caption.trim().isNotEmpty)
                                  //         SizedBox(height: 4.h),
                                  //       if (caption.trim().isNotEmpty)
                                  //         Text(
                                  //           caption,
                                  //           style: AppTypography.bodyMedium
                                  //               .copyWith(
                                  //             fontSize: 13.sp,
                                  //             color: Colors.white,
                                  //             height: 1.4,
                                  //           ),
                                  //           maxLines:
                                  //               _isCaptionExpanded ? null : 2,
                                  //           overflow: _isCaptionExpanded
                                  //               ? null
                                  //               : TextOverflow.ellipsis,
                                  //         ),
                                  //       if (hasOverflow && !_isCaptionExpanded)
                                  //         Padding(
                                  //           padding: EdgeInsets.only(top: 4.h),
                                  //           child: Text(
                                  //             localizations.translate(
                                  //                   'dashboardShowMore',
                                  //                 ) ??
                                  //                 'show more',
                                  //             style: AppTypography.bodySmall
                                  //                 .copyWith(
                                  //               fontSize: 12.sp,
                                  //               color: Colors.white
                                  //                   .withOpacity(0.9),
                                  //               fontWeight: FontWeight.w500,
                                  //             ),
                                  //           ),
                                  //         ),
                                  //     ],
                                  //   ),
                                  // ),
                                  GestureDetector(
                                    onTap: () {
                                      final fullText = "${titleText.trim()} ${caption.trim()}".trim();

                                      if (fullText.length > 25) {
                                        setState(() {
                                          _isCaptionExpanded = !_isCaptionExpanded;
                                        });
                                      }
                                    },
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Builder(
                                        //   builder: (context) {
                                        //     const int maxChars = 25;
                                        //
                                        //     final fullText =
                                        //     "${titleText.trim()} ${caption.trim()}".trim();
                                        //
                                        //     final isLong = fullText.length > maxChars;
                                        //
                                        //     final displayText = _isCaptionExpanded || !isLong
                                        //         ? fullText
                                        //         : fullText.substring(0, maxChars);
                                        //
                                        //     return RichText(
                                        //       text: TextSpan(
                                        //         style: AppTypography.bodyMedium.copyWith(
                                        //           fontSize: 13.sp,
                                        //           color: Colors.white,
                                        //           height: 1.4,
                                        //         ),
                                        //         children: [
                                        //           /// 🔥 TITLE STYLE (bold)
                                        //           if (titleText.trim().isNotEmpty)
                                        //             TextSpan(
                                        //               text: _isCaptionExpanded || !isLong
                                        //                   ? "${titleText.trim()} "
                                        //                   : (displayText.startsWith(titleText.trim())
                                        //                   ? "${titleText.trim()} "
                                        //                   : ""),
                                        //               style: AppTypography.bodyMedium.copyWith(
                                        //                 fontSize: 13.sp,
                                        //                 color: Colors.white,
                                        //                 fontWeight: FontWeight.w600,
                                        //               ),
                                        //             ),
                                        //
                                        //           /// 🔥 CAPTION TEXT
                                        //           TextSpan(
                                        //             text: _isCaptionExpanded || !isLong
                                        //                 ? caption.trim()
                                        //                 : displayText.replaceFirst(titleText.trim(), ''),
                                        //           ),
                                        //
                                        //           /// 🔥 SEE MORE / LESS
                                        //           if (isLong && !_isCaptionExpanded)
                                        //             const TextSpan(text: '... '),
                                        //
                                        //           if (isLong)
                                        //             TextSpan(
                                        //               text: _isCaptionExpanded
                                        //                   ? ' see less'
                                        //                   : ' see more',
                                        //               style: TextStyle(
                                        //                 fontSize: 12.sp,
                                        //                 color: Colors.white.withOpacity(0.9),
                                        //                 fontWeight: FontWeight.w500,
                                        //               ),
                                        //             ),
                                        //         ],
                                        //       ),
                                        //     );
                                        //   },
                                        // ),
                                        Builder(
                                          builder: (context) {
                                            const int maxChars = 25;

                                            final hasTitle = titleText.trim().isNotEmpty;
                                            final hasCaption = caption.trim().isNotEmpty;

                                            final fullText =
                                            "${titleText.trim()} ${caption.trim()}".trim();

                                            final isLong = fullText.length > maxChars;

                                            /// 👉 COLLAPSED → ONLY TITLE
                                            final collapsedText = hasTitle
                                                ? (titleText.length > maxChars
                                                ? titleText.substring(0, maxChars)
                                                : titleText)
                                                : "";

                                            return GestureDetector(
                                              onTap: isLong
                                                  ? () {
                                                setState(() {
                                                  _isCaptionExpanded = !_isCaptionExpanded;
                                                });
                                              }
                                                  : null,
                                              child: RichText(
                                                text: TextSpan(
                                                  style: AppTypography.bodyMedium.copyWith(
                                                    fontSize: 13.sp,
                                                    color: Colors.white,
                                                    height: 1.4,
                                                  ),
                                                  children: [
                                                    /// 🔥 TITLE (ALWAYS)
                                                    if (hasTitle)
                                                      TextSpan(
                                                        text: _isCaptionExpanded || !isLong
                                                            ? "${titleText.trim()}${hasCaption ? '\n' : ''}"
                                                            : collapsedText,
                                                        style: AppTypography.bodyMedium.copyWith(
                                                          fontSize: 13.sp,
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),

                                                    /// 🔥 CAPTION (ONLY WHEN EXPANDED)
                                                    if (_isCaptionExpanded && hasCaption)
                                                      TextSpan(
                                                        text: caption.trim(),
                                                      ),

                                                    /// 🔥 SEE MORE / LESS
                                                    if (isLong && !_isCaptionExpanded)
                                                      const TextSpan(text: '... '),

                                                    if (isLong)
                                                      TextSpan(
                                                        text: _isCaptionExpanded ? ' see less' : ' see more',
                                                        style: TextStyle(
                                                          fontSize: 12.sp,
                                                          color: Colors.white.withOpacity(0.9),
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              )
                            : _CreatorChip(
                                avatarAsset: _feedData!.creatorAvatar,
                                creatorName: creatorName,
                                creatorSubtitle: creatorSubtitle,
                                followLabel: localizations.translate(
                                      'dashboardFollow',
                                    ) ??
                                    'Follow',
                                creatorId: creatorId,
                                createdAt: _feedData!.createdAt,
                                initialFollowed: initialFollowed,
                                onTap: () {
                                  final cId =
                                      _post?.createdBy?.toString() ?? '';
                                  final profileProvider =
                                      context.read<ProfileProvider>();
                                  final isOwnProfile = cId.isNotEmpty &&
                                      profileProvider.userProfile?.userId
                                              .toString() ==
                                          cId;
                                  context.push(
                                    AppRoutes.socialUserProfile,
                                    extra: {
                                      'userId': cId,
                                      'creatorId': cId,
                                      'userName': creatorName,
                                      'userAvatar': _feedData!.creatorAvatar,
                                      'userBio': creatorSubtitle,
                                      'isFollowed': initialFollowed,
                                      'isOwnProfile': isOwnProfile,
                                    },
                                  );
                                },
                              );
                      },
                    ),
                  ),
                ),
              ),

              // Mute/Unmute button - same position as dashboard reel
              if (_shouldShowMuteButton())
                Positioned(
                  left: 16.w,
                  bottom: 120.h,
                  child: GestureDetector(
                    onTap: _toggleSound,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isSoundEnabled ? Icons.volume_up : Icons.volume_off,
                        color: Colors.white,
                        size: 18.w,
                      ),
                    ),
                  ),
                ),

              // Progress bar at bottom - only show for video posts
              if (_isVideo)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final progressWidth =
                          constraints.maxWidth * _videoProgress;
                      return Container(
                        width: double.infinity,
                        height: 2.h,
                        decoration: const BoxDecoration(
                          color: Color(0xFFD9D9D9),
                        ),
                        child: Stack(
                          children: [
                            // Progress indicator with gradient
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 100),
                              width: progressWidth,
                              height: 2.h,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(
                                      0xFFFF467E,
                                    ), // AppColors.dashboardPink
                                    Color(
                                      0xFFFF9557,
                                    ), // AppColors.dashboardOrange
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

          // ✅ Bottom Comment Input (Instagram style - opens bottomsheet)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.75),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                child: GestureDetector(
                  onTap: _handleComment, // ✅ SAME FUNCTION (NO CHANGE)
                  child: Container(
                    height: 45.h,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          color: Colors.white.withOpacity(0.7),
                          size: 18.sp,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            "Add a comment...",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

              // Heart animation overlay
              if (_showHeartAnimation)
                Center(
                  child: HeartAnimationWidget(
                    onComplete: () {
                      setState(() {
                        _showHeartAnimation = false;
                      });
                    },
                  ),
                ),
        ],
      ),
    );
  }
}

/// Helper class for media items
class _MediaItem {
  _MediaItem({required this.url, required this.isVideo});

  final String url;
  final bool isVideo;
}

/// Helper class for feed item data (matches DashboardPage structure)
class _FeedItemData {
  const _FeedItemData({
    required this.imageAssets,
    required this.creatorAvatar,
    required this.creatorNameKey,
    required this.creatorSubtitleKey,
    required this.overlayWordKey,
    required this.captionKey,
    required this.productLabelKey,
    required this.songLabelKey,
    required this.likes,
    required this.shares,
    required this.comments,
    required this.gifts,
    required this.saves,
    this.remix = 0,
    this.reelId,
    this.videoUrl,
    this.creatorId,
    this.trackId,
    this.songImage,
    this.createdAt,
    this.reShare,
    this.roseCount,
    this.diamondCount,
    this.voteEnabled,
    this.voteOptions,
    this.voteExpiry,
    this.voteCount,
    this.votedByMe,
    this.totalVote,
    this.contentType,
    this.myVote,
    this.voteSummary,
    this.allowComments = true,
  });

  final List<String> imageAssets;
  String get imageAsset => imageAssets.isNotEmpty ? imageAssets.first : '';
  bool get hasMultipleImages => imageAssets.length > 1;
  final String creatorAvatar;
  final String creatorNameKey;
  final int? reelId;
  final String? creatorId;
  final String creatorSubtitleKey;
  final String overlayWordKey;
  final String captionKey;
  final String productLabelKey;
  final String songLabelKey;
  final int likes;
  final int shares;
  final int comments;
  final int gifts;
  final int saves;
  final int remix;
  final List<String>? videoUrl;
  final String? trackId;
  final String? songImage;
  final DateTime? createdAt;
  final int? reShare;
  final int? roseCount;
  final int? diamondCount;
  final bool? voteEnabled;
  final List<String>? voteOptions;
  final String? voteExpiry;
  final int? voteCount;
  final bool? votedByMe;
  final int? totalVote;
  final String? contentType;
  final String? myVote;
  final Map<String, int>? voteSummary;

  final bool allowComments;

  bool get isVideo =>
      videoUrl != null && videoUrl!.isNotEmpty && imageAssets.isEmpty;

  List<_MediaItem> get mediaItems {
    final List<_MediaItem> items = [];
    for (final imageUrl in imageAssets) {
      items.add(_MediaItem(url: imageUrl, isVideo: false));
    }
    if (videoUrl != null) {
      for (final videoUrlItem in videoUrl!) {
        items.add(_MediaItem(url: videoUrlItem, isVideo: true));
      }
    }
    return items;
  }

  bool get hasMultipleMedia => mediaItems.length > 1;
  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;
}

/// Creator chip widget (matches DashboardPage)
class _CreatorChip extends StatefulWidget {
  const _CreatorChip({
    required this.avatarAsset,
    required this.creatorName,
    required this.creatorSubtitle,
    required this.followLabel,
    this.creatorId,
    this.createdAt,
    this.initialFollowed = false,
    this.onTap,
  });

  final String avatarAsset;
  final String creatorName;
  final String creatorSubtitle;
  final String followLabel;
  final String? creatorId;
  final DateTime? createdAt;
  final bool initialFollowed;
  final VoidCallback? onTap;

  @override
  State<_CreatorChip> createState() => _CreatorChipState();
}

class _CreatorChipState extends State<_CreatorChip> {
  late bool _isFollowed;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isFollowed = widget.initialFollowed;
  }

  @override
  void didUpdateWidget(covariant _CreatorChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFollowed != widget.initialFollowed) {
      _isFollowed = widget.initialFollowed;
    }
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final isOwnPost =
        currentUserId != null &&
        widget.creatorId != null &&
        widget.creatorId == currentUserId;

    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: widget.avatarAsset.isEmpty
                      ? Container(
                          width: 36.w,
                          height: 36.w,
                          color: Colors.grey[800],
                          child: Icon(
                            Icons.person,
                            color: Colors.grey[400],
                            size: 20.w,
                          ),
                        )
                      : (widget.avatarAsset.startsWith('http://') ||
                            widget.avatarAsset.startsWith('https://'))
                      ? AppCachedNetworkImage(
                          imageUrl: widget.avatarAsset,
                          width: 36.w,
                          height: 36.w,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(999),
                        )
                      : Image.asset(
                          widget.avatarAsset,
                          width: 36.w,
                          height: 36.w,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 36.w,
                              height: 36.w,
                              color: Colors.grey[800],
                              child: Icon(
                                Icons.person,
                                color: Colors.grey[400],
                                size: 20.w,
                              ),
                            );
                          },
                        ),
                ),
                SizedBox(width: 10.w),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.creatorName,
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 15.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!isOwnPost) ...[
                        SizedBox(height: 2.h),
                        if (widget.createdAt != null)
                          Text(
                            _formatTimeAgo(widget.createdAt!),
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 11.sp,
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w400,
                            ),
                          )
                        else
                          Text(
                            widget.creatorSubtitle,
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 11.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ],
                  ),
                ),
                if (!isOwnPost && !_isFollowed) ...[
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () async {
                            if (widget.creatorId != null &&
                                widget.creatorId!.isNotEmpty) {
                              setState(() {
                                _isLoading = true;
                              });

                              final friendRequestProvider =
                                  Provider.of<FriendRequestProvider>(
                                    context,
                                    listen: false,
                                  );
                              final success = await friendRequestProvider
                                  .sendRequest(widget.creatorId!);

                              if (mounted) {
                                setState(() {
                                  _isLoading = false;
                                  if (success) {
                                    _isFollowed = true;
                                  }
                                });

                                if (success &&
                                    widget.creatorId != null &&
                                    widget.creatorId!.isNotEmpty) {
                                  context
                                      .read<SocialReelProvider>()
                                      .updateCreatorFollowed(
                                          widget.creatorId!, true);
                                }

                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Friend request sent successfully',
                                      ),
                                      backgroundColor: Colors.green,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Failed to send friend request',
                                      ),
                                      backgroundColor: Colors.red,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              }
                            }
                          },
                    child: Container(
                      height: 36.h,
                      constraints: BoxConstraints(minWidth: 90.w),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      // decoration: BoxDecoration(
                      //   borderRadius: BorderRadius.circular(20.r),
                      //   color: _isFollowed
                      //       ? Colors.grey.withOpacity(0.5)
                      //       : null,
                      //   // gradient: _isFollowed
                      //   //     ? null
                      //   //     : const LinearGradient(
                      //   //         colors: [
                      //   //           AppColors.brandRed,
                      //   //           AppColors.dashboardPink,
                      //   //         ],
                      //   //       ),
                      // ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        color: _isFollowed
                            ? Colors.grey.withOpacity(0.4)
                            : Colors.white.withOpacity(0.15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: _isLoading
                          ? SizedBox(
                              width: 16.w,
                              height: 16.w,
                              child: ThemedLoader(useLightColor: true, strokeWidth: 2),
                            )
                          : Text(
                              _isFollowed
                                  ? (AppLocalizations.of(
                                          context,
                                        )?.translate('dashboardFollowing') ??
                                        'Following')
                                  : widget.followLabel,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Action rail widget (matches DashboardPage vertical rail exactly)
class _ActionRail extends StatelessWidget {
  const _ActionRail({
    required this.data,
    required this.numberFormat,
    this.onGiftTap,
    this.onSaveTap,
    this.onLikeTap,
    this.onShareTap,
    this.onRemixTap,
    this.onCommentTap,
    this.onMusicTap,
    this.isLiked = false,
    this.isSaved = false,
    this.currentLikes,
    this.currentComments,
    this.currentSaves,
  });

  final _FeedItemData data;
  final NumberFormat numberFormat;
  final VoidCallback? onGiftTap;
  final VoidCallback? onSaveTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onRemixTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onMusicTap;
  final bool isLiked;
  final bool isSaved;
  final int? currentLikes;
  final int? currentComments;
  final int? currentSaves;

  static Color? _parseHexColor(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final bool isOwnPost =
        currentUserId != null &&
        data.creatorId != null &&
        data.creatorId == currentUserId;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isOwnPost)
          GestureDetector(
            onTap: onRemixTap,
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(3.w),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: SvgPicture.asset(
                      'assets/icons/social/dashboard_remix_frame.svg',
                      width: 32.w,
                      height: 32.w,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  numberFormat.format(data.remix),
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        SizedBox(height: 4.h),
        _SideActionButton(
          iconAsset: 'assets/icons/social/like.svg',
          filledIconPath:
              'assets/icons/social/live_stream_heart_filled_icon.svg',
          label: numberFormat.format(currentLikes ?? data.likes),
          onTap: onLikeTap ?? () {},
          isLiked: isLiked,
          iconSize: 32.w,
          likedIconSize: 24.w,
        ),
        if (data.allowComments) ...[
          SizedBox(height: 4.h),
          _ActionMetric(
            iconAsset: 'assets/icons/social/comment.svg',
            value: numberFormat.format(currentComments ?? data.comments),
            onTap: onCommentTap,
          ),
        ],
        SizedBox(height: 4.h),
        _ActionMetric(
          iconAsset: 'assets/icons/social/gift.svg',
          value: numberFormat.format(data.gifts),
          onTap: onGiftTap,
        ),
        SizedBox(height: 4.h),
        _SaveActionMetric(
          value: numberFormat.format(currentSaves ?? data.saves),
          isSaved: isSaved,
          onTap: onSaveTap,
        ),
        SizedBox(height: 4.h),
        _ActionMetric(
          iconAsset: 'assets/icons/social/share.svg',
          value: numberFormat.format(data.reShare ?? data.shares),
          onTap: onShareTap,
        ),
        SizedBox(height: 4.h),
        _ActionMetric(
          iconAsset: 'assets/icons/social/more_options.svg',
          value: '',
          isIconOnly: true,
          onTap: () {
            final reelProvider = Provider.of<SocialReelProvider>(
              context,
              listen: false,
            );
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (bottomSheetContext) =>
                  ChangeNotifierProvider<SocialReelProvider>.value(
                    value: reelProvider,
                    child: SocialMoreOptionsBottomSheet(
                      realPostId: data.reelId,
                    ),
                  ),
            );
          },
        ),
        if (data.trackId != null && data.trackId!.isNotEmpty) ...[
          SizedBox(height: 4.h),
          GestureDetector(
            onTap: onMusicTap,
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(3.w),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: 32.w,
                      height: 32.w,
                      child: ClipOval(
                        child: (data.songImage != null &&
                                data.songImage!.startsWith('#'))
                            ? Container(
                                color: _parseHexColor(data.songImage) ??
                                    Colors.grey.shade800,
                                child: Icon(
                                  Icons.mic_rounded,
                                  size: 20.w,
                                  color: Colors.white,
                                ),
                              )
                            : (data.songImage?.isNotEmpty ?? false)
                                ? AppCachedNetworkImage(
                                    imageUrl: data.songImage!,
                                    width: 32.w,
                                    height: 32.w,
                                    fit: BoxFit.cover,
                                  )
                                : Icon(
                                    Icons.music_note,
                                    size: 20.w,
                                    color: Colors.white,
                                  ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Save/bookmark action (matches DashboardPage)
class _SaveActionMetric extends StatelessWidget {
  const _SaveActionMetric({
    required this.value,
    required this.isSaved,
    this.onTap,
  });

  final String value;
  final bool isSaved;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(3.w),
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: isSaved
                  ? Icon(Icons.bookmark, size: 32.w, color: Colors.white)
                  : SvgPicture.asset(
                      'assets/icons/social/bookmark.svg',
                      width: 32.w,
                      height: 32.w,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Action metric widget (matches DashboardPage)
class _ActionMetric extends StatelessWidget {
  const _ActionMetric({
    required this.iconAsset,
    required this.value,
    this.isIconOnly = false,
    this.onTap,
  });

  final String iconAsset;
  final String value;
  final bool isIconOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(3.w),
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: SvgPicture.asset(
                iconAsset,
                width: 32.w,
                height: 32.w,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          if (!isIconOnly) ...[
            Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Side action button widget (matches DashboardPage)
class _SideActionButton extends StatelessWidget {
  const _SideActionButton({
    required this.iconAsset,
    this.label,
    required this.onTap,
    this.isLiked = false,
    this.filledIconPath,
    this.iconSize,
    this.likedIconSize,
  });

  final String iconAsset;
  final String? label;
  final VoidCallback onTap;
  final bool isLiked;
  final String? filledIconPath;
  final double? iconSize;
  final double? likedIconSize;

  @override
  Widget build(BuildContext context) {
    final baseSize = iconSize ?? 32.w;
    final size = isLiked && filledIconPath != null
        ? (likedIconSize ?? baseSize * 0.75)
        : baseSize;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(3.w),
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: SvgPicture.asset(
                isLiked && filledIconPath != null ? filledIconPath! : iconAsset,
                width: size,
                height: size,
                colorFilter: ColorFilter.mode(
                  isLiked ? const Color(0xFFFF4081) : Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          if (label != null) ...[
            Text(
              label!,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ReelShimmer extends StatelessWidget {
  const ReelShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade900,
      highlightColor: Colors.grey.shade800,
      child: Container(
        color: Colors.black,
      ),
    );
  }
}

class DashboardFeedShimmer extends StatelessWidget {
  const DashboardFeedShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: 3,
      itemBuilder: (_, __) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Background shimmer (video/image area)
            Shimmer.fromColors(
              baseColor: Color(0xFF1A1A1A),
              highlightColor: Color(0xFF2A2A2A),
              child: Container(color: Colors.black),
            ),

            // Right side icons
            Positioned(
              right: 12,
              bottom: 100,
              child: Column(
                children: List.generate(
                  5,
                      (_) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: shimmerCircle(40),
                  ),
                ),
              ),
            ),

            // Bottom text area
            Positioned(
              left: 12,
              right: 80,
              bottom: 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  shimmerBox(width: 120, height: 14),
                  const SizedBox(height: 8),
                  shimmerBox(width: double.infinity, height: 12),
                  const SizedBox(height: 6),
                  shimmerBox(width: 200, height: 12),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget shimmerBox({double? width, double? height}) {
    return Shimmer.fromColors(
      baseColor: Color(0xFF2A2A2A),
      highlightColor: Color(0xFF3A3A3A),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  Widget shimmerCircle(double size) {
    return Shimmer.fromColors(
      baseColor: Color(0xFF2A2A2A),
      highlightColor: Color(0xFF3A3A3A),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.grey,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}