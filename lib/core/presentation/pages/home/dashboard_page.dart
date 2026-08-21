import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audio_session/audio_session.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/navigation/route_observer.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/explore_page.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/business/reels/business_challenge_overlay.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/local/reels/local_challenge_overlay.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/opinion/reels/opinion_overlay.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/reels/quick_vote_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/reels/quick_vote_overlay.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/rating/reels/media_reply_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/rating/reels/rating_overlay.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/rating/reels/reply_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/rating/reels/text_reply_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/vs_challenge/reels/vs_challenge_bottomsheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/vs_challenge/reels/vs_challenge_overlay.dart';
import 'package:mr_amani_customer_app/features/live/presentation/pages/social_live_streams_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_comments_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/providers/people_you_may_know_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_follow_buddies_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_more_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/story/story_view_page.dart'
    show UserStoryGroup;
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/emoji_picker_widget.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/heart_animation_widget.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart'
    show emotionTagToEmoji;
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/core/services/global_audio_controller.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/core/services/global_video_controller.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/services/audius_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart'
    show Song;
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/feed_adaptive_image.dart';
import 'package:mr_amani_customer_app/core/widgets/feed_video_surface.dart';
import 'package:mr_amani_customer_app/core/widgets/dashboard_header.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/core/utils/business_tag_display_helper.dart';
import 'package:mr_amani_customer_app/features/business_tag/data/business_tag_lookup.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:mr_amani_customer_app/core/utils/video_duration_helper.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/onboarding/data/home_tour_storage.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/utils/home_tour_keys.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/widgets/home_tour_coach_mark.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/story_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_challenge_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/utils/reel_allow_comments_lookup.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/social_vote_overlay.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/share_reel_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'dart:async';

part 'dashboard_stories_widgets.dart';
part 'dashboard_feed_card.dart';
part 'dashboard_pip_player.dart';
part 'dashboard_feed_overlays.dart';
part 'dashboard_creator_chip.dart';
part 'dashboard_action_rail.dart';
part 'dashboard_bottom_bar.dart';
part 'dashboard_feed_item_data.dart';
part 'dashboard_feed_shimmer.dart';

String _fixMediaUrl(String? url) => UrlUtil.fixDigitalOceanUrl(url);

