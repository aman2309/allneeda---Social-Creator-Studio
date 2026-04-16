import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:video_player/video_player.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class CreatePostMediaSection extends StatelessWidget {
  const CreatePostMediaSection({
    super.key,
    required this.images,
    this.videos = const [], // CHANGED: Now accepts a List
    required this.onRemoveImage,
    required this.onRemoveVideo, // CHANGED: Now requires ID parameter
    required this.onAddMore,
    this.maxMedia = 5,
    this.selectedMediaIndex = 0,
    this.onMediaSelected,
    this.textOverlays = const <SocialTextOverlayItem>[],
  });

  final List<SelectedImage> images;
  final List<SelectedVideo> videos; // CHANGED: List<SelectedVideo>
  final void Function(String) onRemoveImage;
  final void Function(String) onRemoveVideo; // CHANGED: Callback takes ID
  final VoidCallback onAddMore;
  final int maxMedia;
  /// Index in combined list (videos first, then images). Used to highlight and sync with main preview.
  final int selectedMediaIndex;
  /// Called when user taps a thumbnail (before opening full preview).
  final void Function(int index, bool isVideo)? onMediaSelected;

  /// Shown on top of the fullscreen video preview (same layout as create-post preview).
  final List<SocialTextOverlayItem> textOverlays;

  @override
  Widget build(BuildContext context) {
    // Calculate total media count (images + videos)
    final int totalMediaCount = images.length + videos.length;
    final bool canAddMore = totalMediaCount < maxMedia;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Media count label
        if (totalMediaCount > 0)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              '$totalMediaCount/$maxMedia media selected',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ),
        // Scrollable media row
        SizedBox(
          height: 78.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // 1. Video thumbnails (Render all videos)
              ...videos.asMap().entries.map((entry) {
                final index = entry.key;
                final video = entry.value;
                final combinedIndex = index;
                final isSelected = combinedIndex == selectedMediaIndex;
                return Padding(
                  padding: EdgeInsets.only(right: 11.w),
                  child: CreatePostVideoThumbnail(
                    videoPath: video.path,
                    isSelected: isSelected,
                    onRemove: () => onRemoveVideo(video.id), // Pass ID
                    onTap: () {
                      onMediaSelected?.call(combinedIndex, true);
                      _showVideoPreview(
                        context,
                        video.path,
                        textOverlays: textOverlays,
                      );
                    },
                  ),
                );
              }),

              // 2. Image thumbnails
              ...images.asMap().entries.map((entry) {
                final index = entry.key;
                final image = entry.value;
                final combinedIndex = videos.length + index;
                final isSelected = combinedIndex == selectedMediaIndex;
                return Padding(
                  padding: EdgeInsets.only(right: 11.w),
                  child: CreatePostImageThumbnail(
                    imagePath: image.path,
                    isSelected: isSelected,
                    onRemove: () => onRemoveImage(image.id),
                    onTap: () {
                      onMediaSelected?.call(combinedIndex, false);
                      _showImagePreview(context, images, index);
                    },
                  ),
                );
              }),

              // 3. Add more button
              if (canAddMore)
                GestureDetector(
                  onTap: onAddMore,
                  child: Container(
                    width: 78.w,
                    height: 78.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: const Color(0xFFFF467E),
                        width: 2.w,
                      ),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/social/add_image_plus_icon.svg',
                        width: 43.w,
                        height: 43.h,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF111111),
                          BlendMode.srcIn,
                        ),
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.add,
                          color: const Color(0xFF111111),
                          size: 43.w,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _showImagePreview(
    BuildContext context,
    List<SelectedImage> images,
    int initialIndex,
  ) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (context, animation, secondaryAnimation) {
          return _ImagePreviewDialog(
            images: images,
            initialIndex: initialIndex,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _showVideoPreview(
    BuildContext context,
    String videoPath, {
    List<SocialTextOverlayItem> textOverlays = const [],
  }) {
    SelectedVideo? matched;
    for (final v in videos) {
      if (v.path == videoPath) {
        matched = v;
        break;
      }
    }
    final overlayForDialog =
        (matched?.shouldSkipAppTextOverlay ?? false)
            ? const <SocialTextOverlayItem>[]
            : textOverlays;

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (context, animation, secondaryAnimation) {
          return _VideoPreviewDialog(
            videoPath: videoPath,
            textOverlays: overlayForDialog,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}

class CreatePostVideoThumbnail extends StatelessWidget {
  const CreatePostVideoThumbnail({
    super.key,
    required this.videoPath,
    required this.onRemove,
    this.onTap,
    this.isSelected = false,
  });

  final String videoPath;
  final VoidCallback onRemove;
  final VoidCallback? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78.w,
        height: 78.w,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF467E) : const Color(0xFFFF467E),
            width: isSelected ? 3.w : 2.w,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF467E).withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Video placeholder with play icon
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                width: 78.w,
                height: 78.h,
                color: Colors.black,
                child: const Center(
                  child: Icon(
                    Icons.play_circle_fill,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
            // Video badge
            Positioned(
              left: 4.w,
              bottom: 4.h,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF467E),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  'VIDEO',
                  style: GoogleFonts.poppins(
                    fontSize: 8.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Remove button
            Positioned(
              right: 3.w,
              top: 3.h,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/add_image_close.svg',
                      width: 14.w,
                      height: 14.h,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF111111),
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.close,
                        color: const Color(0xFF111111),
                        size: 14.w,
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
}

class CreatePostImageThumbnail extends StatelessWidget {
  const CreatePostImageThumbnail({
    super.key,
    required this.imagePath,
    required this.onRemove,
    this.onTap,
    this.isSelected = false,
  });

  final String imagePath;
  final VoidCallback onRemove;
  final VoidCallback? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78.w,
        height: 78.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: const Color(0xFFFF467E),
            width: isSelected ? 3.w : 2.w,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF467E).withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        // child: Stack(
        //   clipBehavior: Clip.none,
        //   children: [
        //     // Image - use BoxFit.contain to show full image (no crop)
        //     ClipRRect(
        //       borderRadius: BorderRadius.circular(12.r),
        //       child: Container(
        //         width: 78.w,
        //         height: 78.h,
        //         color: const Color(0xFF1A1A1A),
        //         child: imagePath.startsWith('assets/')
        //             ? Image.asset(
        //                 imagePath,
        //                 width: 78.w,
        //                 height: 78.h,
        //                 fit: BoxFit.contain,
        //               errorBuilder: (context, error, stackTrace) => Container(
        //                 color: Colors.grey[300],
        //                 child: Icon(
        //                   Icons.image_outlined,
        //                   size: 30.w,
        //                   color: Colors.grey[600],
        //                 ),
        //               ),
        //             )
        //             : imagePath.startsWith('http')
        //             ? Image.network(
        //                 imagePath,
        //                 width: 78.w,
        //                 height: 78.h,
        //                 fit: BoxFit.contain,
        //               loadingBuilder: (context, child, loadingProgress) {
        //                 if (loadingProgress == null) return child;
        //                 return Container(
        //                   width: 78.w,
        //                   height: 78.h,
        //                   color: Colors.grey[300],
        //                   child: Center(
        //                     child: ThemedLoader(
        //                       value: loadingProgress.expectedTotalBytes != null
        //                           ? loadingProgress.cumulativeBytesLoaded /
        //                                 loadingProgress.expectedTotalBytes!
        //                           : null,
        //                       strokeWidth: 2,
        //                     ),
        //                   ),
        //                 );
        //               },
        //               errorBuilder: (context, error, stackTrace) => Container(
        //                 color: Colors.grey[300],
        //                 child: Icon(
        //                   Icons.image_outlined,
        //                   size: 30.w,
        //                   color: Colors.grey[600],
        //                 ),
        //               ),
        //             )
        //             : Image.file(
        //                 File(imagePath),
        //                 width: 78.w,
        //                 height: 78.h,
        //                 fit: BoxFit.contain,
        //                 errorBuilder: (context, error, stackTrace) =>
        //                     Container(
        //                   color: Colors.grey[300],
        //                   child: Icon(
        //                     Icons.image_outlined,
        //                     size: 30.w,
        //                     color: Colors.grey[600],
        //                   ),
        //                 ),
        //               ),
        //       ),
        //     ),
        //     // Remove button
        //     Positioned(
        //       right: 3.w,
        //       top: 3.h,
        //       child: GestureDetector(
        //         onTap: onRemove,
        //         child: Container(
        //           width: 20.w,
        //           height: 20.h,
        //           decoration: const BoxDecoration(
        //             color: Colors.white,
        //             shape: BoxShape.circle,
        //           ),
        //           child: Center(
        //             child: SvgPicture.asset(
        //               'assets/icons/social/add_image_close.svg',
        //               width: 14.w,
        //               height: 14.h,
        //               colorFilter: const ColorFilter.mode(
        //                 Color(0xFF111111),
        //                 BlendMode.srcIn,
        //               ),
        //               errorBuilder: (context, error, stackTrace) => Icon(
        //                 Icons.close,
        //                 color: const Color(0xFF111111),
        //                 size: 14.w,
        //               ),
        //             ),
        //           ),
        //         ),
        //       ),
        //     ),
        //   ],

        // ),
        child: Stack(
          children: [
            // 🔥 Image FULL FIT + CORNER FIX
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: imagePath.startsWith('assets/')
                    ? Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                )
                    : imagePath.startsWith('http')
                    ? Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Center(
                      child: ThemedLoader(strokeWidth: 2),
                    );
                  },
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.image_outlined,
                    size: 30.w,
                    color: Colors.grey[600],
                  ),
                )
                    : Image.file(
                  File(imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.image_outlined,
                    size: 30.w,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),

            // 🔥 REMOVE BUTTON (FIXED POSITION)
            Positioned(
              top: 4.h,
              right: 4.w,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 20.w,
                  height: 20.w,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/add_image_close.svg',
                      width: 12.w,
                      height: 12.w,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF111111),
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.close,
                        size: 12.w,
                        color: const Color(0xFF111111),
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
}

/// Full-screen image preview dialog with swipe navigation
class _ImagePreviewDialog extends StatefulWidget {
  const _ImagePreviewDialog({required this.images, required this.initialIndex});

  final List<SelectedImage> images;
  final int initialIndex;

  @override
  State<_ImagePreviewDialog> createState() => _ImagePreviewDialogState();
}

class _ImagePreviewDialogState extends State<_ImagePreviewDialog> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Stack(
          children: [
            // Image PageView
            PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                final image = widget.images[index];
                return InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: image.path.startsWith('assets/')
                        ? Image.asset(image.path, fit: BoxFit.contain)
                        : image.path.startsWith('http')
                        ? Image.network(image.path, fit: BoxFit.contain)
                        : Image.file(File(image.path), fit: BoxFit.contain),
                  ),
                );
              },
            ),
            // Close button
            Positioned(
              top: 16.h,
              right: 16.w,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Icon(Icons.close, color: Colors.white, size: 24.w),
                ),
              ),
            ),
            // Page indicator
            if (widget.images.length > 1)
              Positioned(
                bottom: 32.h,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.images.length,
                    (index) => Container(
                      width: 8.w,
                      height: 8.h,
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == _currentIndex
                            ? const Color(0xFFFF467E)
                            : Colors.white38,
                      ),
                    ),
                  ),
                ),
              ),
            // Image counter
            Positioned(
              top: 16.h,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    '${_currentIndex + 1} / ${widget.images.length}',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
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
}

