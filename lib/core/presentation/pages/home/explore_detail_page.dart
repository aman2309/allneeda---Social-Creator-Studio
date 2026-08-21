import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_comments_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/heart_animation_widget.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/utils/reel_allow_comments_lookup.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/share_reel_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:video_player/video_player.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Explore detail dialog showing product video/image with actions
class ExploreDetailDialog extends StatefulWidget {
  const ExploreDetailDialog({
    super.key,
    this.productImage,
    this.videoPath,
    this.restaurantName = 'Stellina Pizzeria',
    this.productName = 'Basilico alla genz',
    this.priceMin = '\$19.84',
    this.priceMax = '\$21.88',
  });

  final String? productImage;
  final String? videoPath;
  final String restaurantName;
  final String productName;
  final String priceMin;
  final String priceMax;

  static void show(
    BuildContext context, {
    String? productImage,
    String? videoPath,
    String restaurantName = 'Stellina Pizzeria',
    String productName = 'Basilico alla genz',
    String priceMin = '\$19.84',
    String priceMax = '\$21.88',
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      barrierDismissible: true,
      builder: (dialogContext) => Center(
        child: ExploreDetailDialog(
          productImage: productImage,
          // videoPath: videoPath ?? 'assets/videos/dominos_pizza_making.mp4',
          videoPath: videoPath ?? '',
          restaurantName: restaurantName,
          productName: productName,
          priceMin: priceMin,
          priceMax: priceMax,
        ),
      ),
    );
  }

  @override
  State<ExploreDetailDialog> createState() => _ExploreDetailDialogState();
}

