import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/offline_media/data/models/offline_media_item.dart';
import 'package:video_player/video_player.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Full-screen viewer for offline saved media (image or video).
class SocialOfflineMediaViewerPage extends StatefulWidget {
  const SocialOfflineMediaViewerPage({
    super.key,
    required this.item,
  });

  final OfflineMediaItem item;

  @override
  State<SocialOfflineMediaViewerPage> createState() =>
      _SocialOfflineMediaViewerPageState();
}

class _SocialOfflineMediaViewerPageState
    extends State<SocialOfflineMediaViewerPage> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.item.mediaType == OfflineMediaType.video) {
      _initVideo();
    } else {
      _initialized = true;
    }
  }

  Future<void> _initVideo() async {
    try {
      final file = File(widget.item.localPath);
      if (!await file.exists()) {
        setState(() {
          _error = 'File not found';
          _initialized = true;
        });
        return;
      }
      _controller = VideoPlayerController.file(file);
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _initialized = true;
          _controller!.play();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _initialized = true;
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
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (widget.item.mediaType == OfflineMediaType.image)
              _buildImage()
            else
              _buildVideo(),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFF353536),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18.w,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Text(
                          widget.item.title.isNotEmpty
                              ? widget.item.title
                              : 'Offline media',
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontSize: 16.sp,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final file = File(widget.item.localPath);
    if (!file.existsSync()) {
      return Center(
        child: Text(
          'File not found',
          style: AppTypography.bodyMedium.copyWith(color: Colors.white),
        ),
      );
    }
    return Center(
      child: InteractiveViewer(
        child: Image.file(
          file,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildVideo() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48.w, color: Colors.white54),
            SizedBox(height: 16.h),
            Text(
              _error!,
              style: AppTypography.bodyMedium.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    if (!_initialized || _controller == null) {
      return const Center(
        child: ThemedLoader(useLightColor: true),
      );
    }
    return Center(
      child: AspectRatio(
        aspectRatio: _controller!.value.aspectRatio,
        child: VideoPlayer(_controller!),
      ),
    );
  }
}
