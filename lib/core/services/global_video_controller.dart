import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

/// Tracks active [VideoPlayerController] instances so feed media can be
/// paused when the dashboard is hidden (IndexedStack keeps widgets alive).
class GlobalVideoController {
  static final Set<VideoPlayerController> _controllers = {};

  static void register(VideoPlayerController controller) {
    _controllers.add(controller);
  }

  static void unregister(VideoPlayerController controller) {
    _controllers.remove(controller);
  }

  static Future<void> pauseAll() async {
    final copy = List<VideoPlayerController>.from(_controllers);
    for (final controller in copy) {
      try {
        await controller.pause();
      } catch (e) {
        debugPrint('GlobalVideoController.pauseAll error: $e');
      }
    }
  }
}
