import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';

/// Picks [BoxFit] for feed photos from image vs viewport aspect ratio.
///
/// - Square / landscape: [BoxFit.contain] so the full image is visible.
/// - Very tall portraits: [BoxFit.contain] (same — no vertical crop).
/// - Moderately tall portraits: [BoxFit.fitWidth] to fill width without side bars.
class FeedAdaptiveImage extends StatefulWidget {
  const FeedAdaptiveImage({
    super.key,
    required this.imagePath,
    this.isTextPost = false,
    this.forceFit,
  });

  final String imagePath;
  final bool isTextPost;
  final BoxFit? forceFit;

  /// When [imageAr] / [viewAr] is below this, the photo is treated as very tall
  /// and shown with [BoxFit.contain] instead of [BoxFit.fitWidth].
  static const double veryTallThreshold = 0.78;

  static BoxFit fitForAspectRatio({
    required double imageWidth,
    required double imageHeight,
    required double viewportWidth,
    required double viewportHeight,
    bool isTextPost = false,
  }) {
    if (isTextPost) return BoxFit.fill;
    if (imageWidth <= 0 ||
        imageHeight <= 0 ||
        viewportWidth <= 0 ||
        viewportHeight <= 0) {
      return BoxFit.contain;
    }

    final imageAr = imageWidth / imageHeight;
    final viewAr = viewportWidth / viewportHeight;

    // Square or wider than the screen (e.g. 1:1 greeting cards) — never crop.
    if (imageAr >= viewAr) {
      return BoxFit.contain;
    }

    // Taller than the screen (portrait photos).
    final tallness = imageAr / viewAr;
    if (tallness < veryTallThreshold) {
      return BoxFit.contain;
    }
    return BoxFit.fitWidth;
  }

  static bool needsLetterboxBackground(BoxFit fit) =>
      fit == BoxFit.contain || fit == BoxFit.fitWidth;

  @override
  State<FeedAdaptiveImage> createState() => _FeedAdaptiveImageState();
}

class _FeedAdaptiveImageState extends State<FeedAdaptiveImage> {
  Size? _imageSize;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  @override
  void initState() {
    super.initState();
    _resolveImageSize();
  }

  @override
  void didUpdateWidget(FeedAdaptiveImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      _clearImageStream();
      _imageSize = null;
      _resolveImageSize();
    }
  }

  @override
  void dispose() {
    _clearImageStream();
    super.dispose();
  }

  void _clearImageStream() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
  }

  void _resolveImageSize() {
    final provider = _imageProvider(widget.imagePath);
    if (provider == null) return;

    _clearImageStream();
    final stream = provider.resolve(const ImageConfiguration());
    _imageStream = stream;
    _imageListener = ImageStreamListener(
      (ImageInfo info, bool _) {
        if (!mounted) return;
        setState(() {
          _imageSize = Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          );
        });
      },
      onError: (_, __) {},
    );
    stream.addListener(_imageListener!);
  }

  ImageProvider? _imageProvider(String path) {
    if (path.isEmpty) return null;
    if (_isNetworkUrl(path)) {
      return NetworkImage(path);
    }
    if (path.startsWith('assets/')) {
      return AssetImage(path);
    }
    final localPath = _resolveLocalPath(path);
    if (localPath != null && File(localPath).existsSync()) {
      return FileImage(File(localPath));
    }
    return null;
  }

  bool _isNetworkUrl(String url) =>
      url.startsWith('http://') || url.startsWith('https://');

  String? _resolveLocalPath(String path) {
    if (_isNetworkUrl(path)) return null;
    if (path.startsWith('file://')) {
      return Uri.parse(path).path;
    }
    if (path.startsWith('/') && File(path).existsSync()) {
      return path;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imagePath.isEmpty) {
      return Container(
        color: Colors.grey[900],
        child: const Center(
          child: Icon(
            Icons.image_not_supported,
            color: Colors.white54,
            size: 48,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final fit =
            widget.forceFit ??
            (_imageSize != null
                ? FeedAdaptiveImage.fitForAspectRatio(
                    imageWidth: _imageSize!.width,
                    imageHeight: _imageSize!.height,
                    viewportWidth: viewport.width,
                    viewportHeight: viewport.height,
                    isTextPost: widget.isTextPost,
                  )
                : BoxFit.contain);

        final image = _buildImage(
          path: widget.imagePath,
          fit: fit,
          width: viewport.width,
          height: viewport.height,
        );

        if (!FeedAdaptiveImage.needsLetterboxBackground(fit)) {
          return SizedBox.expand(child: image);
        }

        return ColoredBox(
          color: Colors.black,
          child: SizedBox(
            width: viewport.width,
            height: viewport.height,
            child: image,
          ),
        );
      },
    );
  }

  Widget _buildImage({
    required String path,
    required BoxFit fit,
    required double width,
    required double height,
  }) {
    final alignment = Alignment.center;

    if (_isNetworkUrl(path)) {
      return AppCachedNetworkImage(
        imageUrl: path,
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
      );
    }

    final localPath = _resolveLocalPath(path);
    if (localPath != null) {
      return Image.file(
        File(localPath),
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        errorBuilder: (_, __, ___) => _errorPlaceholder(),
      );
    }

    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        errorBuilder: (_, __, ___) => _errorPlaceholder(),
      );
    }

    return _errorPlaceholder();
  }

  Widget _errorPlaceholder() {
    return Container(
      color: Colors.grey[900],
      child: const Center(
        child: Icon(
          Icons.image_not_supported,
          color: Colors.white54,
          size: 48,
        ),
      ),
    );
  }
}
