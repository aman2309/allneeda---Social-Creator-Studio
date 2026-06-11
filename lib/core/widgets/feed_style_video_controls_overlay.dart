import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/utils/video_duration_helper.dart';
import 'package:video_player/video_player.dart';

/// Seek bar, elapsed time, and center play icon — matches dashboard/profile feed UX.
class FeedStyleVideoControlsOverlay extends StatefulWidget {
  const FeedStyleVideoControlsOverlay({
    super.key,
    required this.controller,
    required this.isInitialized,
    required this.progressNotifier,
    this.bottomOffset = 0,
    this.enabled = true,
  });

  final VideoPlayerController controller;
  final bool isInitialized;
  final ValueNotifier<double> progressNotifier;
  /// Lifts seek bar and time above bottom UI (e.g. comment input on single post).
  final double bottomOffset;
  /// When false, ignores controller updates (e.g. page is closing).
  final bool enabled;

  @override
  State<FeedStyleVideoControlsOverlay> createState() =>
      _FeedStyleVideoControlsOverlayState();
}

class _FeedStyleVideoControlsOverlayState
    extends State<FeedStyleVideoControlsOverlay> {
  bool _showSeekUI = false;
  bool _isDragging = false;
  double _dragProgress = 0.0;
  Duration? _resolvedDuration;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerUpdate);
  }

  @override
  void didUpdateWidget(covariant FeedStyleVideoControlsOverlay oldWidget) {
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
    if (!mounted || !widget.enabled) return;
    final duration = widget.controller.value.duration;
    if (duration.inMilliseconds > 0) {
      _resolvedDuration = duration;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) setState(() {});
    });
  }

  void _togglePlayback() {
    if (!widget.isInitialized || !widget.enabled) return;
    if (widget.controller.value.isPlaying) {
      widget.controller.pause();
    } else {
      widget.controller.play();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) setState(() {});
    });
  }

  void _seekToRelativePosition(double relative) {
    if (!widget.isInitialized) return;
    final duration = effectiveVideoDuration(
      widget.controller,
      _resolvedDuration,
    );
    if (duration.inMilliseconds <= 0) return;
    widget.controller.seekTo(duration * relative.clamp(0.0, 1.0));
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Duration _position() {
    return effectiveVideoPosition(controller: widget.controller);
  }

  Duration _duration() {
    return effectiveVideoDuration(widget.controller, _resolvedDuration);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isInitialized) return const SizedBox.shrink();

    final isPlaying = widget.controller.value.isPlaying;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _togglePlayback,
            child: const SizedBox.expand(),
          ),
        ),
        if (!isPlaying)
          Center(
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  padding: EdgeInsets.all(14.r),
                  child: Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 45.sp,
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: widget.bottomOffset,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapDown: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              final local = box.globalToLocal(details.globalPosition);
              final relative = (local.dx / box.size.width).clamp(0.0, 1.0);
              _seekToRelativePosition(relative);
              setState(() => _showSeekUI = true);
              Future.delayed(const Duration(milliseconds: 600), () {
                if (mounted) setState(() => _showSeekUI = false);
              });
            },
            onHorizontalDragStart: (_) {
              setState(() {
                _isDragging = true;
                _showSeekUI = true;
              });
            },
            onHorizontalDragUpdate: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              final local = box.globalToLocal(details.globalPosition);
              final relative = (local.dx / box.size.width).clamp(0.0, 1.0);
              setState(() => _dragProgress = relative);
            },
            onHorizontalDragEnd: (_) {
              _seekToRelativePosition(_dragProgress);
              setState(() => _isDragging = false);
              Future.delayed(const Duration(milliseconds: 800), () {
                if (mounted) setState(() => _showSeekUI = false);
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
                    valueListenable: widget.progressNotifier,
                    builder: (context, videoProgress, _) {
                      final progress =
                          _isDragging ? _dragProgress : videoProgress;
                      return Stack(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            width: constraints.maxWidth * progress,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF51A2FF),
                                  Color(0xFFAD46FF),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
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
        ),
        Positioned(
          left: 12.w,
          right: 12.w,
          bottom: widget.bottomOffset + 10.h,
          child: ValueListenableBuilder<double>(
            valueListenable: widget.progressNotifier,
            builder: (context, _, __) {
              final position = _position();
              final duration = _duration();
              return Row(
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
              );
            },
          ),
        ),
      ],
    );
  }
}