/// Main dashboard page with social media feed
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.showBottomNav = true,
    this.initialTabIndex,
    this.shouldRefresh = false,
    this.onLiveFullScreenChanged,
    this.homeTourKeys,
  });

  final bool showBottomNav;
  final int? initialTabIndex;
  final bool shouldRefresh;

  /// Called with `true` when the Live tab becomes the active tab (so the
  /// live feed can go full-screen, hiding the app's own header/bottom nav)
  /// and `false` when leaving it.
  final ValueChanged<bool>? onLiveFullScreenChanged;

  /// Coach-mark target keys for the first-run home tour (null outside the
  /// main navigation shell, e.g. in previews/tests).
  final HomeTourKeys? homeTourKeys;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with WidgetsBindingObserver, RouteAware {
  final PageController _pageController = PageController();
  late int _selectedTabIndex;
  bool _hasInitialized = false;
  bool _shouldRefresh = false;
  bool _shouldLoadTabReels = false;
  int? _pendingTabIndex;
  bool _isLoadingReelsInitiated = false;
  bool _isLoadingStoriesInitiated = false;
  bool _isPageVisible = true; // Track if page is visible
  bool _isLoadingMoreReels =
      false; // Track if loading more reels for pagination
  int _currentReelPage = 1; // Track current page for reels pagination
  int _lastPaginationCheckPage = -1; // Throttle: only check when page changes
  bool _hasScheduledInitialLoad = false; // Track if initial load is scheduled
  bool _hasScheduledRefresh = false; // Track if refresh is scheduled
  bool _hasScheduledTabLoad = false; // Track if tab load is scheduled
  bool _isFeedScrolling = false;
  bool _homeTourTriggered = false; // First-run home tour shown at most once
  bool _showScrollHintIndicator = false; // Visible only while tour is active
  // Cached at listener-attach time so dispose() can remove the listener
  // without reading an ancestor via context, which is unsafe once the
  // widget tree is being torn down.
  SocialReelProvider? _homeTourReelProvider;

  // Notifier to control video playback
  final ValueNotifier<bool> _isVideoPlayingNotifier = ValueNotifier<bool>(true);
  // Notifier to track current video index
  final ValueNotifier<int> _currentVideoIndexNotifier = ValueNotifier<int>(0);
  // 0 on offline/mobile, 1 on Wi-Fi/Ethernet. A depth of 1 produces the
  // previous/current/next three-controller window.
  final ValueNotifier<int> _videoPreloadDepthNotifier = ValueNotifier<int>(0);
  StreamSubscription<List<ConnectivityResult>>? _preloadConnectivitySub;

  // Memoizes the reel -> feed-item-view-model mapping so it's only redone
  // when the underlying reel content actually changes structurally
  // (SocialReelProvider.feedContentRevision), not on every notifyListeners()
  // — e.g. a like/comment/save count update, which mounted cards already
  // track locally and never read back from this mapping.
  int? _memoFeedContentRevision;
  int? _memoCurrentUserId;
  List<DashboardFeedItemData> _memoFeedItems = const <DashboardFeedItemData>[];

  List<DashboardTab> _tabs = [];

  bool get _isCurrentRoute => ModalRoute.of(context)?.isCurrent ?? true;

  void _recordVisibleReelView(SocialReelProvider reelProvider, int index) {
    if (!mounted) return;

    if (index < 0 || index >= reelProvider.reels.length) {
      return;
    }

    final reel = reelProvider.reels[index];

    final realPostId = reel.realPostId;

    if (realPostId == null || realPostId <= 0) {
      return;
    }

    debugPrint(
      'Dashboard: recording reel view '
      'index=$index realPostId=$realPostId',
    );

    unawaited(reelProvider.recordReelView(realPostId));
  }

  void stopAllMedia() {
    try {
      _isPageVisible = false;
      _isVideoPlayingNotifier.value = false;
      _currentVideoIndexNotifier.value = -1;
      unawaited(GlobalFeedPlayback.suspendHomeFeed());
      setState(() {});
    } catch (e) {
      debugPrint('stopAllMedia error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize selected tab index from route parameter or default to 0
    _selectedTabIndex = widget.initialTabIndex ?? 0;
    if (_selectedTabIndex == 6) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onLiveFullScreenChanged?.call(true);
      });
    }

    // If shouldRefresh is passed (e.g., after creating a post), set flag to refresh data
    if (widget.shouldRefresh) {
      _shouldRefresh = true;
      _hasInitialized = true;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        refreshData();
      });
    }
    _pageController.addListener(_onReelPageScroll);
    unawaited(_refreshVideoPreloadDepth());
    _preloadConnectivitySub = Connectivity().onConnectivityChanged.listen(
      _applyVideoPreloadConnectivity,
    );

    if (widget.homeTourKeys != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _homeTourReelProvider = context.read<SocialReelProvider>();
        _homeTourReelProvider!.addListener(_maybeShowHomeTour);
        _maybeShowHomeTour();
      });
    }

    _tabs = [
      DashboardTab(
        key: 'dashboardTabForMe',
        isSelected: _selectedTabIndex == 0,
      ),
      DashboardTab(
        key: 'dashboardTabExplore',
        isSelected: _selectedTabIndex == 1,
      ),
      DashboardTab(
        key: 'dashboardTabTrending',
        isSelected: _selectedTabIndex == 2,
      ),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      try {
        final state = GoRouterState.of(context);
        final uri = state.uri;

        final isIncremental = uri.queryParameters['incremental'] == 'true';

        if (isIncremental) {
          Future.delayed(const Duration(milliseconds: 800), () {
            if (!mounted) return;
            refreshIncremental();
          });
        }
      } catch (_) {}
    });
  }

  Future<void> _refreshVideoPreloadDepth() async {
    try {
      _applyVideoPreloadConnectivity(await Connectivity().checkConnectivity());
    } catch (_) {
      _videoPreloadDepthNotifier.value = 0;
    }
  }

  void _applyVideoPreloadConnectivity(List<ConnectivityResult> results) {
    final fastUnmetered =
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
    final depth = fastUnmetered ? 1 : 0;
    if (_videoPreloadDepthNotifier.value != depth) {
      _videoPreloadDepthNotifier.value = depth;
    }
  }

  @override
  void didPushNext() {
    // Called when a new route is pushed on top - pause video/audio/music
    pauseVideos();
  }

  @override
  void didPopNext() {
    // Do not auto-resume here. SocialMainNavigationPage resumes only when the
    // Home tab is active; resuming here caused home reels to play on Profile.
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Pause videos when app goes to background, resume when app comes to foreground
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _pauseVideos();
    } else if (state == AppLifecycleState.resumed && _isPageVisible) {
      _resumeVideos();
    }
  }

  @override
  void didUpdateWidget(DashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.shouldRefresh && !oldWidget.shouldRefresh) {
      _shouldRefresh = true;
      _hasScheduledRefresh = false;
      refreshData();
    }

    /// ✅ INCREMENTAL REFRESH (post create case)
    final routeName = ModalRoute.of(context)?.settings.name ?? "";

    if (routeName.contains('incremental=true')) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        refreshIncremental();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to route observer to pause video/audio when navigating away
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      appRouteObserver.subscribe(this, route);
    }
    // Check if this route is currently active
    _updatePageVisibility();

    // Load data when dependencies are available (only once)
    if (!_hasInitialized && !_hasScheduledInitialLoad && mounted) {
      _hasInitialized = true;
      _hasScheduledInitialLoad = true;

      if (widget.shouldRefresh) {
        debugPrint("🚀 NAVIGATION REFRESH TRIGGERED");

        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;

          debugPrint("🔥 CALLING refreshData()");
          refreshData(); // ✅ FORCE API CALL
        });
      }
      // Schedule API calls after frame is built (providers will be available)
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        try {
          final reelProvider = context.read<SocialReelProvider>();
          final storyProvider = context.read<StoryProvider>();

          // Load initial reels for selected tab
          if (!_isLoadingReelsInitiated &&
              reelProvider.reels.isEmpty &&
              !reelProvider.isLoading) {
            _isLoadingReelsInitiated = true;
            _currentReelPage = 1;
            _isLoadingMoreReels = false;
            _loadReelsForTab(reelProvider, _selectedTabIndex, page: 1);
          }

          // Load initial stories
          if (!_isLoadingStoriesInitiated &&
              storyProvider.stories.isEmpty &&
              !storyProvider.isLoading) {
            _isLoadingStoriesInitiated = true;
            final result = await Connectivity().checkConnectivity();

            if (result != ConnectivityResult.none) {
              storyProvider.loadAllStories();
              storyProvider.loadMyStories();
            } else {
              debugPrint("Offline: skipping story APIs");
            }
          }
        } catch (e) {
          // Providers not available yet, will retry on next didChangeDependencies
          _hasScheduledInitialLoad = false;
          _hasInitialized = false;
        }
      });
    }

    // Handle refresh request (from returning after post/story creation)
    if (_shouldRefresh && !_hasScheduledRefresh && mounted) {
      _hasScheduledRefresh = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) {
          _hasScheduledRefresh = false;
          return;
        }

        try {
          final reelProvider = context.read<SocialReelProvider>();
          final storyProvider = context.read<StoryProvider>();

          if (!reelProvider.isLoading && !storyProvider.isLoading) {
            _shouldRefresh = false;
            _hasScheduledRefresh = false;
            _isLoadingReelsInitiated = false;
            _isLoadingStoriesInitiated = false;

            // Reset to first page when refreshing
            if (_pageController.hasClients) {
              _pageController.jumpToPage(0);
            }
            // Reset pagination when refreshing
            _currentReelPage = 1;
            _isLoadingMoreReels = false;
            // Ensure video playback is enabled and set to first card
            _isVideoPlayingNotifier.value = true;
            _currentVideoIndexNotifier.value = 0;
            // Refresh reels based on selected tab
            _loadReelsForTab(reelProvider, _selectedTabIndex, page: 1);
            // Refresh stories - loadAllStories for others, loadMyStories for user's own
            final result = await Connectivity().checkConnectivity();

            if (result != ConnectivityResult.none) {
              storyProvider.loadAllStories();
              storyProvider.loadMyStories();
            } else {
              debugPrint("Offline: skipping story APIs");
            }
          } else {
            _hasScheduledRefresh = false;
          }
        } catch (e) {
          // Providers not available yet, will retry on next didChangeDependencies
          _hasScheduledRefresh = false;
        }
      });
    }

    // Handle tab change - load reels for selected tab
    if (_shouldLoadTabReels &&
        _pendingTabIndex != null &&
        !_hasScheduledTabLoad &&
        mounted) {
      _hasScheduledTabLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          _hasScheduledTabLoad = false;
          return;
        }

        try {
          final reelProvider = context.read<SocialReelProvider>();

          if (!reelProvider.isLoading) {
            _shouldLoadTabReels = false;
            _hasScheduledTabLoad = false;
            _isLoadingReelsInitiated = true;
            final tabIndex = _pendingTabIndex!;
            _pendingTabIndex = null;

            // Reset pagination when switching tabs
            _currentReelPage = 1;
            _isLoadingMoreReels = false;
            _loadReelsForTab(reelProvider, tabIndex, page: 1);
          } else {
            _hasScheduledTabLoad = false;
          }
        } catch (e) {
          // Providers not available yet, will retry on next didChangeDependencies
          _hasScheduledTabLoad = false;
        }
      });
    }
  }

  void _updatePageVisibility() {
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null) {
      final wasVisible = _isPageVisible;
      final isRouteCurrent = modalRoute.isCurrent;

      // Only PAUSE when route is not current (another route pushed on top)
      // Do NOT auto-resume here - the parent (SocialMainNavigationPage)
      // controls resuming via resumeVideos() based on which tab is visible
      if (wasVisible && !isRouteCurrent) {
        _isPageVisible = false;
        _pauseVideos();
      }
    }
  }

  void _pauseVideos() {
    _isVideoPlayingNotifier.value = false;
    _currentVideoIndexNotifier.value = -1;
    unawaited(GlobalFeedPlayback.suspendHomeFeed());
  }

  void _resumeVideos() {
    if (!_isCurrentRoute) return;

    GlobalFeedPlayback.resumeHomeFeed();
    _isVideoPlayingNotifier.value = true;
    // Restore current video index to the current page position
    if (_pageController.hasClients) {
      final currentPage = _pageController.page?.round() ?? 0;
      _currentVideoIndexNotifier.value = currentPage;
    } else {
      // If page controller not ready, default to first page
      _currentVideoIndexNotifier.value = 0;
    }
  }

  /// Public method to pause videos - called by parent when page is not visible
  void pauseVideos() {
    _isPageVisible = false;
    _pauseVideos();
  }

  /// Public method to resume videos - called by parent when page becomes visible
  void resumeVideos() {
    if (!_isCurrentRoute) return;

    _isPageVisible = true;
    _resumeVideos();
  }

  /// Called when the user swipes between reels in the feed.
  void _onFeedPageChanged(
    int index,
    SocialReelProvider reelProvider,
    int feedLength,
  ) {
    _currentVideoIndexNotifier.value = index;

    // ============================================================
    // REEL VIEW TRACKING
    // ============================================================
    _recordVisibleReelView(reelProvider, index);

    // ============================================================
    // EXISTING PLAYBACK LOGIC
    // ============================================================
    if (!_isFeedScrolling &&
        (_selectedTabIndex == 0 || _selectedTabIndex == 2)) {
      resumeVideos();
    }

    // ============================================================
    // EXISTING PREFETCH
    // ============================================================
    _prefetchUpcomingMedia(reelProvider, index);

    // ============================================================
    // EXISTING PAGINATION
    // ============================================================
    _loadMoreReelsIfNeeded(reelProvider, index, feedLength).catchError((error) {
      if (mounted) {
        _isLoadingMoreReels = false;
      }
    });
  }

  /// Warms upcoming feed content while the user is still scrolling, so
  /// arriving at the next post(s) doesn't show a blank poster or wait on a
  /// fresh video download. Poster/avatar images are prefetched
  /// unconditionally (cheap, deduped by cached_network_image); video byte
  /// warming reuses the existing [FeedVideoSourceCache] and is gated by the
  /// same Wi-Fi/Ethernet-only policy that already governs video controller
  /// preload, so it never adds cellular data usage.
  void _prefetchUpcomingMedia(
    SocialReelProvider reelProvider,
    int currentIndex,
  ) {
    if (!mounted) return;
    final reels = reelProvider.reels;
    if (reels.isEmpty) return;

    for (var offset = 1; offset <= 2; offset++) {
      final idx = currentIndex + offset;
      if (idx >= reels.length) break;
      _precacheReelPoster(reels[idx]);
    }

    if (_videoPreloadDepthNotifier.value <= 0) {
      return; // Cellular/offline: don't warm upcoming video bytes.
    }
    // current+1 already gets a full VideoPlayerController via the existing
    // preload window; warm current+2's bytes one step further ahead.
    final videoIdx = currentIndex + 2;
    if (videoIdx >= reels.length) return;
    final reel = reels[videoIdx];
    final isAudio = AudioPostUtils.isReelAudioPost(
      songImage: reel.songImage,
      postType: reel.postType,
      songs: reel.songs,
      videoUrls: reel.videoUrl,
      imageUrls: reel.image,
    );
    if (isAudio || reel.videoUrl.isEmpty) return;
    final url = _fixMediaUrl(reel.videoUrl.first);
    if (isNetworkVideoUrl(url)) {
      FeedVideoSourceCache.warmNetworkSource(url);
    }
  }

  void _precacheReelPoster(Reel reel) {
    final poster = reel.coverImage.isNotEmpty
        ? reel.coverImage
        : (reel.image.isNotEmpty ? reel.image.first : null);
    if (poster == null || poster.isEmpty) return;
    final fixed = _fixMediaUrl(poster);
    if (!(fixed.startsWith('http://') || fixed.startsWith('https://'))) {
      return;
    }
    unawaited(
      precacheImage(
        CachedNetworkImageProvider(fixed),
        context,
      ).catchError((_) {}),
    );
  }

  bool _onFeedScrollNotification(ScrollNotification notification) {
    // Ignore horizontal media carousels nested inside a feed card.
    if (notification.depth != 0) return false;

    if (notification is ScrollStartNotification) {
      _isFeedScrolling = true;
      // Pausing decoder playback while the PageView is moving reduces texture
      // and audio work during the gesture. The initialized surface stays on
      // screen, so the swipe does not flash or rebuild the post.
      _isVideoPlayingNotifier.value = false;
    } else if (notification is ScrollEndNotification) {
      _isFeedScrolling = false;
      if (_selectedTabIndex == 0 ||
          _selectedTabIndex == 2 ||
          _selectedTabIndex == 6) {
        resumeVideos();
      }
    }
    return false;
  }

  @override
  void deactivate() {
    // Pause videos when widget is deactivated (navigating away)
    _pauseVideos();
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    // Check if we need to refresh when page becomes active again
    // This handles the case when navigating back from create post/story
    if (widget.shouldRefresh) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          refreshData();
        }
      });
    }
  }

  /// Called when reel PageView scrolls - triggers pagination when near end
  void _onReelPageScroll() {
    if (!mounted || !_pageController.hasClients) return;
    try {
      final pos = _pageController.position;
      final viewportHeight = pos.viewportDimension;
      if (viewportHeight <= 0) return;
      final currentPage = (pos.pixels / viewportHeight).round().clamp(
        0,
        999999,
      );
      if (currentPage == _lastPaginationCheckPage) return;
      _lastPaginationCheckPage = currentPage;

      final reelProvider = context.read<SocialReelProvider>();
      final totalItems = reelProvider.reels.length;
      if (totalItems == 0) return;

      _loadMoreReelsIfNeeded(reelProvider, currentPage, totalItems);
    } catch (_) {}
  }

  @override
  void dispose() {
    _pageController.removeListener(_onReelPageScroll);
    _homeTourReelProvider?.removeListener(_maybeShowHomeTour);
    appRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _isVideoPlayingNotifier.dispose();
    _currentVideoIndexNotifier.dispose();
    _videoPreloadDepthNotifier.dispose();
    _preloadConnectivitySub?.cancel();
    super.dispose();
  }

  /// Shows the first-run home tour once the first reel card has data to
  /// anchor to, and only if it hasn't been shown before on this device.
  void _maybeShowHomeTour() {
    if (_homeTourTriggered || !mounted || widget.homeTourKeys == null) return;
    final reelProvider = _homeTourReelProvider;
    if (reelProvider == null || reelProvider.reels.isEmpty) return;

    _homeTourTriggered = true;
    reelProvider.removeListener(_maybeShowHomeTour);

    HomeTourStorage.hasSeenHomeTour().then((seen) async {
      if (seen || !mounted) return;

      // The scroll-hint graphic must be in the tree before the tour can
      // anchor to it, and should disappear again once the tour is over.
      setState(() => _showScrollHintIndicator = true);

      // Give the first card/header time to finish laying out. The Follow
      // button in particular depends on profile data resolving (isOwnPost/
      // isCreatorFollowed), which can lag behind the first paint, so poll
      // for it instead of relying on a single fixed delay.
      final followKey = widget.homeTourKeys!.followButtonKey;
      for (var attempt = 0; attempt < 15; attempt++) {
        await Future.delayed(const Duration(milliseconds: 200));
        if (!mounted) return;
        if (followKey.currentContext != null) break;
      }
      if (!mounted) return;
      HomeTourCoachMark.show(
        context,
        widget.homeTourKeys!,
        onDone: () {
          if (mounted) setState(() => _showScrollHintIndicator = false);
        },
        onScrollHintStepAdvanced: () {
          if (mounted) setState(() => _showScrollHintIndicator = false);
        },
      );
    });
  }

  /// Called when page becomes visible to load data (lazy loading pattern)
  void loadPageData() {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;

    // Schedule API calls after frame is built (providers will be available)
    if (!_hasScheduledInitialLoad) {
      _hasScheduledInitialLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        try {
          final reelProvider = context.read<SocialReelProvider>();
          final storyProvider = context.read<StoryProvider>();

          // Load initial reels for selected tab
          if (!_isLoadingReelsInitiated &&
              reelProvider.reels.isEmpty &&
              !reelProvider.isLoading) {
            _isLoadingReelsInitiated = true;
            _currentReelPage = 1;
            _isLoadingMoreReels = false;
            _loadReelsForTab(reelProvider, _selectedTabIndex, page: 1);
          }

          // Load initial stories
          if (!_isLoadingStoriesInitiated &&
              storyProvider.stories.isEmpty &&
              !storyProvider.isLoading) {
            _isLoadingStoriesInitiated = true;
            final result = await Connectivity().checkConnectivity();

            if (result != ConnectivityResult.none) {
              storyProvider.loadAllStories();
              storyProvider.loadMyStories();
            } else {
              debugPrint("Offline: skipping story APIs");
            }
          }
        } catch (e) {
          // Providers not available yet, will retry via didChangeDependencies
          _hasScheduledInitialLoad = false;
          _hasInitialized = false;
        }
      });
    }
  }

  /// Called to refresh reels and stories data
  void refreshData() {
    if (!mounted) return;

    // Reset all flags to allow fresh reload
    _shouldRefresh = true;
    _hasScheduledRefresh = false;
    _isLoadingReelsInitiated = false;
    _isLoadingStoriesInitiated = false;
    _currentReelPage = 1;
    _isLoadingMoreReels = false;

    // Reset to first page when refreshing
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }

    if (_isCurrentRoute) {
      // Ensure home feed playback is allowed and notify visible cards to play
      _isPageVisible = true;
      GlobalFeedPlayback.resumeHomeFeed();
      _isVideoPlayingNotifier.value = true;
      _currentVideoIndexNotifier.value = 0;
    } else {
      _isPageVisible = false;
      _isVideoPlayingNotifier.value = false;
      _currentVideoIndexNotifier.value = -1;
    }

    // Trigger refresh immediately with multiple attempts to ensure it works
    _performRefresh(attempt: 1);
  }

  /// Called to refresh only incremental changes (used after creating/deleting posts)
  void refreshIncremental() {
    if (!mounted) return;

    refreshIncrementalData();
  }

  /// Performs the actual refresh with retry logic
  void _performRefresh({int attempt = 1, int maxAttempts = 3}) {
    if (!mounted || attempt > maxAttempts) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      try {
        final reelProvider = context.read<SocialReelProvider>();
        final storyProvider = context.read<StoryProvider>();

        // If providers are still loading, wait a bit and retry
        if (reelProvider.isLoading || storyProvider.isLoading) {
          if (attempt < maxAttempts) {
            Future.delayed(Duration(milliseconds: 200 * attempt), () {
              if (mounted) {
                _performRefresh(attempt: attempt + 1, maxAttempts: maxAttempts);
              }
            });
          }
          return;
        }

        // Clear flags
        _shouldRefresh = false;
        _hasScheduledRefresh = false;
        _isLoadingReelsInitiated = false;
        _isLoadingStoriesInitiated = false;

        // Force refresh by calling with page 1 (which replaces existing data)
        await _loadReelsForTab(reelProvider, _selectedTabIndex, page: 1);
        final result = await Connectivity().checkConnectivity();

        if (result != ConnectivityResult.none) {
          storyProvider.loadAllStories();
          storyProvider.loadMyStories();
        } else {
          debugPrint("Offline: skipping story APIs");
        }

        if (_isPageVisible && _selectedTabIndex == 0) {
          _resumeVideos();
        }
      } catch (e) {
        // Providers not available yet, retry
        if (attempt < maxAttempts) {
          Future.delayed(Duration(milliseconds: 200 * attempt), () {
            if (mounted) {
              _performRefresh(attempt: attempt + 1, maxAttempts: maxAttempts);
            }
          });
        }
      }
    });
  }

  /// Refresh only new data without reloading the entire feed
  /// This is used when creating/deleting posts to only fetch incremental changes
  void refreshIncrementalData() {
    if (!mounted) return;

    debugPrint(
      'DashboardPage.refreshIncrementalData: Starting incremental refresh',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      try {
        final reelProvider = context.read<SocialReelProvider>();
        final storyProvider = context.read<StoryProvider>();

        // Only refresh stories (they change less frequently)
        if (!storyProvider.isLoading) {
          final result = await Connectivity().checkConnectivity();

          if (result != ConnectivityResult.none) {
            storyProvider.loadAllStories();
            storyProvider.loadMyStories();
          } else {
            debugPrint("Offline: skipping story APIs");
          }
        }

        // For reels, instead of full reload, we could implement logic to:
        // 1. Check for new posts at the top
        // 2. Update existing posts that may have changed (like counts)
        // 3. Remove deleted posts

        // For now, do a minimal refresh by just updating the current tab's data
        // without resetting pagination or scrolling to top
        if (!reelProvider.isLoading && !_isLoadingReelsInitiated) {
          _isLoadingReelsInitiated = true;
          // Load current page again to get any updates, but don't reset to page 1
          _loadReelsForTab(
            reelProvider,
            _selectedTabIndex,
            page: _currentReelPage,
          );

          // Reset the flag after a delay
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              _isLoadingReelsInitiated = false;
            }
          });
        }

        debugPrint(
          'DashboardPage.refreshIncrementalData: Completed incremental refresh',
        );
      } catch (e) {
        debugPrint('DashboardPage.refreshIncrementalData: Error - $e');
      }
    });
  }

  /// Switch to For Me tab (called when user taps Home on bottom nav).
  /// If already on the For Me tab, refresh the feed instead of no-op'ing.
  void switchToForMeTab() {
    if (_selectedTabIndex != 0) {
      _onTabSelected(0);
    } else {
      refreshData();
    }
  }

  void _onTabSelected(int index) {
    // Stop all music/videos when changing tabs
    _currentVideoIndexNotifier.value = -1;
    _pauseVideos();

    final wasLiveTab = _selectedTabIndex == 6;
    final isLiveTab = index == 6;
    if (isLiveTab != wasLiveTab) {
      widget.onLiveFullScreenChanged?.call(isLiveTab);
    }

    setState(() {
      _selectedTabIndex = index;
      _tabs = _tabs.asMap().entries.map((entry) {
        return DashboardTab(
          key: entry.value.key,
          isSelected: entry.key == index,
        );
      }).toList();
      // Only jump to page 0 if PageView is actually displayed (not for Explore, Follow Buddies, or Live)
      if (index != 1 &&
          index != 4 &&
          index != 6 &&
          _pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      // Load reels for For Me, Trending, and LIVE tabs immediately
      if (index == 0 || index == 2 || index == 6) {
        _currentReelPage = 1;
        _isLoadingMoreReels = false;
        _lastPaginationCheckPage = -1;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          try {
            if (index != 6) {
              final reelProvider = context.read<SocialReelProvider>();
              _loadReelsForTab(reelProvider, index, page: 1);
            }
          } catch (_) {}
          // Resume video auto-play when switching to a reel or live tab
          _resumeVideos();
        });
      }
    });
  }

  /// Helper method to load reels based on selected tab.
  /// Returns whether the load succeeded (false on failure, or trivially
  /// true if the tab has no reel-loading API to call). Callers that drive
  /// page-number bookkeeping (see `_loadMoreReelsIfNeeded`) must only
  /// advance their page counter when this returns true — otherwise a
  /// failed page gets silently skipped on the next pagination attempt.
  Future<bool> _loadReelsForTab(
    SocialReelProvider reelProvider,
    int tabIndex, {
    int page = 1,
  }) async {
    if (tabIndex == 2) {
      // Local tab uses getLocalByAuth API
      return reelProvider.loadLocalReels(page: page, limit: 10);
    } else if (tabIndex == 0) {
      // For Me tab uses getAll API
      return reelProvider.loadReels(
        page: page,
        limit: 10,
        search: '',
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );
    }
    return true;
  }

  /// Number of items from the end of the loaded feed at which the next
  /// page is prefetched, so the user reaches the end of the request
  /// latency window before they reach the end of the loaded content.
  static const int _paginationTriggerDistance = 5;

  /// Load more reels when user scrolls near the end (pagination)
  Future<void> _loadMoreReelsIfNeeded(
    SocialReelProvider reelProvider,
    int currentIndex,
    int totalItems,
  ) async {
    if (totalItems == 0) return;
    final isNearEnd =
        totalItems <= _paginationTriggerDistance ||
        currentIndex >= totalItems - _paginationTriggerDistance;

    // Check if there are more pages available
    final pagination = reelProvider.pagination;
    final bool hasNextPage = pagination == null
        ? true
        : (pagination.hasNextPage ||
              pagination.currentPage < pagination.totalPages);

    // Don't load if already loading, no more pages, not near end, or initial load in progress
    if (_isLoadingMoreReels ||
        !hasNextPage ||
        !isNearEnd ||
        reelProvider.isLoading ||
        reelProvider.isLoadingMore)
      return;

    // Load next page
    _isLoadingMoreReels = true;
    final nextPage = _currentReelPage + 1;

    try {
      final success = await _loadReelsForTab(
        reelProvider,
        _selectedTabIndex,
        page: nextPage,
      );
      // Only commit the page number on success — a failed request leaves
      // _currentReelPage where it was so the next trigger retries the same
      // page instead of silently skipping ahead to nextPage + 1.
      if (success && mounted) {
        _currentReelPage = nextPage;
      }
    } finally {
      if (mounted) {
        _isLoadingMoreReels = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final numberFormat = NumberFormat.compact(locale: locale.toLanguageTag());

    // Use providers from app-level MultiProvider (main.dart)
    // This allows context.read to work from state methods like refreshData()
    return Consumer3<SocialReelProvider, StoryProvider, ProfileProvider>(
      builder: (context, reelProvider, storyProvider, profileProvider, _) {
        // Convert API stories to _StoryData format
        // Group stories by user (separating user's own stories from others)
        final storiesByUser = <int, List<StoryModel>>{};

        // Get the current user's ID from myStories (if available)
        int? currentUserId;
        if (storyProvider.myStories.isNotEmpty) {
          currentUserId = storyProvider.myStories.first.creator?.userId;
        }

        // First, add user's own stories (from getByAuth API)
        for (final story in storyProvider.myStories) {
          final userId = story.creator?.userId ?? 0;
          if (userId > 0) {
            if (storiesByUser.containsKey(userId)) {
              storiesByUser[userId]!.add(story);
            } else {
              storiesByUser[userId] = [story];
            }
          }
        }

        // Then add OTHER users' stories (exclude current user's stories from getAll API)
        for (final story in storyProvider.stories) {
          final userId = story.creator?.userId ?? 0;
          // Skip if this is current user's story (already loaded from getByAuth)
          if (userId > 0 && userId != currentUserId) {
            if (storiesByUser.containsKey(userId)) {
              // Merge with existing stories if user already has stories
              if (!storiesByUser[userId]!.any((s) => s.id == story.id)) {
                storiesByUser[userId]!.add(story);
              }
            } else {
              storiesByUser[userId] = [story];
            }
          }
        }

        // Create UserStoryGroup list for story view navigation
        final allUserStories = storiesByUser.entries
            .map((entry) {
              final userStories = StoryModel.filterForViewer(entry.value);
              if (userStories.isEmpty) return null;
              final firstStory = userStories.first;
              final creator = firstStory.creator;
              final userProfileImage = creator?.userImage ?? '';
              return UserStoryGroup(
                userId: entry.key,
                userName: creator?.fullName ?? 'Unknown',
                userImage: userProfileImage,
                stories: userStories,
              );
            })
            .whereType<UserStoryGroup>()
            .toList();

        // Check if current user has stories (from myStories)
        final userHasStories = storyProvider.myStories.isNotEmpty;
        final userStoriesList = userHasStories
            ? StoryModel.filterForViewer(storyProvider.myStories)
            : <StoryModel>[];

        // If user has stories, add them to storiesByUser if not already there
        if (userHasStories && userStoriesList.isNotEmpty) {
          final firstUserStory = userStoriesList.first;
          final userId = firstUserStory.creator?.userId ?? 0;
          if (userId > 0 && !storiesByUser.containsKey(userId)) {
            storiesByUser[userId] = userStoriesList;
          }
        }

        // Create story data items grouped by user
        // Get user's profile photo - always show profile photo in icon (not story image)
        final userProfilePhoto = profileProvider.profileImagePath.isNotEmpty
            ? profileProvider.profileImagePath
            : '';

        final apiStories = <_StoryData>[
          // First item is "Add Story" with plus icon, but can also view own stories
          _StoryData(
            assetPath:
                userProfilePhoto, // Always show profile photo in icon (not story image)
            isOwner: true,
            isAddStory: true,
            hasStories: userHasStories,
            userStories: userHasStories ? userStoriesList : null,
            creatorName: userHasStories && userStoriesList.isNotEmpty
                ? (userStoriesList.first.creator?.fullName ?? 'You')
                : null,
            creatorImage: userHasStories && userStoriesList.isNotEmpty
                ? (userStoriesList.first.creator?.userImage ?? '')
                : userProfilePhoto, // Use profile photo only; empty shows avatar
          ),
          // Then add grouped stories by user (exclude current user's stories since they're already shown as first item)
          ...storiesByUser.entries
              .where((entry) => entry.key != currentUserId)
              .map((entry) {
                final userStories = entry.value;
                final firstStory = userStories.first;
                final creator = firstStory.creator;
                // Use creator's profile picture only; when empty, story bar shows avatar placeholder
                final userProfileImage = creator?.userImage ?? '';
                return _StoryData(
                  imageUrl: userProfileImage,
                  isOwner: false,
                  hasStories: userStories.isNotEmpty,
                  storyModel: firstStory,
                  userStories: userStories,
                  creatorName: creator?.fullName ?? 'Unknown',
                  creatorImage: userProfileImage,
                );
              }),
        ];

        // Map reels to feed items if available. Memoized on
        // feedContentRevision so a like/comment/save notify (which doesn't
        // change revision — mounted cards already track that locally)
        // doesn't re-run this O(n) mapping on every rebuild.
        final currentUserIdInt = profileProvider.userProfile?.userId;
        final contentRevision = reelProvider.feedContentRevision;
        final needsRemap =
            _memoFeedContentRevision != contentRevision ||
            _memoCurrentUserId != currentUserIdInt;
        if (needsRemap) {
          _memoFeedItems = reelProvider.reels.isNotEmpty
              ? reelProvider.reels
                    .map(
                      (reel) => mapReelToDashboardFeedItem(
                        reel,
                        currentUserId: currentUserIdInt,
                      ),
                    )
                    .toList()
              : const <DashboardFeedItemData>[];
          _memoFeedContentRevision = contentRevision;
          _memoCurrentUserId = currentUserIdInt;

          // New/refreshed/appended content just landed (initial load,
          // pagination, refresh) — warm what's just past the current
          // position so a fresh page doesn't make the user wait either.
          final prefetchIndex = _currentVideoIndexNotifier.value
              .clamp(0, math.max(0, reelProvider.reels.length - 1))
              .toInt();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _prefetchUpcomingMedia(reelProvider, prefetchIndex);
          });
        }
        final apiFeedItems = _memoFeedItems;

        // Show loader only on initial load (not during pagination). The
        // Live tab has its own loading/empty states, so never let this
        // reel-feed shimmer (and its header) paint over it.
        if (_selectedTabIndex != 6 &&
            reelProvider.isLoading &&
            reelProvider.reels.isEmpty) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              top: true,
              bottom: false,
              child: Stack(
                children: [
                  // const Center(child: LoadingIndicator(color: Colors.white)),
                  const DashboardFeedShimmer(),

                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: DashboardHeader(
                      tabs: _tabs,
                      localizations: localizations,
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                      onServicesTap: () =>
                          context.push(AppRoutes.mainNavigation),
                      onTabSelected: _onTabSelected,
                      selectedTabIndex: _selectedTabIndex,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Use only API feed items
        final currentFeed = apiFeedItems;

        return Scaffold(
          backgroundColor: Colors.black,
          // The Live tab is edge-to-edge and owns its own keyboard-avoidance
          // around its comment field (see LiveViewerWidget). Leaving this
          // shared Scaffold's default resize on for that tab shrinks the
          // whole Live viewport on every keystroke (the on-screen keyboard's
          // suggestion strip changes height slightly per key), repeatedly
          // relaying out the video/PageView underneath and producing a
          // visible blink while typing. Every other tab keeps the normal
          // resize behavior.
          resizeToAvoidBottomInset: _selectedTabIndex != 6,
          body: SafeArea(
            top: true,
            bottom: false,
            child: Stack(
              children: [
                if (_selectedTabIndex == 1)
                  ExplorePage(localizations: localizations)
                else if (_selectedTabIndex == 4)
                  Padding(
                    padding: EdgeInsets.only(top: 60.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (apiStories.isNotEmpty) ...[
                          Container(
                            height: 112.h,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.85),
                                  Colors.black.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 8.h,
                              ),
                              child: _StoriesBar(
                                stories: apiStories,
                                allUserStories: allUserStories,
                              ),
                            ),
                          ),
                        ],
                        Expanded(
                          child:
                              ChangeNotifierProvider<
                                PeopleYouMayKnowProvider
                              >.value(
                                value: di.sl<PeopleYouMayKnowProvider>(),
                                child: FollowBuddiesList(
                                  localizations: localizations,
                                ),
                              ),
                        ),
                      ],
                    ),
                  )
                else if (_selectedTabIndex == 6)
                  // Live feed goes fully edge-to-edge — no header tabs, no
                  // bottom nav — while this tab is active.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _onFeedScrollNotification,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _isVideoPlayingNotifier,
                        builder: (context, isPlaying, _) {
                          return SocialLiveStreamsPage(
                            isDashboardActive: isPlaying,
                            onExitLiveFeed: () => _onTabSelected(0),
                          );
                        },
                      ),
                    ),
                  )
                else
                  // Main reels feed - positioned below tab bar
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: RefreshIndicator(
                      onRefresh: () async {
                        // Reset to first page when refreshing
                        if (_pageController.hasClients) {
                          _pageController.jumpToPage(0);
                        }
                        // Reset pagination state
                        _currentReelPage = 1;
                        _isLoadingMoreReels = false;
                        _lastPaginationCheckPage = -1;
                        // Refresh reels based on selected tab and stories
                        Future<void> reelsFuture;
                        if (_selectedTabIndex == 2) {
                          // Local tab
                          reelsFuture = reelProvider.loadLocalReels(
                            page: 1,
                            limit: 10,
                          );
                        } else {
                          // For Me tab (default)
                          reelsFuture = reelProvider.loadReels(
                            page: 1,
                            limit: 10,
                            search: '',
                            status: true,
                            sortBy: 'created_at',
                            sortOrder: 'desc',
                          );
                        }
                        await Future.wait([
                          reelsFuture,
                          storyProvider.loadAllStories(),
                          storyProvider.loadMyStories(),
                        ]);
                      },
                      color: Colors.white,
                      backgroundColor: Colors.black,
                      child: currentFeed.isEmpty && !reelProvider.isLoading
                          ? SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height,
                                child: Center(
                                  child: Text(
                                    localizations.translate(
                                          'dashboardNoPosts',
                                        ) ??
                                        'No posts available',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 16.sp,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : NotificationListener<ScrollNotification>(
                              onNotification: _onFeedScrollNotification,
                              child: PageView.builder(
                                key: const PageStorageKey<String>(
                                  'dashboard_feed_page_view',
                                ),
                                controller: _pageController,
                                scrollDirection: Axis.vertical,
                                physics: const PageScrollPhysics(
                                  parent: ClampingScrollPhysics(),
                                ),
                                // Builds the adjacent pages so their paused
                                // controllers can be initialized ahead of time.
                                allowImplicitScrolling: true,
                                itemCount: currentFeed.length,
                                onPageChanged: (index) => _onFeedPageChanged(
                                  index,
                                  reelProvider,
                                  currentFeed.length,
                                ),
                                itemBuilder: (context, index) => DashboardFeedCard(
                                  // Use unique key based on reelId to force widget recreation
                                  // when data changes (e.g., after creating a new post)
                                  key: ValueKey<String>(
                                    'feed_${currentFeed[index].reelId ?? 'local_$index'}',
                                  ),
                                  data: currentFeed[index],
                                  localizations: localizations,
                                  numberFormat: numberFormat,
                                  stories: null,
                                  allUserStories: null,
                                  isFirstPost: index == 0,
                                  selectedTabIndex: _selectedTabIndex,
                                  isVideoPlayingNotifier:
                                      _isVideoPlayingNotifier,
                                  currentVideoIndexNotifier:
                                      _currentVideoIndexNotifier,
                                  preloadDepthNotifier:
                                      _videoPreloadDepthNotifier,
                                  cardIndex: index,
                                  followButtonKey:
                                      widget.homeTourKeys?.followButtonKey,
                                  scrollHintKey:
                                      widget.homeTourKeys?.scrollHintKey,
                                  showScrollHint: _showScrollHintIndicator,
                                ),
                              ),
                            ),
                    ),
                  ),
                // Picture-in-Picture mini player for reels (if active)
                if (reelProvider.pictureInPictureReel != null &&
                    (reelProvider.pictureInPictureReel!.videoUrl.isNotEmpty ||
                        reelProvider.pictureInPictureReel!.image.isNotEmpty ||
                        reelProvider
                            .pictureInPictureReel!
                            .coverImage
                            .isNotEmpty))
                  Positioned(
                    right: 12.w,
                    bottom: 16.h + MediaQuery.of(context).padding.bottom,
                    child: _PictureInPictureReelPlayer(
                      reel: reelProvider.pictureInPictureReel!,
                      onClose: () => reelProvider.stopPictureInPicture(),
                    ),
                  ),

                // Header - hidden in clear display mode and while the Live
                // tab is showing its own full-screen chrome.
                if (!reelProvider.isClearDisplayMode && _selectedTabIndex != 6)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: DashboardHeader(
                      tabs: _tabs,
                      localizations: localizations,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.42),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      onServicesTap: () =>
                          context.push(AppRoutes.mainNavigation),
                      onTabSelected: _onTabSelected,
                      selectedTabIndex: _selectedTabIndex,
                      barKey: widget.homeTourKeys?.headerBarKey,
                      trendingTabKey: widget.homeTourKeys?.trendingTabKey,
                      exploreTabKey: widget.homeTourKeys?.exploreTabKey,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
