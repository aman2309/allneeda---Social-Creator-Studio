import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:provider/provider.dart';

/// Vertical reel player for profile (and explore) grids — same UX as dashboard feed.
class SocialPostsScrollPage extends StatefulWidget {
  const SocialPostsScrollPage({
    super.key,
    required this.posts,
    required this.initialIndex,
  });

  final List<Reel> posts;
  final int initialIndex;

  @override
  State<SocialPostsScrollPage> createState() => _SocialPostsScrollPageState();
}

class _SocialPostsScrollPageState extends State<SocialPostsScrollPage> {
  late final PageController _pageController;
  final ValueNotifier<bool> _isVideoPlayingNotifier = ValueNotifier(false);
  final ValueNotifier<int> _currentVideoIndexNotifier = ValueNotifier(0);
  final ValueNotifier<int> _videoPreloadDepthNotifier = ValueNotifier(1);
  final Map<int, Map<String, dynamic>> _engagementUpdates = {};
  final Set<int> _recordedViewPostIds = {};

  @override
  void initState() {
    super.initState();
    final initialIndex = widget.initialIndex.clamp(0, widget.posts.length - 1);
    _pageController = PageController(initialPage: initialIndex);
    _currentVideoIndexNotifier.value = initialIndex;
    // Enable playback before the first frame so audio posts initialize correctly.
    _isVideoPlayingNotifier.value = true;
    unawaited(GlobalFeedPlayback.suspendHomeFeed());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _recordVisibleReelView(initialIndex);
      }
    });
  }

  @override
  void dispose() {
    _isVideoPlayingNotifier.value = false;
    _currentVideoIndexNotifier.value = -1;
    _pageController.dispose();
    _isVideoPlayingNotifier.dispose();
    _currentVideoIndexNotifier.dispose();
    _videoPreloadDepthNotifier.dispose();
    super.dispose();
  }

  void _recordEngagementUpdate(DashboardFeedEngagementUpdate update) {
    _engagementUpdates[update.realPostId] = update.toMap();
  }

  void _recordVisibleReelView(int index) {
    if (index < 0 || index >= widget.posts.length) return;
    final realPostId = widget.posts[index].realPostId;
    if (realPostId == null || !_recordedViewPostIds.add(realPostId)) return;

    unawaited(context.read<SocialReelProvider>().recordReelView(realPostId));
  }

  void _popWithEngagementUpdates() {
    context.pop(_engagementUpdates);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.posts.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(child: Text('No posts')),
      );
    }

    final localizations = AppLocalizations.of(context)!;
    final numberFormat = NumberFormat.compact();
    final profileProvider = context.watch<ProfileProvider>();
    final currentUserId = profileProvider.userProfile?.userId;

    final feedItems = widget.posts
        .map(
          (reel) =>
              mapReelToDashboardFeedItem(reel, currentUserId: currentUserId),
        )
        .toList();

    return WillPopScope(
      onWillPop: () async {
        _popWithEngagementUpdates();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          top: false,
          bottom: false,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                physics: const PageScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                allowImplicitScrolling: true,
                itemCount: feedItems.length,
                onPageChanged: (index) {
                  _currentVideoIndexNotifier.value = index;
                  _isVideoPlayingNotifier.value = true;
                  _recordVisibleReelView(index);
                },
                itemBuilder: (context, index) => DashboardFeedCard(
                  key: ValueKey<String>(
                    'profile_feed_${feedItems[index].reelId ?? 'local_$index'}',
                  ),
                  data: feedItems[index],
                  localizations: localizations,
                  numberFormat: numberFormat,
                  stories: null,
                  allUserStories: null,
                  isFirstPost: index == 0,
                  selectedTabIndex: 0,
                  isVideoPlayingNotifier: _isVideoPlayingNotifier,
                  currentVideoIndexNotifier: _currentVideoIndexNotifier,
                  preloadDepthNotifier: _videoPreloadDepthNotifier,
                  cardIndex: index,
                  playbackSource: FeedPlaybackSource.overlay,
                  onEngagementChanged: _recordEngagementUpdate,
                ),
              ),
              _BackButton(onTap: _popWithEngagementUpdates),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8.h,
      left: 16.w,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.arrow_back, color: Colors.white, size: 20.sp),
        ),
      ),
    );
  }
}