class _ExploreDetailDialogState extends State<ExploreDetailDialog> {
  VideoPlayerController? _videoController;
  bool _isMuted = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.videoPath != null) {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    try {
      // Try asset path first
      if (widget.videoPath!.startsWith('assets/')) {
        // For assets, we need to copy to a temporary file first
        final ByteData data = await rootBundle.load(widget.videoPath!);
        final Directory tempDir = await getTemporaryDirectory();
        final File tempFile = File('${tempDir.path}/temp_video.mp4');
        await tempFile.writeAsBytes(data.buffer.asUint8List());

        _videoController = VideoPlayerController.file(tempFile);
      } else {
        // For file paths
        _videoController = VideoPlayerController.file(File(widget.videoPath!));
      }

      await _videoController!.initialize();
      _videoController!.setLooping(true);
      _videoController!.setVolume(_isMuted ? 0.0 : 1.0);
      _videoController!.play();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing video: $e');
      if (mounted) {
        setState(() {
          _isInitialized = false;
        });
      }
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _videoController?.setVolume(_isMuted ? 0.0 : 1.0);
    });
  }

  Future<void> _shareProduct() async {
    try {
      final shareText =
          'Check out ${widget.productName} from ${widget.restaurantName} - ${widget.priceMin} - ${widget.priceMax}';
      await Share.share(shareText, subject: widget.productName);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 352.w,
      height: 550.h,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: widget.videoPath != null && _isInitialized
                ? FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: _videoController!.value.size.width,
                      height: _videoController!.value.size.height,
                      child: VideoPlayer(_videoController!),
                    ),
                  )
                : widget.videoPath != null && !_isInitialized
                ? Container(
                    color: Colors.grey[900],
                    child: Center(child: ThemedLoader(useLightColor: true)),
                  )
                : widget.productImage != null
                ? Image.asset(
                    widget.productImage!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[900],
                        child: Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 60.w,
                            color: Colors.grey[600],
                          ),
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey[900],
                    child: Center(child: ThemedLoader(useLightColor: true)),
                  ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 12.13.h,
            left: 12.w,
            child: GestureDetector(
              onTap: widget.videoPath != null ? _toggleMute : () {},
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                ),
                child: Stack(
                  children: [
                    ClipOval(
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/social/explore_detail_mute_icon.svg',
                            width: 16.w,
                            height: 16.w,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          SvgPicture.asset(
                            'assets/icons/social/explore_detail_mute_wave.svg',
                            width: 14.w,
                            height: 14.w,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 12.13.h,
            right: 9.92.w,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: SizedBox(
                width: 40.w,
                height: 40.w,
                child: SvgPicture.asset(
                  'assets/icons/social/explore_detail_close_icon.svg',
                  width: 40.w,
                  height: 40.w,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 143.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.5),
                    Colors.black,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10.r),
                        topRight: Radius.circular(10.r),
                      ),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(13.52.w, 8.75.h, 13.52.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.restaurantName,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          widget.productName,
                          style: AppTypography.bodyLarge.copyWith(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: widget.priceMin,
                                style: AppTypography.bodyLarge.copyWith(
                                  fontSize: 20.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: ' - ',
                                style: AppTypography.bodyLarge.copyWith(
                                  fontSize: 20.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: widget.priceMax,
                                style: AppTypography.bodyLarge.copyWith(
                                  fontSize: 20.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Padding(
                          padding: EdgeInsets.only(left: 0.w, right: 50.w),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    context.push(
                                      '/explore/product-detail',
                                      extra: {
                                        'productImage': widget.productImage,
                                        'productName': widget.productName,
                                        'productDescription': null,
                                        'price': widget.priceMin,
                                        'priceNote':
                                            'Including taxes and duties',
                                      },
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.r),
                                    child: BackdropFilter(
                                      filter: ui.ImageFilter.blur(
                                        sigmaX: 10,
                                        sigmaY: 10,
                                      ),
                                      child: Container(
                                        height: 42.h,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.w,
                                          ),
                                          color: Colors.black.withValues(
                                            alpha: 0.51,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Buy Now',
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  fontSize: 12.sp,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    context.push(
                                      '/explore/product-detail',
                                      extra: {
                                        'productImage': widget.productImage,
                                        'productName': widget.productName,
                                        'productDescription': null,
                                        'price': widget.priceMin,
                                        'priceNote':
                                            'Including taxes and duties',
                                      },
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.r),
                                    child: BackdropFilter(
                                      filter: ui.ImageFilter.blur(
                                        sigmaX: 10,
                                        sigmaY: 10,
                                      ),
                                      child: Container(
                                        height: 42.h,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.w,
                                          ),
                                          color: Colors.black.withValues(
                                            alpha: 0.51,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Add to Cart',
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  fontSize: 12.sp,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 16.h,
            right: 9.92.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _ActionButton(
                  icon:
                      'assets/icons/social/explore_detail_profile_button_icon.svg',
                  label: 'Profile',
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(
                      '/restaurant-profile',
                      extra: {'restaurantName': widget.restaurantName},
                    );
                  },
                ),
                SizedBox(height: 14.h),
                _RatingButton(
                  rating: 8.5,
                  onTap: () {
                    // Handle rating tap - visibility is managed internally
                  },
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_heart.webp',
                  label: '396K',
                  onTap: () {
                    // Handle like tap
                  },
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_dislike.webp',
                  label: '1K',
                  onTap: () {
                    // Handle dislike tap
                  },
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_comment.webp',
                  label: '1,115',
                  onTap: () {
                    showModalBottomSheet(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(36.r),
                        ),
                      ),
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (context) => SocialCommentsBottomSheet(),
                    );
                  },
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_repost.webp',
                  label: '1.2K',
                  onTap: () {
                    // Handle repost tap
                  },
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_share.webp',
                  label: '14.1K',
                  onTap: () {
                    _shareProduct();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Explore reel detail dialog showing reel video/image with social actions
class ExploreReelDetailDialog extends StatefulWidget {
  const ExploreReelDetailDialog({super.key, required this.reel});

  final dynamic reel;

  static void show(BuildContext context, {required dynamic reel}) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      barrierDismissible: true,
      builder: (dialogContext) => ExploreReelDetailDialog(reel: reel),
    );
  }

  @override
  State<ExploreReelDetailDialog> createState() =>
      _ExploreReelDetailDialogState();
}

class _ExploreReelDetailDialogState extends State<ExploreReelDetailDialog> {
  VideoPlayerController? _videoController;
  bool _isMuted = false;
  bool _isInitialized = false;
  bool _isFollowed = false;
  bool _isFollowLoading = false;
  bool _showHeartAnimation = false;
  int _commentCount = 0;
  bool? _localIsSaved;
  int? _localSaveCount;

  @override
  void initState() {
    super.initState();
    _isFollowed = widget.reel.isFollowedByMe ?? false;
    _commentCount = widget.reel.totalComment ?? 0;
    _localIsSaved = _isSavedByMe(widget.reel);
    _localSaveCount = _saveCountFromReel(widget.reel);
    // Determine media URL (video takes priority, then image)
    String? mediaUrl = _getMediaUrl();
    if (mediaUrl != null && _isVideoUrl(mediaUrl)) {
      _initializeVideo(mediaUrl);
    }
  }

  String? _getMediaUrl() {
    // Priority: video > image
    if (widget.reel.videoUrl != null && widget.reel.videoUrl.isNotEmpty) {
      return widget.reel.videoUrl.first;
    } else if (widget.reel.image != null && widget.reel.image.isNotEmpty) {
      return widget.reel.image.first;
    } else if (widget.reel.coverImage != null &&
        widget.reel.coverImage.isNotEmpty) {
      return widget.reel.coverImage;
    }
    return null;
  }

  bool _isVideoUrl(String url) {
    // Simple check for video extensions
    return url.contains('.mp4') ||
        url.contains('.mov') ||
        url.contains('.avi') ||
        url.contains('.mkv') ||
        url.contains('video');
  }

  Future<void> _initializeVideo(String videoUrl) async {
    try {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(UrlUtil.fixDigitalOceanUrl(videoUrl)),
      );
      await _videoController!.initialize();
      _videoController!.setLooping(true);
      _videoController!.setVolume(_isMuted ? 0.0 : 1.0);
      _videoController!.play();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing video: $e');
      if (mounted) {
        setState(() {
          _isInitialized = false;
        });
      }
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _videoController?.setVolume(_isMuted ? 0.0 : 1.0);
    });
  }

  Future<void> _shareReel() async {
    await _shareReelWithContent();
  }

  Future<void> _shareReelWithContent() async {
    final postId = widget.reel.realPostId;
    final String shareText = postId != null
        ? AppConstants.buildReelShareText(
            postId,
            title: widget.reel.title.trim().isNotEmpty
                ? widget.reel.title.trim()
                : null,
          )
        : (widget.reel.image.isNotEmpty
              ? widget.reel.image.first
              : (widget.reel.videoUrl.isNotEmpty
                    ? widget.reel.videoUrl.first
                    : 'Check out this reel'));
    final title = widget.reel.title.trim();
    final subject = title.isNotEmpty ? title : 'Reel';
    final coverImage = widget.reel.coverImage.isNotEmpty
        ? widget.reel.coverImage
        : (widget.reel.image.isNotEmpty ? widget.reel.image.first : null);

    await ShareReelBottomSheet.show(
      context,
      shareText: shareText,
      realPostId: postId,
      thumbnailUrl: coverImage,
      title: subject,
    );
  }

  Future<void> _handleLike() async {
    final provider = context.read<SocialReelProvider>();
    final isLiked = widget.reel.likedByMe ?? false;

    if (isLiked) {
      await provider.unlikeReel(realPostId: widget.reel.realPostId);
    } else {
      setState(() => _showHeartAnimation = true);
      final likeId = await provider.likeReel(
        realPostId: widget.reel.realPostId,
        status: true,
      );
      if (likeId != null) {
        provider.updateReelLikeStatus(
          widget.reel.realPostId,
          true,
          likeId: likeId,
        );
      }
    }
  }

  Future<void> _handleShare() async {
    await _shareReelWithContent();
  }

  Future<void> _handleSave() async {
    final provider = context.read<SocialReelProvider>();
    final wasSaved = _localIsSaved ?? _isSavedByMe(widget.reel);
    final prevCount = _localSaveCount ?? _saveCountFromReel(widget.reel);
    setState(() {
      _localIsSaved = !wasSaved;
      _localSaveCount = wasSaved ? prevCount - 1 : prevCount + 1;
      if (_localSaveCount! < 0) _localSaveCount = 0;
    });
    final success = await provider.saveOrUnsaveUserPost(
      realPostId: widget.reel.realPostId,
    );
    if (success && mounted) {
      final profileProvider = context.read<ProfileProvider>();
      final currentUserId = profileProvider.userProfile?.userId;
      provider.updateReelSaveStatus(
        widget.reel.realPostId,
        _localIsSaved!,
        currentUserId: currentUserId,
      );
    } else if (mounted) {
      setState(() {
        _localIsSaved = wasSaved;
        _localSaveCount = prevCount;
      });
    }
  }

  Future<void> _handleRoseGift() async {
    final provider = context.read<SocialReelProvider>();
    await provider.giveReelRoseCountLike(realPostId: widget.reel.realPostId);
    provider.incrementReelRoseCount(widget.reel.realPostId);
  }

  Future<void> _handleDiamondGift() async {
    final provider = context.read<SocialReelProvider>();
    await provider.giveReelDiamondCountLike(realPostId: widget.reel.realPostId);
    provider.incrementReelDiamondCount(widget.reel.realPostId);
  }

  Future<void> _handleNotInterested() async {
    final provider = context.read<SocialReelProvider>();
    final success = await provider.markNotInterestedPost(
      realPostId: widget.reel.realPostId,
    );
    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  int _saveCountFromReel(dynamic reel) {
    final savedUser = reel.savedUser;
    if (savedUser != null && savedUser.isNotEmpty) return savedUser.length;
    return reel.totalSaves ?? 0;
  }

  bool _isSavedByMe(dynamic reel) {
    final savedUser = reel.savedUser;
    if (savedUser == null) return false;
    final profileProvider = context.read<ProfileProvider>();
    final currentUserId = profileProvider.userProfile?.userId;
    return currentUserId != null && savedUser.contains(currentUserId);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaUrl = _getMediaUrl();
    final isVideo = mediaUrl != null && _isVideoUrl(mediaUrl);
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = screenSize.width * 0.85; // 85% of screen width
    final dialogHeight = screenSize.height * 0.8; // 80% of screen height

    final profileProvider = context.read<ProfileProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final isOwnPost =
        currentUserId != null &&
        widget.reel.createdBy != null &&
        widget.reel.createdBy.toString() == currentUserId;

    return Container(
      width: dialogWidth,
      height: dialogHeight,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: isVideo && _isInitialized
                ? FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: _videoController!.value.size.width,
                      height: _videoController!.value.size.height,
                      child: VideoPlayer(_videoController!),
                    ),
                  )
                : isVideo && !_isInitialized
                ? Container(
                    color: Colors.grey[900],
                    child: Center(child: ThemedLoader(useLightColor: true)),
                  )
                : mediaUrl != null
                ? Image.network(
                    mediaUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[900],
                        child: Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 60.w,
                            color: Colors.grey[600],
                          ),
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey[900],
                    child: Center(child: ThemedLoader(useLightColor: true)),
                  ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          if (isVideo)
            Positioned(
              top: 12.13.h,
              left: 12.w,
              child: GestureDetector(
                onTap: _toggleMute,
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Stack(
                    children: [
                      ClipOval(
                        child: BackdropFilter(
                          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            width: 40.w,
                            height: 40.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/social/explore_detail_mute_icon.svg',
                              width: 16.w,
                              height: 16.w,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            SvgPicture.asset(
                              'assets/icons/social/explore_detail_mute_wave.svg',
                              width: 14.w,
                              height: 14.w,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            top: 12.13.h,
            right: 9.92.w,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: SizedBox(
                width: 40.w,
                height: 40.w,
                child: SvgPicture.asset(
                  'assets/icons/social/explore_detail_close_icon.svg',
                  width: 40.w,
                  height: 40.w,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 143.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75),
                    Colors.black,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10.r),
                        topRight: Radius.circular(10.r),
                      ),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(13.52.w, 8.75.h, 13.52.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (widget.reel.senderLogo != null &&
                                widget.reel.senderLogo!.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(right: 8.w),
                                child: CircleAvatar(
                                  radius: 14.r,
                                  backgroundImage: NetworkImage(
                                    widget.reel.senderLogo!,
                                  ),
                                  onBackgroundImageError: (_, __) {},
                                ),
                              ),
                            Expanded(
                              child: Text(
                                widget.reel.senderName ?? 'Unknown User',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            if (!isOwnPost && !_isFollowed)
                              GestureDetector(
                                onTap: _isFollowLoading
                                    ? null
                                    : () async {
                                        final creatorId =
                                            widget.reel.creatorMongoId ??
                                            widget.reel.createdBy?.toString();
                                        if (creatorId != null &&
                                            creatorId.isNotEmpty) {
                                          setState(
                                            () => _isFollowLoading = true,
                                          );
                                          final friendRequestProvider = context
                                              .read<FriendRequestProvider>();
                                          final success =
                                              await friendRequestProvider
                                                  .sendRequest(creatorId);
                                          if (mounted) {
                                            final alreadySent =
                                                friendRequestProvider
                                                    .isFriendRequestAlreadySent;
                                            setState(() {
                                              _isFollowLoading = false;
                                              if (success || alreadySent) {
                                                _isFollowed = true;
                                              }
                                            });
                                            if ((success || alreadySent) &&
                                                widget.reel.realPostId !=
                                                    null) {
                                              context
                                                  .read<SocialReelProvider>()
                                                  .updateReelFollowStatus(
                                                    widget.reel.realPostId!,
                                                    true,
                                                  );
                                            }
                                            if (success) {
                                              AppSnackbar.showSuccess(
                                                'Friend request sent successfully',
                                                context: context,
                                              );
                                            } else if (alreadySent) {
                                              AppSnackbar.showInfo(
                                                friendRequestProvider
                                                    .sendRequestFailureMessage,
                                                context: context,
                                              );
                                            } else {
                                              AppSnackbar.showError(
                                                friendRequestProvider
                                                    .sendRequestFailureMessage,
                                                context: context,
                                              );
                                            }
                                          }
                                        }
                                      },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: BackdropFilter(
                                    filter: ui.ImageFilter.blur(
                                      sigmaX: 10,
                                      sigmaY: 10,
                                    ),
                                    child: Container(
                                      height: 42.h,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                        color: Colors.black.withValues(
                                          alpha: 0.26,
                                        ),
                                      ),
                                      child: _isFollowLoading
                                          ? SizedBox(
                                              width: 20.w,
                                              height: 20.w,
                                              child: const ThemedLoader(
                                                useLightColor: true,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Center(
                                              child: Text(
                                                _isFollowed
                                                    ? 'Following'
                                                    : 'Follow',
                                                style: AppTypography.bodyMedium
                                                    .copyWith(
                                                      fontSize: 12.sp,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          widget.reel.title ??
                              widget.reel.description ??
                              'No title',
                          style: AppTypography.bodyLarge.copyWith(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 16.h,
            right: 9.92.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _ActionButton(
                  icon:
                      'assets/icons/social/explore_detail_profile_button_icon.svg',
                  label: 'Profile',
                  onTap: () {
                    // Handle profile tap
                  },
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_heart.webp',
                  label: '${widget.reel.totalLike ?? 0}',
                  onTap: _handleLike,
                ),
                SizedBox(height: 14.h),
                _SaveActionButton(
                  saveCount: _localSaveCount ?? _saveCountFromReel(widget.reel),
                  isSaved: _localIsSaved ?? _isSavedByMe(widget.reel),
                  onTap: _handleSave,
                ),
                if (widget.reel is Reel &&
                    ReelAllowCommentsLookup.instance.commentsEnabled(
                      widget.reel as Reel,
                    )) ...[
                  SizedBox(height: 14.h),
                  _ActionButton(
                    icon: 'assets/icons/social/home_feed/ic_comment.webp',
                    label: '$_commentCount',
                    onTap: () {
                      showModalBottomSheet(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(36.r),
                          ),
                        ),
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (context) => SocialCommentsBottomSheet(
                          realPostId: widget.reel.realPostId,
                          onCommentAdded: () {
                            if (mounted) {
                              setState(() => _commentCount++);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ],
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_repost.webp',
                  label: '${widget.reel.reShare ?? 0}',
                  onTap: _handleShare,
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_share.webp',
                  label: 'Share',
                  onTap: _shareReel,
                ),
                SizedBox(height: 14.h),
                _GiftButton(
                  icon: 'assets/icons/social/explore_detail_rose_icon.svg',
                  count: widget.reel.roseCount ?? 0,
                  onTap: _handleRoseGift,
                ),
                SizedBox(height: 14.h),
                _GiftButton(
                  icon: 'assets/icons/social/explore_detail_diamond_icon.svg',
                  count: widget.reel.diamondCount ?? 0,
                  onTap: _handleDiamondGift,
                ),
                SizedBox(height: 14.h),
                _ActionButton(
                  icon: 'assets/icons/social/home_feed/ic_dislike.webp',
                  label: 'Not Interested',
                  onTap: _handleNotInterested,
                ),
              ],
            ),
          ),
          if (_showHeartAnimation)
            Positioned.fill(
              child: HeartAnimationWidget(
                onComplete: () {
                  setState(() => _showHeartAnimation = false);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _GiftButton extends StatelessWidget {
  const _GiftButton({
    required this.icon,
    required this.count,
    required this.onTap,
  });

  final String icon;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: Center(
                child: icon.toLowerCase().endsWith('.svg')
                    ? SvgPicture.asset(icon, width: 40.w, height: 40.w)
                    : Image.asset(
                        icon,
                        width: 40.w,
                        height: 40.w,
                        fit: BoxFit.contain,
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                      ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            count.toString(),
            style: AppTypography.caption.copyWith(
              fontSize: 10.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: Center(
                child: icon.toLowerCase().endsWith('.svg')
                    ? SvgPicture.asset(icon, width: 40.w, height: 40.w)
                    : Image.asset(
                        icon,
                        width: 40.w,
                        height: 40.w,
                        fit: BoxFit.contain,
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                      ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 10.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveActionButton extends StatelessWidget {
  const _SaveActionButton({
    required this.saveCount,
    required this.isSaved,
    required this.onTap,
  });

  final int saveCount;
  final bool isSaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: Center(
                child: Image.asset(
                  isSaved
                      ? 'assets/icons/social/home_feed/ic_fav_fill.webp'
                      : 'assets/icons/social/home_feed/ic_fav.webp',
                  width: 32.w,
                  height: 32.w,
                  fit: BoxFit.contain,
                  color: Colors.white,
                  colorBlendMode: BlendMode.srcIn,
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            saveCount.toString(),
            style: AppTypography.caption.copyWith(
              fontSize: 10.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingButton extends StatefulWidget {
  const _RatingButton({required this.rating, required this.onTap});

  final double rating;
  final VoidCallback onTap;

  @override
  State<_RatingButton> createState() => _RatingButtonState();
}

class _RatingButtonState extends State<_RatingButton> {
  bool _showRatingIndicator = false;
  final TextEditingController _ratingController = TextEditingController();
  int _currentRating = 0;

  @override
  void dispose() {
    _ratingController.dispose();
    super.dispose();
  }

  void _toggleRatingIndicator() {
    setState(() {
      _showRatingIndicator = !_showRatingIndicator;
    });
    widget.onTap();
  }

  void _updateRating(String value) {
    final rating = int.tryParse(value) ?? 0;
    setState(() {
      _currentRating = rating.clamp(0, 10);
      _ratingController.text = _currentRating.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleRatingIndicator,
      child: SizedBox(
        width: 165.5.w,
        height: 51.h,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              child: ClipOval(
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(shape: BoxShape.circle),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/explore_detail_rating_icon.svg',
                      width: 40.w,
                      height: 40.w,
                    ),
                  ),
                ),
              ),
            ),
            if (_showRatingIndicator)
              Positioned(
                left: 20.w,
                top: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100.r),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: 90.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100.r),
                        color: Colors.black.withValues(alpha: 0.5),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Material(
                                color: Colors.transparent,
                                child: TextField(
                                  controller: _ratingController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(2),
                                  ],
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontSize: 12.sp,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    hintStyle: AppTypography.bodyMedium
                                        .copyWith(
                                          fontSize: 12.sp,
                                          color: Colors.white.withValues(
                                            alpha: 0.6,
                                          ),
                                          fontWeight: FontWeight.w500,
                                        ),
                                    border: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.white,
                                        width: 1.w,
                                      ),
                                    ),
                                    errorBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.white,
                                        width: 1.w,
                                      ),
                                    ),
                                    focusedBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.white,
                                        width: 1.w,
                                      ),
                                    ),
                                    enabledBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.white,
                                        width: 1.w,
                                      ),
                                    ),
                                    disabledBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.white.withValues(
                                          alpha: 0.5,
                                        ),
                                        width: 1.w,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.only(
                                      bottom: 4.h,
                                    ),
                                    isDense: true,
                                  ),
                                  onChanged: (value) {
                                    if (value.isNotEmpty) {
                                      final rating = int.tryParse(value) ?? 0;
                                      if (rating > 10) {
                                        _ratingController.text = '10';
                                        _currentRating = 10;
                                      } else {
                                        _updateRating(value);
                                      }
                                    } else {
                                      _currentRating = 0;
                                    }
                                  },
                                ),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              '/10',
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 20.w,
              top: 44.h,
              child: Text(
                widget.rating.toString(),
                style: AppTypography.caption.copyWith(
                  fontSize: 10.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
