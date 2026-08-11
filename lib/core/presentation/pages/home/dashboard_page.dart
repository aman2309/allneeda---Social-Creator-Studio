import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audio_session/audio_session.dart';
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
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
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

String _fixMediaUrl(String? url) => UrlUtil.fixDigitalOceanUrl(url);

/// Main dashboard page with social media feed
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.showBottomNav = true,
    this.initialTabIndex,
    this.shouldRefresh = false,
    this.enableIntroShowcase = false,
    this.onLiveFullScreenChanged,
  });

  final bool showBottomNav;
  final int? initialTabIndex;
  final bool shouldRefresh;

  /// When true, wraps the Live tab for the first-time showcase tour.
  final bool enableIntroShowcase;

  /// Called with `true` when the Live tab becomes the active tab (so the
  /// live feed can go full-screen, hiding the app's own header/bottom nav)
  /// and `false` when leaving it.
  final ValueChanged<bool>? onLiveFullScreenChanged;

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

  // Notifier to control video playback
  final ValueNotifier<bool> _isVideoPlayingNotifier = ValueNotifier<bool>(true);
  // Notifier to track current video index
  final ValueNotifier<int> _currentVideoIndexNotifier = ValueNotifier<int>(0);
  // 0 on offline/mobile, 1 on Wi-Fi/Ethernet. A depth of 1 produces the
  // previous/current/next three-controller window.
  final ValueNotifier<int> _videoPreloadDepthNotifier = ValueNotifier<int>(0);
  StreamSubscription<List<ConnectivityResult>>? _preloadConnectivitySub;

  List<DashboardTab> _tabs = [];

  bool get _isCurrentRoute => ModalRoute.of(context)?.isCurrent ?? true;

  // void stopAllMedia() {
  //   try {
  //     // 🔥 Stop video logic
  //     _isVideoPlayingNotifier.value = false;
  //     _currentVideoIndexNotifier.value = -1;
  //
  //     // 🔥 EXTRA: trigger rebuild so all cards stop
  //     setState(() {});
  //   } catch (e) {
  //     debugPrint("stopAllMedia error: $e");
  //   }
  // }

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
  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addObserver(this);
  //
  //   // Initialize selected tab index from route parameter or default to 0
  //   _selectedTabIndex = widget.initialTabIndex ?? 0;
  //
  //   // If shouldRefresh is passed (e.g., after creating a post), set flag to refresh data
  //   if (widget.shouldRefresh) {
  //     _shouldRefresh = true;
  //     _hasInitialized = true;
  //   }
  //
  //   _pageController.addListener(_onReelPageScroll);
  //
  //   _tabs = [
  //     DashboardTab(
  //       key: 'dashboardTabForMe',
  //       isSelected: _selectedTabIndex == 0,
  //     ),
  //     DashboardTab(
  //       key: 'dashboardTabExplore',
  //       isSelected: _selectedTabIndex == 1,
  //     ),
  //     DashboardTab(
  //       key: 'dashboardTabLocal',
  //       isSelected: _selectedTabIndex == 2,
  //     ),
  //   ];
  // }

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

    /// 🔥 ADD THIS (NO IMPACT SAFE BLOCK)
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (!mounted) return;
    //
    //   try {
    //     final uri = Uri.base;
    //     debugPrint("🔗 URI: $uri");
    //
    //     final isIncremental = uri.queryParameters['incremental'] == 'true';
    //
    //     if (isIncremental) {
    //       debugPrint("🚀 INCREMENTAL REFRESH DETECTED");
    //
    //       Future.delayed(const Duration(milliseconds: 800), () {
    //         if (!mounted) return;
    //
    //         debugPrint("⏳ CALLING refreshIncremental()");
    //         refreshIncremental();
    //       });
    //     }
    //   } catch (e) {
    //     debugPrint("❌ INIT incremental error: $e");
    //   }
    // });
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

  // @override
  // void didUpdateWidget(DashboardPage oldWidget) {
  //   super.didUpdateWidget(oldWidget);
  //
  //   // Handle shouldRefresh parameter change (when navigating back from create post/story)
  //   if (widget.shouldRefresh && !oldWidget.shouldRefresh) {
  //     _shouldRefresh = true;
  //     _hasScheduledRefresh = false; // Reset to allow refresh to be scheduled
  //     // Trigger refresh immediately
  //     refreshData();
  //   }
  // }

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
            // storyProvider.loadAllStories();
            // storyProvider.loadMyStories();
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
            // storyProvider.loadAllStories();
            // storyProvider.loadMyStories();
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

  // void _pauseVideos() {
  //   _isVideoPlayingNotifier.value = false;
  //   // Reset current index to stop all music
  //   _currentVideoIndexNotifier.value = -1;
  // }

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
    // After create-post, [_isPageVisible] can stay false until an explicit resume.
    // Tab switches call [resumeVideos]; scrolling must do the same.
    if (!_isFeedScrolling &&
        (_selectedTabIndex == 0 || _selectedTabIndex == 2)) {
      resumeVideos();
    }
    _loadMoreReelsIfNeeded(reelProvider, index, feedLength).catchError((error) {
      if (mounted) {
        _isLoadingMoreReels = false;
      }
    });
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
      if (_selectedTabIndex == 0 || _selectedTabIndex == 2 || _selectedTabIndex == 6) {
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
    appRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _isVideoPlayingNotifier.dispose();
    _currentVideoIndexNotifier.dispose();
    _videoPreloadDepthNotifier.dispose();
    _preloadConnectivitySub?.cancel();
    super.dispose();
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
            // storyProvider.loadAllStories();
            // storyProvider.loadMyStories();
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
        // storyProvider.loadAllStories();
        // storyProvider.loadMyStories();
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
          // storyProvider.loadAllStories();
          // storyProvider.loadMyStories();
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

  /// Switch to For Me tab (called when user taps Home on bottom nav)
  void switchToForMeTab() {
    if (_selectedTabIndex != 0) {
      _onTabSelected(0);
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

  /// Helper method to load reels based on selected tab
  Future<void> _loadReelsForTab(
    SocialReelProvider reelProvider,
    int tabIndex, {
    int page = 1,
  }) async {
    _currentReelPage = page;
    if (tabIndex == 2) {
      // Local tab uses getLocalByAuth API
      await reelProvider.loadLocalReels(page: page, limit: 10);
    } else if (tabIndex == 0) {
      // For Me tab uses getAll API
      await reelProvider.loadReels(
        page: page,
        limit: 10,
        search: '',
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );
    }
  }

  /// Load more reels when user scrolls near the end (pagination)
  Future<void> _loadMoreReelsIfNeeded(
    SocialReelProvider reelProvider,
    int currentIndex,
    int totalItems,
  ) async {
    // Load when user reaches within 3 items of end (e.g. items 7-9 of 10)
    if (totalItems == 0) return;
    final isNearEnd = totalItems <= 3 || currentIndex >= totalItems - 3;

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
      await _loadReelsForTab(reelProvider, _selectedTabIndex, page: nextPage);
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

        // Map reels to feed items if available
        final currentUserIdInt = profileProvider.userProfile?.userId;
        final apiFeedItems = reelProvider.reels.isNotEmpty
            ? reelProvider.reels
                  .map(
                    (reel) => mapReelToDashboardFeedItem(
                      reel,
                      currentUserId: currentUserIdInt,
                    ),
                  )
                  .toList()
            : [];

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
                      enableIntroShowcase: widget.enableIntroShowcase,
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
                                  Colors.black.withOpacity(0.85),
                                  Colors.black.withOpacity(0.0),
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
                if (!reelProvider.isClearDisplayMode &&
                    _selectedTabIndex != 6)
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
                      enableIntroShowcase: widget.enableIntroShowcase,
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

class _StoriesBar extends StatelessWidget {
  const _StoriesBar({required this.stories, required this.allUserStories});

  final List<_StoryData> stories;
  final List<UserStoryGroup> allUserStories;
  // static const Color _storyBorderColor = Color(0xFFFF467E);
  static const Color _storyBorderColor = Color(0xFF51A2FF);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // height: 56.h,
      height: 96.h, // 🔥 enough space for 70 avatar + label

      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final story = stories[index];
          return _StoryAvatar(
            imagePath: story.displayImage,
            label: story.displayLabel(context),
            isOwner: story.isOwner,
            hasStories: story.hasStories,
            onTap: () {
              // Stop dashboard media playback when navigating to stories/create
              final dashboardState = context
                  .findAncestorStateOfType<_DashboardPageState>();
              dashboardState?._pauseVideos();

              if (story.userStories != null && story.userStories!.isNotEmpty) {
                // View stories (own or others)
                context.push(
                  AppRoutes.socialStoryView,
                  extra: {
                    'stories': story.userStories,
                    'initialIndex': 0,
                    'creatorName': story.creatorName,
                    'creatorImage': story.creatorImage,
                    // For own story: don't pass allUserStories so it exits when done
                    // For others: pass allUserStories to continue to next user
                    'allUserStories': story.isOwner ? null : allUserStories,
                    'initialUserIndex': story.isOwner ? 0 : index,
                  },
                );
              } else if (story.isOwner) {
                // Owner with no stories: open create page
                context.push(AppRoutes.socialCreate);
              }
            },
            onAddTap: story.isOwner
                ? () {
                    final dashboardState = context
                        .findAncestorStateOfType<_DashboardPageState>();
                    dashboardState?.pauseVideos();
                    context.push(AppRoutes.socialCreate);
                  }
                : null,
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemCount: stories.length,
      ),
    );
  }
}

// class _StoryAvatar extends StatelessWidget {
//   const _StoryAvatar({
//     required this.imagePath,
//     required this.isOwner,
//     this.hasStories = false,
//     this.onTap,
//     this.onAddTap,
//   });
//
//   final String imagePath;
//   final bool isOwner;
//   final bool hasStories;
//   final VoidCallback? onTap;
//   final VoidCallback? onAddTap;
//
//   Widget _buildImage() {
//     // Show user icon if imagePath is empty (no profile photo)
//     if (imagePath.isEmpty) {
//       return _buildUserIconPlaceholder();
//     }
//
//     final isNetworkImage =
//         imagePath.startsWith('http://') || imagePath.startsWith('https://');
//
//     if (isNetworkImage) {
//       return AppCachedNetworkImage(
//         imageUrl: imagePath,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: double.infinity,
//         borderRadius: BorderRadius.circular(999),
//       );
//     } else {
//       return Image.asset(
//         imagePath,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: double.infinity,
//         errorBuilder: (context, error, stackTrace) {
//           // Show user icon placeholder if image fails to load
//           return _buildUserIconPlaceholder();
//         },
//       );
//     }
//   }
//
//   Widget _buildUserIconPlaceholder() {
//     return Container(
//       width: double.infinity,
//       height: double.infinity,
//       color: Colors.grey[300],
//       child: Icon(Icons.person, color: Colors.grey[600], size: 40.w),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final boxShadow = isOwner
//         ? [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.18),
//               blurRadius: 12.r,
//               offset: Offset(0, 6.h),
//             ),
//           ]
//         : null;
//
//     // Show prominent outline when user has stories (including own story)
//     final showBorder = hasStories;
//     final borderWidth = 3.5.w;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 56.w,
//         height: 56.w,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           border: showBorder
//               ? Border.all(
//                   color: _StoriesBar._storyBorderColor,
//                   width: borderWidth,
//                 )
//               : null,
//           boxShadow: [
//             if (boxShadow != null) ...boxShadow,
//             if (showBorder)
//               BoxShadow(
//                 color: _StoriesBar._storyBorderColor.withOpacity(0.5),
//                 blurRadius: 8.r,
//                 spreadRadius: 1.r,
//               ),
//           ],
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(999),
//           child: Stack(
//             alignment: Alignment.center,
//             children: [
//               Container(
//                 width: double.infinity,
//                 height: double.infinity,
//                 color: Colors.white,
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(999),
//                   child: _buildImage(),
//                 ),
//               ),
//               if (isOwner)
//                 Align(
//                   alignment: Alignment.bottomCenter,
//                   child: GestureDetector(
//                     onTap: onAddTap,
//                     child: Container(
//                       width: 24.w,
//                       height: 24.w,
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: _StoriesBar._storyBorderColor,
//                           width: 1.5.w,
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.2),
//                             blurRadius: 6.r,
//                             offset: Offset(0, 2.h),
//                           ),
//                         ],
//                       ),
//                       child: Icon(
//                         Icons.add,
//                         size: 16.w,
//                         color: _StoriesBar._storyBorderColor,
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

class _StoryAvatar extends StatelessWidget {
  const _StoryAvatar({
    required this.imagePath,
    required this.label,
    required this.isOwner,
    this.hasStories = false,
    this.onTap,
    this.onAddTap,
  });

  final String imagePath;
  final String label;
  final bool isOwner;
  final bool hasStories;
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;

  Widget _buildImage() {
    if (imagePath.isEmpty) {
      return _buildUserIconPlaceholder();
    }

    final isNetworkImage =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');

    if (isNetworkImage) {
      return AppCachedNetworkImage(imageUrl: imagePath, fit: BoxFit.cover);
    } else {
      return Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildUserIconPlaceholder();
        },
      );
    }
  }

  Widget _buildUserIconPlaceholder() {
    return Container(
      color: Colors.grey[300],
      child: Icon(Icons.person, color: Colors.grey[600], size: 32.w),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double size = 70.w; // 🔥 Increased size (Instagram feel)

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              /// 🔥 OUTER BORDER (Story Ring)
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // gradient: hasStories
                  //     ? const LinearGradient(
                  //   colors: [
                  //     Color(0xFFFEDA75),
                  //     Color(0xFFFA7E1E),
                  //     Color(0xFFD62976),
                  //     Color(0xFF962FBF),
                  //     Color(0xFF4F5BD5),
                  //   ],
                  // )
                  //     : null,
                  gradient: hasStories
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF51A2FF), // blue
                            Color(0xFFAD46FF), // purple
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  border: !hasStories
                      ? Border.all(color: Colors.grey.shade400, width: 2)
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3), // 🔥 gap like Instagram
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    padding: const EdgeInsets.all(2),
                    child: ClipOval(child: _buildImage()),
                  ),
                ),
              ),

              /// ➕ ADD BUTTON (Owner only)
              if (isOwner)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: onAddTap,
                    child: Container(
                      width: 22.w,
                      height: 22.w,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(Icons.add, size: 14.w, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 4.h),
          SizedBox(
            width: 76.w,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardFeedCard extends StatefulWidget {
  const DashboardFeedCard({
    super.key,
    required this.data,
    required this.localizations,
    required this.numberFormat,
    this.stories,
    this.allUserStories,
    this.isFirstPost = false,
    required this.selectedTabIndex,
    required this.isVideoPlayingNotifier,
    required this.currentVideoIndexNotifier,
    required this.preloadDepthNotifier,
    required this.cardIndex,
    this.playbackSource = FeedPlaybackSource.home,
    this.onEngagementChanged,
  });

  final DashboardFeedItemData data;
  final AppLocalizations localizations;
  final NumberFormat numberFormat;
  final List<_StoryData>? stories;
  final List<UserStoryGroup>? allUserStories;
  final bool isFirstPost;
  final int selectedTabIndex;
  final ValueNotifier<bool> isVideoPlayingNotifier;
  final ValueNotifier<int> currentVideoIndexNotifier;
  final ValueNotifier<int> preloadDepthNotifier;
  final int cardIndex;
  final FeedPlaybackSource playbackSource;
  final ValueChanged<DashboardFeedEngagementUpdate>? onEngagementChanged;

  @override
  State<DashboardFeedCard> createState() => DashboardFeedCardState();
}

class DashboardFeedEngagementUpdate {
  const DashboardFeedEngagementUpdate({
    required this.realPostId,
    required this.likes,
    required this.comments,
    required this.saves,
    required this.isLiked,
    this.realPostLikeId,
  });

  final int realPostId;
  final int likes;
  final int comments;
  final int saves;
  final bool isLiked;
  final int? realPostLikeId;

  Map<String, dynamic> toMap() {
    return {
      'realPostId': realPostId,
      'likes': likes,
      'comments': comments,
      'saves': saves,
      'isLiked': isLiked,
      'realPostLikeId': realPostLikeId,
    };
  }
}

class DashboardFeedCardState extends State<DashboardFeedCard>
    with SingleTickerProviderStateMixin {
  bool get _isHomeFeedCard => widget.playbackSource == FeedPlaybackSource.home;

  bool get _isCurrentCard =>
      widget.currentVideoIndexNotifier.value == widget.cardIndex;

  bool get _shouldRetainVideoPlayer {
    if (_isCurrentCard) return true;
    final current = widget.currentVideoIndexNotifier.value;
    // Always retain the previous controller for a fast reverse swipe. Preload
    // the next controller only when the network policy allows it.
    if (widget.cardIndex == current - 1) return true;
    return widget.cardIndex == current + 1 &&
        widget.preloadDepthNotifier.value > 0;
  }

  bool get _isInPreloadWindow {
    if (_isCurrentCard) return true;
    final distance = (widget.cardIndex - widget.currentVideoIndexNotifier.value)
        .abs();
    return distance <= widget.preloadDepthNotifier.value;
  }

  bool get _feedPlaybackEnabled {
    if (!widget.isVideoPlayingNotifier.value) return false;
    if (_isHomeFeedCard && !GlobalFeedPlayback.isHomeFeedActive) {
      return false;
    }
    return true;
  }

  bool get _canPlayMedia => _feedPlaybackEnabled && _isCurrentCard;

  /// Recorded voice post or Audius overlay — same visibility rules as video.
  bool get _needsFeedAudio =>
      _showAudioPostUi ||
      (widget.data.trackId != null && widget.data.trackId!.isNotEmpty);

  String? get _recordedAudioUrl =>
      widget.data.audioUrl ??
      AudioPostUtils.resolveAudioPlaybackUrl(widget.data.songLabelKey);

  bool _isEmojiPickerOpen = false;
  bool _showHeartAnimation = false;
  bool _showDoubleTapHeartOverlay = false;
  bool _isCaptionExpanded = false;
  bool _isTitleExpanded = false; // ✅ ADD THIS
  bool _isExpanded = false; // ✅ only ONE

  bool _isSoundEnabled = true;

  bool _showRepostOverlay = false;

  bool _isReposted = false;

  bool _isDragging = false;
  double _dragProgress = 0.0;
  bool _showSeekUI = false;

  bool _isVideoLoading = true;
  Stopwatch? _visibleFirstFrameStopwatch;
  bool _firstFrameMetricSent = false;
  bool _hasRenderedFirstFrame = false;
  Timer? _progressUpdateTimer;
  bool _isVideoInitInProgress = false;
  bool _videoInitFailed = false;
  int _videoInitGeneration = 0;
  int _videoInitAutoRetryCount = 0;
  static const int _maxVideoInitAutoRetries = 2;
  Timer? _videoInitRetryDebounce;
  bool _isAudioInitInProgress = false;
  int _audioInitGeneration = 0;
  bool _isOffline = false;
  StreamSubscription? _connectivitySub;

  // bool get _showNextVideoLoader {
  //   /// show only when:
  //   /// - this card is NOT current
  //   /// - next card loading state
  //
  //   final currentIndex = widget.currentVideoIndexNotifier.value;
  //
  //   return widget.cardIndex == currentIndex &&
  //       _isVideoLoading &&
  //       !_isBuffering &&
  //       !_isOffline;
  // }

  bool get _showNextVideoLoader {
    final currentIndex = widget.currentVideoIndexNotifier.value;

    return widget.cardIndex == currentIndex &&
        _isVideoInitInProgress &&
        !_isVideoInitialized;
  }

  List<ReelVoteOption> get _quickVoteOptions {
    return widget.data.options ?? const [];
  }

  double _votePercent(int voteCount) {
    final total = _quickVoteOptions.fold<int>(
      0,
      (sum, e) => sum + (e.voteCount ?? 0),
    );

    if (total == 0) return 0;

    return voteCount / total;
  }

  Future<void> _openQuickVoteSheet() async {
    if (_quickVoteOptions.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),

      builder: (_) {
        return QuickVoteBottomSheet(
          question: widget.data.question ?? "",
          options: _quickVoteOptions,
          onSubmit: (index) async {
            final controller =
            Get.isRegistered<ChallengeController>()
                ? Get.find<ChallengeController>()
                : Get.put(ChallengeController());

            final success = await controller.voteChallenge(
              challengeId: widget.data.realPostId ?? 0,
              optionIndex: index,
            );

            if (success) {
              await context.read<SocialReelProvider>().loadReels(
                page: 1,
                limit: 10,
                search: '',
                status: true,
                sortBy: 'created_at',
                sortOrder: 'desc',
              );
            }

            return success;
          },
        );
      },
    );
  }

  void showVsBottomSheet(
    BuildContext context,
    DashboardFeedItemData reel,
  ) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => VsChallengeBottomSheet(
        item1: reel.vsItem1!,
        item2: reel.vsItem2!,
        onSubmit: (index) async {
          final ChallengeController controller =
              Get.isRegistered<ChallengeController>()
              ? Get.find<ChallengeController>()
              : Get.put(ChallengeController());

          return await controller.voteVsChallenge(
            challengeId: widget.data.realPostId ?? 0,
            selectedIndex: index,
          );
        },
      ),
    );

    if (result == true && mounted) {
      await context.read<SocialReelProvider>().loadReels(
        page: 1,
        limit: 10,
        search: '',
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );
    }
  }

  Future<void> _submitRating(int rating) async {
    final controller = Get.isRegistered<ChallengeController>()
        ? Get.find<ChallengeController>()
        : Get.put(ChallengeController());

    final success = await controller.voteRatingChallenge(
      challengeId: widget.data.realPostId ?? 0,
      starRating: rating,
    );

    if (!mounted) return;

    await context.read<SocialReelProvider>().loadReels(
      page: 1,
      limit: 10,
      search: '',
      status: true,
      sortBy: 'created_at',
      sortOrder: 'desc',
    );
  }

  void _showReplyOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return ReplyOptionsBottomSheet(
          onTextReply: () {
            _showTextReplySheet();
          },
          onMediaReply: () {
            _showMediaReplySheet();
          },
        );
      },
    );
  }

  void _showTextReplySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return TextReplyBottomSheet(
          onSubmit: (text) async {
            final controller = Get.isRegistered<ChallengeController>()
                ? Get.find<ChallengeController>()
                : Get.put(ChallengeController());

            final success = await controller.replyChallenge(
              challengeId: widget.data.realPostId ?? 0,
              replyType: "text",
              textContent: text,
            );

            if (!success) return;

            await context.read<SocialReelProvider>().loadReels(
              page: 1,
              limit: 10,
              search: "",
              status: true,
              sortBy: "created_at",
              sortOrder: "desc",
            );
          },
        );
      },
    );
  }

  void _showMediaReplySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return MediaReplyBottomSheet(
          onSubmit: (file, type) async {
            final controller = Get.isRegistered<ChallengeController>()
                ? Get.find<ChallengeController>()
                : Get.put(ChallengeController());

            final mediaUrl = await controller.uploadImage(file);

            if (mediaUrl == null) return;

            final success = await controller.replyChallenge(
              challengeId: widget.data.realPostId ?? 0,
              replyType: type, // image or video
              mediaUrl: mediaUrl,
            );

            if (!success) return;
          },
        );
      },
    );
  }

  void forceStopAudio() {
    try {
      if (_isMusicInitialized) {
        _audioPlayer.stop(); // 🔥 HARD STOP
        _musicRotationController?.stop();
      }
    } catch (e) {
      debugPrint("forceStopAudio error: $e");
    }
  }

  void forceMute() {
    if (_isSoundEnabled) {
      _toggleSound(); // 🔥 SAME LOGIC USE
    }

    // 🔥 HARD STOP (extra safety)
    if (_isMusicInitialized) {
      _audioPlayer.pause();
    }
  }

  void muteAllFeedAudio() {
    try {
      final elements = context.findAncestorRenderObjectOfType<RenderObject>();
      // 🔴 simpler approach below instead
    } catch (_) {}
  }

  void _seekToRelativePosition(double relative) {
    if (_videoController == null || !_isVideoInitialized) return;

    final duration = effectiveVideoDuration(
      _videoController!,
      _resolvedVideoDuration,
    );
    if (duration.inMilliseconds <= 0) return;

    final newPosition = duration * relative;
    _videoController!.seekTo(newPosition);
  }

  Duration _effectiveDuration(
    VideoPlayerController controller, {
    int? carouselIndex,
  }) {
    if (carouselIndex != null) {
      return effectiveVideoDuration(
        controller,
        _resolvedCarouselDurations[carouselIndex],
      );
    }
    return effectiveVideoDuration(controller, _resolvedVideoDuration);
  }

  Duration _effectivePosition(VideoPlayerController controller) {
    final reported = controller.value.position;
    if (reported.inMilliseconds > 0) return reported;
    return effectiveVideoPosition(
      controller: controller,
      playbackStartedAt: _playbackStartedAt,
      playbackStartPosition: _playbackStartPosition,
    );
  }

  void _syncPlaybackClock(VideoPlayerValue value) {
    if (value.isPlaying && value.position.inMilliseconds <= 0) {
      _playbackStartedAt ??= DateTime.now();
      _playbackStartPosition = Duration.zero;
    } else if (!value.isPlaying) {
      _playbackStartedAt = null;
      _playbackStartPosition = Duration.zero;
    }
  }

  void _startProgressTimer() {
    _progressUpdateTimer?.cancel();
    _progressUpdateTimer = Timer.periodic(const Duration(milliseconds: 200), (
      _,
    ) {
      if (!mounted) return;
      _onVideoProgress();
    });
  }

  void _stopProgressTimer() {
    _progressUpdateTimer?.cancel();
    _progressUpdateTimer = null;
  }

  Widget _buildSeekBar() {
    if (!widget.data.isVideo) return const SizedBox();

    return Positioned(
      // top: 0.h,
      // left: 12.w,
      // right: 12.w,
      left: 0,
      right: 0,
      bottom: 0,

      child: GestureDetector(
        behavior: HitTestBehavior.translucent,

        onTapDown: (details) {
          final box = context.findRenderObject() as RenderBox;
          final local = box.globalToLocal(details.globalPosition);
          final relative = (local.dx / box.size.width).clamp(0.0, 1.0);

          _seekToRelativePosition(relative);

          setState(() {
            _showSeekUI = true;
          });

          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) {
              setState(() => _showSeekUI = false);
            }
          });
        },

        onHorizontalDragStart: (_) {
          setState(() {
            _isDragging = true;
            _showSeekUI = true;
          });
        },

        onHorizontalDragUpdate: (details) {
          final box = context.findRenderObject() as RenderBox;
          final local = box.globalToLocal(details.globalPosition);
          final relative = (local.dx / box.size.width).clamp(0.0, 1.0);

          setState(() {
            _dragProgress = relative;
          });
        },

        onHorizontalDragEnd: (_) {
          _seekToRelativePosition(_dragProgress);

          setState(() {
            _isDragging = false;
          });

          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) {
              setState(() => _showSeekUI = false);
            }
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _showSeekUI ? 8.h : 3.h,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ValueListenableBuilder<double>(
                valueListenable: _videoProgressNotifier,
                builder: (context, videoProgress, _) {
                  final progress = _isDragging ? _dragProgress : videoProgress;

                  return Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        width: constraints.maxWidth * progress,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              // Color(0xFFFF467E),
                              // Color(0xFFFF9557),
                              Color(0xFF51A2FF), // blue
                              Color(0xFFAD46FF), // purple
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),

                      /// Thumb (TikTok style zoom)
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
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  Widget _buildTimeLabels() {
    if (_videoController == null || !_isVideoInitialized) {
      return const SizedBox.shrink();
    }

    return ValueListenableBuilder<double>(
      valueListenable: _videoProgressNotifier,
      builder: (context, _, __) {
        final controller = _videoController;
        if (controller == null || !controller.value.isInitialized) {
          return const SizedBox.shrink();
        }

        final position = _effectivePosition(controller);
        final duration = _effectiveDuration(controller);

        return Positioned(
          left: 12,
          right: 12,
          bottom: 10,
          child: Row(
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
          ),
        );
      },
    );
  }

  /// Check if text overflows when limited to maxLines at given width
  bool _doesTextOverflow(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth,
    int maxLines,
  ) {
    if (text.trim().isEmpty) return false;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: Directionality.of(context),
    );
    painter.layout(maxWidth: maxWidth);
    return painter.didExceedMaxLines;
  }

  /// Bottom offset for profile + caption block
  double _profileAndCaptionBottomOffset({
    required String caption,
    required String titleKey,
    required bool isFirstPost,
  }) {
    if (!caption.trim().isNotEmpty && !titleKey.trim().isNotEmpty) {
      return isFirstPost ? 24.h : 28.h;
    }
    return 24.h;
  }

  bool _isLiked = false;
  bool _isSaved = false;
  int? _currentLikes;
  int? _currentComments;
  int? _currentShares;
  int? _currentSaves;
  int? _currentRemix;
  int? _realPostLikeId;
  double _currentVideoSpeed = 1.0; // Track current video speed

  int _nonNegativeCount(int value) => value < 0 ? 0 : value;

  void _notifyEngagementChanged() {
    final reelId = widget.data.reelId;
    if (reelId == null) return;

    widget.onEngagementChanged?.call(
      DashboardFeedEngagementUpdate(
        realPostId: reelId,
        likes: _nonNegativeCount(_currentLikes ?? widget.data.likes),
        comments: _nonNegativeCount(_currentComments ?? widget.data.comments),
        saves: _nonNegativeCount(_currentSaves ?? widget.data.saves),
        isLiked: _isLiked,
        realPostLikeId: _realPostLikeId,
      ),
    );
  }

  // Video players for carousel (key = media index)
  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, bool> _videoInitialized = {};
  final Map<int, Duration?> _resolvedCarouselDurations = {};
  final ValueNotifier<double> _videoProgressNotifier = ValueNotifier(0);

  // Legacy single video controller (for video-only posts without carousel)
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  Duration? _resolvedVideoDuration;
  DateTime? _playbackStartedAt;
  Duration _playbackStartPosition = Duration.zero;

  /// Waveform bar levels for audio posts (14 bars, 0–1)
  List<double> _audioWaveformLevels = List.filled(14, 0.2);
  StreamSubscription<Duration>? _audioPositionSub;

  // Media carousel for multiple images/videos
  final PageController _mediaPageController = PageController();
  int _currentMediaIndex = 0;

  // Auto-slideshow timer for template image posts (e.g. 4-image fade-in)
  Timer? _templateSlideshowTimer;

  // Music playback
  // final AudioPlayer _audioPlayer = AudioPlayer();

  late AudioPlayer _audioPlayer;

  final AudiusService _audiusService = AudiusService.instance;
  bool _isMusicInitialized = false;
  AnimationController? _musicRotationController;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // 🔥 REGISTER
    GlobalAudioController.register(_audioPlayer);

    _currentLikes = widget.data.likes;
    _currentComments = widget.data.comments;
    _currentShares = widget.data.shares;
    _currentSaves = widget.data.saves;
    _currentRemix = widget.data.remix;
    _isSaved = widget.data.savedByMe;
    _isLiked = widget.data.isLiked ?? (widget.data.realPostLikeId != null);
    _realPostLikeId = widget.data.realPostLikeId;

    _musicRotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );
    if (_isCurrentCard) {
      _visibleFirstFrameStopwatch = Stopwatch()..start();
    }
    if (widget.data.trackId != null &&
        widget.data.trackId!.isNotEmpty &&
        _musicRotationController != null) {
      _musicRotationController!.repeat();
    }

    _maybeInitializeVideosIfNeeded();
    _maybeInitializeAudioIfNeeded();
    _maybeStartTemplateSlideshow();

    // Same notifiers drive video + audio (lazy init when card is current).
    widget.isVideoPlayingNotifier.addListener(_onVideoPlayingChanged);
    widget.currentVideoIndexNotifier.addListener(_onVideoPlayingChanged);
    widget.preloadDepthNotifier.addListener(_onVideoPlayingChanged);
    _connectivitySub = Connectivity().onConnectivityChanged.listen((result) {
      final offline = result == ConnectivityResult.none;

      if (mounted) {
        setState(() {
          _isOffline = offline;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant DashboardFeedCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.data.shares != widget.data.shares) {
      _currentShares = widget.data.shares;
    }

    if (!_feedPlaybackEnabled) {
      _forceStopHomeMedia();
    } else if (_isCurrentCard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _onVideoPlayingChanged();
      });
    }
  }

  /// Whether this reel should be treated as a template-style image post
  /// (no videos, multiple images, and an applied effect).
  bool get _isTemplateImagePost {
    final data = widget.data;
    final hasEffect =
        (data.isEffectApplied ?? false) && (data.effectName != null);
    final hasOnlyImages =
        (data.videoUrl == null || data.videoUrl!.isEmpty) &&
        data.imageAssets.length > 1;
    return hasEffect && hasOnlyImages;
  }

  void _maybeStartTemplateSlideshow() {
    _templateSlideshowTimer?.cancel();

    if (!_isTemplateImagePost) return;

    // Fixed duration: each photo is shown for 2 seconds regardless of effect.
    _templateSlideshowTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      final total = widget.data.imageAssets.length;
      if (total <= 1) return;
      setState(() {
        _currentMediaIndex = (_currentMediaIndex + 1) % total;
      });
    });
  }

  /// Handle video speed changes from more options bottom sheet
  void _onVideoSpeedChanged(double speed) {
    // Store current speed
    _currentVideoSpeed = speed;

    // Apply speed to current video controller
    if (_videoController != null && _isVideoInitialized) {
      _videoController!.setPlaybackSpeed(speed);
    }

    // Apply speed to carousel video controllers
    for (final entry in _videoControllers.entries) {
      final controller = entry.value;
      final isInitialized = _videoInitialized[entry.key] ?? false;
      if (isInitialized) {
        controller.setPlaybackSpeed(speed);
      }
    }

    // Apply speed to audio/music player when music is playing
    if (_isMusicInitialized) {
      unawaited(_audioPlayer.setSpeed(speed));
    }
  }

  // Future<void> _initializeMusic() async {
  //   // Only initialize music if this reel has a trackId
  //   if (widget.data.trackId == null || widget.data.trackId!.isEmpty) {
  //     return;
  //   }
  //
  //   try {
  //     // Configure audio session to allow music to play alongside video
  //     final session = await AudioSession.instance;
  //     await session.configure(
  //       const AudioSessionConfiguration(
  //         avAudioSessionCategory: AVAudioSessionCategory.playback,
  //         avAudioSessionCategoryOptions:
  //             AVAudioSessionCategoryOptions.mixWithOthers,
  //         avAudioSessionMode: AVAudioSessionMode.defaultMode,
  //         avAudioSessionRouteSharingPolicy:
  //             AVAudioSessionRouteSharingPolicy.defaultPolicy,
  //         avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
  //         androidAudioAttributes: AndroidAudioAttributes(
  //           contentType: AndroidAudioContentType.music,
  //           flags: AndroidAudioFlags.none,
  //           usage: AndroidAudioUsage.media,
  //         ),
  //         androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
  //         androidWillPauseWhenDucked: false,
  //       ),
  //     );
  //
  //     // Get stream URL from Audius service
  //     final streamUrl = _audiusService.getStreamUrl(widget.data.trackId!);
  //
  //     // Set audio source
  //     await _audioPlayer.setUrl(streamUrl);
  //     _audioPlayer.setLoopMode(LoopMode.one);
  //     _isMusicInitialized = true;
  //
  //     // Start rotating album art slowly when track is present (always, even when muted)
  //     if (_musicRotationController != null) {
  //       _musicRotationController!.repeat();
  //     }
  //
  //     // Play music if this is the current visible card AND page is visible (not background)
  //     // AND sound is enabled
  //     final isPageVisible = widget.isVideoPlayingNotifier.value;
  //     final isCurrentCard =
  //         widget.currentVideoIndexNotifier.value == widget.cardIndex;
  //     if (isCurrentCard && isPageVisible && _isSoundEnabled) {
  //       await _audioPlayer.play();
  //       debugPrint('_initializeMusic: Music started playing');
  //     }
  //   } catch (e) {
  //     debugPrint('Error initializing music: $e');
  //     _isMusicInitialized = false;
  //   }
  // }

  void _maybeInitializeAudioIfNeeded() {
    if (!_needsFeedAudio || !_isCurrentCard) return;
    if (_isMusicInitialized || _isAudioInitInProgress) return;
    unawaited(_initializeAudio());
  }

  Future<void> _configureFeedAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        avAudioSessionRouteSharingPolicy:
            AVAudioSessionRouteSharingPolicy.defaultPolicy,
        avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ),
    );
  }

  void _bindAudioPositionStream() {
    _audioPositionSub?.cancel();
    if (!_showAudioPostUi) return;
    _audioPositionSub = _audioPlayer.positionStream.listen((position) {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < 14; i++) {
          _audioWaveformLevels[i] =
              (0.3 +
                      0.5 *
                          (0.5 +
                              0.5 *
                                  math.sin(
                                    2 *
                                            math.pi *
                                            position.inMilliseconds /
                                            600 +
                                        i * 0.5,
                                  )))
                  .clamp(0.1, 1.0);
        }
      });
    });
  }

  /// Load audio source when this card is current (mirrors [_initializeVideos]).
  Future<void> _initializeAudio() async {
    if (!_needsFeedAudio || !_isCurrentCard) return;

    final hasAudiusTrack =
        widget.data.trackId != null && widget.data.trackId!.isNotEmpty;
    final recordedUrl = _recordedAudioUrl;
    if (!hasAudiusTrack && (recordedUrl == null || recordedUrl.isEmpty)) {
      return;
    }

    final generation = ++_audioInitGeneration;
    _isAudioInitInProgress = true;
    _isMusicInitialized = false;

    try {
      await _configureFeedAudioSession();
      await _audioPlayer.stop();

      if (hasAudiusTrack) {
        final streamUrl = _audiusService.getStreamUrl(widget.data.trackId!);
        await _audioPlayer.setUrl(streamUrl);
      } else {
        final url = recordedUrl!;
        if (url.startsWith('/') || url.startsWith('file://')) {
          final path = url.startsWith('file://') ? Uri.parse(url).path : url;
          await _audioPlayer.setFilePath(path);
        } else {
          await _audioPlayer.setUrl(url);
        }
      }

      await _audioPlayer.setLoopMode(LoopMode.one);

      await _audioPlayer.playerStateStream
          .firstWhere(
            (state) =>
                state.processingState == ProcessingState.ready ||
                state.processingState == ProcessingState.completed,
          )
          .timeout(
            const Duration(seconds: 12),
            onTimeout: () => _audioPlayer.playerState,
          );

      if (!mounted || generation != _audioInitGeneration) return;

      _isMusicInitialized = true;
      _bindAudioPositionStream();

      if (hasAudiusTrack && _musicRotationController != null) {
        _musicRotationController!.repeat();
      }

      if (_canPlayMedia && _isSoundEnabled) {
        await _startAudioPlayback();
      }
    } catch (e) {
      debugPrint('Feed audio init failed (card ${widget.cardIndex}): $e');
      if (mounted && generation == _audioInitGeneration) {
        _isMusicInitialized = false;
      }
    } finally {
      if (mounted && generation == _audioInitGeneration) {
        _isAudioInitInProgress = false;
      }
    }
  }

  Future<void> _startAudioPlayback() async {
    if (!_isMusicInitialized || !_canPlayMedia || !_isSoundEnabled) return;

    try {
      if (_audioPlayer.processingState == ProcessingState.idle) {
        _isMusicInitialized = false;
        await _initializeAudio();
        return;
      }
      if (!_audioPlayer.playing) {
        await _audioPlayer.play();
      }
      _musicRotationController?.repeat();
    } catch (e) {
      debugPrint('_startAudioPlayback error: $e');
      _isMusicInitialized = false;
      if (_isCurrentCard) {
        await _initializeAudio();
      }
    }
  }

  Future<void> _pauseAudioPlayback() async {
    try {
      await _audioPlayer.stop();
      _musicRotationController?.stop();
    } catch (_) {}
    _isMusicInitialized = false;
    if (mounted && _showAudioPostUi) {
      setState(() {
        _audioWaveformLevels = List.filled(14, 0.2);
      });
    }
  }

  Future<void> _releaseAudioResources() async {
    if (!_isMusicInitialized && !_isAudioInitInProgress) return;
    _audioInitGeneration++;
    _isAudioInitInProgress = false;
    await _pauseAudioPlayback();
    await _audioPositionSub?.cancel();
    _audioPositionSub = null;
  }
  // void _onMusicPlayingChanged() {
  //   final isPageVisible = widget.isVideoPlayingNotifier.value;
  //   final isCurrentCard =
  //       widget.currentVideoIndexNotifier.value == widget.cardIndex;
  //
  //   if (_isMusicInitialized) {
  //     // Play music when card is visible, regardless of video state
  //     // Use stop() (not pause) when navigating away to fully release audio
  //     if (isCurrentCard) {
  //       // Only play if page is visible (not background/navigation) and sound is enabled
  //       if (isPageVisible && _isSoundEnabled) {
  //         _audioPlayer.play();
  //         _musicRotationController?.repeat();
  //       } else {
  //         // Page not visible or in background or sound is muted - stop music fully
  //         _audioPlayer.stop();
  //         _musicRotationController?.stop();
  //       }
  //     } else {
  //       // Card not visible - stop music fully, stop rotation
  //       _audioPlayer.stop();
  //       _musicRotationController?.stop();
  //     }
  //   }
  // }

  // void _onMusicPlayingChanged() {
  //   final isPageVisible = widget.isVideoPlayingNotifier.value;
  //   final isCurrentCard =
  //       widget.currentVideoIndexNotifier.value == widget.cardIndex;
  //
  //   if (_isMusicInitialized) {
  //     // 🔥 IMPORTANT: If page not visible → ALWAYS STOP
  //     if (!isPageVisible) {
  //       _audioPlayer.stop();
  //       _musicRotationController?.stop();
  //       return; // 🔥 prevent re-play
  //     }
  //
  //     if (isCurrentCard && _isSoundEnabled) {
  //       _audioPlayer.play();
  //       _musicRotationController?.repeat();
  //     } else {
  //       _audioPlayer.stop();
  //       _musicRotationController?.stop();
  //     }
  //   }
  // }

  // void _onMusicPlayingChanged() {
  //   final isPageVisible = widget.isVideoPlayingNotifier.value;
  //   final isCurrentCard =
  //       widget.currentVideoIndexNotifier.value == widget.cardIndex;
  //
  //   if (!_isMusicInitialized) return;
  //
  //   // 🔥 GLOBAL STOP CONDITION
  //   if (!isPageVisible) {
  //     _audioPlayer.stop();
  //     _musicRotationController?.stop();
  //     return;
  //   }
  //
  //   if (isCurrentCard && _isSoundEnabled) {
  //     _audioPlayer.play();
  //     _musicRotationController?.repeat();
  //   } else {
  //     _audioPlayer.stop();
  //     _musicRotationController?.stop();
  //   }
  // }

  /// Applies the correct volume for feed video based on music overlay and mute state.
  void _applyFeedVideoVolume(VideoPlayerController controller) {
    final hasMusic =
        widget.data.trackId != null && widget.data.trackId!.isNotEmpty;
    if (hasMusic || !_isSoundEnabled) {
      controller.setVolume(0.0);
    } else {
      controller.setVolume(1.0);
    }
  }

  /// Toggle sound on/off for both video and music
  void _toggleSound() {
    setState(() {
      _isSoundEnabled = !_isSoundEnabled;
    });

    // Update video volume
    if (_videoController != null && _isVideoInitialized) {
      _applyFeedVideoVolume(_videoController!);
    }

    // Update carousel video volumes
    for (final entry in _videoControllers.entries) {
      final controller = entry.value;
      final isInitialized = _videoInitialized[entry.key] ?? false;
      if (isInitialized) {
        _applyFeedVideoVolume(controller);
      }
    }

    unawaited(_startAudioPlayback());
  }

  /// Handle like tap from action rail or double-tap on video
  void _handleLikeTap() {
    if (widget.data.reelId != null) {
      final reelProvider = Provider.of<SocialReelProvider>(
        context,
        listen: false,
      );
      final wasLiked = _isLiked;
      final previousLikes = _currentLikes ?? widget.data.likes;
      final previousLikeId = _realPostLikeId;
      setState(() {
        _isLiked = !wasLiked;
        _currentLikes = wasLiked ? previousLikes - 1 : previousLikes + 1;
        _realPostLikeId = wasLiked ? null : (_realPostLikeId ?? 0);
        _isEmojiPickerOpen = false;
        if (!wasLiked) _showHeartAnimation = true;
      });
      _notifyEngagementChanged();
      reelProvider.updateReelLikeStatus(
        widget.data.reelId!,
        !wasLiked,
        likeId: wasLiked ? null : (_realPostLikeId ?? 0),
      );
      if (wasLiked) {
        reelProvider
            .unlikeReel(realPostId: widget.data.reelId!)
            .then((success) {
              if (!success && mounted) {
                setState(() {
                  _isLiked = true;
                  _realPostLikeId = previousLikeId;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  true,
                  likeId: previousLikeId,
                );
              }
            })
            .catchError((error, stackTrace) {
              if (mounted) {
                setState(() {
                  _isLiked = true;
                  _realPostLikeId = previousLikeId;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  true,
                  likeId: previousLikeId,
                );
              }
            });
      } else {
        reelProvider
            .likeReel(realPostId: widget.data.reelId!, status: true)
            .then((realPostLikeId) {
              if (realPostLikeId != null && mounted) {
                setState(() => _realPostLikeId = realPostLikeId);
                _notifyEngagementChanged();
                reelProvider.applyReelEngagementUpdates({
                  widget.data.reelId!: {
                    'likes': _nonNegativeCount(
                      _currentLikes ?? widget.data.likes,
                    ),
                    'comments': _nonNegativeCount(
                      _currentComments ?? widget.data.comments,
                    ),
                    'saves': _nonNegativeCount(
                      _currentSaves ?? widget.data.saves,
                    ),
                    'isLiked': _isLiked,
                    'realPostLikeId': realPostLikeId,
                  },
                });
              } else if (mounted) {
                setState(() {
                  _isLiked = false;
                  _realPostLikeId = null;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  false,
                  likeId: null,
                );
              }
            })
            .catchError((error, stackTrace) {
              if (mounted) {
                setState(() {
                  _isLiked = false;
                  _realPostLikeId = null;
                  _currentLikes = previousLikes;
                });
                _notifyEngagementChanged();
                reelProvider.updateReelLikeStatus(
                  widget.data.reelId!,
                  false,
                  likeId: null,
                );
              }
            });
      }
    } else {
      setState(() {
        _isLiked = !_isLiked;
        final current = _currentLikes ?? widget.data.likes;
        _currentLikes = _isLiked ? current + 1 : current - 1;
        _isEmojiPickerOpen = false;
        if (_isLiked) _showHeartAnimation = true;
      });
      _notifyEngagementChanged();
    }
  }

  /// Handle double-tap on video: like + show large heart overlay
  void _handleDoubleTapLike() {
    _handleLikeTap();
    setState(() => _showDoubleTapHeartOverlay = true);
  }

  void _maybeInitializeVideosIfNeeded() {
    if (!widget.data.isVideo && !widget.data.hasVideo) return;
    // Avoid native player init on optimistic local files while upload runs.
    if (widget.data.isPendingUpload) return;

    if (_isInPreloadWindow) {
      if (widget.data.hasMultipleMedia) {
        final mediaItems = widget.data.mediaItems;
        if (_currentMediaIndex >= mediaItems.length ||
            !mediaItems[_currentMediaIndex].isVideo) {
          return;
        }
        if (_videoInitialized[_currentMediaIndex] ?? false) return;
      } else {
        if (_isVideoInitialized || _isVideoInitInProgress) return;
      }
      unawaited(_initializeVideos(preloadOnly: !_isCurrentCard));
      return;
    }
  }

  void _onVideoPlayingChanged() {
    if (_isCurrentCard && _visibleFirstFrameStopwatch == null) {
      _visibleFirstFrameStopwatch = Stopwatch()..start();
      _firstFrameMetricSent = false;
    } else if (!_isCurrentCard) {
      _visibleFirstFrameStopwatch = null;
      _firstFrameMetricSent = false;
    }
    if (widget.data.isVideo || widget.data.hasVideo) {
      if (!_shouldRetainVideoPlayer) {
        unawaited(_releaseVideoResources());
      } else if (_isInPreloadWindow) {
        _maybeInitializeVideosIfNeeded();
        if (_canPlayMedia && widget.data.isVideo) {
          _maybeRetryVideoInitWhenVisible();
        }
      }
    }

    if (_needsFeedAudio) {
      if (!_isCurrentCard) {
        unawaited(_releaseAudioResources());
      } else {
        _maybeInitializeAudioIfNeeded();
        if (_isMusicInitialized) {
          if (_canPlayMedia && _isSoundEnabled) {
            unawaited(_startAudioPlayback());
          } else {
            unawaited(_pauseAudioPlayback());
          }
        }
      }
    }

    if (_isHomeFeedCard && !GlobalFeedPlayback.isHomeFeedActive) {
      _forceStopHomeMedia();
      return;
    }

    if (_videoController != null && _isVideoInitialized) {
      if (_canPlayMedia) {
        final value = _videoController!.value;
        if (!value.isPlaying && !value.isBuffering) {
          unawaited(_startVideoPlayback());
        }
      } else {
        _videoController!.pause();
        if (widget.data.isAudioPost && mounted) {
          setState(() {
            _audioWaveformLevels = List.filled(14, 0.2);
          });
        }
      }
    }

    // Handle carousel video controllers
    for (final entry in _videoControllers.entries) {
      final mediaIndex = entry.key;
      final controller = entry.value;
      final isInitialized = _videoInitialized[mediaIndex] ?? false;

      if (isInitialized) {
        final isCurrentMedia = _currentMediaIndex == mediaIndex;
        if (_canPlayMedia && isCurrentMedia) {
          _applyFeedVideoVolume(controller);
          unawaited(controller.play());
        } else {
          controller.pause();
        }
      }
    }
  }

  void _forceStopHomeMedia() {
    _videoController?.pause();
    for (final controller in _videoControllers.values) {
      controller.pause();
    }
    unawaited(_pauseAudioPlayback());
  }

  bool get _shouldResumeAfterOverlay =>
      _isCurrentCard &&
      _feedPlaybackEnabled &&
      (widget.data.isVideo || widget.data.hasVideo || _needsFeedAudio);

  Future<void> _resumePlaybackAfterOverlay(bool shouldResume) async {
    if (!shouldResume || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;

    if (_isHomeFeedCard) {
      GlobalFeedPlayback.resumeHomeFeed();
    }
    widget.isVideoPlayingNotifier.value = true;
    widget.currentVideoIndexNotifier.value = widget.cardIndex;
    _onVideoPlayingChanged();

    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _onVideoPlayingChanged();
  }

  Future<void> _showMoreOptionsSheet() async {
    final shouldResume = _shouldResumeAfterOverlay;
    final reelProvider = Provider.of<SocialReelProvider>(
      context,
      listen: false,
    );

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) =>
          ChangeNotifierProvider<SocialReelProvider>.value(
            value: reelProvider,
            child: SocialMoreOptionsBottomSheet(
              realPostId: widget.data.reelId,
              currentSpeed: _currentVideoSpeed,
              onSpeedChanged: _onVideoSpeedChanged,
              qrCode: widget.data.qrCode,
              isVideoPost: widget.data.isVideo,
            ),
          ),
    );

    await _resumePlaybackAfterOverlay(shouldResume);
  }

  // Future<void> _initializeVideos() async {
  //   final mediaItems = widget.data.mediaItems;
  //   debugPrint(
  //     '_initializeVideos: cardIndex=${widget.cardIndex}, isVideo=${widget.data.isVideo}, mediaItems=${mediaItems.length}',
  //   );
  //
  //   // If it's a video-only post (single video, no images), use legacy controller
  //   if (widget.data.isVideo && mediaItems.length == 1) {
  //     final videoUrl = widget.data.videoUrl!.first;
  //     // Check if music is present - if so, use mixWithOthers to prevent audio focus conflicts
  //     final hasMusic =
  //         widget.data.trackId != null && widget.data.trackId!.isNotEmpty;
  //     debugPrint(
  //       '_initializeVideos: Initializing single video: $videoUrl, hasMusic=$hasMusic',
  //     );
  //     try {
  //       _videoController =
  //           VideoPlayerController.networkUrl(
  //               Uri.parse(videoUrl),
  //               videoPlayerOptions: VideoPlayerOptions(mixWithOthers: hasMusic),
  //             )
  //             ..initialize().then((_) {
  //               debugPrint(
  //                 '_initializeVideos: Video initialized for cardIndex=${widget.cardIndex}',
  //               );
  //               if (mounted) {
  //                 setState(() {
  //                   _isVideoInitialized = true;
  //                 });
  //                 _videoController!.setLooping(true);
  //
  //                 // Mute video audio if music is present (hasMusic already checked above)
  //                 // or if sound is disabled
  //                 if (hasMusic || !_isSoundEnabled) {
  //                   _videoController!.setVolume(0.0);
  //                 } else {
  //                   _videoController!.setVolume(1.0);
  //                 }
  //
  //                 // Play if videos are allowed and this is the current visible video
  //                 // With mixWithOthers, video won't be paused by audio focus changes
  //                 final shouldPlay = widget.isVideoPlayingNotifier.value;
  //                 final isCurrentVideo =
  //                     widget.currentVideoIndexNotifier.value ==
  //                     widget.cardIndex;
  //                 debugPrint(
  //                   '_initializeVideos: shouldPlay=$shouldPlay, isCurrentVideo=$isCurrentVideo, hasMusic=$hasMusic',
  //                 );
  //                 if (shouldPlay && isCurrentVideo) {
  //                   _videoController!.play();
  //                 }
  //
  //                 _videoController!.addListener(_onVideoProgress);
  //               }
  //             });
  //     } catch (e) {
  //       debugPrint('Error initializing video: $e');
  //     }
  //     return;
  //   }
  //
  //   // Initialize videos in carousel (for posts with multiple media)
  //   for (int i = 0; i < mediaItems.length; i++) {
  //     final media = mediaItems[i];
  //     if (media.isVideo) {
  //       _initializeCarouselVideo(i, media.url);
  //     }
  //   }
  //   // _videoController!.addListener(() {
  //   //   if (!mounted) return;
  //   //
  //   //   final value = _videoController!.value;
  //   //
  //   //   setState(() {
  //   //     _isVideoLoading = !value.isInitialized;
  //   //
  //   //     /// 🔥 BUFFERING DETECT
  //   //     _isBuffering = value.isBuffering ||
  //   //         (value.position == Duration.zero && value.isPlaying == false);
  //   //   });
  //   // });
  //   _videoController!.addListener(() {
  //     if (!mounted) return;
  //
  //     final value = _videoController!.value;
  //
  //     setState(() {
  //       _isBuffering = value.isBuffering;
  //
  //       /// ✅ THIS IS KEY
  //       _isVideoLoading = !value.isInitialized;
  //     });
  //   });
  //
  // }

  /// Start playback when this card is visible and feed playback is enabled.
  Future<void> _startVideoPlayback() async {
    final controller = _videoController;
    if (controller == null || !_isVideoInitialized) return;

    if (!_canPlayMedia) return;

    try {
      _applyFeedVideoVolume(controller);
      if (!controller.value.isPlaying) {
        await controller.play();
      }
    } catch (e) {
      debugPrint('_startVideoPlayback error: $e');
    }
  }

  void _onVideoControllerUpdate() {
    if (!mounted || _videoController == null) return;

    final value = _videoController!.value;
    if (!_firstFrameMetricSent &&
        _isCurrentCard &&
        value.isPlaying &&
        value.position > Duration.zero) {
      _firstFrameMetricSent = true;
      if (!_hasRenderedFirstFrame) {
        setState(() => _hasRenderedFirstFrame = true);
      }
      final elapsed = _visibleFirstFrameStopwatch?.elapsed;
      if (elapsed != null) {
        FeedVideoMetrics.event('first_frame', widget.data.videoUrl!.first, {
          'elapsedMs': elapsed.inMilliseconds,
          'cardIndex': widget.cardIndex,
        });
      }
    }

    if (value.duration.inMilliseconds > 0) {
      _resolvedVideoDuration = value.duration;
    }
    _syncPlaybackClock(value);

    final shouldTrackProgress =
        value.isInitialized &&
        _canPlayMedia &&
        (value.isPlaying || value.isBuffering);

    if (shouldTrackProgress) {
      if (_progressUpdateTimer == null) {
        _startProgressTimer();
      }
      _onVideoProgress();
    } else {
      _stopProgressTimer();
      if (value.isInitialized) {
        _onVideoProgress();
      }
    }

    if (_isHomeFeedCard &&
        !GlobalFeedPlayback.isHomeFeedActive &&
        value.isPlaying) {
      _videoController?.pause();
    }
  }

  void _retryVideoInitialization({bool manual = false}) {
    if (_isVideoInitInProgress || !mounted) return;
    if (manual) {
      _videoInitAutoRetryCount = 0;
    }
    unawaited(_initializeVideos());
  }

  void _maybeRetryVideoInitWhenVisible() {
    if (!widget.data.isVideo ||
        _isVideoInitialized ||
        _isVideoInitInProgress ||
        _videoInitAutoRetryCount >= _maxVideoInitAutoRetries) {
      return;
    }

    if (!_canPlayMedia) {
      return;
    }

    _videoInitRetryDebounce?.cancel();
    _videoInitRetryDebounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted ||
          _isVideoInitialized ||
          _isVideoInitInProgress ||
          _videoInitAutoRetryCount >= _maxVideoInitAutoRetries) {
        return;
      }
      if (!_canPlayMedia) {
        return;
      }
      _videoInitAutoRetryCount++;
      _retryVideoInitialization();
    });
  }

  Future<void> _resolveVideoDurationAfterInit(
    String videoUrl,
    int generation,
  ) async {
    final controller = _videoController;
    if (controller == null) return;

    final reported = controller.value.duration;
    if (reported.inMilliseconds > 0) {
      if (mounted && generation == _videoInitGeneration) {
        _resolvedVideoDuration = reported;
      }
      return;
    }

    try {
      final duration = await resolveFeedVideoDuration(
        controller: controller,
        videoUrl: videoUrl,
      );
      if (!mounted || generation != _videoInitGeneration) return;
      if (duration != null && duration.inMilliseconds > 0) {
        _resolvedVideoDuration = duration;
        _onVideoProgress();
      }
    } catch (_) {}
  }

  Future<void> _releaseVideoResources() async {
    if (_videoController == null &&
        _videoControllers.isEmpty &&
        !_isVideoInitInProgress) {
      return;
    }

    _videoInitGeneration++;
    _videoInitRetryDebounce?.cancel();
    _stopProgressTimer();

    // Capture controllers to dispose after the UI has been updated
    final controllerToDispose = _videoController;
    final otherControllers = _videoControllers.values.toList();

    // Nullify references before calling setState to ensure VideoPlayer widgets are removed
    _videoController = null;
    _videoControllers.clear();
    _videoInitialized.clear();
    _resolvedCarouselDurations.clear();
    _playbackStartedAt = null;
    _playbackStartPosition = Duration.zero;
    _videoProgressNotifier.value = 0;

    if (mounted) {
      setState(() {
        _isVideoInitialized = false;
        _isVideoInitInProgress = false;
        _isVideoLoading = true;
        _videoInitFailed = false;
        _hasRenderedFirstFrame = false;
        _resolvedVideoDuration = null;
      });
      // Wait for the frame to render so VideoPlayer widgets are removed
      await Future.delayed(Duration.zero);
    }

    if (controllerToDispose != null) {
      final networkUrl = widget.data.videoUrl?.isNotEmpty == true
          ? widget.data.videoUrl!.first
          : null;
      if (networkUrl != null) {
        FeedVideoSourceCache.markPlaybackInactive(networkUrl);
      }
      GlobalVideoController.unregister(controllerToDispose);
      controllerToDispose.removeListener(_onVideoControllerUpdate);
      final shouldCacheAfterDispose =
          networkUrl != null && widget.preloadDepthNotifier.value > 0;
      unawaited(() async {
        await controllerToDispose.dispose();
        if (shouldCacheAfterDispose) {
          FeedVideoSourceCache.warmNetworkSource(networkUrl);
        }
      }());
    }

    for (final controller in otherControllers) {
      GlobalVideoController.unregister(controller);
      unawaited(controller.dispose());
    }
  }

  void _disposeCarouselVideoAt(int index) {
    final controller = _videoControllers.remove(index);
    if (controller == null) return;
    GlobalVideoController.unregister(controller);
    _videoInitialized.remove(index);
    _resolvedCarouselDurations.remove(index);
    // Dispose after the current frame to avoid "Bad state: No active player" error
    // if the VideoPlayer widget is still being built or rendered.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });
  }

  Future<void> _initializeVideos({bool preloadOnly = false}) async {
    if (!_isInPreloadWindow) return;

    final mediaItems = widget.data.mediaItems;
    final generation = ++_videoInitGeneration;

    /// RESET STATES (IMPORTANT)
    _isVideoInitInProgress = true;
    _videoInitFailed = false;
    _isVideoInitialized = false;
    _isVideoLoading = true;
    _hasRenderedFirstFrame = false;
    _resolvedVideoDuration = null;
    _resolvedCarouselDurations.clear();
    _playbackStartedAt = null;
    _playbackStartPosition = Duration.zero;

    /// ===============================
    /// 🎬 SINGLE VIDEO CASE
    /// ===============================
    if (widget.data.isVideo && mediaItems.length == 1) {
      final videoUrl = widget.data.videoUrl!.first;

      final hasMusic =
          widget.data.trackId != null && widget.data.trackId!.isNotEmpty;

      Object? lastError;
      var playbackSource = videoUrl;
      final initializationStopwatch = Stopwatch()..start();

      try {
        if (isNetworkVideoUrl(videoUrl)) {
          playbackSource = await FeedVideoSourceCache.prepareNetworkSource(
            videoUrl,
          );
        }
        if (!mounted || generation != _videoInitGeneration) return;

        for (var attempt = 0; attempt < 2; attempt++) {
          if (!mounted || generation != _videoInitGeneration) return;

          try {
            if (_videoController != null) {
              GlobalVideoController.unregister(_videoController!);
              _videoController!.removeListener(_onVideoControllerUpdate);
              await _videoController?.dispose();
              _videoController = null;
            }

            _videoController = _createFeedVideoController(
              playbackSource,
              mixWithOthers: hasMusic,
            );
            GlobalVideoController.register(_videoController!);
            if (playbackSource == videoUrl && isNetworkVideoUrl(videoUrl)) {
              FeedVideoSourceCache.markPlaybackActive(videoUrl);
            }

            await _videoController!.initialize().timeout(
              const Duration(seconds: 12),
              onTimeout: () =>
                  throw TimeoutException('Video initialization timed out'),
            );

            if (!mounted || generation != _videoInitGeneration) return;

            _videoController!.setLooping(true);

            if (hasMusic || !_isSoundEnabled) {
              _videoController!.setVolume(0.0);
            } else {
              _videoController!.setVolume(1.0);
            }

            _videoController!.removeListener(_onVideoControllerUpdate);
            _videoController!.addListener(_onVideoControllerUpdate);

            if (!mounted || generation != _videoInitGeneration) return;

            _videoProgressNotifier.value = 0;
            _playbackStartedAt = null;
            _playbackStartPosition = Duration.zero;

            setState(() {
              _isVideoInitialized = true;
              _isVideoLoading = false;
              _videoInitFailed = false;
              _videoInitAutoRetryCount = 0;
            });
            FeedVideoMetrics.event(
              preloadOnly ? 'preload_ready' : 'controller_ready',
              videoUrl,
              {
                'elapsedMs': initializationStopwatch.elapsedMilliseconds,
                'cacheHit': playbackSource != videoUrl,
                'cardIndex': widget.cardIndex,
              },
            );

            _startProgressTimer();
            unawaited(_resolveVideoDurationAfterInit(videoUrl, generation));
            await _startVideoPlayback();
            return;
          } catch (e) {
            lastError = e;

            if (attempt == 0 && isNetworkVideoUrl(videoUrl)) {
              final cached = await FeedVideoSourceCache.prepareNetworkSource(
                videoUrl,
              );
              if (cached != videoUrl && cached != playbackSource) {
                playbackSource = cached;
                continue;
              }
            }
          }
        }

        if (lastError != null) {
          debugPrint('Video init failed for $videoUrl: $lastError');
        }
      } finally {
        if (!mounted || generation != _videoInitGeneration) return;

        _isVideoInitInProgress = false;
        if (!_isVideoInitialized) {
          setState(() {
            _isVideoLoading = false;
            _videoInitFailed = true;
          });
          _maybeRetryVideoInitWhenVisible();
        } else {
          _isVideoInitInProgress = false;
        }
      }

      return;
    }

    _isVideoInitInProgress = false;

    /// ===============================
    /// 🎞️ CAROUSEL VIDEO CASE — only the visible slide
    /// ===============================
    if (_currentMediaIndex < mediaItems.length &&
        mediaItems[_currentMediaIndex].isVideo &&
        !(_videoInitialized[_currentMediaIndex] ?? false)) {
      unawaited(
        _initializeCarouselVideo(
          _currentMediaIndex,
          mediaItems[_currentMediaIndex].url,
        ),
      );
    }
  }

  Widget _buildCenterLoader() {
    if (!_isVideoInitInProgress) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black26,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        ),
      ),
    );
  }

  // Widget _buildBottomLoader() {
  //   /// ❌ Never show if buffering or offline
  //   if (_isOffline || _isBuffering) return const SizedBox();
  //
  //   /// ❌ Never show if current video not ready
  //   if (!_isVideoInitialized) return const SizedBox();
  //
  //   /// ✅ Show only during loading state
  //   if (!_isVideoLoading) return const SizedBox();
  //
  //   return Positioned(
  //     bottom: 20,
  //     left: 0,
  //     right: 0,
  //     child: Center(
  //       child: SizedBox(
  //         width: 18,
  //         height: 18,
  //         child: CircularProgressIndicator(
  //           strokeWidth: 2,
  //           color: Colors.white,
  //         ),
  //       ),
  //     ),
  //   );
  // }
  Widget _buildBottomLoader() {
    if (!_showNextVideoLoader) return const SizedBox();

    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
      ),
    );
  }

  /// Initialize a video controller for a specific carousel index
  Future<void> _initializeCarouselVideo(int index, String videoUrl) async {
    if (!_isInPreloadWindow || !mounted) return;
    if (_videoInitialized[index] == true) return;
    final initializationStopwatch = Stopwatch()..start();

    // Check if music is present - if so, use mixWithOthers to prevent audio focus conflicts
    final hasMusic =
        widget.data.trackId != null && widget.data.trackId!.isNotEmpty;

    try {
      var playbackSource = videoUrl;
      if (isNetworkVideoUrl(videoUrl)) {
        playbackSource = await FeedVideoSourceCache.prepareNetworkSource(
          videoUrl,
        );
      }

      var controller = _createFeedVideoController(
        playbackSource,
        mixWithOthers: hasMusic,
      );
      _videoControllers[index] = controller;
      GlobalVideoController.register(controller);

      await controller.initialize().timeout(
        const Duration(seconds: 12),
        onTimeout: () =>
            throw TimeoutException('Video initialization timed out'),
      );

      if (mounted) {
        setState(() {
          _videoInitialized[index] = true;
        });
        FeedVideoMetrics.event(
          _isCurrentCard ? 'controller_ready' : 'preload_ready',
          videoUrl,
          {
            'elapsedMs': initializationStopwatch.elapsedMilliseconds,
            'cacheHit': playbackSource != videoUrl,
            'cardIndex': widget.cardIndex,
            'mediaIndex': index,
          },
        );
        unawaited(() async {
          final resolvedDuration = await resolveFeedVideoDuration(
            controller: controller,
            videoUrl: videoUrl,
          );
          if (!mounted) return;
          setState(() {
            _resolvedCarouselDurations[index] = resolvedDuration;
          });
        }());
        controller.setLooping(true);

        // Mute video audio if music is present or if sound is disabled
        if (hasMusic || !_isSoundEnabled) {
          controller.setVolume(0.0);
        } else {
          controller.setVolume(1.0);
        }

        final isCurrentMedia = _currentMediaIndex == index;

        if (_canPlayMedia && isCurrentMedia) {
          unawaited(controller.play());
        }

        controller.addListener(() => _onCarouselVideoProgress(index));
      }
    } catch (e) {
      debugPrint('Error initializing carousel video at index $index: $e');
    }
  }

  void _onVideoProgress() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;

    final duration = _effectiveDuration(controller);
    if (duration.inMilliseconds <= 0) return;

    final position = _effectivePosition(controller);
    final progress = (position.inMilliseconds / duration.inMilliseconds).clamp(
      0.0,
      1.0,
    );

    if ((progress - _videoProgressNotifier.value).abs() >= 0.001) {
      _videoProgressNotifier.value = progress;
    }

    if (widget.data.isAudioPost && mounted) {
      setState(() {
        for (int i = 0; i < 14; i++) {
          _audioWaveformLevels[i] =
              (0.3 +
                      0.5 *
                          (0.5 +
                              0.5 *
                                  math.sin(
                                    2 *
                                            math.pi *
                                            position.inMilliseconds /
                                            600 +
                                        i * 0.5,
                                  )))
                  .clamp(0.1, 1.0);
        }
      });
    }
  }

  void _onCarouselVideoProgress(int index) {
    final controller = _videoControllers[index];
    if (controller != null &&
        controller.value.isInitialized &&
        _currentMediaIndex == index) {
      final duration = _effectiveDuration(controller, carouselIndex: index);
      final position = effectiveVideoPosition(controller: controller);
      if (!_firstFrameMetricSent &&
          _isCurrentCard &&
          controller.value.isPlaying &&
          position > Duration.zero) {
        _firstFrameMetricSent = true;
        final elapsed = _visibleFirstFrameStopwatch?.elapsed;
        final mediaItems = widget.data.mediaItems;
        if (elapsed != null && index < mediaItems.length) {
          FeedVideoMetrics.event('first_frame', mediaItems[index].url, {
            'elapsedMs': elapsed.inMilliseconds,
            'cardIndex': widget.cardIndex,
            'mediaIndex': index,
          });
        }
      }
      if (duration.inMilliseconds > 0) {
        if (controller.value.duration.inMilliseconds > 0) {
          _resolvedCarouselDurations[index] = controller.value.duration;
        }
        final progress = (position.inMilliseconds / duration.inMilliseconds)
            .clamp(0.0, 1.0);
        if ((progress - _videoProgressNotifier.value).abs() > 0.008) {
          _videoProgressNotifier.value = progress;
        }
      }
    }
  }

  /// Check if mute/unmute button should be shown
  /// Show for: any video (including original sound), music posts (trackId present), or when viewing video in carousel
  bool _shouldShowMuteButton() {
    // Music posts (image or video with track) - always show sound toggle
    if (widget.data.trackId != null && widget.data.trackId!.isNotEmpty) {
      return true;
    }

    // Any video content - show sound toggle (includes original sound / no added music)
    if (widget.data.hasVideo) {
      // Single video post (no images) - includes original sound
      if (widget.data.isVideo) {
        return true;
      }
      // Multiple media items - show when current media is a video
      if (widget.data.hasMultipleMedia) {
        final mediaItems = widget.data.mediaItems;
        if (mediaItems.isNotEmpty && _currentMediaIndex < mediaItems.length) {
          return mediaItems[_currentMediaIndex].isVideo;
        }
      }
    }

    return false;
  }

  /// Called when carousel page changes - pause old video, play new video
  void _onMediaPageChanged(int newIndex) {
    final oldIndex = _currentMediaIndex;
    setState(() {
      _currentMediaIndex = newIndex;
    });

    // Release the previous slide's decoder — keep one carousel player at a time.
    if (oldIndex != newIndex) {
      _disposeCarouselVideoAt(oldIndex);
    }

    final mediaItems = widget.data.mediaItems;
    if (newIndex < mediaItems.length &&
        mediaItems[newIndex].isVideo &&
        !(_videoInitialized[newIndex] ?? false)) {
      unawaited(_initializeCarouselVideo(newIndex, mediaItems[newIndex].url));
    }

    // Play video at new index if conditions are met
    final newController = _videoControllers[newIndex];
    if (newController != null && (_videoInitialized[newIndex] ?? false)) {
      // Mute video audio if music is present or if sound is disabled
      final hasMusic =
          widget.data.trackId != null && widget.data.trackId!.isNotEmpty;
      if (hasMusic || !_isSoundEnabled) {
        newController.setVolume(0.0);
      } else {
        newController.setVolume(1.0);
      }

      if (_canPlayMedia) {
        newController.play();
        if (_needsFeedAudio) {
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted && _canPlayMedia) {
              unawaited(_startAudioPlayback());
            }
          });
        }
      }
    }

    if (_needsFeedAudio && _canPlayMedia) {
      unawaited(_startAudioPlayback());
    }
  }

  @override
  void dispose() {
    widget.isVideoPlayingNotifier.removeListener(_onVideoPlayingChanged);
    widget.currentVideoIndexNotifier.removeListener(_onVideoPlayingChanged);
    widget.preloadDepthNotifier.removeListener(_onVideoPlayingChanged);
    if (_videoController != null) {
      final networkUrl = widget.data.videoUrl?.isNotEmpty == true
          ? widget.data.videoUrl!.first
          : null;
      if (networkUrl != null) {
        FeedVideoSourceCache.markPlaybackInactive(networkUrl);
      }
      GlobalVideoController.unregister(_videoController!);
      _videoController!.removeListener(_onVideoControllerUpdate);
      _videoController!.dispose();
      _videoController = null;
    }

    for (final controller in _videoControllers.values) {
      GlobalVideoController.unregister(controller);
      controller.dispose();
    }
    _videoControllers.clear();

    // Dispose audio player
    // _audioPlayer.dispose();
    _audioPlayer.stop();
    _musicRotationController?.stop();

    _mediaPageController.dispose();
    _musicRotationController?.dispose();
    _templateSlideshowTimer?.cancel();
    _videoInitRetryDebounce?.cancel();
    _stopProgressTimer();
    _videoProgressNotifier.dispose();
    _videoInitGeneration++;

    GlobalAudioController.unregister(_audioPlayer);
    _audioPlayer.dispose();

    _connectivitySub?.cancel();
    _audioPositionSub?.cancel();

    super.dispose();
  }

  /// Toggle music playback when tapping on an image card.
  Future<void> _toggleMusicPlayback() async {
    if (!_isMusicInitialized) {
      await _initializeAudio();
      return;
    }
    try {
      if (_audioPlayer.playing) {
        await _audioPlayer.pause();
        _musicRotationController?.stop();
      } else {
        await _startAudioPlayback();
      }
    } catch (e) {
      debugPrint('Error toggling music playback: $e');
    }
  }

  /// Helper method to build image widget (handles both network and asset images).
  /// [useAdaptiveFit] picks cover / fitWidth / contain from image aspect ratio.
  Widget _buildImageWidget(
    String imagePath, {
    BoxFit fit = BoxFit.cover,
    bool useAdaptiveFit = false,
    bool isTextPost = false,
  }) {
    if (useAdaptiveFit) {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _toggleMusicPlayback,
        onDoubleTap: _handleDoubleTapLike,
        child: FeedAdaptiveImage(imagePath: imagePath, isTextPost: isTextPost),
      );
    }

    Widget inner;

    if (imagePath.isEmpty) {
      inner = Container(
        color: Colors.grey[900],
        child: Center(
          child: Icon(
            Icons.image_not_supported,
            color: Colors.grey[600],
            size: 48.w,
          ),
        ),
      );
    } else {
      if (_isNetworkMediaUrl(imagePath)) {
        inner = AppCachedNetworkImage(imageUrl: imagePath, fit: fit);
      } else if (_isLocalMediaPath(imagePath)) {
        inner = Image.file(
          File(_resolveLocalMediaPath(imagePath)),
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[900],
              child: Center(
                child: Icon(
                  Icons.image_not_supported,
                  color: Colors.grey[600],
                  size: 48.w,
                ),
              ),
            );
          },
        );
      } else {
        inner = Image.asset(
          imagePath,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[900],
              child: Center(
                child: Icon(
                  Icons.image_not_supported,
                  color: Colors.grey[600],
                  size: 48.w,
                ),
              ),
            );
          },
        );
      }
    }

    // Allow tapping on image posts to toggle music playback; double-tap to like
    final content = SizedBox.expand(child: inner);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        _toggleMusicPlayback();
      },
      onDoubleTap: _handleDoubleTapLike,
      child: fit == BoxFit.contain
          ? ColoredBox(color: Colors.black, child: content)
          : content,
    );
  }

  /// Helper method to build video player widget
  ///
  /// IMPORTANT: The [GestureDetector] is placed *inside* the [LayoutBuilder]
  /// so that hit testing only happens on a render box that has already
  /// been laid out.
  Widget _buildVideoWidget() {
    if (!_isVideoInitialized || _videoController == null) {
      if (_videoInitFailed) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _retryVideoInitialization(manual: true),
          child: ColoredBox(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh, color: Colors.white, size: 40.w),
                  SizedBox(height: 8.h),
                  Text(
                    'Tap to retry',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return _buildVideoPosterLayer();
    }

    // return LayoutBuilder(
    //   builder: (context, constraints) {
    //     // Get video dimensions
    //     final videoWidth = _videoController!.value.size.width;
    //     final videoHeight = _videoController!.value.size.height;
    //
    //     if (videoWidth > 0 && videoHeight > 0) {
    //       return GestureDetector(
    //         behavior: HitTestBehavior.translucent,
    //         onTap: () {
    //           // Toggle play/pause on tap
    //           if (_videoController!.value.isPlaying) {
    //             _videoController!.pause();
    //           } else {
    //             _videoController!.play();
    //           }
    //         },
    //         onDoubleTap: _handleDoubleTapLike,
    //         child: FittedBox(
    //           fit: BoxFit.cover,
    //           alignment: Alignment.center,
    //           child: SizedBox(
    //             width: videoWidth,
    //             height: videoHeight,
    //             child: VideoPlayer(_videoController!),
    //           ),
    //         ),
    //       );
    //     }
    //
    //     // Fallback: just fill the space
    //     return GestureDetector(
    //       behavior: HitTestBehavior.translucent,
    //       onTap: () {
    //         if (_videoController!.value.isPlaying) {
    //           _videoController!.pause();
    //         } else {
    //           _videoController!.play();
    //         }
    //       },
    //       onDoubleTap: _handleDoubleTapLike,
    //       child: SizedBox.expand(child: VideoPlayer(_videoController!)),
    //     );
    //   },
    // );
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildVideoPosterLayer(),
        IgnorePointer(
          ignoring: !_hasRenderedFirstFrame,
          child: AnimatedOpacity(
            opacity: _hasRenderedFirstFrame ? 1 : 0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: FeedVideoSurface(
              key: ValueKey(_videoController),
              controller: _videoController!,
              onTap: () {
                if (_videoController == null || !_isVideoInitialized) return;

                if (_videoController!.value.isPlaying) {
                  _videoController!.pause();
                  widget.isVideoPlayingNotifier.value = false;
                } else {
                  _videoController!.play();
                  widget.isVideoPlayingNotifier.value = true;
                  widget.currentVideoIndexNotifier.value = widget.cardIndex;
                }
              },
              onDoubleTap: _handleDoubleTapLike,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoPosterLayer() {
    final poster = widget.data.imageAsset;
    if (poster.isEmpty) {
      return _buildPendingUploadFallbackSurface();
    }
    if (_isLocalMediaPath(poster)) {
      return Image.file(
        File(_resolveLocalMediaPath(poster)),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildPendingUploadFallbackSurface(),
      );
    }
    return AppCachedNetworkImage(
      imageUrl: _fixMediaUrl(poster),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }

  /// Preview while upload is in progress (image or video).
  Widget _buildPendingUploadFallbackSurface() {
    if (widget.data.imageAsset.isNotEmpty &&
        _isLocalMediaPath(widget.data.imageAsset)) {
      return Image.file(
        File(_resolveLocalMediaPath(widget.data.imageAsset)),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black),
      );
    }
    return const ColoredBox(color: Colors.black);
  }

  /// Build audio post widget: uploaded color cover image (or hex fallback), mic + waveform.
  Widget _buildAudioPostWidget() {
    final bgColor = AudioPostUtils.parseBackgroundColor(widget.data.songImage);
    final coverUrl = AudioPostUtils.resolveAudioCoverImageUrl(
      imageUrls: widget.data.imageAssets,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              if (_needsFeedAudio) {
                if (_audioPlayer.playing) {
                  unawaited(_audioPlayer.pause());
                  _musicRotationController?.stop();
                  widget.isVideoPlayingNotifier.value = false;
                } else {
                  widget.isVideoPlayingNotifier.value = true;
                  widget.currentVideoIndexNotifier.value = widget.cardIndex;
                  unawaited(_startAudioPlayback());
                }
              } else if (_videoController != null) {
                if (_videoController!.value.isPlaying) {
                  _videoController!.pause();
                } else {
                  _videoController!.play();
                }
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (coverUrl != null)
                  Positioned.fill(child: _buildAudioTextOverlayLayer(coverUrl))
                else
                  ColoredBox(color: bgColor),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(24.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.mic_rounded,
                        size: 64.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(14, (index) {
                          final level = index < _audioWaveformLevels.length
                              ? _audioWaveformLevels[index]
                              : 0.2;
                          final barHeight = (level * 24).clamp(4.0, 24.0);
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index < 13 ? 4.w : 0,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 80),
                              width: 12.w,
                              height: barHeight.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(3.r),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color? _parseHexColor(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      final h = hex.substring(1);
      final value = h.length == 8
          ? int.parse(h, radix: 16)
          : int.parse('FF$h', radix: 16);
      return Color(value);
    } catch (_) {
      return null;
    }
  }

  Widget _buildAudioTextOverlayLayer(String url) {
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    final file = File(url);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    return const SizedBox.shrink();
  }

  bool get _showAudioPostUi =>
      widget.data.isAudioPost ||
      AudioPostUtils.isAudioPost(
        songImage: widget.data.songImage,
        postType: widget.data.postType,
        songs: widget.data.songLabelKey,
        videoUrls: widget.data.videoUrl ?? const [],
        imageUrls: widget.data.imageAssets,
      );

  /// Build content widget (video or image based on post type)
  Widget _buildContentWidget() {
    // Text posts are sent as images - show the image (cover) in the feed

    // Handle audio posts: show rounded audio icon on colored background (no thumbnail)
    if (_showAudioPostUi) {
      return _buildAudioPostWidget();
    }

    if (widget.data.isPendingUpload && !widget.data.isVideo) {
      return _buildPendingUploadFallbackSurface();
    }

    // Handle video-only posts (single video, no images)
    if (widget.data.isVideo) {
      return _buildVideoWidget();
    }

    // Handle posts with multiple media items (images and/or videos)
    if (widget.data.hasMultipleMedia) {
      return _buildMediaCarousel();
    }

    // Single image post (including text posts - they are sent as generated covers)
    return _buildImageWidget(
      widget.data.imageAsset,
      useAdaptiveFit: widget.data.isImagePost,
      isTextPost: widget.data.isTextPost,
      fit: widget.data.isTextPost ? BoxFit.fill : BoxFit.cover,
    );
  }

  /// Build a carousel video widget for a specific media index
  ///
  /// Same pattern as [_buildVideoWidget]: gesture handling happens on
  /// a laid-out child inside the [LayoutBuilder].
  Widget _buildCarouselVideoWidget(int mediaIndex, String videoUrl) {
    final controller = _videoControllers[mediaIndex];
    final isInitialized = _videoInitialized[mediaIndex] ?? false;

    if (!isInitialized || controller == null) {
      // Show loading indicator while video initializes
      // return Container(
      //   color: Colors.black,
      //   child: const Center(
      //     child: ThemedLoader(useLightColor: true),
      //   ),

      // );
      return DashboardFeedShimmer();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Get video dimensions
        final videoWidth = controller.value.size.width;
        final videoHeight = controller.value.size.height;

        if (videoWidth > 0 && videoHeight > 0) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              // Toggle play/pause on tap
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
            },
            onDoubleTap: _handleDoubleTapLike,
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.center,
              child: SizedBox(
                width: videoWidth,
                height: videoHeight,
                child: VideoPlayer(controller),
              ),
            ),
          );
        }

        // Fallback: just fill the space
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (controller.value.isPlaying) {
              controller.pause();
            } else {
              controller.play();
            }
          },
          onDoubleTap: _handleDoubleTapLike,
          child: SizedBox.expand(child: VideoPlayer(controller)),
        );
      },
    );
  }

  /// Build media carousel for posts with multiple images/videos
  Widget _buildMediaCarousel() {
    // For template posts with multiple images and an applied effect, use an
    // auto-advancing slideshow instead of a swipeable carousel.
    if (_isTemplateImagePost) {
      return _buildTemplateFadeInCarousel();
    }

    final mediaItems = widget.data.mediaItems;
    final currentMedia =
        mediaItems.isNotEmpty && _currentMediaIndex < mediaItems.length
        ? mediaItems[_currentMediaIndex]
        : null;

    return Stack(
      children: [
        // PageView for sliding media (horizontal) - use NeverScrollableScrollPhysics
        // when only 1 item so vertical scroll passes through to parent reel PageView
        PageView.builder(
          controller: _mediaPageController,
          physics: mediaItems.length <= 1
              ? const NeverScrollableScrollPhysics()
              : const PageScrollPhysics(),
          itemCount: mediaItems.length,
          onPageChanged: _onMediaPageChanged,
          itemBuilder: (context, index) {
            final media = mediaItems[index];
            return SizedBox.expand(
              child: media.isVideo
                  ? _buildCarouselVideoWidget(index, media.url)
                  : _buildImageWidget(
                      media.url,
                      useAdaptiveFit: widget.data.isImagePost,
                      isTextPost: widget.data.isTextPost,
                      fit: widget.data.isTextPost ? BoxFit.fill : BoxFit.cover,
                    ),
            );
          },
        ),
        // Media counter (e.g., "1/3") with video indicator
        Positioned(
          top: 16.h,
          right: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentMedia?.isVideo == true) ...[
                  Icon(Icons.videocam, size: 14.sp, color: Colors.white),
                  SizedBox(width: 4.w),
                ],
                Text(
                  '${_currentMediaIndex + 1}/${mediaItems.length}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Progress bar for video
        if (currentMedia?.isVideo == true)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final progressWidth =
                    constraints.maxWidth * _videoProgressNotifier.value;
                return Container(
                  height: 3.h,
                  width: double.infinity,
                  color: Colors.white.withValues(alpha: 0.3),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 3.h,
                    width: progressWidth,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// Slideshow for template image posts.
  /// All effects show each photo for 2 seconds, but use different transitions
  /// based on [effectName] to make them visually distinct.
  Widget _buildTemplateFadeInCarousel() {
    final images = widget.data.imageAssets;
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    final index = _currentMediaIndex.clamp(0, images.length - 1);
    final imageUrl = images[index];

    final effect = (widget.data.effectName ?? '').toLowerCase();
    final bool isFadeEffect = effect.contains('fade');
    final bool isSoftZoomEffect =
        effect.contains('soft') || effect.contains('zoom');
    final bool isFastCutEffect = effect.contains('fast');
    final bool isBurstEffect = effect.contains('burst');
    final bool isEpicEffect = effect.contains('epic');

    final baseImage = _buildImageWidget(
      imageUrl,
      useAdaptiveFit: widget.data.isImagePost,
      isTextPost: widget.data.isTextPost,
      fit: widget.data.isTextPost ? BoxFit.fill : BoxFit.cover,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: Builder(
            builder: (context) {
              // 1) Fade-style effects: classic cross-fade between images.
              if (isFadeEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  switchInCurve: Curves.easeIn,
                  switchOutCurve: Curves.easeOut,
                  child: KeyedSubtree(
                    key: ValueKey<String>('fade_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 2) Soft Zoom: gentle zoom in over the 2-second display time.
              if (isSoftZoomEffect) {
                return TweenAnimationBuilder<double>(
                  key: ValueKey<String>('softzoom_$imageUrl'),
                  tween: Tween<double>(begin: 0.9, end: 1.1),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeInOut,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: baseImage,
                );
              }

              // 3) Fast Cut: quick horizontal slide-in to feel snappy.
              if (isFastCutEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  transitionBuilder: (child, animation) {
                    final offsetAnimation =
                        Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        );
                    return SlideTransition(
                      position: offsetAnimation,
                      child: child,
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<String>('fast_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 4) Burst Flash: small pop + brief white flash overlay.
              if (isBurstEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, animation) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    );
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.85,
                            end: 1.0,
                          ).animate(curved),
                          child: child,
                        ),
                        FadeTransition(
                          opacity: Tween<double>(
                            begin: 0.4,
                            end: 0.0,
                          ).animate(curved),
                          child: Container(color: Colors.white),
                        ),
                      ],
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<String>('burst_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 5) Epic Cuts: slight rotation + scale for a cinematic feel.
              if (isEpicEffect) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  transitionBuilder: (child, animation) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOut,
                    );
                    return RotationTransition(
                      turns: Tween<double>(
                        begin: -0.02,
                        end: 0.0,
                      ).animate(curved),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.9,
                          end: 1.0,
                        ).animate(curved),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<String>('epic_$imageUrl'),
                    child: baseImage,
                  ),
                );
              }

              // 6) Default: simple hard cut between images.
              return KeyedSubtree(
                key: ValueKey<String>('cut_$imageUrl'),
                child: baseImage,
              );
            },
          ),
        ),
        Positioned(
          top: 16.h,
          right: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '${index + 1}/${images.length}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasStories = widget.stories != null && widget.stories!.isNotEmpty;
    final double storiesBandHeight = hasStories ? 100.h : 0;
    final creatorName =
        widget.localizations.translate(widget.data.creatorNameKey) ??
        widget.data.creatorNameKey;
    final creatorSubtitle =
        widget.localizations.translate(widget.data.creatorSubtitleKey) ??
        widget.data.creatorSubtitleKey;
    final overlayWord =
        widget.localizations.translate(widget.data.overlayWordKey) ??
        widget.data.overlayWordKey;
    final productLabel =
        widget.localizations.translate(widget.data.productLabelKey) ??
        widget.data.productLabelKey;
    final songLabel =
        widget.localizations.translate(widget.data.songLabelKey) ??
        widget.data.songLabelKey;

    final socialReelProvider = context.watch<SocialReelProvider>();
    final isClearDisplay = socialReelProvider.isClearDisplayMode;
    final captionsTranslationEnabled =
        socialReelProvider.isReelCaptionsTranslationEnabled;

    String localizeReelLine(String raw) {
      if (raw.trim().isEmpty) return '';
      return widget.localizations.translate(raw) ?? raw.trim();
    }

    final reelTitleResolved = localizeReelLine(widget.data.titleKey);
    final caption = localizeReelLine(widget.data.captionKey);
    final hashtags = localizeReelLine(widget.data.hashtagKey);
    final businessTagsLine = formatBusinessTagsLine(
      widget.data.businessTagNames,
    );

    /// Bottom-left title/caption/business-tags block: only visible when toggle is ON.
    final reelTitleShown = captionsTranslationEnabled ? reelTitleResolved : '';
    final captionShown = captionsTranslationEnabled ? caption : '';
    final businessTagsShown = captionsTranslationEnabled
        ? businessTagsLine
        : '';

    // Determine if this post belongs to the current user
    final profileProvider = context.read<ProfileProvider>();
    final reelProvider = context.watch<SocialReelProvider>();
    final friendProvider = context.watch<FriendRequestProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final bool isOwnPost =
        currentUserId != null &&
        widget.data.creatorId != null &&
        widget.data.creatorId == currentUserId;

    final creatorId = widget.data.creatorId ?? '';
    final reelFollowedFromProvider =
        creatorId.isNotEmpty &&
        reelProvider.reels.any(
          (r) =>
              r.createdBy?.toString() == creatorId && r.isFollowedByMe == true,
        );
    final isCreatorFollowed =
        creatorId.isNotEmpty &&
        (widget.data.isFollowedByMe == true ||
            reelProvider.isCreatorFollowed(creatorId) ||
            reelFollowedFromProvider ||
            friendProvider.friends.any(
              (f) =>
                  f.userId.toString() == creatorId ||
                  f.userMongoId == creatorId,
            ));

    final hashtagsShown = captionsTranslationEnabled ? hashtags : '';

    final hasCaptionOrTitle =
        reelTitleShown.trim().isNotEmpty ||
        captionShown.trim().isNotEmpty ||
        hashtagsShown.trim().isNotEmpty ||
        businessTagsShown.trim().isNotEmpty;
    // final creatorChipBottom = hasCaptionOrTitle ? 120.h : 80.h;
    final creatorChipBottom = hasCaptionOrTitle ? 0.h : 0.h;

    final bool isQuickVote =
        (widget.data.challengeType?.toLowerCase() == 'quickvote');

    final bool isVsChallenge =
        (widget.data.challengeType?.toLowerCase() == 'vschallenge');
    final bool isRating =
        (widget.data.challengeType?.toLowerCase() == 'rating');
    final bool isOpinion =
        (widget.data.challengeType?.toLowerCase() == 'opinion');
    final bool isLocal = (widget.data.challengeType?.toLowerCase() == 'local');
    final bool isBusiness =
        (widget.data.challengeType?.toLowerCase() == 'business');

    return Padding(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.zero,
        child: Stack(
          children: [
            Positioned(
              top: isClearDisplay ? 0 : storiesBandHeight,
              left: 0,
              right: 0,
              bottom: creatorChipBottom,
              child: ClipRect(child: _buildContentWidget()),
            ),

            if (widget.data.isPendingUpload)
              Positioned(
                top: (isClearDisplay ? 0 : storiesBandHeight) + 12.h,
                left: 12.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 14.w,
                        height: 14.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Posting...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Clear display: only mobile icon to restore overlays
            if (isClearDisplay)
              Positioned(
                left: 0,
                right: 0,
                bottom: 48.h,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      context.read<SocialReelProvider>().setClearDisplayMode(
                        false,
                      );
                    },
                    child: Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.6),
                          width: 2,
                        ),
                        color: Colors.black.withOpacity(0.3),
                      ),
                      padding: EdgeInsets.all(12.w),
                      child: Image.asset(
                        'assets/icons/social/fa7-solid_mobile.webp',
                        fit: BoxFit.contain,
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.phone_android,
                          color: Colors.white,
                          size: 28.w,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Location chip - top left (opens Google Maps on tap)
            if (!isClearDisplay && widget.data.hasLocation)
              Positioned(
                top: storiesBandHeight + 16.h,
                left: 16.w,
                child: _LocationChip(
                  label: widget.data.locationAddress!,
                  lat: widget.data.locationLat!,
                  lng: widget.data.locationLng!,
                ),
              ),

            // Emotion tag chip (if post is emotion type and has emotionTag)
            if (!isClearDisplay &&
                widget.data.isEmotion &&
                widget.data.emotionTag != null &&
                widget.data.emotionTag!.isNotEmpty)
              Positioned(
                left: 16.w,
                bottom: widget.isFirstPost ? 100.h : 170.h,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0xFFFF467E).withOpacity(0.8),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Feeling ${widget.data.emotionTag!.length > 1 ? widget.data.emotionTag![0].toUpperCase() + widget.data.emotionTag!.substring(1) : widget.data.emotionTag!.toUpperCase()} ${widget.data.emotionEmoji ?? emotionTagToEmoji[widget.data.emotionTag] ?? ''}'
                        .trim(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            // Vote Overlay (if post is a vote post)
            if (!isClearDisplay && widget.data.isVote)
              Positioned(
                left: 40.w,
                bottom: widget.isFirstPost ? 150.h : 260.h,
                child: SocialVoteOverlay(
                  realPostId: widget.data.reelId ?? 0,
                  // Show the reel title as the vote question; fall back to caption/description if empty
                  question: reelTitleResolved.trim().isNotEmpty
                      ? reelTitleResolved
                      : caption,
                  options: widget.data.voteOptions ?? [],
                  voteCount:
                      widget.data.totalVote ?? widget.data.voteCount ?? 0,
                  votedByMe: widget.data.votedByMe ?? false,
                  voteExpiry: widget.data.voteExpiry,
                  myVote: widget.data.myVote,
                  voteSummary: widget.data.voteSummary,
                ),
              ),

            // -------------------- QUICK VOTE --------------------
            if (!isClearDisplay && isQuickVote)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: QuickVoteOverlay(
                  reel: widget.data,
                  onVoteTap: _openQuickVoteSheet,
                ),
              ),
            // -------------------- Vs Challenge --------------------
            if (!isClearDisplay && isVsChallenge)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: VsChallengeOverlay(
                  reel: widget.data,
                  onVoteTap: () {
                    showVsBottomSheet(context, widget.data);
                  },
                ),
              ),

            // -------------------- Rating --------------------
            if (!isClearDisplay && isRating)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 100.h,
                child: RatingOverlay(
                  reel: widget.data,
                  onStarTap: (rating) async {
                    await _submitRating(rating);
                  },
                ),
              ),

            // -------------------- Opinion --------------------
            if (!isClearDisplay && isOpinion)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 100.h,
                child: OpinionOverlay(
                  reel: widget.data,
                  onReplyTap: () {
                    _showReplyOptions();
                  },
                ),
              ),

            // -------------------- Local --------------------
            if (!isClearDisplay && isLocal)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: LocalChallengeOverlay(
                  data: widget.data,
                  // onReplyTap: () {
                  //   _showReplyOptions();
                  // },
                ),
              ),
            // -------------------- Business --------------------
            if (!isClearDisplay && isBusiness)
              Positioned(
                left: 18.w,
                right: 82.w,
                bottom: 105.h,
                child: BusinessChallengeOverlay(data: widget.data),
              ),

            if (!isClearDisplay && hasStories)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: storiesBandHeight,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.85),
                        Colors.black.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),

            if (!isClearDisplay && hasStories)
              Positioned(
                top: 24.h,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: _StoriesBar(
                    stories: widget.stories!,
                    allUserStories: widget.allUserStories ?? [],
                  ),
                ),
              ),
            // Black bar at bottom (above bottom nav) with profile chip + text
            if (!isClearDisplay)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Container(
                  padding: EdgeInsets.fromLTRB(12.w, 8.h, 85.w, 12.h),

                  ///Black background
                  // decoration: BoxDecoration(
                  //   color: Colors.black.withOpacity(0.75),
                  // ),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child:
                        (captionShown.trim().isNotEmpty ||
                            reelTitleShown.trim().isNotEmpty ||
                            hashtagsShown.trim().isNotEmpty ||
                            businessTagsShown.trim().isNotEmpty)
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CreatorChip(
                                avatarAsset: widget.data.creatorAvatar,
                                creatorName: creatorName,
                                creatorSubtitle: creatorSubtitle,
                                followLabel:
                                    widget.localizations.translate(
                                      'dashboardFollow',
                                    ) ??
                                    'Follow',
                                creatorId: widget.data.creatorId,
                                creatorMongoId: widget.data.creatorMongoId,
                                createdAt: widget.data.createdAt,
                                initialFollowed: isCreatorFollowed,
                                reelId: widget.data.reelId,
                                isCompact: true,
                                onTap: () {
                                  widget.isVideoPlayingNotifier.value = false;
                                  widget.currentVideoIndexNotifier.value = -1;
                                  unawaited(
                                    GlobalFeedPlayback.suspendHomeFeed(),
                                  );
                                  context.push(
                                    AppRoutes.socialUserProfile,
                                    extra: {
                                      'userId': widget.data.creatorId ?? '',
                                      'creatorId': widget.data.creatorId,
                                      'userName': creatorName,
                                      'userAvatar': widget.data.creatorAvatar,
                                      'userBio': creatorSubtitle,
                                      'isFollowed': isCreatorFollowed,
                                      'isOwnProfile': isOwnPost,
                                    },
                                  );
                                },
                              ),
                              SizedBox(height: 6.h),
                              Builder(
                                builder: (context) {
                                  final titleText = reelTitleShown;
                                  final captionText = captionShown;
                                  final businessTagsText = businessTagsShown;
                                  final hashtagsText = hashtagsShown;
                                  final textStyle = AppTypography.bodyMedium
                                      .copyWith(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        height: 1.4,
                                      );
                                  final titleStyle = AppTypography.bodyMedium
                                      .copyWith(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      );
                                  final maxWidth = 1.sw - 16.w - 85.w - 24.w;
                                  final titleOverflows =
                                      reelTitleShown.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          titleText,
                                          titleStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final captionOverflows =
                                      captionText.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          captionText,
                                          textStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final businessTagsOverflows =
                                      businessTagsText.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          businessTagsText,
                                          textStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final hashtagsOverflows =
                                      hashtagsText.trim().isNotEmpty
                                      ? _doesTextOverflow(
                                          context,
                                          hashtagsText,
                                          textStyle,
                                          maxWidth,
                                          1,
                                        )
                                      : false;
                                  final hasOverflow =
                                      titleOverflows ||
                                      captionOverflows ||
                                      businessTagsOverflows ||
                                      hashtagsOverflows;

                                  // return GestureDetector(
                                  //   onTap: hasOverflow
                                  //       ? () {
                                  //           setState(() =>
                                  //               _isCaptionExpanded =
                                  //                   !_isCaptionExpanded);
                                  //         }
                                  //       : null,
                                  //   // child: Column(
                                  //   //   mainAxisSize: MainAxisSize.min,
                                  //   //   crossAxisAlignment: CrossAxisAlignment.start,
                                  //   //   children: [
                                  //   //     if (widget.data.titleKey.trim().isNotEmpty)
                                  //   //       Text(
                                  //   //         titleText,
                                  //   //         style: AppTypography.bodyMedium
                                  //   //             .copyWith(
                                  //   //           fontSize: 13.sp,
                                  //   //           color: Colors.white,
                                  //   //           fontWeight: FontWeight.w600,
                                  //   //           height: 1.4,
                                  //   //         ),
                                  //   //         maxLines:
                                  //   //             _isCaptionExpanded ? null : 1,
                                  //   //         overflow: _isCaptionExpanded
                                  //   //             ? null
                                  //   //             : TextOverflow.ellipsis,
                                  //   //       ),
                                  //   //     if (widget.data.titleKey.trim().isNotEmpty &&
                                  //   //         caption.trim().isNotEmpty)
                                  //   //       SizedBox(height: 4.h),
                                  //   //     if (caption.trim().isNotEmpty)
                                  //   //       Text(
                                  //   //         caption,
                                  //   //         style: AppTypography.bodyMedium
                                  //   //             .copyWith(
                                  //   //           fontSize: 13.sp,
                                  //   //           color: Colors.white,
                                  //   //           height: 1.4,
                                  //   //         ),
                                  //   //         maxLines:
                                  //   //             _isCaptionExpanded ? null : 1,
                                  //   //         overflow: _isCaptionExpanded
                                  //   //             ? null
                                  //   //             : TextOverflow.ellipsis,
                                  //   //       ),
                                  //   //     if (hasOverflow && !_isCaptionExpanded)
                                  //   //       Padding(
                                  //   //         padding: EdgeInsets.only(top: 4.h),
                                  //   //         child: Text(
                                  //   //           widget.localizations.translate(
                                  //   //                 'dashboardShowMore',
                                  //   //               ) ??
                                  //   //               'show more',
                                  //   //           style: AppTypography.bodySmall
                                  //   //               .copyWith(
                                  //   //             fontSize: 12.sp,
                                  //   //             color: Colors.white
                                  //   //                 .withOpacity(0.9),
                                  //   //             fontWeight: FontWeight.w500,
                                  //   //           ),
                                  //   //         ),
                                  //   //       ),
                                  //   //   ],
                                  //   // ),
                                  //   child: Column(
                                  //     mainAxisSize: MainAxisSize.min,
                                  //     crossAxisAlignment: CrossAxisAlignment.start,
                                  //     children: [
                                  //       /// TITLE
                                  //       if (widget.data.titleKey.trim().isNotEmpty)
                                  //         _buildExpandableText(
                                  //           text: titleText,
                                  //           isExpanded: _isTitleExpanded,
                                  //           onToggle: () {
                                  //             setState(() {
                                  //               _isTitleExpanded = !_isTitleExpanded;
                                  //             });
                                  //           },
                                  //           style: titleStyle,
                                  //         ),
                                  //
                                  //       if (widget.data.titleKey.trim().isNotEmpty &&
                                  //           caption.trim().isNotEmpty)
                                  //         SizedBox(height: 4.h),
                                  //
                                  //       /// CAPTION
                                  //       if (caption.trim().isNotEmpty)
                                  //         _buildExpandableText(
                                  //           text: caption,
                                  //           isExpanded: _isCaptionExpanded,
                                  //           onToggle: () {
                                  //             setState(() {
                                  //               _isCaptionExpanded = !_isCaptionExpanded;
                                  //             });
                                  //           },
                                  //           style: textStyle,
                                  //         ),
                                  //     ],
                                  //   ),
                                  // );
                                  return GestureDetector(
                                    onTap: hasOverflow
                                        ? () {
                                            setState(
                                              () => _isExpanded = !_isExpanded,
                                            );
                                          }
                                        : null,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        /// COMBINED TEXT
                                        _buildExpandableText(
                                          title: titleText,
                                          caption: captionText,
                                          businessTags: businessTagsText,
                                          hashtags: hashtagsText,
                                          isExpanded: _isExpanded,
                                          styleTitle: titleStyle,
                                          styleCaption: textStyle,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        : _CreatorChip(
                            avatarAsset: widget.data.creatorAvatar,
                            creatorName: creatorName,
                            creatorSubtitle: creatorSubtitle,
                            followLabel:
                                widget.localizations.translate(
                                  'dashboardFollow',
                                ) ??
                                'Follow',
                            creatorId: widget.data.creatorId,
                            creatorMongoId: widget.data.creatorMongoId,
                            createdAt: widget.data.createdAt,
                            initialFollowed: isCreatorFollowed,
                            reelId: widget.data.reelId,
                            isCompact: true,
                            onTap: () {
                              widget.isVideoPlayingNotifier.value = false;
                              widget.currentVideoIndexNotifier.value = -1;
                              unawaited(GlobalFeedPlayback.suspendHomeFeed());
                              context.push(
                                AppRoutes.socialUserProfile,
                                extra: {
                                  'userId': widget.data.creatorId ?? '',
                                  'creatorId': widget.data.creatorId,
                                  'userName': creatorName,
                                  'userAvatar': widget.data.creatorAvatar,
                                  'userBio': creatorSubtitle,
                                  'isFollowed': isCreatorFollowed,
                                  'isOwnProfile': isOwnPost,
                                },
                              );
                            },
                          ),
                  ),
                ),
              ),
            // Backdrop to close emoji picker when tapping outside
            if (!isClearDisplay && _isEmojiPickerOpen)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isEmojiPickerOpen = false;
                    });
                  },
                  behavior: HitTestBehavior.translucent,
                  child: Container(color: Colors.transparent),
                ),
              ),

            // Positioned(
            //   left: 24.w,
            //   bottom: 150.h,
            //   child: GestureDetector(
            //     onTap: () {
            //       ProductDetailBottomSheet.show(
            //         context,
            //         productImage: widget.data.imageAsset,
            //       );
            //     },
            //     child: _HighlightBadge(label: productLabel),
            //   ),
            // ),
            // Positioned(
            //   left: 24.w,
            //   bottom: 100.h,
            // Mute/Unmute button - only show when viewing a video, positioned just above creator chip
            // Creator chip bar: compact ~76-80.h, expanded ~126-140.h. Mute sits 12-16.h above.

            // if (_shouldShowMuteButton())
            //   Positioned(
            //     left: 16.w,
            //     bottom: (caption.trim().isEmpty)
            //         ? 92.h  // Just above compact creator chip (~76-80.h)
            //         : 142.h, // Just above expanded creator chip (~126-132.h)
            //     child: GestureDetector(
            //       onTap: _toggleSound,
            //       behavior: HitTestBehavior.opaque,
            //       child: Container(
            //         width: 36.w,
            //         height: 36.w,
            //         decoration: BoxDecoration(
            //           color: Colors.black.withOpacity(0.4),
            //           shape: BoxShape.circle,
            //         ),
            //         child: Icon(
            //           _isSoundEnabled ? Icons.volume_up : Icons.volume_off,
            //           color: Colors.white,
            //           size: 18.w,
            //         ),
            //       ),
            //     ),
            //   ),
            // Seek bar and time labels - video posts only
            if (!isClearDisplay && widget.data.isVideo) ...[
              _buildSeekBar(),
              _buildTimeLabels(),
            ],
            // Centered play icon - video and audio posts (same pause/feed state as video)
            if (!isClearDisplay && (widget.data.isVideo || _showAudioPostUi))
              ValueListenableBuilder(
                valueListenable: widget.isVideoPlayingNotifier,
                builder: (_, __, ___) {
                  return ValueListenableBuilder(
                    valueListenable: widget.currentVideoIndexNotifier,
                    builder: (_, __, ___) {
                      final isCurrent =
                          widget.currentVideoIndexNotifier.value ==
                          widget.cardIndex;
                      final showIcon =
                          !widget.isVideoPlayingNotifier.value || !isCurrent;

                      return IgnorePointer(
                        ignoring: true,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: showIcon ? 1 : 0,
                          child: Center(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(14),
                              child: const Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 45,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

            // Emoji Picker Bottom Sheet
            if (!isClearDisplay && _isEmojiPickerOpen)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: EmojiPickerWidget(
                  onEmojiSelected: (emoji) {
                    setState(() {
                      _isEmojiPickerOpen = false;
                      _showHeartAnimation = true;
                    });
                  },
                  onSoundToggle: () {
                    _toggleSound();
                  },
                  isSoundEnabled: _isSoundEnabled,
                ),
              ),
            // Heart Animation Overlay
            if (!isClearDisplay && _showHeartAnimation)
              Positioned.fill(
                child: HeartAnimationWidget(
                  onComplete: () {
                    setState(() {
                      _showHeartAnimation = false;
                    });
                  },
                ),
              ),
            // Double-tap heart overlay (large 120.w heart, fade in 200ms, fade out 400ms)
            if (!isClearDisplay && _showDoubleTapHeartOverlay)
              Positioned.fill(
                child: _DoubleTapHeartOverlay(
                  onComplete: () {
                    setState(() {
                      _showDoubleTapHeartOverlay = false;
                    });
                  },
                ),
              ),
            // Action rail (like, comment, share, etc.) - stick to bottom, compact
            if (!isClearDisplay)
              Positioned(
                right: 12.w,
                bottom: 20.h,
                child: _ActionRail(
                  data: widget.data,
                  numberFormat: widget.numberFormat,
                  musicRotation: _musicRotationController,
                  isLiked: _isLiked,
                  currentLikes: _currentLikes,
                  currentComments: _currentComments,
                  currentShares: _currentShares,
                  currentSaves: _currentSaves,
                  currentRemix: _currentRemix,
                  isSaved: _isSaved,
                  isReposted: _isReposted, // ✅ IMPORTANT
                  onRemakeTap: () {
                    setState(() {
                      _isEmojiPickerOpen = false;
                    });
                    context.push(
                      AppRoutes.socialRemakeStyle,
                      extra: <String, dynamic>{
                        'reelId': widget.data.reelId,
                        'videoUrl': widget.data.videoUrl,
                        'imageAsset': widget.data.imageAsset,
                        'creatorId': widget.data.creatorId,
                      },
                    );
                  },
                  onLikeTap: _handleLikeTap,
                  onSaveTap: () async {
                    if (widget.data.reelId == null) {
                      return;
                    }

                    final reelProvider = Provider.of<SocialReelProvider>(
                      context,
                      listen: false,
                    );

                    final previousSaves = _currentSaves ?? widget.data.saves;
                    final wasSaved = _isSaved;

                    setState(() {
                      _isSaved = !wasSaved;
                      final current = _currentSaves ?? widget.data.saves;
                      final newCount = _isSaved ? current + 1 : current - 1;
                      _currentSaves = newCount < 0 ? 0 : newCount;
                    });
                    _notifyEngagementChanged();

                    final success = await reelProvider.saveOrUnsaveUserPost(
                      realPostId: widget.data.reelId!,
                    );

                    if (success && mounted) {
                      final profileProvider = Provider.of<ProfileProvider>(
                        context,
                        listen: false,
                      );
                      final currentUserId = profileProvider.userProfile?.userId;
                      reelProvider.updateReelSaveStatus(
                        widget.data.reelId!,
                        _isSaved,
                        currentUserId: currentUserId,
                      );
                    } else if (!success && mounted) {
                      setState(() {
                        _isSaved = wasSaved;
                        _currentSaves = previousSaves;
                      });
                      _notifyEngagementChanged();
                    }
                  },
                  onShareTap: () async {
                    final shouldResume = _shouldResumeAfterOverlay;
                    final title = reelTitleResolved.trim();
                    final String shareText;
                    if (widget.data.reelId != null) {
                      shareText = AppConstants.buildReelShareText(
                        widget.data.reelId!,
                        title: title.isNotEmpty ? title : null,
                      );
                    } else if (widget.data.imageAssets.isNotEmpty) {
                      shareText = widget.data.imageAssets.first;
                    } else if (widget.data.videoUrl != null &&
                        widget.data.videoUrl!.isNotEmpty) {
                      shareText = widget.data.videoUrl!.first;
                    } else {
                      shareText = 'Check out this reel';
                    }
                    await ShareReelBottomSheet.show(
                      context,
                      shareText: shareText,
                      realPostId: widget.data.reelId,
                      thumbnailUrl: widget.data.imageAsset.isNotEmpty
                          ? widget.data.imageAsset
                          : null,
                      title: title.isNotEmpty ? title : 'Social Post',
                    );
                    await _resumePlaybackAfterOverlay(shouldResume);
                  },
                  onCommentTap: () async {
                    final shouldResume = _shouldResumeAfterOverlay;
                    final resumeAfterComments =
                        await showModalBottomSheet<bool>(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(36.r),
                            ),
                          ),
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (bottomSheetContext) =>
                              SocialCommentsBottomSheet(
                                realPostId: widget.data.reelId,
                                onCommentAdded: () {
                                  if (!mounted) return;
                                  setState(() {
                                    _currentComments =
                                        (_currentComments ??
                                            widget.data.comments) +
                                        1;
                                  });
                                  _notifyEngagementChanged();
                                  final reelId = widget.data.reelId;
                                  if (reelId != null) {
                                    context
                                        .read<SocialReelProvider>()
                                        .incrementReelCommentCount(reelId);
                                  }
                                },
                              ),
                        );
                    if (resumeAfterComments != false) {
                      await _resumePlaybackAfterOverlay(shouldResume);
                    }
                  },
                  onMoreTap: _showMoreOptionsSheet,
                  onMusicTap:
                      ((widget.data.trackId != null &&
                              widget.data.trackId!.isNotEmpty) ||
                          songLabel.trim().isNotEmpty)
                      ? () {
                          GlobalAudioController.stopAll();

                          final song = Song(
                            title: songLabel,
                            albumArtPath: widget.data.songImage ?? '',
                            albumArtOverlayPath: '',
                            albumArtUrl: widget.data.songImage,
                            trackId: widget.data.trackId,
                            streamUrl: widget.data.trackId != null
                                ? AudiusService.instance.getStreamUrl(
                                    widget.data.trackId!,
                                  )
                                : null,
                          );
                          context.push(
                            AppRoutes.socialCreate,
                            extra: {'selectedSong': song},
                          );
                        }
                      : null,
                  // onRemixTap: () async {
                  //   if (widget.data.reelId != null) {
                  //     final profileProvider = context.read<ProfileProvider>();
                  //     final currentUserId = profileProvider.userProfile?.userId
                  //         .toString();
                  //     if (currentUserId != null &&
                  //         widget.data.creatorId != null &&
                  //         widget.data.creatorId == currentUserId) {
                  //       return;
                  //     }
                  //     final reelProvider = Provider.of<SocialReelProvider>(
                  //       context,
                  //       listen: false,
                  //     );
                  //     Reel? originalReel;
                  //     try {
                  //       originalReel = reelProvider.reels.firstWhere(
                  //         (reel) => reel.realPostId == widget.data.reelId,
                  //       );
                  //     } catch (e) {
                  //       if (mounted) {
                  //         AppSnackbar.showError(
                  //           widget.localizations.translate(
                  //                 'dashboardReelNotFound',
                  //               ) ??
                  //               'Reel not found',
                  //           context: context,
                  //         );
                  //       }
                  //       return;
                  //     }
                  //     await reelProvider.createReShareReel(
                  //       sharePostId: originalReel.id,
                  //       title: originalReel.title,
                  //       description: originalReel.description,
                  //       image:
                  //           const [], // Reshare: no extra thumbnail, only video and text
                  //       emoji: originalReel.emoji,
                  //       videoUrl: originalReel.videoUrl.isNotEmpty
                  //           ? originalReel.videoUrl
                  //           : [],
                  //       coverImage: '', // Reshare: no cover/thumbnail
                  //       status: originalReel.status,
                  //       reelType: originalReel.reelType,
                  //       shoppingDealsItemId: null,
                  //       trackId: originalReel.trackId,
                  //       tagged: null,
                  //       songs: originalReel.songs,
                  //       hashtag: originalReel.hashtag,
                  //       caption: originalReel.caption,
                  //     );
                  //   }
                  // },
                  onRemixTap: () async {
                    if (_isReposted) return; // ✅ already reposted

                    if (widget.data.reelId != null) {
                      final profileProvider = context.read<ProfileProvider>();
                      final currentUserId = profileProvider.userProfile?.userId
                          .toString();

                      if (currentUserId != null &&
                          widget.data.creatorId != null &&
                          widget.data.creatorId == currentUserId) {
                        return;
                      }

                      final reelProvider = Provider.of<SocialReelProvider>(
                        context,
                        listen: false,
                      );

                      Reel? originalReel;

                      try {
                        originalReel = reelProvider.reels.firstWhere(
                          (reel) => reel.realPostId == widget.data.reelId,
                        );
                      } catch (e) {
                        return; // ❌ no toast (as per requirement)
                      }

                      final previousRemix = _currentRemix ?? widget.data.remix;

                      // ✅ 1. Instant UI update (icon + count)
                      setState(() {
                        _isReposted = true;
                        _currentRemix = previousRemix + 1;
                        _showRepostOverlay = true;
                      });

                      Future.delayed(const Duration(seconds: 1), () {
                        if (mounted) {
                          setState(() {
                            _showRepostOverlay = false;
                          });
                        }
                      });

                      try {
                        // ✅ Background API call (no UI block)
                        await reelProvider.createReShareReel(
                          sharePostId: originalReel.id,
                          title: originalReel.title,
                          description: originalReel.description,
                          image: const [],
                          emoji: originalReel.emoji,
                          videoUrl: originalReel.videoUrl.isNotEmpty
                              ? originalReel.videoUrl
                              : [],
                          coverImage: '',
                          status: originalReel.status,
                          reelType: originalReel.reelType,
                          shoppingDealsItemId: null,
                          trackId: originalReel.trackId,
                          tagged: null,
                          songs: originalReel.songs,
                          hashtag: originalReel.hashtag,
                          caption: originalReel.caption,
                        );
                      } catch (_) {
                        if (!mounted) return;
                        setState(() {
                          _isReposted = false;
                          _currentRemix = previousRemix;
                        });
                      }
                    }
                  },
                ),
              ),
            if (_showRepostOverlay)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _showRepostOverlay ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.repeat,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "Reposted",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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

  Widget _buildExpandableText({
    required String title,
    required String caption,
    required String businessTags,
    required String hashtags,
    required bool isExpanded,
    required TextStyle styleTitle,
    required TextStyle styleCaption,
  }) {
    const int maxChars = 25;

    final bool hasTitle = title.trim().isNotEmpty;
    final bool hasCaption = caption.trim().isNotEmpty;
    final bool hasBusinessTags = businessTags.trim().isNotEmpty;
    final bool hasHashtags = hashtags.trim().isNotEmpty;

    if (!hasTitle && !hasCaption && !hasBusinessTags && !hasHashtags) {
      return const SizedBox();
    }

    final bodyParts = <String>[
      if (hasCaption) caption.trim(),
      if (hasBusinessTags) businessTags.trim(),
      if (hasHashtags) hashtags.trim(),
    ];
    final String fullText = [
      if (hasTitle) title.trim(),
      ...bodyParts,
    ].join('\n');

    final bool isLong = fullText.length > maxChars;

    final String collapsedTitle = hasTitle
        ? (title.length > maxChars ? title.substring(0, maxChars) : title)
        : '';

    String expandedBody = '';
    if (hasCaption) {
      expandedBody += '${caption.trim()}${bodyParts.length > 1 ? '\n' : ''}';
    }
    if (hasBusinessTags) {
      expandedBody += '${businessTags.trim()}${hasHashtags ? '\n' : ''}';
    }
    if (hasHashtags) {
      expandedBody += hashtags.trim();
    }

    final bool showBusinessTagsCollapsed = hasBusinessTags && !isExpanded;
    final bool showHashtagsCollapsed =
        hasHashtags && !isExpanded && !hasCaption;

    return RichText(
      text: TextSpan(
        children: [
          if (hasTitle)
            TextSpan(
              text: isExpanded || !isLong
                  ? '${title.trim()}${bodyParts.isNotEmpty ? '\n' : ''}'
                  : collapsedTitle,
              style: styleTitle,
            ),
          if (isExpanded && expandedBody.isNotEmpty)
            TextSpan(text: expandedBody, style: styleCaption),
          if (showBusinessTagsCollapsed)
            TextSpan(
              text:
                  '${hasTitle && !isExpanded ? '\n' : ''}'
                  '${businessTags.trim()}'
                  '${showHashtagsCollapsed ? '\n' : ''}',
              style: styleCaption,
            ),
          if (showHashtagsCollapsed)
            TextSpan(text: hashtags.trim(), style: styleCaption),
          if (isLong && !isExpanded) const TextSpan(text: '... '),
          if (isLong)
            TextSpan(
              text: isExpanded ? 'Show less' : 'See more',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}

/// Floating mini-player for Picture-in-Picture reels.
/// Supports video, image, and slideshow (shows first image for slideshow).
class _PictureInPictureReelPlayer extends StatefulWidget {
  const _PictureInPictureReelPlayer({
    required this.reel,
    required this.onClose,
  });

  final Reel reel;
  final VoidCallback onClose;

  @override
  State<_PictureInPictureReelPlayer> createState() =>
      _PictureInPictureReelPlayerState();
}

class _PictureInPictureReelPlayerState
    extends State<_PictureInPictureReelPlayer>
    with WidgetsBindingObserver, RouteAware {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;
  bool _isVideo = false;
  bool _isRouteVisible = true;
  bool _isAppActive = true;
  bool _wasPlayingBeforeRouteChange = false;
  PageRoute<dynamic>? _subscribedRoute;

  /// Image URL for image/slideshow posts (first image or coverImage)
  String? get _imageUrl {
    final reel = widget.reel;
    if (reel.image.isNotEmpty) return reel.image.first;
    if (reel.coverImage.isNotEmpty) return reel.coverImage;
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initMedia();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        appRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() {
    _isRouteVisible = false;
    _wasPlayingBeforeRouteChange = _controller?.value.isPlaying ?? false;
    _controller?.pause();
  }

  @override
  void didPopNext() {
    _isRouteVisible = true;
    if (_isAppActive && _wasPlayingBeforeRouteChange) {
      _controller?.play();
    }
    _wasPlayingBeforeRouteChange = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
    if (!_isAppActive) {
      _controller?.pause();
    } else if (_isRouteVisible && _isVideoInitialized) {
      _controller?.play();
    }
  }

  Future<void> _initMedia() async {
    final reel = widget.reel;
    if (reel.videoUrl.isNotEmpty) {
      _isVideo = true;
      await _initVideoController();
    }
    // For image/slideshow, no async init needed - _imageUrl is used directly
  }

  Future<void> _initVideoController() async {
    final urls = widget.reel.videoUrl;
    if (urls.isEmpty) return;

    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(_fixMediaUrl(urls.first)),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _controller = controller;
      GlobalVideoController.register(controller);
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _isVideoInitialized = true;
      });
      controller
        ..setLooping(true)
        ..setVolume(1.0);
      controller.play();
    } catch (e) {
      debugPrint(
        '_PictureInPictureReelPlayer: Error initializing controller: $e',
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    if (_controller != null) {
      GlobalVideoController.unregister(_controller!);
      _controller!.dispose();
      _controller = null;
    }
    super.dispose();
  }

  void _togglePlayPause() {
    final controller = _controller;
    if (controller == null || !_isVideoInitialized) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    setState(() {});
  }

  Widget _buildMediaContent() {
    if (_isVideo) {
      final controller = _controller;
      if (_isVideoInitialized && controller != null) {
        return FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.size.width,
            height: controller.value.size.height,
            child: VideoPlayer(controller),
          ),
        );
      }
      // return Center(
      //   child: SizedBox(
      //     width: 20.w,
      //     height: 20.w,
      //     child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
      //   ),
      // );
      return DashboardFeedShimmer();
    }

    // Image or slideshow - show first image
    final imageUrl = _imageUrl;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return AppCachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: 140.w,
        height: 200.h,
      );
    }

    // Fallback: placeholder if no media found
    return Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 32.w,
        color: Colors.white54,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        // onTap: widget.onClose,
        onTap: () {
          final reelProvider = context.read<SocialReelProvider>();
          final reel = widget.reel;

          // 🔥 Step 1: Stop PiP
          reelProvider.stopPictureInPicture();

          // 🔥 Step 2: Dashboard state access
          final dashboardState = context
              .findAncestorStateOfType<_DashboardPageState>();

          if (dashboardState != null) {
            final reels = reelProvider.reels;

            // 🔥 Step 3: Find same reel index
            final index = reels.indexWhere(
              (r) => r.realPostId == reel.realPostId,
            );

            if (index != -1) {
              // 🔥 Step 4: Jump to that reel
              dashboardState._pageController.jumpToPage(index);

              // 🔥 Step 5: Resume video properly
              dashboardState._currentVideoIndexNotifier.value = index;
              dashboardState._isVideoPlayingNotifier.value = true;
            }
          }
        },
        child: Container(
          width: 140.w,
          height: 200.h,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: SizedBox.expand(child: _buildMediaContent()),
              ),
              Positioned(
                top: 6.h,
                right: 6.w,
                child: GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 16.w, color: Colors.white),
                  ),
                ),
              ),
              // Play/pause only for video
              if (_isVideo)
                Positioned(
                  bottom: 6.h,
                  left: 6.w,
                  child: GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        controller != null && controller.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                        size: 18.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Large heart overlay for double-tap like: fades in 200ms, fades out 400ms
class _DoubleTapHeartOverlay extends StatefulWidget {
  const _DoubleTapHeartOverlay({required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<_DoubleTapHeartOverlay> createState() => _DoubleTapHeartOverlayState();
}

class _DoubleTapHeartOverlayState extends State<_DoubleTapHeartOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 2,
      ),
    ]).animate(_controller);
    _controller.forward().then((_) {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return IgnorePointer(
          child: Center(
            child: Opacity(
              opacity: _opacity.value,
              child: Icon(
                Icons.favorite,
                color: const Color(0xFFFF4081),
                size: 120.w,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HighlightBadge extends StatelessWidget {
  const _HighlightBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(color: Colors.transparent),
              child: Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.dashboardHighlightYellow,
                size: 18.w,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.dashboardHighlightYellow,
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Location chip shown on top left of reel when post has location.
/// Tapping opens Google Maps app.
class _LocationChip extends StatelessWidget {
  const _LocationChip({
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String label;
  final double lat;
  final double lng;

  Future<void> _openInGoogleMaps(BuildContext context) async {
    final hasLocation = await PermissionHelper.instance.checkLocationForFeature(
      context,
      featureName: 'opening post location',
    );
    if (!hasLocation) return;

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: PermissionHelper.instance.isLocationPermissionAllowed(),
      builder: (context, snapshot) {
        if (snapshot.data != true) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: () => _openInGoogleMaps(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    LocationAddressFormatter.formatForDisplay(label),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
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

class _CreatorChip extends StatefulWidget {
  const _CreatorChip({
    required this.avatarAsset,
    required this.creatorName,
    required this.creatorSubtitle,
    required this.followLabel,
    this.creatorId,
    this.createdAt,
    this.onTap,
    this.initialFollowed = false,
    this.reelId,
    this.isCompact = false,
    this.creatorMongoId,
  });

  final String avatarAsset;
  final String creatorName;
  final String creatorSubtitle;
  final String followLabel;
  final String? creatorId;
  final String? creatorMongoId;
  final DateTime? createdAt;
  final VoidCallback? onTap;
  final bool initialFollowed;
  final int? reelId;
  final bool isCompact;

  @override
  State<_CreatorChip> createState() => _CreatorChipState();
}

class _CreatorChipState extends State<_CreatorChip> {
  late bool _isFollowed;

  bool _isFollowRequestInProgress = false;
  bool _showFollowedText = false;
  Timer? _followedTimer;

  bool _hideFollowButton = false;

  @override
  void initState() {
    super.initState();
    _isFollowed = widget.initialFollowed;
  }

  @override
  void didUpdateWidget(covariant _CreatorChip oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialFollowed != widget.initialFollowed) {
      _syncLocalFollowState(widget.initialFollowed);
    }
  }

  void _syncLocalFollowState(bool isFollowed) {
    _isFollowed = isFollowed;
    if (!isFollowed) {
      _hideFollowButton = false;
      _showFollowedText = false;
      _isFollowRequestInProgress = false;
      _followedTimer?.cancel();
    }
  }

  static String _parseCreatorNameFirst(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : '';
  }

  static String _parseCreatorNameLast(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  @override
  void dispose() {
    _followedTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();
    final reelProvider = context.watch<SocialReelProvider>();
    final friendProvider = context.watch<FriendRequestProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final isOwnPost =
        currentUserId != null &&
        widget.creatorId != null &&
        widget.creatorId == currentUserId;

    final creatorId = widget.creatorId;
    final isFollowedFromProvider =
        creatorId != null &&
        creatorId.isNotEmpty &&
        (reelProvider.isCreatorFollowed(creatorId) ||
            friendProvider.friends.any(
              (f) =>
                  f.userId.toString() == creatorId ||
                  f.userMongoId == creatorId,
            ));
    final isFollowedFromSource =
        widget.initialFollowed || isFollowedFromProvider;
    final isFollowed = isFollowedFromSource || _isFollowed;

    // Reset stale local state after unfollow on profile (or elsewhere).
    if (!isFollowedFromSource && _isFollowed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncLocalFollowState(false);
        setState(() {});
      });
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.isCompact ? 16.r : 20.r),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            padding: EdgeInsets.all(widget.isCompact ? 3.w : 5.w),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.06),
              borderRadius: BorderRadius.circular(
                widget.isCompact ? 16.r : 20.r,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: widget.avatarAsset.isEmpty
                      ? UserInitialsAvatar(
                          size: widget.isCompact ? 45.w : 32.w,
                          imageUrl: null,
                          firstName: _parseCreatorNameFirst(widget.creatorName),
                          lastName: _parseCreatorNameLast(widget.creatorName),
                        )
                      : (widget.avatarAsset.startsWith('http://') ||
                            widget.avatarAsset.startsWith('https://'))
                      ? UserInitialsAvatar(
                          size: widget.isCompact ? 45.w : 32.w,
                          imageUrl: widget.avatarAsset,
                          firstName: _parseCreatorNameFirst(widget.creatorName),
                          lastName: _parseCreatorNameLast(widget.creatorName),
                        )
                      : Image.asset(
                          widget.avatarAsset,
                          width: widget.isCompact ? 40.w : 32.w,
                          height: widget.isCompact ? 40.w : 32.w,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              UserInitialsAvatar(
                                size: widget.isCompact ? 34.w : 32.w,
                                imageUrl: null,
                                firstName: _parseCreatorNameFirst(
                                  widget.creatorName,
                                ),
                                lastName: _parseCreatorNameLast(
                                  widget.creatorName,
                                ),
                              ),
                        ),
                ),
                SizedBox(width: widget.isCompact ? 5.w : 8.w),
                // Flexible(
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     mainAxisSize: MainAxisSize.min,
                //     children: [
                //       Text(
                //         widget.creatorName,
                //         style: AppTypography.bodyLarge.copyWith(
                //           fontSize: widget.isCompact ? 13.sp : 14.sp,
                //           color: Colors.white,
                //           fontWeight: FontWeight.w600,
                //         ),
                //         maxLines: 1,
                //         overflow: TextOverflow.ellipsis,
                //       ),
                //       if (!isOwnPost) ...[
                //         SizedBox(height: 2.h),
                //         if (widget.createdAt != null)
                //           Text(
                //             _formatTimeAgo(widget.createdAt!),
                //             style: AppTypography.bodySmall.copyWith(
                //               fontSize: widget.isCompact ? 10.sp : 10.sp,
                //               color: Colors.white.withOpacity(0.7),
                //               fontWeight: FontWeight.w400,
                //             ),
                //           )
                //         else
                //           Text(
                //             widget.creatorSubtitle,
                //             style: AppTypography.caption.copyWith(
                //               color: Colors.white.withOpacity(0.8),
                //               fontSize: widget.isCompact ? 9.sp : 10.sp,
                //             ),
                //             maxLines: 1,
                //             overflow: TextOverflow.ellipsis,
                //           ),
                //       ],
                //     ],
                //   ),
                // ),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.creatorName
                            .split(' ')
                            .map(
                              (e) => e.isNotEmpty
                                  ? '${e[0].toUpperCase()}${e.substring(1).toLowerCase()}'
                                  : '',
                            )
                            .join(' '),
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: widget.isCompact ? 13.sp : 14.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!isOwnPost) ...[
                        SizedBox(height: 2.h),
                        if (widget.createdAt != null)
                          Text(
                            _formatTimeAgo(widget.createdAt!),
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: widget.isCompact ? 10.sp : 10.sp,
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w400,
                            ),
                          )
                        else
                          Text(
                            widget.creatorSubtitle,
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: widget.isCompact ? 9.sp : 10.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ],
                  ),
                ),
                if (!isOwnPost && !isFollowed) ...[
                  SizedBox(width: widget.isCompact ? 6.w : 8.w),
                  GestureDetector(
                    // onTap: _isLoading
                    //     ? null
                    //     : () async {
                    //         if (widget.creatorId != null &&
                    //             widget.creatorId!.isNotEmpty) {
                    //           setState(() {
                    //             _isLoading = true;
                    //           });
                    //
                    //           final friendRequestProvider =
                    //               Provider.of<FriendRequestProvider>(
                    //                 context,
                    //                 listen: false,
                    //               );
                    //           final success = await friendRequestProvider
                    //               .sendRequest(widget.creatorId!);
                    //
                    //           if (mounted) {
                    //             setState(() {
                    //               _isLoading = false;
                    //               if (success) {
                    //                 _isFollowed = true;
                    //               }
                    //             });
                    //
                    //             if (success && widget.creatorId != null) {
                    //               final reelProvider =
                    //                   Provider.of<SocialReelProvider>(
                    //                     context,
                    //                     listen: false,
                    //                   );
                    //               reelProvider.updateCreatorFollowed(
                    //                 widget.creatorId!,
                    //                 true,
                    //               );
                    //               if (widget.reelId != null) {
                    //                 reelProvider.updateReelFollowStatus(
                    //                   widget.reelId!,
                    //                   true,
                    //                 );
                    //               }
                    //             }
                    //           }
                    //         }
                    //       },

                    // onTap: () async {
                    //         if (widget.creatorId != null &&
                    //             widget.creatorId!.isNotEmpty) {
                    //           setState(() {
                    //             _isLoading = true;
                    //           });
                    //
                    //           final friendRequestProvider =
                    //               Provider.of<FriendRequestProvider>(
                    //                 context,
                    //                 listen: false,
                    //               );
                    //           final success = await friendRequestProvider
                    //               .sendRequest(widget.creatorId!);
                    //
                    //           if (mounted) {
                    //             setState(() {
                    //               _isLoading = false;
                    //               if (success) {
                    //                 _isFollowed = true;
                    //               }
                    //             });
                    //
                    //             if (success && widget.creatorId != null) {
                    //               final reelProvider =
                    //                   Provider.of<SocialReelProvider>(
                    //                     context,
                    //                     listen: false,
                    //                   );
                    //               reelProvider.updateCreatorFollowed(
                    //                 widget.creatorId!,
                    //                 true,
                    //               );
                    //               if (widget.reelId != null) {
                    //                 reelProvider.updateReelFollowStatus(
                    //                   widget.reelId!,
                    //                   true,
                    //                 );
                    //               }
                    //             }
                    //           }
                    //         }
                    //       },
                    onTap: _isFollowRequestInProgress
                        ? null
                        : () async {
                            final creatorId =
                                widget.creatorMongoId ?? widget.creatorId;
                            if (creatorId == null || creatorId.isEmpty) {
                              return;
                            }

                            /// SHOW FOLLOWED INSTANTLY
                            setState(() {
                              _isFollowRequestInProgress = true;
                              _showFollowedText = true;
                            });

                            final friendRequestProvider =
                                Provider.of<FriendRequestProvider>(
                                  context,
                                  listen: false,
                                );
                            final reelProvider = context
                                .read<SocialReelProvider>();

                            final success = await friendRequestProvider
                                .sendRequest(creatorId);

                            if (!mounted) return;
                            final alreadySent = friendRequestProvider
                                .isFriendRequestAlreadySent;

                            if (success || alreadySent) {
                              final creatorIds = <String>{
                                creatorId,
                                if (widget.creatorId?.isNotEmpty == true)
                                  widget.creatorId!,
                                if (widget.creatorMongoId?.isNotEmpty == true)
                                  widget.creatorMongoId!,
                              };
                              for (final id in creatorIds) {
                                reelProvider.updateCreatorFollowed(id, true);
                              }
                              if (widget.reelId != null) {
                                reelProvider.updateReelFollowStatus(
                                  widget.reelId!,
                                  true,
                                );
                              }
                              setState(() => _isFollowed = true);

                              if (alreadySent) {
                                AppSnackbar.showInfo(
                                  friendRequestProvider
                                      .sendRequestFailureMessage,
                                  context: context,
                                );
                              }

                              /// KEEP FOLLOWED FOR 5 SEC then hide button
                              _followedTimer?.cancel();

                              _followedTimer = Timer(
                                const Duration(seconds: 5),
                                () {
                                  if (!mounted) return;
                                  setState(() {
                                    _showFollowedText = false;
                                    _isFollowRequestInProgress = false;
                                  });
                                },
                              );
                            } else {
                              /// API FAIL
                              setState(() {
                                _showFollowedText = false;
                                _isFollowRequestInProgress = false;
                              });
                              AppSnackbar.showError(
                                friendRequestProvider.sendRequestFailureMessage,
                                context: context,
                              );
                            }
                          },

                    // child: ClipRRect(
                    //   borderRadius: BorderRadius.circular(999.r),
                    //   child: BackdropFilter(
                    //     filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    //     child: Container(
                    //       height: 32.h,
                    //       constraints: BoxConstraints(minWidth: 88.w),
                    //       padding: EdgeInsets.symmetric(horizontal: 12.w),
                    //       decoration: BoxDecoration(
                    //         borderRadius: BorderRadius.circular(999.r),
                    //         color: Colors.white.withOpacity(
                    //           _isFollowed ? 0.08 : 0.14,
                    //         ),
                    //         border: Border.all(
                    //           color: Colors.white.withOpacity(0.25),
                    //           width: 1,
                    //         ),
                    //         boxShadow: [
                    //           BoxShadow(
                    //             color: Colors.black.withOpacity(0.15),
                    //             blurRadius: 6,
                    //             offset: const Offset(0, 2),
                    //           ),
                    //         ],
                    //       ),
                    //       alignment: Alignment.center,
                    //       // child: _isLoading
                    //       //     ? SizedBox(
                    //       //         width: 16.w,
                    //       //         height: 16.w,
                    //       //         child: ThemedLoader(
                    //       //           useLightColor: true,
                    //       //           strokeWidth: 2,
                    //       //         ),
                    //       //       )
                    //       //     : Text(
                    //       //         _isFollowed
                    //       //             ? (AppLocalizations.of(
                    //       //                     context,
                    //       //                   )?.translate('dashboardFollowed') ??
                    //       //                   'Followed')
                    //       //             : widget.followLabel,
                    //       //         style: AppTypography.bodyMedium.copyWith(
                    //       //           fontSize: 12.sp,
                    //       //           color: Colors.white,
                    //       //           fontWeight: FontWeight.w600,
                    //       //         ),
                    //       //         maxLines: 1,
                    //       //         overflow: TextOverflow.ellipsis,
                    //       //       ),
                    //
                    //       // child: Text(
                    //       //   _isFollowed
                    //       //       ? (AppLocalizations.of(context)?.translate('dashboardFollowed') ?? 'Followed')
                    //       //       : widget.followLabel,
                    //       //   style: AppTypography.bodyMedium.copyWith(
                    //       //     fontSize: 12.sp,
                    //       //     color: Colors.white,
                    //       //     fontWeight: FontWeight.w600,
                    //       //   ),
                    //       //   maxLines: 1,
                    //       //   overflow: TextOverflow.ellipsis,
                    //       // ),
                    //       child: AnimatedSwitcher(
                    //         duration: const Duration(milliseconds: 220),
                    //         child: _isLoading
                    //             ? SizedBox(
                    //           key: const ValueKey('loader'),
                    //           width: 16.w,
                    //           height: 16.w,
                    //           child: ThemedLoader(
                    //             useLightColor: true,
                    //             strokeWidth: 2,
                    //           ),
                    //         )
                    //             : Text(
                    //           key: ValueKey(_isFollowed),
                    //           _isFollowed
                    //               ? (AppLocalizations.of(context)
                    //               ?.translate('dashboardFollowed') ??
                    //               'Followed')
                    //               : widget.followLabel,
                    //           style: AppTypography.bodyMedium.copyWith(
                    //             fontSize: 12.sp,
                    //             color: Colors.white,
                    //             fontWeight: FontWeight.w600,
                    //           ),
                    //           maxLines: 1,
                    //           overflow: TextOverflow.ellipsis,
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),

                    // child: ClipRRect(
                    //   borderRadius: BorderRadius.circular(999.r),
                    //   child: BackdropFilter(
                    //     filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    //     child: Container(
                    //       height: 32.h,
                    //       constraints: BoxConstraints(minWidth: 88.w),
                    //       padding: EdgeInsets.symmetric(horizontal: 12.w),
                    //       decoration: BoxDecoration(
                    //         borderRadius: BorderRadius.circular(999.r),
                    //         color: Colors.white.withOpacity(
                    //           _isFollowed ? 0.08 : 0.14,
                    //         ),
                    //         border: Border.all(
                    //           color: Colors.white.withOpacity(0.25),
                    //           width: 1,
                    //         ),
                    //         boxShadow: [
                    //           BoxShadow(
                    //             color: Colors.black.withOpacity(0.15),
                    //             blurRadius: 6,
                    //             offset: const Offset(0, 2),
                    //           ),
                    //         ],
                    //       ),
                    //       alignment: Alignment.center,
                    //
                    //       child: AnimatedSwitcher(
                    //         duration: const Duration(milliseconds: 220),
                    //
                    //         child: Text(
                    //           key: ValueKey(_showFollowedText),
                    //
                    //           _showFollowedText
                    //               ? (AppLocalizations.of(context)
                    //               ?.translate('dashboardFollowed') ??
                    //               'Followed')
                    //               : widget.followLabel,
                    //
                    //           style: AppTypography.bodyMedium.copyWith(
                    //             fontSize: 12.sp,
                    //             color: Colors.white,
                    //             fontWeight: FontWeight.w600,
                    //           ),
                    //
                    //           maxLines: 1,
                    //           overflow: TextOverflow.ellipsis,
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999.r),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          height: 32.h,
                          constraints: BoxConstraints(minWidth: 88.w),
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999.r),

                            color: Colors.white.withOpacity(
                              _showFollowedText ? 0.08 : 0.14,
                            ),

                            border: Border.all(
                              color: Colors.white.withOpacity(0.25),
                              width: 1,
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),

                          alignment: Alignment.center,

                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),

                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },

                            child: Text(
                              _showFollowedText
                                  ? (AppLocalizations.of(
                                          context,
                                        )?.translate('dashboardFollowed') ??
                                        'Followed')
                                  : widget.followLabel,

                              key: ValueKey(_showFollowedText),

                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),

                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({
    required this.data,
    required this.numberFormat,
    this.onRemakeTap,
    this.onSaveTap,
    this.onLikeTap,
    this.onShareTap,
    this.onRemixTap,
    this.onCommentTap,
    this.onMoreTap,
    this.onMusicTap,
    this.musicRotation,
    this.isLiked = false,
    this.currentLikes,
    this.currentComments,
    this.currentShares,
    this.currentSaves,
    this.currentRemix,
    this.isSaved = false,
    this.isReposted = false, // ✅ ADD THIS
  });

  final DashboardFeedItemData data;
  final NumberFormat numberFormat;
  final VoidCallback? onRemakeTap;
  final VoidCallback? onSaveTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onRemixTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onMoreTap;
  final VoidCallback? onMusicTap;
  final Animation<double>? musicRotation;
  final bool isLiked;
  final int? currentLikes;
  final int? currentComments;
  final int? currentShares;
  final int? currentSaves;
  final int? currentRemix;
  final bool isSaved;
  final bool isReposted;

  static const double _iconSize = 30.0;
  static const double _spacing = 7.0;

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final bool isOwnPost =
        currentUserId != null &&
        data.creatorId != null &&
        data.creatorId == currentUserId;
    final bool hasMusic =
        (data.trackId != null && data.trackId!.isNotEmpty) ||
        data.songLabelKey.trim().isNotEmpty;

    // Match the reference rail while retaining every existing action.
    final List<Widget> items = [
      _SideActionButton(
        iconAsset: 'assets/icons/social/home_feed/ic_heart.webp',
        filledIconPath: 'assets/icons/social/home_feed/ic_heart_fill.webp',
        label: numberFormat.format(currentLikes ?? data.likes),
        onTap: onLikeTap ?? () {},
        isLiked: isLiked,
        iconSize: _iconSize.w,
        likedIconSize: _iconSize.w,
      ),
      if (data.allowComments)
        _ActionMetric(
          iconAsset: 'assets/icons/social/home_feed/ic_comment.webp',
          value: numberFormat.format(currentComments ?? data.comments),
          onTap: onCommentTap,
          iconSize: _iconSize.w,
        ),
      _ActionMetric(
        iconAsset: 'assets/icons/social/home_feed/ic_remake.webp',
        value: 'Remake',
        onTap: onRemakeTap,
        iconSize: _iconSize.w,
      ),
      _ActionMetric(
        iconAsset: 'assets/icons/social/home_feed/ic_share.webp',
        value: numberFormat.format(currentShares ?? data.shares),
        onTap: onShareTap,
        iconSize: _iconSize.w,
      ),
      _SaveActionMetric(
        value: numberFormat.format(currentSaves ?? data.saves),
        isSaved: isSaved,
        onTap: onSaveTap,
        iconSize: _iconSize.w,
      ),
    ];

    // More (3 dots)
    items.add(
      _ActionMetric(
        iconAsset: 'assets/icons/social/home_feed/ic_threedot.webp',
        value: '',
        isIconOnly: true,
        iconSize: _iconSize.w,
        onTap: onMoreTap,
      ),
    );

    // Rotating music disc at bottom (below 3 dots) when has track
    if (hasMusic && onMusicTap != null && musicRotation != null) {
      items.add(
        GestureDetector(
          onTap: onMusicTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.all(2.w),
            child: SizedBox(
              width: _iconSize.w,
              height: _iconSize.w,
              child: RotationTransition(
                turns: musicRotation!,
                child: Image.asset(
                  'assets/icons/social/music_disc.webp',
                  width: _iconSize.w,
                  height: _iconSize.w,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // // Remix at top - hide for own posts
    // if (!isOwnPost)
    //   items.insert(
    //     0,
    //     GestureDetector(
    //       onTap: onRemixTap,
    //       behavior: HitTestBehavior.opaque,
    //       child: Column(
    //         mainAxisSize: MainAxisSize.min,
    //         children: [
    //           Padding(
    //             padding: EdgeInsets.all(3.w),
    //             child: SvgPicture.asset(
    //               'assets/icons/social/dashboard_remix_frame.svg',
    //               width: _iconSize.w,
    //               height: _iconSize.w,
    //               colorFilter: const ColorFilter.mode(
    //                 Colors.white,
    //                 BlendMode.srcIn,
    //               ),
    //             ),
    //           ),
    //           SizedBox(height: 2.h),
    //           Text(
    //             numberFormat.format(data.remix),
    //             style: AppTypography.bodySmall.copyWith(
    //               fontSize: 10.sp,
    //               color: Colors.white,
    //               fontWeight: FontWeight.w500,
    //             ),
    //             textAlign: TextAlign.center,
    //           ),
    //         ],
    //       ),
    //     ),
    //   );

    // Repost sits below comments, matching the supplied feed design.
    if (!isOwnPost) {
      items.insert(
        data.allowComments ? 2 : 1,
        GestureDetector(
          onTap: onRemixTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(3.w),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Image.asset(
                    'assets/icons/social/home_feed/ic_repost.webp',
                    fit: BoxFit.contain,
                    key: ValueKey(isReposted),
                    width: _iconSize.w,
                    height: _iconSize.w,
                    color: isReposted ? const Color(0xFFFF4081) : Colors.white,
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                numberFormat.format(currentRemix ?? data.remix),
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 10.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final List<Widget> columnChildren = [];
    for (var i = 0; i < items.length; i++) {
      columnChildren.add(items[i]);
      if (i < items.length - 1) {
        columnChildren.add(SizedBox(height: _spacing.h));
      }
    }
    return Column(mainAxisSize: MainAxisSize.min, children: columnChildren);
  }
}

class _ActionMetric extends StatelessWidget {
  const _ActionMetric({
    required this.iconAsset,
    required this.value,
    this.iconColor = Colors.white,
    this.isIconOnly = false,
    this.iconSize,
    this.onTap,
  });

  final String iconAsset;
  final String value;
  final Color iconColor;
  final bool isIconOnly;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = iconSize ?? 32.w;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(2.w),
            child: _FeedActionAsset(
              assetPath: iconAsset,
              size: size,
              color: iconColor,
            ),
          ),
          SizedBox(height: 1.h),
          if (!isIconOnly && value.isNotEmpty) ...[
            Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 10.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Save/bookmark action with filled state when saved by current user.
class _SaveActionMetric extends StatelessWidget {
  const _SaveActionMetric({
    required this.value,
    required this.isSaved,
    this.iconSize,
    this.onTap,
  });

  final String value;
  final bool isSaved;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = iconSize ?? 32.w;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(2.w),
            child: isSaved
                ? _FeedActionAsset(
                    assetPath: 'assets/icons/social/home_feed/ic_fav_fill.webp',
                    size: size,
                  )
                : _FeedActionAsset(
                    assetPath: 'assets/icons/social/home_feed/ic_fav.webp',
                    size: size,
                  ),
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 10.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SideActionButton extends StatelessWidget {
  const _SideActionButton({
    required this.iconAsset,
    this.label,
    this.iconColor = Colors.white,
    required this.onTap,
    this.isLiked = false,
    this.filledIconPath,
    this.iconSize,
    this.likedIconSize,
  });

  final String iconAsset;
  final String? label;
  final Color iconColor;
  final VoidCallback onTap;
  final bool isLiked;
  final String? filledIconPath;
  final double? iconSize;

  /// Smaller size for filled heart when liked (avoids oversized appearance)
  final double? likedIconSize;

  @override
  Widget build(BuildContext context) {
    final baseSize = iconSize ?? 32.w;
    final size = isLiked && filledIconPath != null
        ? (likedIconSize ?? baseSize * 0.8)
        : baseSize;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(3.w),
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: _FeedActionAsset(
                assetPath: isLiked && filledIconPath != null
                    ? filledIconPath!
                    : iconAsset,
                size: size,
                // Preserve the supplied filled heart's native pink.
                color: isLiked ? null : iconColor,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          if (label != null) ...[
            Text(
              label!,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeedActionAsset extends StatelessWidget {
  const _FeedActionAsset({
    required this.assetPath,
    required this.size,
    this.color = Colors.white,
  });

  final String assetPath;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (assetPath.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        assetPath,
        width: size,
        height: size,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      );
    }
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
  }
}

class _RepeatedWordPattern extends StatelessWidget {
  const _RepeatedWordPattern({required this.word});

  final String word;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -30 * (math.pi / 180),
      child: Wrap(
        spacing: 40.w,
        runSpacing: 32.h,
        children: List.generate(
          18,
          (_) => Text(
            word,
            style: AppTypography.labelLarge.copyWith(
              color: Colors.white.withOpacity(0.18),
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2.sp,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardBottomBar extends StatelessWidget {
  const _DashboardBottomBar({
    required this.currentIndex,
    required this.onItemTap,
    required this.localizations,
  });

  final int currentIndex;
  final ValueChanged<int> onItemTap;
  final AppLocalizations localizations;

  static const List<_DashboardNavConfig> _items = [
    _DashboardNavConfig(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      labelKey: 'dashboardNavHome',
    ),
    _DashboardNavConfig(
      icon: Icons.chat_bubble_outline,
      activeIcon: Icons.chat_bubble,
      labelKey: 'dashboardNavMessenger',
    ),
    _DashboardNavConfig(icon: Icons.add, isPrimary: true),
    _DashboardNavConfig(
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view,
      labelKey: 'dashboardNavRoom',
    ),
    _DashboardNavConfig(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      labelKey: 'dashboardNavProfile',
    ),
  ];

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 20.h),
        child: Container(
          height: 88.h,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 16.r,
                offset: Offset(0, 6.h),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 12.h,
                left: 48.w,
                right: 48.w,
                child: Container(
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    _items.length,
                    (index) => SizedBox(
                      width: 60.w,
                      child: Center(child: _buildItem(index)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index) {
    final config = _items[index];

    if (config.isPrimary) {
      return _DashboardPrimaryAction(
        icon: config.icon,
        onTap: () => onItemTap(index),
      );
    }

    final isActive = index == currentIndex;
    final label =
        localizations.translate(config.labelKey ?? '') ?? config.labelKey ?? '';

    return _DashboardNavButton(
      icon: isActive ? (config.activeIcon ?? config.icon) : config.icon,
      label: label,
      isActive: isActive,
      onTap: () => onItemTap(index),
      gradient: _gradient,
    );
  }
}

class _DashboardNavButton extends StatelessWidget {
  const _DashboardNavButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.gradient,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final LinearGradient gradient;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 24.w, color: Colors.white);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: isActive
                  ? ShaderMask(
                      shaderCallback: (bounds) => gradient.createShader(bounds),
                      blendMode: BlendMode.srcIn,
                      child: iconWidget,
                    )
                  : Icon(icon, size: 22.w, color: Colors.grey[500]),
            ),
          ),
          SizedBox(height: 4.h),
          if (label.isNotEmpty) ...[
            isActive
                ? ShaderMask(
                    shaderCallback: (bounds) => gradient.createShader(bounds),
                    blendMode: BlendMode.srcIn,
                    child: Text(
                      label,
                      style: AppTypography.caption.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  )
                : Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[500],
                    ),
                  ),
          ],
        ],
      ),
    );
  }
}

class _DashboardPrimaryAction extends StatelessWidget {
  const _DashboardPrimaryAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: const BoxDecoration(
          gradient: _gradient,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            width: 48.w,
            height: 48.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26.w, color: Colors.black),
          ),
        ),
      ),
    );
  }
}

class _DashboardNavConfig {
  const _DashboardNavConfig({
    required this.icon,
    this.activeIcon,
    this.labelKey,
    this.isPrimary = false,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String? labelKey;
  final bool isPrimary;
}

/// Represents a media item (image or video) in a post
class _MediaItem {
  const _MediaItem({required this.url, required this.isVideo});

  final String url;
  final bool isVideo;
}

/// Format time ago string (e.g., "2h ago", "5m ago", "3d ago")
String _formatTimeAgo(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inMinutes < 1) {
    return 'Just now';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes}m ago';
  } else if (difference.inHours < 24) {
    return '${difference.inHours}h ago';
  } else if (difference.inDays == 1) {
    return 'Yesterday';
  } else if (difference.inDays < 7) {
    return '${difference.inDays}d ago';
  } else if (difference.inDays < 30) {
    final weeks = (difference.inDays / 7).floor();
    return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
  } else if (difference.inDays < 365) {
    final months = (difference.inDays / 30).floor();
    return months == 1 ? '1 month ago' : '$months months ago';
  } else {
    final years = (difference.inDays / 365).floor();
    return years == 1 ? '1 year ago' : '$years years ago';
  }
}

/// Derives total gift count from a reel: use TotalGifts if present, else roseCount + diamondCount.
int _totalGiftsFromReel(dynamic reel) {
  final total = reel.totalGifts;
  if (total != null && total > 0) return total;
  final rose = reel.roseCount ?? 0;
  final diamond = reel.diamondCount ?? 0;
  return rose + diamond;
}

/// Builds caption with hashtag appended when present.
String _buildCaptionWithHashtag(String base, String? hashtag) {
  if (hashtag == null || hashtag.isEmpty) return base;
  return base.trim().isEmpty ? hashtag : '$base $hashtag';
}

/// Derives save count from a reel.
/// Prefer savedUser.length when available (from API).
int _savesFromReel(dynamic reel) {
  final savedUser = reel.savedUser;
  if (savedUser != null && savedUser.isNotEmpty) return savedUser.length;
  return reel.totalSaves ?? 0;
}

/// Maps a [Reel] entity to dashboard feed card data (dashboard + profile player).
DashboardFeedItemData mapReelToDashboardFeedItem(
  Reel reel, {
  int? currentUserId,
}) {
  final isAudioReel = AudioPostUtils.isAudioPost(
    songImage: reel.songImage,
    postType: reel.postType,
    songs: reel.songs,
    videoUrls: reel.videoUrl,
    imageUrls: reel.image,
  );
  // Audio posts: only text-overlay images — never duplicate cover/preview video as a slide.
  final List<String> imageUrls;
  if (isAudioReel) {
    imageUrls = reel.image.isNotEmpty
        ? List<String>.from(reel.image)
        : (reel.coverImage.isNotEmpty ? [reel.coverImage] : <String>[]);
  } else {
    imageUrls = reel.image.isNotEmpty
        ? List<String>.from(reel.image)
        : (reel.videoUrl.isNotEmpty
              ? <String>[]
              : (reel.coverImage.isNotEmpty ? [reel.coverImage] : <String>[]));
  }
  final audioUrl = isAudioReel
      ? (AudioPostUtils.resolveAudioPlaybackUrl(reel.songs) ??
            (reel.videoUrl.isNotEmpty ? reel.videoUrl.first : null))
      : null;

  final creatorName = reel.senderName?.isNotEmpty == true
      ? reel.senderName!
      : (reel.title.isNotEmpty ? reel.title : 'dashboardCreatorAllneeda');

  final creatorAvatar = reel.senderLogo ?? '';

  final creatorSubtitle = reel.senderBio?.isNotEmpty == true
      ? reel.senderBio!
      : 'dashboardCreatorSubtitle';

  final savedByMe =
      currentUserId != null &&
      (reel.savedUser?.contains(currentUserId) ?? false);

  return DashboardFeedItemData(
    imageAssets: imageUrls,
    videoPosterUrl: reel.coverImage.isNotEmpty ? reel.coverImage : null,
    creatorAvatar: creatorAvatar,
    creatorNameKey: creatorName,
    creatorSubtitleKey: creatorSubtitle,
    overlayWordKey: 'dashboardOverlayAllneeda',
    titleKey: reel.title,
    captionKey: reel.caption ?? reel.description,
    hashtagKey: reel.hashtag ?? '',
    businessTagNames: BusinessTagLookup.instance.namesForTags(
      reel.businessTags,
    ),
    productLabelKey: reel.isProductToBuy == true
        ? 'dashboardProductPremium'
        : 'dashboardProductPremium',
    songLabelKey: reel.songs ?? '',
    likes: reel.totalLike ?? 0,
    shares: reel.totalShare ?? 0,
    comments: reel.totalComment ?? 0,
    gifts: _totalGiftsFromReel(reel),
    saves: _savesFromReel(reel),
    remix: reel.totalRemix ?? 0,
    reelId: reel.realPostId,
    videoUrl: isAudioReel
        ? null
        : (reel.videoUrl.isNotEmpty ? reel.videoUrl : null),
    audioUrl: audioUrl,
    creatorId: reel.createdBy?.toString(),
    qrCode: reel.qrCode,
    trackId: reel.trackId,
    songImage: reel.songImage,
    createdAt: reel.createdAt,
    reShare: reel.reShare ?? 0,
    realPostId: reel.realPostId ?? 0,
    roseCount: reel.roseCount ?? 0,
    diamondCount: reel.diamondCount ?? 0,
    isLiked: reel.likedByMe,
    realPostLikeId: reel.realPostLikeId,
    voteEnabled: reel.voteEnabled,
    voteOptions: reel.voteOptions,
    voteExpiry: reel.voteExpiry,
    voteCount: reel.voteCount ?? 0,
    votedByMe: reel.votedByMe ?? false,
    totalVote: reel.totalVote ?? reel.voteCount ?? 0,
    myVote: reel.myVote,
    voteSummary: reel.voteSummary,
    contentType: reel.contentType,
    postType: reel.postType,
    emotionTag: reel.emotionTag,
    textPostContent: reel.textPostContent,
    emotionEmoji: reel.contentType == 'Emotions' ? reel.emoji : null,
    effectName: reel.effectName,
    isEffectApplied: reel.isEffectApplied,
    isFollowedByMe: reel.isFollowedByMe,
    savedByMe: savedByMe,
    locationAddress: reel.locationAddress,
    locationLat: _latFromLocation(reel.location),
    locationLng: _lngFromLocation(reel.location),
    allowComments: ReelAllowCommentsLookup.instance.commentsEnabled(reel),
    audienceControl: reel.audienceControl,
    alternativeText: reel.alternativeText,
    aiGeneratedContent: reel.aiGeneratedContent ?? false,
    isPendingUpload: SocialReelProvider.isOptimisticReelId(reel.id),

    challengeType: reel.challengeType,
    question: reel.question,
    duration: reel.duration,
    expiresAt: reel.expiresAt,

    averageRating: reel.averageRating,
    totalRatings: reel.totalRatings,
    myStarRating: reel.myStarRating,

    allowMultipleAnswers: reel.allowMultipleAnswers,
    options: reel.options,
    vsItem1: reel.vsItem1,
    vsItem2: reel.vsItem2,
    reward: reel.rewardTitle,
    usage: reel.rewardUsage,
    rules: reel.rules,
    currentParticipants: reel.participantCount,

    maxParticipants: reel.maxParticipants,

    isAudioPost: isAudioReel,
    creatorMongoId: reel.creatorMongoId,
  );
}

/// Extract latitude from location GeoJSON. Format: { "coordinates": [lng, lat] }
double? _latFromLocation(Map<String, dynamic>? loc) {
  if (loc == null) return null;
  final coords = loc['coordinates'] as List?;
  if (coords == null || coords.length < 2) return null;
  final lat = coords[1];
  if (lat is num) return lat.toDouble();
  return null;
}

/// Extract longitude from location GeoJSON. Format: { "coordinates": [lng, lat] }
double? _lngFromLocation(Map<String, dynamic>? loc) {
  if (loc == null) return null;
  final coords = loc['coordinates'] as List?;
  if (coords == null || coords.isEmpty) return null;
  final lng = coords[0];
  if (lng is num) return lng.toDouble();
  return null;
}

bool _isNetworkMediaUrl(String url) =>
    url.startsWith('http://') || url.startsWith('https://');

bool _isLocalMediaPath(String path) {
  if (path.isEmpty || _isNetworkMediaUrl(path)) return false;
  if (path.startsWith('file://')) return true;
  if (path.startsWith('assets/')) return false;
  return path.startsWith('/');
}

String _resolveLocalMediaPath(String path) =>
    path.startsWith('file://') ? Uri.parse(path).path : path;

VideoPlayerController _createFeedVideoController(
  String videoUrl, {
  required bool mixWithOthers,
}) {
  if (_isLocalMediaPath(videoUrl)) {
    return VideoPlayerController.file(
      File(_resolveLocalMediaPath(videoUrl)),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: mixWithOthers),
    );
  }
  return VideoPlayerController.networkUrl(
    Uri.parse(_fixMediaUrl(videoUrl)),
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: mixWithOthers),
  );
}

class DashboardFeedItemData {
  const DashboardFeedItemData({
    required this.imageAssets,
    this.videoPosterUrl,
    required this.creatorAvatar,
    required this.creatorNameKey,
    required this.creatorSubtitleKey,
    required this.overlayWordKey,
    this.titleKey = '',
    required this.captionKey,
    this.hashtagKey = '',
    this.businessTagNames = const [],
    required this.productLabelKey,
    required this.songLabelKey,
    required this.likes,
    required this.shares,
    required this.comments,
    required this.gifts,
    required this.saves,
    this.remix = 0,
    this.reelId,
    this.videoUrl,
    this.audioUrl,
    this.creatorId,
    this.qrCode,
    this.trackId,
    this.songImage,
    this.createdAt,
    this.reShare,
    this.realPostId,
    this.roseCount,
    this.diamondCount,
    this.isLiked,
    this.realPostLikeId,
    this.voteEnabled,
    this.voteOptions,
    this.voteExpiry,
    this.voteCount,
    this.votedByMe,
    this.totalVote,
    this.myVote,
    this.voteSummary,
    this.contentType,
    this.postType,
    this.emotionTag,
    this.emotionEmoji,
    this.effectName,
    this.isEffectApplied,
    this.isFollowedByMe,
    this.savedByMe = false,
    this.textPostContent,
    this.locationAddress,
    this.locationLat,
    this.locationLng,
    this.allowComments = true,
    this.audienceControl,
    this.alternativeText,
    this.aiGeneratedContent = false,
    this.isPendingUpload = false,
    this.isAudioPost = false,
    this.challengeType,
    this.question,
    this.duration,
    this.expiresAt,
    this.averageRating,
    this.totalRatings,
    this.myStarRating,
    this.allowMultipleAnswers,
    this.options,
    this.vsItem1,
    this.vsItem2,

    this.reward,
    this.usage,
    this.rules,
    this.maxParticipants,
    this.currentParticipants,
    this.creatorMongoId,
  });

  final List<String> imageAssets;
  final String? videoPosterUrl;
  final bool isPendingUpload;
  final bool isAudioPost;

  final String? challengeType;

  final String? question;

  final String? duration;

  final String? expiresAt;

  final int? averageRating;
  final int? totalRatings;
  final int? myStarRating;

  final bool? allowMultipleAnswers;

  final List<ReelVoteOption>? options;

  final ReelVsItem? vsItem1;

  final ReelVsItem? vsItem2;

  final String? reward;
  final String? usage;

  final String? rules;

  final int? maxParticipants;

  final int? currentParticipants;

  final String? creatorMongoId;

  /// Get the first/primary image asset for backwards compatibility
  String get imageAsset {
    if (imageAssets.isNotEmpty) return imageAssets.first;
    return videoPosterUrl ?? '';
  }

  /// Check if this post has multiple images
  bool get hasMultipleImages => imageAssets.length > 1;
  final String creatorAvatar;
  final String creatorNameKey;
  final int? reelId;
  final String? creatorId;
  final String? qrCode; // ✅ ADD
  final String creatorSubtitleKey;
  final String overlayWordKey;
  final String titleKey;
  final String captionKey;
  final String hashtagKey;
  final List<String> businessTagNames;
  final String productLabelKey;
  final String songLabelKey;
  final int likes;
  final int shares;
  final int comments;
  final int gifts;
  final int saves;
  final int remix;
  final List<String>? videoUrl;
  final String? audioUrl;
  final String? trackId;
  final String? songImage;
  final DateTime? createdAt;
  final int? realPostId;
  final int? reShare;
  final int? roseCount;
  final int? diamondCount;
  final bool? isLiked;
  final int? realPostLikeId;
  final bool? voteEnabled;
  final List<String>? voteOptions;
  final String? voteExpiry;
  final int? voteCount;
  final bool? votedByMe;
  final int? totalVote;

  /// The option text that the current user voted for, e.g. "Yes".
  final String? myVote;

  /// Summary of votes per option, including "total" key.
  /// Example: { "total": 7, "Yes": 2, "No": 5 }.
  final Map<String, int>? voteSummary;
  final String? contentType;
  final String? postType;

  /// True if this post has voting enabled.
  bool get isVote =>
      voteEnabled == true || contentType?.toLowerCase() == 'vote';

  /// True if this post is an emotion post (contentType or has emotionTag).
  bool get isEmotion =>
      contentType?.toLowerCase() == 'emotions' ||
      (emotionTag != null && emotionTag!.isNotEmpty);

  final String? emotionTag;

  /// Stored emoji for emotion posts (from reel.emoji when contentType is Emotions).
  final String? emotionEmoji;
  final String? effectName;

  /// Whether a visual effect/template is applied to this reel.
  final bool? isEffectApplied;

  /// Whether the current user follows the creator of this reel.
  final bool? isFollowedByMe;

  /// JSON string for text posts: array of { text, textColor, backgroundColor, alignment, fontSize, hasBackground }
  final String? textPostContent;

  /// True if this is a text-only post (contentType is text).
  bool get isTextPost =>
      contentType?.toLowerCase() == 'text' ||
      (textPostContent != null && textPostContent!.isNotEmpty);

  /// True if current user has saved this reel (from savedUser.contains).
  final bool savedByMe;

  /// Location display name (e.g. "Central Park")
  final String? locationAddress;

  /// Latitude for opening Google Maps
  final double? locationLat;

  /// Longitude for opening Google Maps
  final double? locationLng;

  /// Whether comments are allowed. Old reels: true.
  final bool allowComments;

  /// audienceControl: "public" | "18_plus". Old reels: null.
  final String? audienceControl;

  /// Alternative text for accessibility.
  final String? alternativeText;

  /// Whether content is AI-generated.
  final bool aiGeneratedContent;

  /// Whether this post has location (coordinates + place name). Excludes 0,0.
  bool get hasLocation =>
      locationLat != null &&
      locationLng != null &&
      (locationLat != 0 || locationLng != 0) &&
      locationAddress != null &&
      locationAddress!.trim().isNotEmpty;

  /// Video-only post — excludes image posts even if they carry a videoUrl.
  bool get isVideo {
    if (isAudioPost) return false;
    final type = postType?.trim().toLowerCase();
    if (type == 'image' || type == 'audio') return false;
    if (type == 'video') {
      return videoUrl != null && videoUrl!.isNotEmpty;
    }
    return videoUrl != null && videoUrl!.isNotEmpty && imageAssets.isEmpty;
  }

  /// Photo/image-only post (no video) — show full image without cropping in feed.
  bool get isImagePost {
    if (isAudioPost || isTextPost || isVideo) return false;
    final type = postType?.trim().toLowerCase();
    if (type == 'image') return imageAssets.isNotEmpty;
    return imageAssets.isNotEmpty && (videoUrl == null || videoUrl!.isEmpty);
  }

  /// Get all media items (images + videos combined)
  List<_MediaItem> get mediaItems {
    final List<_MediaItem> items = [];

    // Add all images
    for (final imageUrl in imageAssets) {
      items.add(_MediaItem(url: imageUrl, isVideo: false));
    }

    // Audio posts use [audioUrl] for playback — not carousel video slides.
    if (!isAudioPost && videoUrl != null) {
      for (final videoUrlItem in videoUrl!) {
        items.add(_MediaItem(url: videoUrlItem, isVideo: true));
      }
    }

    return items;
  }

  /// Check if this post has multiple media items (images + videos)
  bool get hasMultipleMedia => mediaItems.length > 1;

  /// Check if this post has any video
  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;
}

class _StoryData {
  const _StoryData({
    this.assetPath,
    this.imageUrl,
    this.isOwner = false,
    this.isAddStory = false,
    this.hasStories = false,
    this.storyModel,
    this.userStories,
    this.creatorName,
    this.creatorImage,
  });

  final String? assetPath;
  final String? imageUrl;
  final bool isOwner;
  final bool isAddStory;
  final bool hasStories;
  final StoryModel? storyModel;
  final List<StoryModel>? userStories;
  final String? creatorName;
  final String? creatorImage;

  /// Get the display image (prefers imageUrl, falls back to assetPath)
  String get displayImage => imageUrl ?? assetPath ?? '';

  String displayLabel(BuildContext context) {
    if (isOwner) {
      return AppLocalizations.of(context)?.translate('dashboardStoryMe') ??
          'Me';
    }

    final name = creatorName?.trim();
    return name == null || name.isEmpty ? 'Unknown' : name;
  }
}

class DashboardFeedShimmer extends StatelessWidget {
  const DashboardFeedShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: 3,
      itemBuilder: (_, __) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Background shimmer (video/image area)
            Shimmer.fromColors(
              baseColor: Color(0xFF1A1A1A),
              highlightColor: Color(0xFF2A2A2A),
              child: Container(color: Colors.black),
            ),

            // Right side icons
            Positioned(
              right: 12,
              bottom: 100,
              child: Column(
                children: List.generate(
                  5,
                  (_) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: shimmerCircle(40),
                  ),
                ),
              ),
            ),

            // Bottom text area
            Positioned(
              left: 12,
              right: 80,
              bottom: 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  shimmerBox(width: 120, height: 14),
                  const SizedBox(height: 8),
                  shimmerBox(width: double.infinity, height: 12),
                  const SizedBox(height: 6),
                  shimmerBox(width: 200, height: 12),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget shimmerBox({double? width, double? height}) {
    return Shimmer.fromColors(
      baseColor: Color(0xFF2A2A2A),
      highlightColor: Color(0xFF3A3A3A),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  Widget shimmerCircle(double size) {
    return Shimmer.fromColors(
      baseColor: Color(0xFF2A2A2A),
      highlightColor: Color(0xFF3A3A3A),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.grey,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
