import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/navigation/route_observer.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/inbox/social_inbox_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_profile_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_rooms_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_bottom_navigation_bar.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/social_intro_overlay.dart';
import 'package:mr_amani_customer_app/core/services/global_audio_controller.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/profile_content_cache.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';

/// Main navigation for social media experience with bottom navigation bar.
class SocialMainNavigationPage extends StatefulWidget {
  const SocialMainNavigationPage({
    super.key,
    this.initialIndex = 0,
    this.shouldRefresh = false,
    this.dashboardInitialTabIndex,
    this.openPostId,
    this.resumePlaybackToken,
    this.inboxInitialTab = 0,
    this.inboxRefreshToken,
  });

  final int initialIndex;
  final bool shouldRefresh;
  final int? dashboardInitialTabIndex;
  final int inboxInitialTab;
  final String? inboxRefreshToken;

  /// One-time post to open from deep link (not stored in URL).
  final int? openPostId;

  /// Changes when navigating back from create-post (`?t=` query) to resume feed playback.
  final String? resumePlaybackToken;

  @override
  State<SocialMainNavigationPage> createState() =>
      _SocialMainNavigationPageState();
}

class _SocialMainNavigationPageState extends State<SocialMainNavigationPage>
    with RouteAware {
  // _currentIndex tracks bottom nav index (0-4), where 2 is Create button
  late int _currentIndex = _clampBottomNavIndex(widget.initialIndex);
  // _displayedPageIndex tracks which page to show in IndexedStack (0-3, no Create)
  late int _displayedPageIndex = _mapToPageIndex(_currentIndex);

  final GlobalKey _dashboardPageKey = GlobalKey();
  final GlobalKey _messagesPageKey = GlobalKey();
  final GlobalKey _roomsPageKey = GlobalKey();
  final GlobalKey _profilePageKey = GlobalKey();

  // Track which pages have been initialized to prevent duplicate API calls
  final Set<int> _initializedPages = {};

  List<Widget> _pages = [];
  bool _introShowcaseEnabled = false;
  int? _openedPostId;

  // Hides the bottom nav bar while the dashboard's Live tab is showing its
  // own full-screen chrome (no app header/tabs, no bottom nav).
  bool _isLiveFullScreen = false;

  void _onLiveFullScreenChanged(bool isFullScreen) {
    if (!mounted || _isLiveFullScreen == isFullScreen) return;
    setState(() => _isLiveFullScreen = isFullScreen);
  }

  bool get _canResumeDashboardPlayback {
    final route = ModalRoute.of(context);
    return (route?.isCurrent ?? true) &&
        _currentIndex == 0 &&
        _displayedPageIndex == 0;
  }

  void _rebuildDashboardPage() {
    _pages[0] = DashboardPage(
      key: _dashboardPageKey,
      shouldRefresh: widget.shouldRefresh,
      initialTabIndex: widget.dashboardInitialTabIndex,
      enableIntroShowcase: _introShowcaseEnabled,
      onLiveFullScreenChanged: _onLiveFullScreenChanged,
    );
  }

  void _syncDashboardIntroShowcase() {
    _pages[0] = DashboardPage(
      key: _dashboardPageKey,
      shouldRefresh: widget.shouldRefresh,
      initialTabIndex: widget.dashboardInitialTabIndex,
      enableIntroShowcase: _introShowcaseEnabled,
      onLiveFullScreenChanged: _onLiveFullScreenChanged,
    );
  }

  @override
  void initState() {
    super.initState();

    // Create pages with shouldRefresh passed to DashboardPage
    _pages = [
      DashboardPage(
        key: _dashboardPageKey,
        shouldRefresh: widget.shouldRefresh,
        initialTabIndex: widget.dashboardInitialTabIndex,
        enableIntroShowcase: _introShowcaseEnabled,
        onLiveFullScreenChanged: _onLiveFullScreenChanged,
      ),
      SocialInboxPage(
        key: _messagesPageKey,
        initialTab: widget.inboxInitialTab,
        notificationRefreshToken: widget.inboxRefreshToken,
      ),
      SocialRoomsPage(key: _roomsPageKey),
      SocialProfilePage(key: _profilePageKey),
    ];

    // Ensure that when dashboard home is displayed, currentIndex is 0
    // This ensures the home tab is always selected when dashboard home is visible
    if (_displayedPageIndex == 0 && _currentIndex != 0) {
      _currentIndex = 0;
    }

    // Handle refresh in initState if shouldRefresh is true (e.g. after posting a reel)
    if (widget.shouldRefresh) {
      ProfileContentCache.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_dashboardPageKey.currentState != null) {
          (_dashboardPageKey.currentState as dynamic).refreshData();
        }
        (_profilePageKey.currentState as dynamic)?.refreshData();
      });
    }

    // First-time social tour: Scroll → Live arrow → Services arrow
    Future.microtask(() async {
      final show = await SocialIntroShowcase.shouldShow();
      if (!mounted || !show) return;

      setState(() {
        _introShowcaseEnabled = true;
        _syncDashboardIntroShowcase();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SocialIntroShowcase.maybeStart();
      });

      SocialIntroShowcase.phase.addListener(_onIntroPhaseChanged);
    });

    // Initialize the initial visible page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePage(_displayedPageIndex);
      if (_displayedPageIndex != 0) {
        unawaited(_pauseDashboardVideos());
      } else {
        _resumeDashboardVideos();
        // Returning from create-post can dispose the previous dashboard after this
        // frame and call suspendHomeFeed again — retry once feed cards are built.
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted && _displayedPageIndex == 0) {
            _resumeDashboardVideos();
          }
        });
      }
      _openSharedPostIfNeeded();
    });
    // Index 3 is now Services (opens MainNavigation), so no Rooms dialog.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to route observer to track navigation events
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    SocialIntroShowcase.phase.removeListener(_onIntroPhaseChanged);
    SocialIntroShowcase.reset();
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  void _onIntroPhaseChanged() {
    if (!mounted) return;
    final phase = SocialIntroShowcase.phase.value;
    if (phase == SocialIntroPhase.done || phase == SocialIntroPhase.idle) {
      setState(() {
        _introShowcaseEnabled = false;
        _syncDashboardIntroShowcase();
      });
    } else {
      // Rebuild so Live/Services anchors & arrow overlay update.
      setState(() {});
    }
  }

  @override
  void didPushNext() {
    // Called when a new route is pushed on top of this route
    // Always pause dashboard videos when navigating away (regardless of current tab)
    // This handles edge cases where videos might still be playing
    _pauseDashboardVideos();
  }

  @override
  void didPopNext() {
    // Called when returning to this route from a pushed route
    // Ensure bottom nav is visible and state is correct
    if (mounted) {
      setState(() {
        // Force rebuild to ensure bottom nav is visible
        if (_displayedPageIndex == 0 && _currentIndex != 0) {
          _currentIndex = 0;
        }
      });
      // Resume videos when returning to DashboardPage
      if (_displayedPageIndex == 0) {
        _resumeDashboardVideos();
      }
    }
  }

  @override
  void didUpdateWidget(covariant SocialMainNavigationPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.inboxInitialTab != widget.inboxInitialTab ||
        oldWidget.inboxRefreshToken != widget.inboxRefreshToken) {
      _pages[1] = SocialInboxPage(
        key: _messagesPageKey,
        initialTab: widget.inboxInitialTab,
        notificationRefreshToken: widget.inboxRefreshToken,
      );
    }

    final dashboardConfigurationChanged =
        oldWidget.shouldRefresh != widget.shouldRefresh ||
        oldWidget.dashboardInitialTabIndex != widget.dashboardInitialTabIndex;
    if (dashboardConfigurationChanged) {
      _rebuildDashboardPage();
    }
    // Handle refresh parameter change - switch to dashboard and trigger full reel refresh
    // (e.g. after posting a reel so the new post appears at the top)
    if (widget.shouldRefresh) {
      ProfileContentCache.clear();
      // Switch to dashboard tab (index 0) if not already there
      if (_currentIndex != 0 || _displayedPageIndex != 0) {
        setState(() {
          _currentIndex = 0;
          _displayedPageIndex = 0;
        });
      }
      // Trigger full refresh on dashboard so reels are reloaded from page 1
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        (_dashboardPageKey.currentState as dynamic)?.refreshData();
        (_profilePageKey.currentState as dynamic)?.refreshData();
        _resumeDashboardVideos();
      });
      // Also try after a short delay to ensure providers are available
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        (_dashboardPageKey.currentState as dynamic)?.refreshData();
        (_profilePageKey.currentState as dynamic)?.refreshData();
        _resumeDashboardVideos();
      });
    }

    // Returning from create-post via context.go(?t=...) — resume home feed playback.
    if (widget.resumePlaybackToken != null &&
        widget.resumePlaybackToken != oldWidget.resumePlaybackToken) {
      if (_currentIndex != 0 || _displayedPageIndex != 0) {
        setState(() {
          _currentIndex = 0;
          _displayedPageIndex = 0;
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resumeDashboardVideos();
      });
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted && _displayedPageIndex == 0) {
          _resumeDashboardVideos();
        }
      });
    }

    if (widget.openPostId != null &&
        widget.openPostId != oldWidget.openPostId) {
      _openSharedPostIfNeeded();
    }

    if (oldWidget.initialIndex != widget.initialIndex) {
      final newIndex = _clampBottomNavIndex(widget.initialIndex);
      if (newIndex != _currentIndex) {
        setState(() {
          _currentIndex = newIndex;
          _displayedPageIndex = _mapToPageIndex(_currentIndex);
        });
        // Initialize the page if it hasn't been initialized yet
        final newPageIndex = _mapToPageIndex(newIndex);
        _initializePage(newPageIndex);

        // Refresh data when navigating to a page
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _refreshPageData(newPageIndex);
          }
        });

        // If Rooms page (index 3) is now visible, trigger its visibility callback
        if (newIndex == 3 && _roomsPageKey.currentState != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            (_roomsPageKey.currentState as dynamic).showDialogIfNeeded();
          });
        }
      }
    }
    // Ensure that when dashboard home is displayed, currentIndex is 0
    // This ensures the home tab is always selected when dashboard home is visible
    if (_displayedPageIndex == 0 && _currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
      });
    }
  }

  void _openSharedPostIfNeeded() {
    final postId = widget.openPostId;
    if (postId == null || !mounted) return;
    if (_openedPostId == postId) return;
    _openedPostId = postId;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.push('${AppRoutes.socialSinglePost}?postId=$postId');
    });
  }

  /// Initialize a page when it becomes visible for the first time
  void _initializePage(int pageIndex) {
    if (_initializedPages.contains(pageIndex)) {
      return; // Already initialized
    }

    _initializedPages.add(pageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      switch (pageIndex) {
        case 0: // DashboardPage
          (_dashboardPageKey.currentState as dynamic)?.loadPageData();
          break;
        case 1: // SocialMessagesPage
          (_messagesPageKey.currentState as dynamic)?.loadPageData();
          break;
        case 2: // SocialRoomsPage
          (_roomsPageKey.currentState as dynamic)?.loadPageData();
          break;
        case 3: // SocialProfilePage
          (_profilePageKey.currentState as dynamic)?.loadPageData();
          break;
      }
    });
  }

  /// Refresh data for a page when navigating to it
  void _refreshPageData(int pageIndex) {
    if (!mounted) return;

    switch (pageIndex) {
      case 0: // DashboardPage
        (_dashboardPageKey.currentState as dynamic)?.refreshData();
        break;
      case 1: // SocialMessagesPage
        (_messagesPageKey.currentState as dynamic)?.refreshData();
        break;
      case 2: // SocialRoomsPage
        (_roomsPageKey.currentState as dynamic)?.refreshData();
        break;
      case 3: // SocialProfilePage
        (_profilePageKey.currentState as dynamic)?.refreshData();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    // Ensure that when dashboard home is displayed, currentIndex is 0
    // This check runs on every build to catch cases like returning from Create page or Live streams
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_displayedPageIndex == 0 && _currentIndex != 0 && mounted) {
        setState(() {
          _currentIndex = 0;
        });
      }
    });

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.black,
          body: IndexedStack(index: _displayedPageIndex, children: _pages),
          bottomNavigationBar: _isLiveFullScreen
              ? null
              : SocialBottomNavigationBar(
                  currentIndex: _currentIndex,
                  onItemTap: _handleNavTap,
                  localizations: localizations,
                  enableIntroShowcase: _introShowcaseEnabled,
                ),
        ),
        if (_introShowcaseEnabled)
          const Positioned.fill(child: SocialIntroOverlayLayer()),
      ],
    );
  }

  void _syncSocialTabLocation(int index) {
    final targetLocation = '${AppRoutes.socialNavigation}?index=$index';
    final currentLocation = GoRouterState.of(context).uri.toString();

    if (currentLocation != targetLocation) {
      context.go(targetLocation);
    }
  }

  void _handleNavTap(int index) {
    // // Index 2 is the Create button - navigate to SocialCreatePage as separate page
    // if (index == 2) {
    //   // Pause videos when navigating to Create page
    //   _pauseDashboardVideos();
    //   // context.push(AppRoutes.socialCreate);
    //   GlobalAudioController.stopAll();
    //
    //   Future.microtask(() {
    //     if (!mounted) return;
    //     context.push(AppRoutes.socialCreate);
    //   });
    //
    //
    //   // Keep _currentIndex as 2 so the Create button stays highlighted
    //   setState(() {
    //     _currentIndex = 2;
    //     // Keep showing the previous page (don't change _displayedPageIndex)
    //   });
    //   return;
    // }
    if (index == 2) {
      // ✅ STEP 1: Stop everything (video + audio)
      _pauseDashboardVideos();

      // 🔥 STEP 2: HARD RESET AUDIO (restart jaisa)
      try {
        GlobalAudioController.stopAll();
      } catch (e) {
        debugPrint("Audio stop error: $e");
      }

      // 🔥 STEP 3: FORCE CLEAN DASHBOARD STATE (VERY IMPORTANT)
      try {
        (_dashboardPageKey.currentState as dynamic)?.stopAllMedia();
      } catch (e) {
        debugPrint("Dashboard reset error: $e");
      }

      // 🔥 STEP 4: SMALL DELAY (IMPORTANT - race condition fix)
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;

        // ✅ STEP 5: Navigate
        context.push(AppRoutes.socialCreate);
      });

      // Keep create selected
      setState(() {
        _currentIndex = 2;
      });

      return;
    }

    // Index 3 is Services - open Services screen (MainNavigation) instead of Rooms.
    // Keep the currently displayed social page intact (similar to Create behavior).
    // if (index == 3) {
    //   _pauseDashboardVideos();
    //   context.push(AppRoutes.mainNavigation);
    //   setState(() {
    //     _currentIndex = 3;
    //     // Keep showing the previous page (don't change _displayedPageIndex)
    //   });
    //   return;
    // }
    if (index == 3) {
      SocialIntroShowcase.onServicesOpened();
      AppSnackbar.showInfo('Coming Soon');
      return;
    }

    final previousPageIndex = _displayedPageIndex;
    // For other indices, update both current index and displayed page
    final newPageIndex = _mapToPageIndex(index);
    setState(() {
      _currentIndex = index;
      _displayedPageIndex = newPageIndex;
    });
    _syncSocialTabLocation(index);

    // A second tap on an already-visible Home tab keeps the existing behavior
    // of returning to For Me. Returning from another bottom tab must preserve
    // the dashboard tab, feed order, and current page.
    if (index == 0 &&
        previousPageIndex == 0 &&
        _dashboardPageKey.currentState != null) {
      (_dashboardPageKey.currentState as dynamic).switchToForMeTab();
    }

    // Handle video playback based on page visibility
    if (previousPageIndex == 0 && newPageIndex != 0) {
      // Leaving DashboardPage - pause videos
      _pauseDashboardVideos();
    } else if (previousPageIndex != 0 && newPageIndex == 0) {
      // Entering DashboardPage - resume videos
      _resumeDashboardVideos();
    }

    // Lazy-load on first visit. Existing IndexedStack pages retain their data
    // and scroll position; only the newly selected non-dashboard page refreshes.
    _initializePage(newPageIndex);
    if (newPageIndex != 0) {
      _refreshPageData(newPageIndex);
    }

    // Rooms is no longer a bottom-nav destination (Services took its place).
  }

  /// Pause videos on DashboardPage
  // void _pauseDashboardVideos() {
  //   if (_dashboardPageKey.currentState != null) {
  //     (_dashboardPageKey.currentState as dynamic).pauseVideos();
  //   }
  // }

  // void _pauseDashboardVideos() {
  //   if (_dashboardPageKey.currentState != null) {
  //     final state = _dashboardPageKey.currentState as dynamic;
  //
  //     state.stopAllMedia(); // notifier stop
  //
  //     // 🔥 EXTRA: force rebuild next frame (IMPORTANT)
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       if (mounted) {
  //         setState(() {}); // 🔥 force UI update
  //       }
  //     });
  //   }
  // }

  Future<void> _pauseDashboardVideos() async {
    await GlobalFeedPlayback.suspendHomeFeed();

    try {
      (_dashboardPageKey.currentState as dynamic)?.pauseVideos();
    } catch (e) {
      debugPrint('Dashboard pauseVideos error: $e');
    }

    try {
      if (mounted) {
        context.read<SocialReelProvider>().stopPictureInPicture();
      }
    } catch (e) {
      debugPrint('PiP stop error: $e');
    }
  }

  // void _pauseDashboardVideos() {
  //   if (_dashboardPageKey.currentState != null) {
  //     final state = _dashboardPageKey.currentState as dynamic;
  //
  //     state.stopAllMedia(); // 🔥 USE THIS (NOT pauseVideos)
  //   }
  // }
  /// Resume videos on DashboardPage
  void _resumeDashboardVideos() {
    if (!_canResumeDashboardPlayback) return;

    GlobalFeedPlayback.resumeHomeFeed();
    if (_dashboardPageKey.currentState != null) {
      (_dashboardPageKey.currentState as dynamic).resumeVideos();
    }
  }

  /// Maps bottom nav index (0-4) to page index (0-3)
  /// Bottom nav: 0=Home, 1=Messages, 2=Create, 3=Services, 4=Profile
  /// Pages: 0=Home, 1=Messages, 2=Rooms (legacy), 3=Profile

  int _mapToPageIndex(int bottomNavIndex) {
    if (bottomNavIndex < 0) return 0;
    if (bottomNavIndex == 0) return 0; // Home
    if (bottomNavIndex == 1) return 1; // Messages
    if (bottomNavIndex == 2)
      return _displayedPageIndex; // Create - keep current page
    if (bottomNavIndex == 3)
      return _displayedPageIndex; // Services - keep current page
    if (bottomNavIndex == 4) return 3; // Profile
    return 0;
  }

  /// Clamps bottom nav index to valid range (0-4)
  int _clampBottomNavIndex(int index) {
    if (index < 0) return 0;
    if (index > 4) return 4;
    return index;
  }
}