/// Text overlay layer for fullscreen video preview (matches [SocialCreatePostPage] preview math).
class _FullscreenVideoTextOverlays extends StatelessWidget {
  const _FullscreenVideoTextOverlays({required this.overlays});

  final List<SocialTextOverlayItem> overlays;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = MediaQuery.of(context).size;
        final safeScreenWidth = screenSize.width <= 0 ? 1.0 : screenSize.width;
        final safeScreenHeight =
            screenSize.height <= 0 ? 1.0 : screenSize.height;

        return IgnorePointer(
          child: Stack(
            children: overlays.map((item) {
              final left = (item.position.dx / safeScreenWidth) *
                  constraints.maxWidth;
              final top = (item.position.dy / safeScreenHeight) *
                  constraints.maxHeight;
              final fontSize = (item.fontSize / safeScreenWidth) *
                  constraints.maxWidth;

              final text = Text(
                item.isUppercase ? item.text.toUpperCase() : item.text,
                textAlign: item.alignment,
                style: GoogleFonts.poppins(
                  color: item.color,
                  fontSize: fontSize.clamp(12.0, 72.0),
                  fontWeight: item.fontWeight,
                  fontStyle: item.fontStyle,
                ),
              );

              return Positioned(
                left: left.clamp(0.0, constraints.maxWidth - 8),
                top: top.clamp(0.0, constraints.maxHeight - 8),
                child: item.hasBackground
                    ? Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: item.backgroundColor ??
                              Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: text,
                      )
                    : text,
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

/// Full-screen video preview dialog with playback controls
class _VideoPreviewDialog extends StatefulWidget {
  const _VideoPreviewDialog({
    required this.videoPath,
    this.textOverlays = const <SocialTextOverlayItem>[],
  });

  final String videoPath;
  final List<SocialTextOverlayItem> textOverlays;

  @override
  State<_VideoPreviewDialog> createState() => _VideoPreviewDialogState();
}

class _VideoPreviewDialogState extends State<_VideoPreviewDialog> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Handle both local files and network URLs
    if (widget.videoPath.startsWith('http')) {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoPath))
            ..initialize()
                .then((_) {
                  if (mounted) {
                    setState(() => _isInitialized = true);
                    _controller.play();
                  }
                })
                .catchError((error) {
                  if (mounted) {
                    setState(() => _isInitialized = false);
                  }
                });
    } else {
      _controller = VideoPlayerController.file(File(widget.videoPath))
        ..initialize().then((_) {
          if (mounted) {
            setState(() => _isInitialized = true);
            _controller.play();
          }
        });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Stack(
          children: [
            // Video player
            Center(
              child: _isInitialized
                  ? AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    )
                  : ThemedLoader(
                      strokeWidth: 2.w,
                    ),
            ),
            if (widget.textOverlays.isNotEmpty)
              Positioned.fill(
                child: _FullscreenVideoTextOverlays(
                  overlays: widget.textOverlays,
                ),
              ),
            // Close button
            Positioned(
              top: 16.h,
              right: 16.w,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Icon(Icons.close, color: Colors.white, size: 24.w),
                ),
              ),
            ),
            // Video controls
            if (_isInitialized)
              Positioned(
                bottom: 32.h,
                left: 16.w,
                right: 16.w,
                child: Column(
                  children: [
                    // Progress bar
                    ValueListenableBuilder(
                      valueListenable: _controller,
                      builder: (context, VideoPlayerValue value, _) {
                        final duration = value.duration;
                        final position = value.position;
                        return Column(
                          children: [
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 4.h,
                                thumbShape: RoundSliderThumbShape(
                                  enabledThumbRadius: 6.w,
                                ),
                                overlayShape: RoundSliderOverlayShape(
                                  overlayRadius: 12.w,
                                ),
                                activeTrackColor: const Color(0xFFFF467E),
                                inactiveTrackColor: Colors.white38,
                                thumbColor: const Color(0xFFFF467E),
                              ),
                              child: Slider(
                                value: position.inMilliseconds.toDouble(),
                                max: duration.inMilliseconds.toDouble(),
                                onChanged: (value) {
                                  _controller.seekTo(
                                    Duration(milliseconds: value.toInt()),
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(position),
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.sp,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(duration),
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.sp,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 16.h),
                    // Play/Pause button
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_controller.value.isPlaying) {
                            _controller.pause();
                          } else {
                            _controller.play();
                          }
                        });
                      },
                      child: Container(
                        width: 56.w,
                        height: 56.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF467E),
                          borderRadius: BorderRadius.circular(28.r),
                        ),
                        child: Icon(
                          _controller.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                          color: Colors.white,
                          size: 32.w,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
