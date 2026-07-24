import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Renders [VideoPlayer] in an isolated subtree so feed UI rebuilds
/// (progress, likes, captions) do not recreate the texture every frame.
class FeedVideoSurface extends StatefulWidget {
  const FeedVideoSurface({
    super.key,
    required this.controller,
    required this.onTap,
    this.onDoubleTap,
  });

  final VideoPlayerController controller;
  final VoidCallback onTap;
  final VoidCallback? onDoubleTap;

  @override
  State<FeedVideoSurface> createState() => _FeedVideoSurfaceState();
}

class _FeedVideoSurfaceState extends State<FeedVideoSurface> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerUpdate);
  }

  @override
  void didUpdateWidget(covariant FeedVideoSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerUpdate);
      widget.controller.addListener(_onControllerUpdate);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    super.dispose();
  }

  void _onControllerUpdate() {
    final size = widget.controller.value.size;
    if (size.width > 0 && size.height > 0 && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    // Defensive check: if controller is disposed, accessing value might throw.
    // video_player doesn't provide isDisposed, so we try-catch as a last resort
    // to avoid crashing the whole feed.
    VideoPlayerValue value;
    try {
      value = widget.controller.value;
    } catch (_) {
      return const SizedBox.expand(
        child: ColoredBox(color: Colors.black),
      );
    }

    if (!value.isInitialized) {
      return const SizedBox.expand(
        child: ColoredBox(color: Colors.black),
      );
    }

    final size = value.size;

    if (value.hasError) {
      return const SizedBox.expand(
        child: Center(child: Icon(Icons.error, color: Colors.white)),
      );
    }

    Widget player;
    if (size.width > 0 && size.height > 0) {
      player = FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment.center,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: VideoPlayer(widget.controller),
        ),
      );
    } else {
      player = SizedBox.expand(child: VideoPlayer(widget.controller));
    }

    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        child: player,
      ),
    );
  }
}
