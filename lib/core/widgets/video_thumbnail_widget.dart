import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:video_player/video_player.dart';

/// Widget that displays a thumbnail extracted from a video URL
/// Uses video_player to extract the first frame of the video
class VideoThumbnailWidget extends StatefulWidget {
  const VideoThumbnailWidget({
    super.key,
    required this.videoUrl,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  final String videoUrl;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  State<VideoThumbnailWidget> createState() => _VideoThumbnailWidgetState();
}

class _VideoThumbnailWidgetState extends State<VideoThumbnailWidget> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(UrlUtil.fixDigitalOceanUrl(widget.videoUrl)),
      );

      await _controller!.initialize();

      // Seek to first frame (0 seconds)
      await _controller!.seekTo(Duration.zero);
      // Pause the video
      await _controller!.pause();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing video thumbnail: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return widget.errorWidget ??
          Container(
            color: Colors.grey.withOpacity(0.3),
            child: Icon(
              Icons.broken_image,
              color: Colors.white.withOpacity(0.5),
              size: 24,
            ),
          );
    }

    // if (!_isInitialized || _controller == null) {
    //   return widget.placeholder ??
    //       Container(
    //         color: Colors.grey.withOpacity(0.3),
    //         child: const Center(
    //           child: const ThemedLoader(
    //             strokeWidth: 2,
    //           ),
    //         ),
    //       );
    // }

    if (!_isInitialized || _controller == null) {
      return widget.placeholder ??
          Shimmer.fromColors(
            baseColor: Colors.grey[800]!,
            highlightColor: Colors.grey[700]!,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          );
    }
    return VideoPlayer(_controller!);
  }
}
