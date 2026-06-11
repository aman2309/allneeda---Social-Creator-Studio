import 'package:mr_amani_customer_app/core/services/global_audio_controller.dart';
import 'package:mr_amani_customer_app/core/services/global_video_controller.dart';

/// Coordinates whether the main home feed (IndexedStack dashboard) may play media.
/// Profile/explore reel overlays keep the dashboard alive underneath; suspend home
/// playback so only one feed plays at a time.
class GlobalFeedPlayback {
  static bool _homeFeedActive = true;

  static bool get isHomeFeedActive => _homeFeedActive;

  static Future<void> suspendHomeFeed() async {
    _homeFeedActive = false;
    await GlobalVideoController.pauseAll();
    await GlobalAudioController.stopAll();
  }

  static void resumeHomeFeed() {
    _homeFeedActive = true;
  }
}

/// Identifies which feed surface owns a [DashboardFeedCard].
enum FeedPlaybackSource {
  home,
  overlay,
}
