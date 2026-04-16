import 'dart:io';
import 'dart:ui' as ui;

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_camera_text_editor_page.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/create_post_service.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Preview screen shown after selecting picture or video from gallery.
/// Offers: "Your Story" (post directly to story) and "Next" (navigate to Create screen).
class SocialPostPreviewSelectPage extends StatefulWidget {
  const SocialPostPreviewSelectPage({
    super.key,
    required this.selectedImages,
    required this.selectedVideos,
    this.createPostExtras,
  });

  final List<SelectedImage> selectedImages;
  final List<SelectedVideo> selectedVideos;

  /// Optional extras to pass when navigating to Create post (e.g. effect, postMode)
  final Map<String, dynamic>? createPostExtras;

  @override
  State<SocialPostPreviewSelectPage> createState() =>
      _SocialPostPreviewSelectPageState();
}

/// Represents a single media item (image or video) for the combined list
class _MediaItem {
  const _MediaItem({required this.path, required this.isVideo});
  final String path;
  final bool isVideo;
}

class _SocialPostPreviewSelectPageState
    extends State<SocialPostPreviewSelectPage> {
  final ValueNotifier<bool> _isPostingNotifier = ValueNotifier<bool>(false);
  final ScrollController _thumbScrollController = ScrollController();
  VideoPlayerController? _videoController;

  /// Optional text overlays per media index (only applied to images).
  final Map<int, SocialTextOverlayItem> _overlayPerIndex = {};

  late List<SelectedImage> _images;
  late List<SelectedVideo> _videos;
  int _currentIndex = 0;

  List<_MediaItem> get _allMedia {
    final items = <_MediaItem>[];
    for (final img in _images) {
      items.add(_MediaItem(path: img.path, isVideo: false));
    }
    for (final vid in _videos) {
      items.add(_MediaItem(path: vid.path, isVideo: true));
    }
    return items;
  }

  @override
  void initState() {
    super.initState();
    _images = List.from(widget.selectedImages);
    _videos = List.from(widget.selectedVideos);
    _initVideoForIndex(0);
  }

  void _initVideoForIndex(int index) {
    _videoController?.dispose();
    _videoController = null;

    final items = _allMedia;
    if (index >= items.length) return;

    final item = items[index];
    if (!item.isVideo) return;

    _videoController = VideoPlayerController.file(File(item.path))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _videoController!.setLooping(true);
          _videoController!.play();
        }
      });
  }

  void _selectIndex(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
      _initVideoForIndex(index);
    });
    // Scroll thumbnail into view when there are many items
    _scrollThumbIntoView(index);
  }

  void _scrollThumbIntoView(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_thumbScrollController.hasClients) return;
      final itemWidth = 56.w + 8.w;
      final scrollOffset = (index * itemWidth) - 40.w;
      final maxScroll = _thumbScrollController.position.maxScrollExtent;
      if (maxScroll > 0) {
        _thumbScrollController.animateTo(
          scrollOffset.clamp(0.0, maxScroll),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _thumbScrollController.dispose();
    _isPostingNotifier.dispose();
    super.dispose();
  }

  // Future<void> _postToStory() async {
  //   if (_isPostingNotifier.value) return;
  //   if (_images.isEmpty && _videos.isEmpty) {
  //     AppSnackbar.showError(
  //       'Please select at least one image or video.',
  //       context: context,
  //     );
  //     return;
  //   }
  //
  //   // Apply any text overlays added in this preview screen before posting.
  //   // await _applyOverlaysToImagesIfNeeded();
  //
  //   await _applyOverlaysToImagesIfNeeded();
  //   await Future.delayed(const Duration(milliseconds: 100)); // ensure write complete
  //
  //   await CreatePostService.submitStory(
  //     context: context,
  //     images: _images,
  //     videos: _videos,
  //     caption: '',
  //     hashtags: '',
  //     isPostingNotifier: _isPostingNotifier,
  //   );
  //
  //   // submitStory navigates to social nav on success; on failure we stay
  //   if (!mounted) return;
  //   _isPostingNotifier.value = false;
  // }

  Future<void> _postToStory() async {
    if (_images.isEmpty && _videos.isEmpty) {
      AppSnackbar.showError(
        'Please select at least one image or video.',
        context: context,
      );
      return;
    }

    // ✅ 1. Instant Navigation (NO WAIT)
    context.go(AppRoutes.socialNavigation); // ya jo bhi tumhara main screen hai

    // ✅ 2. Background me kaam chalu karo (NO await)
    Future(() async {
      try {
        await _applyOverlaysToImagesIfNeeded();

        await CreatePostService.submitStory(
          context: context,
          images: _images,
          videos: _videos,
          caption: '',
          hashtags: '',
          isPostingNotifier: _isPostingNotifier,
        );
      } catch (e) {
        debugPrint("Story upload error: $e");
      }
    });
  }

  Future<void> _openGalleryPicker() async {
    final result = await AddImageBottomSheet.show(
      context,
      shouldNavigate: false,
    );
    if (!mounted || result == null) return;

    final map = result as Map<String, dynamic>?;
    if (map == null) return;

    final newImages = map['images'] is List
        ? List<SelectedImage>.from(map['images'] as List)
        : <SelectedImage>[];
    final newVideos = map['videos'] is List
        ? List<SelectedVideo>.from(map['videos'] as List)
        : <SelectedVideo>[];

    if (newImages.isEmpty && newVideos.isEmpty) return;

    _videoController?.dispose();
    _videoController = null;

    setState(() {
      _images = [..._images, ...newImages];
      _videos = [..._videos, ...newVideos];
      _currentIndex = _images.length + _videos.length - 1;
    });

    _initVideoForIndex(_currentIndex);
  }

  Future<void> _navigateToCreate() async {
    // Apply any text overlays added in this preview screen before navigating.
    // await _applyOverlaysToImagesIfNeeded();

    await _applyOverlaysToImagesIfNeeded();
    await Future.delayed(const Duration(milliseconds: 100)); // ensure write complete

    final items = _allMedia;
    final fallbackVideoOverlays = <SocialTextOverlayItem>[];
    for (final entry in _overlayPerIndex.entries) {
      final idx = entry.key;
      if (idx < 0 || idx >= items.length) continue;
      if (!items[idx].isVideo) continue;
      // Burned videos use a temp path containing `video_overlay_`; if FFmpeg failed,
      // keep Flutter overlays so create-post preview still matches the editor.
      if (!items[idx].path.contains('video_overlay_')) {
        fallbackVideoOverlays.add(entry.value);
      }
    }

    final extra = <String, dynamic>{'images': _images, 'videos': _videos};
    if (widget.createPostExtras != null) {
      extra.addAll(widget.createPostExtras!);
    }
    if (fallbackVideoOverlays.isNotEmpty) {
      extra['textOverlays'] = fallbackVideoOverlays;
    }
    context.push(AppRoutes.socialCreatePost, extra: extra);
  }

  Widget _buildMediaPreview() {
    final items = _allMedia;
    if (items.isEmpty) {
      return Container(
        color: const Color(0xFF2A2A2A),
        child: Center(
          child: Icon(
            Icons.image_outlined,
            size: 80.w,
            color: Colors.white.withOpacity(0.3),
          ),
        ),
      );
    }

    final index = _currentIndex.clamp(0, items.length - 1);
    final item = items[index];

    if (item.isVideo && _videoController != null) {
      if (_videoController!.value.isInitialized) {
        final videoOverlay = _overlayPerIndex[index];
        final videoWidget = FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _videoController!.value.size.width,
            height: _videoController!.value.size.height,
            child: VideoPlayer(_videoController!),
          ),
        );

        if (videoOverlay == null) {
          return videoWidget;
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            videoWidget,
            Center(
              child: _buildOverlayPreview(videoOverlay),
            ),
          ],
        );
      }
      return const Center(
        child: ThemedLoader(useLightColor: true),
      );
    }
    // For images, show the base image and, if present, a preview of the text
    // overlay that will be rendered onto the image when posting.
    final overlay = _overlayPerIndex[index];

    final imageWidget = Image.file(
      File(item.path),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );

    if (overlay == null) {
      return imageWidget;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        imageWidget,
        Center(
          child: _buildOverlayPreview(overlay),
        ),
      ],
    );
  }

  Widget _buildThumbnail(_MediaItem item, int index) {
    final isSelected = index == _currentIndex;
    return GestureDetector(
      onTap: () => _selectIndex(index),
      child: Container(
        width: 56.w,
        height: 56.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFF467E)
                : Colors.white.withOpacity(0.3),
            width: isSelected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: item.isVideo
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(item.path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF2A2A2A),
                      child: Icon(
                        Icons.videocam,
                        color: Colors.white54,
                        size: 24.w,
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      color: Colors.white.withOpacity(0.8),
                      size: 24.w,
                    ),
                  ),
                ],
              )
            : Image.file(
                File(item.path),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF2A2A2A),
                  child: Icon(
                    Icons.image,
                    color: Colors.white54,
                    size: 24.w,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildHorizontalMediaList() {
    final items = _allMedia;

    return SizedBox(
      height: 64.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: items.isEmpty
                ? const SizedBox.shrink()
                : ListView.separated(
                    controller: _thumbScrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => SizedBox(width: 8.w),
                    itemBuilder: (context, index) =>
                        _buildThumbnail(items[index], index),
                  ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: _openGalleryPicker,
            child: Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(Icons.add, color: Colors.white, size: 24.w),
            ),
          ),
        ],
      ),
    );
  }

  /// Small preview widget for the text overlay in the preview screen.
  Widget _buildOverlayPreview(SocialTextOverlayItem item) {
    final displayText = item.isUppercase ? item.text.toUpperCase() : item.text;

    final textWidget = Text(
      displayText,
      textAlign: item.alignment,
      style: GoogleFonts.poppins(
        color: item.color,
        fontSize: item.fontSize.sp,
        fontWeight: item.fontWeight,
        fontStyle: item.fontStyle,
      ),
    );

    if (!item.hasBackground) return textWidget;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: (item.backgroundColor ?? Colors.black.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: textWidget,
    );
  }

  /// Apply any configured text overlays onto the underlying image files.
  // Future<void> _applyOverlaysToImagesIfNeeded() async {
  //   if (_overlayPerIndex.isEmpty) return;
  //
  //   final items = _allMedia;
  //   for (final entry in _overlayPerIndex.entries) {
  //     final mediaIndex = entry.key;
  //     if (mediaIndex < 0 || mediaIndex >= items.length) continue;
  //
  //     final mediaItem = items[mediaIndex];
  //     if (mediaItem.isVideo) continue;
  //
  //     final overlay = entry.value;
  //     final file = File(mediaItem.path);
  //     // await _renderTextOverlayOnImage(file, overlay);
  //     await _renderTextOverlayOnImage(file, overlay);
  //
  //     /// 🔥 IMPORTANT FIX
  //     _images = List.from(_images); // force refresh updated files
  //   }
  // }

  Future<void> _applyOverlaysToImagesIfNeeded() async {
    if (_overlayPerIndex.isEmpty) return;

    final items = _allMedia;

    for (final entry in _overlayPerIndex.entries) {
      final mediaIndex = entry.key;

      if (mediaIndex < 0 || mediaIndex >= items.length) continue;

      final mediaItem = items[mediaIndex];
      final overlay = entry.value;
      final file = File(mediaItem.path);

      if (mediaItem.isVideo) {
        debugPrint("🎬 APPLYING TEXT ON VIDEO: ${file.path}");
        final newPath = await _renderTextOverlayOnVideo(file, overlay);
        if (newPath != null) {
          final videoIndex = _videos.indexWhere((v) => v.path == mediaItem.path);
          if (videoIndex != -1) {
            final updatedVideos = List<SelectedVideo>.from(_videos);
            updatedVideos[videoIndex] = SelectedVideo(
              id: _videos[videoIndex].id,
              path: newPath,
            );
            _videos = updatedVideos;
          }
        }
      } else {
        debugPrint("🔥 APPLYING TEXT ON IMAGE: ${file.path}");
        await _renderTextOverlayOnImage(file, overlay);
        _images = List.from(_images);
      }
    }

    setState(() {
      _images = List.from(_images);
      _videos = List.from(_videos);
    });
  }
  /// Render a single text overlay onto the given image file.
  Future<void> _renderTextOverlayOnImage(
    File file,
    SocialTextOverlayItem overlay,
  ) async {
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final uiImage = frame.image;
      final imageWidth = uiImage.width.toDouble();
      final imageHeight = uiImage.height.toDouble();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, imageWidth, imageHeight),
      );

      final paint = Paint();
      canvas.drawImage(uiImage, Offset.zero, paint);

      final displayText =
          overlay.isUppercase ? overlay.text.toUpperCase() : overlay.text;

      // Scale font size relative to image width to keep proportions reasonable.
      // final baseFontSize = overlay.fontSize;
      final scaledFontSize = imageWidth * 0.06; // dynamic scale

      final textStyle = TextStyle(
        color: overlay.color,
        fontSize: scaledFontSize,
        fontWeight: overlay.fontWeight,
        fontStyle: overlay.fontStyle,
        fontFamily: GoogleFonts.poppins().fontFamily,
      );

      final textPainter = TextPainter(
        text: TextSpan(text: displayText, style: textStyle),
        textAlign: overlay.alignment,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(
        minWidth: 0,
        maxWidth: imageWidth * 0.9,
      );

      // Center horizontally and place slightly above the bottom.
      // final dx = (imageWidth - textPainter.width) / 2;
      // final dy = imageHeight * 0.75 - textPainter.height / 2;

      final dx = (imageWidth - textPainter.width) / 2;
      final dy = (imageHeight - textPainter.height) / 2; // ✅ CENTER FIX

      if (overlay.hasBackground) {
        const paddingX = 10.0;
        const paddingY = 6.0;
        final bgRect = Rect.fromLTWH(
          dx - paddingX,
          dy - paddingY,
          textPainter.width + paddingX * 2,
          textPainter.height + paddingY * 2,
        );
        final bgColor =
            overlay.backgroundColor ?? Colors.black.withOpacity(0.5);
        final bgPaint = Paint()
          ..color = bgColor
          ..style = PaintingStyle.fill;
        canvas.drawRRect(
          RRect.fromRectAndRadius(bgRect, const Radius.circular(12)),
          bgPaint,
        );
      }

      textPainter.paint(canvas, Offset(dx, dy));

      final picture = recorder.endRecording();
      final renderedImage =
          await picture.toImage(imageWidth.toInt(), imageHeight.toInt());
      final byteData =
          await renderedImage.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        final pngBytes = byteData.buffer.asUint8List();
        final pngImage = img.decodeImage(pngBytes);
        if (pngImage != null) {
          final jpgBytes = img.encodeJpg(pngImage, quality: 95);
          await file.writeAsBytes(jpgBytes, flush: true);
        }
      }

      uiImage.dispose();
      picture.dispose();
      renderedImage.dispose();
    } catch (e) {
      debugPrint('Error rendering text overlay on preview image: $e');
    }
  }

  /// Burns [overlay] text into [file] using FFmpeg.
  /// Returns the path of the new converted video file, or null on failure.
  /// The original file is NOT modified.
  Future<String?> _renderTextOverlayOnVideo(
    File file,
    SocialTextOverlayItem overlay,
  ) async {
    try {
      if (!await file.exists()) {
        debugPrint('Video file does not exist: ${file.path}');
        return null;
      }

      // Get actual video dimensions via FFprobe; fall back to screen size
      final screenSize = MediaQuery.of(context).size;
      int videoWidth = screenSize.width.round();
      int videoHeight = screenSize.height.round();
      try {
        final probeSession = await FFprobeKit.getMediaInformation(file.path);
        final info = await probeSession.getMediaInformation();
        if (info != null) {
          for (final stream in info.getStreams()) {
            final w = stream.getWidth();
            final h = stream.getHeight();
            if (w != null && h != null && w > 0 && h > 0) {
              videoWidth = w;
              videoHeight = h;
              break;
            }
          }
        }
      } catch (e) {
        debugPrint('FFprobe failed, using screen dimensions: $e');
      }

      // Use writable temp directory — gallery paths may be read-only
      final tempDir = await getTemporaryDirectory();

      // Render overlay to a transparent PNG
      final pngPath = await _renderOverlaysToPng(
        [overlay],
        videoWidth,
        videoHeight,
        screenSize,
        tempDir.path,
      );

      if (pngPath == null) {
        debugPrint('❌ Failed to render overlay PNG');
        return null;
      }

      final outputPath =
          '${tempDir.path}/video_overlay_${DateTime.now().millisecondsSinceEpoch}.mp4';

      debugPrint('🎬 Burning text overlay into video...');
      debugPrint('Input:  ${file.path}');
      debugPrint('Output: $outputPath');

      final args = <String>[
        '-y',
        '-i', file.path,
        '-loop', '1', '-i', pngPath,
        '-filter_complex', '[0:v][1:v]overlay=0:0:shortest=1',
        '-map', '0:a?',
        '-c:v', 'libx264',
        '-preset', 'ultrafast',
        '-crf', '23',
        '-pix_fmt', 'yuv420p',
        '-c:a', 'aac',
        '-b:a', '128k',
        outputPath,
      ];

      final session = await FFmpegKit.executeWithArguments(args);
      final returnCode = await session.getReturnCode();

      // Clean up temp PNG
      try { await File(pngPath).delete(); } catch (_) {}

      debugPrint('FFmpeg return code: $returnCode');

      if (ReturnCode.isSuccess(returnCode)) {
        final outputFile = File(outputPath);
        if (await outputFile.exists()) {
          debugPrint('✅ Video overlay burning successful: $outputPath');
          return outputPath;
        }
        debugPrint('❌ Output file not found after FFmpeg');
        return null;
      }

      final logs = await session.getOutput();
      debugPrint('❌ FFmpeg failed: $returnCode\n$logs');
      return null;
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to render text overlay on video: $e\n$stackTrace');
      return null;
    }
  }

  /// Renders [overlays] to a transparent PNG at [videoWidth]x[videoHeight].
  /// Text is centered in the frame — matching how the preview page displays it.
  Future<String?> _renderOverlaysToPng(
    List<SocialTextOverlayItem> overlays,
    int videoWidth,
    int videoHeight,
    Size screenSize,
    String outputDir,
  ) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final safeScreenWidth = screenSize.width <= 0 ? 1.0 : screenSize.width;

      for (final overlay in overlays) {
        final text = overlay.isUppercase ? overlay.text.toUpperCase() : overlay.text;
        if (text.isEmpty) continue;

        final scaledFontSize =
            ((overlay.fontSize / safeScreenWidth) * videoWidth).clamp(10.0, 400.0);

        final textPainter = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: overlay.color,
              fontSize: scaledFontSize,
              fontWeight: overlay.fontWeight,
              fontStyle: overlay.fontStyle,
            ),
          ),
          textAlign: overlay.alignment,
          textDirection: TextDirection.ltr,
        );
        // Layout with max 90 % of video width so text never clips
        textPainter.layout(maxWidth: videoWidth * 0.9);

        // Center the text in the video frame (mirrors the Center() widget in the preview)
        final dx = (videoWidth - textPainter.width) / 2;
        final dy = (videoHeight - textPainter.height) / 2;

        if (overlay.hasBackground) {
          const padX = 10.0;
          const padY = 6.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                dx - padX,
                dy - padY,
                textPainter.width + padX * 2,
                textPainter.height + padY * 2,
              ),
              const Radius.circular(12),
            ),
            Paint()
              ..color = overlay.backgroundColor ?? Colors.black.withOpacity(0.5),
          );
        }

        textPainter.paint(canvas, Offset(dx, dy));
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(videoWidth, videoHeight);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) return null;

      final pngPath = '$outputDir/overlay_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(pngPath).writeAsBytes(byteData.buffer.asUint8List());
      return pngPath;
    } catch (e) {
      debugPrint('Error rendering overlay PNG: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full-screen media
          Positioned.fill(child: _buildMediaPreview()),

          // Top bar: back button (top-left) + Aa (top-right)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20.w,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      // onTap: _onTextOverlayTap,
                      onTap: () async {
                        final items = _allMedia;

                        if (items.isEmpty) return;

                        final index = _currentIndex.clamp(0, items.length - 1);

                        final result = await Navigator.push<SocialTextOverlayItem>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SocialCameraTextEditorPage(
                              item: _overlayPerIndex[index],
                            ),
                          ),
                        );

                        if (result != null) {
                          setState(() {
                            _overlayPerIndex[index] = result;
                          });
                        }
                      },
                      child: Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Aa',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom section: avatar + buttons
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                bottom: MediaQuery.of(context).padding.bottom + 24.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Thumbnails list + add icon
                  _buildHorizontalMediaList(),
                  SizedBox(height: 20.h),

                  // Your Story | Next buttons
                  Row(
                    children: [
                      // Your Story - post directly to story
                      Expanded(
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _isPostingNotifier,
                          builder: (context, isPosting, _) {
                            return GestureDetector(
                              onTap: isPosting ? null : _postToStory,
                              child: Container(
                                height: 52.h,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: const Color(0xFF9B5DE5),
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: isPosting
                                      ? SizedBox(
                                          width: 24.w,
                                          height: 24.w,
                                          child:
                                              const ThemedLoader(useLightColor: true, strokeWidth: 2),
                                        )
                                      : Text(
                                          'Your Story',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 12.w),
                      // Next - navigate to create screen
                      Expanded(
                        child: GestureDetector(
                          onTap: _navigateToCreate,
                          child: Container(
                            height: 52.h,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                              ),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Center(
                              child: Text(
                                'Next',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
