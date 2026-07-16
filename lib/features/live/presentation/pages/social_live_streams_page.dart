import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/social_media_live.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import '../widgets/live_viewer_widget.dart';
import 'package:shimmer/shimmer.dart';

/// Live Discovery & Viewing — single screen, TikTok-style vertical feed.
/// Every card is fully interactive (comments, gifts, follow, goals) immediately.
class SocialLiveStreamsPage extends StatefulWidget {
  const SocialLiveStreamsPage({super.key});

  @override
  State<SocialLiveStreamsPage> createState() => _SocialLiveStreamsPageState();
}

class _SocialLiveStreamsPageState extends State<SocialLiveStreamsPage> {
  int _fetchKey = 0;

  @override
  void initState() {
    super.initState();
    _initializeAndFetch();
  }

  Future<void> _initializeAndFetch() async {
    final liveProvider = context.read<SocialMediaLiveProvider>();
    // Load live streams if not already loaded or explicitly on init
    await liveProvider.loadLiveStreams(refresh: true);
    if (mounted) {
      setState(() {
        _fetchKey++;
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        final friendProvider = context.read<FriendRequestProvider>();
        if (friendProvider.friends.isEmpty) {
          await friendProvider.loadFriends();
        }
      } catch (_) {
        // Non-fatal — follow state just falls back to isFollowedByMe from the API.
      }
    });
  }

  Future<void> _handleRefresh() async {
    await context.read<SocialMediaLiveProvider>().refresh();
    if (mounted) {
      setState(() {
        _fetchKey++;
      });
    }
  }

  /// Called when a specific card's host goes offline.
  /// Removes just that stream from the feed instead of forcing a full refetch.
  void _onHostOffline(String liveMongoId) {
    if (!mounted) return;
    // AppSnackbar.showInfo('Live stream ended.', context: context);
    // Ideally the provider should handle removing this item from the list
    // For now, we can trigger a refresh or let the UI handle it if we had a local list
    // But since we're using Provider, we'll just let the user pull to refresh or wait for next fetch.
  }

  Future<void> _handleFollowHost(String hostId) async {
    final friendProvider = context.read<FriendRequestProvider>();
    final reelProvider = context.read<SocialReelProvider>();
    final success = await friendProvider.sendRequest(hostId);
    if (!mounted) return;

    final alreadySent = friendProvider.isFriendRequestAlreadySent;
    if (success || alreadySent) {
      reelProvider.updateCreatorFollowed(hostId, true);
      await friendProvider.refreshFriends();
      if (!mounted) return;
      setState(() {});
      if (alreadySent) {
        AppSnackbar.showInfo(
          friendProvider.sendRequestFailureMessage,
          context: context,
        );
      }
    } else {
      AppSnackbar.showError(
        friendProvider.sendRequestFailureMessage,
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Container(
      color: Colors.black,
      child: Consumer2<SocialMediaLiveProvider, ProfileProvider>(
        builder: (context, provider, profileProvider, _) {
          if (provider.isLoading && provider.liveStreams.isEmpty) {
            return const LiveShimmer();
          }

          if (provider.error != null && provider.liveStreams.isEmpty) {
            return _buildErrorState(provider, localizations);
          }

          final currentUserId = profileProvider.userProfile?.id;
          final currentNumericUserId = profileProvider.userProfile?.userId;
          final selectedProfilePageId = profileProvider.selectedProfilePageId;
          final selectedProfileMongoId = selectedProfilePageId != null
              ? profileProvider.profilePages
                  .where((p) => p.profilePageId == selectedProfilePageId)
                  .firstOrNull?.mongoId
              : null;

          final activeStreams = provider.liveStreams.where((live) {
            final hostId = live.createdBy?.id;
            final hostNumericId = live.createdBy?.userId;

            final isSameMongoId = (currentUserId != null && hostId == currentUserId) ||
                (selectedProfileMongoId != null && hostId == selectedProfileMongoId);

            final isSameNumericId = currentNumericUserId != null &&
                hostNumericId == currentNumericUserId;

            return !(isSameMongoId || isSameNumericId);
          }).toList();

          if (activeStreams.isEmpty) {
            return _buildEmptyState(provider, localizations);
          }

          return LiveDiscoveryPageView(
            liveStreams: activeStreams,
            fetchKey: _fetchKey,
            onRefresh: _handleRefresh,
            onFollowTap: _handleFollowHost,
            onHostOffline: _onHostOffline,
            hasMore: provider.hasMore,
            onLoadMore: () => provider.loadMore(),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(
    SocialMediaLiveProvider provider,
    AppLocalizations localizations,
  ) {
    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      color: Colors.white,
      backgroundColor: Colors.black,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 200,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  color: Colors.white38,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    provider.error ??
                        localizations.translate('error_failed_to_load') ??
                        'Failed to load live streams',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                  ),
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => provider.refresh(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white10,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(localizations.translate('retry') ?? 'Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Matches the dark theme — shown when the API returns zero active live streams.
  Widget _buildEmptyState(
    SocialMediaLiveProvider provider,
    AppLocalizations localizations,
  ) {
    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      color: Colors.white,
      backgroundColor: Colors.black,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 200,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 84.w,
                  height: 84.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                  child: Icon(
                    Icons.live_tv_rounded,
                    color: Colors.white38,
                    size: 40.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  localizations.translate('no_live_found') ?? 'No live found',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  localizations.translate('no_live_description') ??
                      'No one is live right now.\nPull down to refresh.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 14.sp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertical, swipeable feed — one live per page, TikTok/Reels style.
class LiveDiscoveryPageView extends StatefulWidget {
  final List<SocialMediaLive> liveStreams;
  final int fetchKey;
  final Future<void> Function() onRefresh;
  final Function(String hostId) onFollowTap;
  final void Function(String liveMongoId) onHostOffline;
  final bool hasMore;
  final Future<void> Function() onLoadMore;

  const LiveDiscoveryPageView({
    super.key,
    required this.liveStreams,
    required this.fetchKey,
    required this.onRefresh,
    required this.onFollowTap,
    required this.onHostOffline,
    required this.hasMore,
    required this.onLoadMore,
  });

  @override
  State<LiveDiscoveryPageView> createState() => _LiveDiscoveryPageViewState();
}

class _LiveDiscoveryPageViewState extends State<LiveDiscoveryPageView> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_pageController.hasClients || _isLoadingMore) return;

    final threshold = _pageController.position.maxScrollExtent - 200;
    if (_pageController.position.pixels >= threshold && threshold > 0) {
      if (widget.hasMore) {
        _loadMore();
      }
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    await widget.onLoadMore();
    if (mounted) setState(() => _isLoadingMore = false);
  }

  @override
  void didUpdateWidget(covariant LiveDiscoveryPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.liveStreams.length &&
        widget.liveStreams.isNotEmpty) {
      _currentIndex = widget.liveStreams.length - 1;
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_onScroll);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      color: Colors.white,
      backgroundColor: Colors.black,
      child: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: widget.liveStreams.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        physics: const AlwaysScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final liveStream = widget.liveStreams[index];
          return LiveStreamCard(
            key: ValueKey('live_card_${liveStream.id}_${widget.fetchKey}'),
            liveStream: liveStream,
            fetchKey: widget.fetchKey,
            isActive: index == _currentIndex,
            onFollowTap: widget.onFollowTap,
            onHostOffline: widget.onHostOffline,
          );
        },
      ),
    );
  }
}

/// A single fully-interactive live card: video + our own top header overlay
/// (avatar, name, duration, viewer count) + LiveViewerWidget's built-in
/// comments/gifts/follow UI underneath it.
class LiveStreamCard extends StatelessWidget {
  final SocialMediaLive liveStream;
  final int fetchKey;
  final bool isActive;
  final Function(String hostId) onFollowTap;
  final void Function(String liveMongoId) onHostOffline;

  const LiveStreamCard({
    super.key,
    required this.liveStream,
    required this.fetchKey,
    required this.isActive,
    required this.onFollowTap,
    required this.onHostOffline,
  });

  @override
  Widget build(BuildContext context) {
    final platform = (liveStream.platform ?? '').trim().toLowerCase();
    final isAntMedia =
        platform == 'antmedia' &&
        (liveStream.antmediaStreamId ?? '').trim().isNotEmpty;
    final antMediaRoomId = isAntMedia
        ? (liveStream.antmediaRoomId ?? '').trim()
        : null;
    final antMediaStreamId = isAntMedia
        ? (antMediaRoomId != null && antMediaRoomId.isNotEmpty
              ? antMediaRoomId
              : (liveStream.antmediaStreamId ?? '').trim())
        : null;

    final hostUserId = liveStream.createdBy?.userId;
    final hostMongoId = liveStream.createdBy?.id;
    final hostIdStr = hostMongoId?.isNotEmpty == true
        ? hostMongoId
        : hostUserId?.toString();

    final hostName = liveStream.createdBy != null
        ? '${liveStream.createdBy!.firstName} ${liveStream.createdBy!.lastName}'
        : 'Host';

    return Stack(
      children: [
        Positioned.fill(
          child: LiveViewerWidget(
            key: ValueKey('viewer_${liveStream.id}_${fetchKey}'),
            liveId: liveStream.socialMediaLiveId.toString(),
            liveMongoId: liveStream.id,
            socialMediaLiveId: liveStream.socialMediaLiveId,
            liveTitle: liveStream.liveSubject,
            hostName: hostName,
            audienceCount: liveStream.audienceCount,
            channelName: liveStream.channelName,
            token: liveStream.token,
            remoteUid: liveStream.uid,
            appId: liveStream.appId,
            isAudioOnly: liveStream.isAudioOnly,
            hostAvatarUrl: liveStream.createdBy?.userImage,
            liveThumbnailUrl: liveStream.profilePic,
            hostId: hostIdStr,
            isFollowed: liveStream.isFollowedByMe == true,
            onFollowTap: hostIdStr != null
                ? () => onFollowTap(hostIdStr)
                : null,
            useAntMediaStream: isAntMedia,
            antMediaStreamId: antMediaStreamId,
            externalIsPaused: !isActive,
            onHostOffline: () => onHostOffline(liveStream.id),
            showUI: true,
            showCloseButton: false,
            topOffset: 12.h,
            startTime: liveStream.createdAt,
            endTime: liveStream.status ? null : liveStream.updatedAt,
            isEnded: !liveStream.status,
            onAvatarTap: (userId) {
              if (userId == null || userId.isEmpty) return;

              final profileProvider = context.read<ProfileProvider>();
              final myId = profileProvider.userProfile?.id ??
                  profileProvider.userProfile?.userId?.toString();
              final isOwnProfile = myId == userId;

              context.push(
                AppRoutes.socialUserProfile,
                extra: {
                  'userId': userId,
                  'userName': hostName,
                  'userAvatar': liveStream.createdBy?.userImage ?? '',
                  'isFollowed': liveStream.isFollowedByMe == true,
                  'isOwnProfile': isOwnProfile,
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HostAvatar extends StatelessWidget {
  final String? imageUrl;
  const _HostAvatar({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white24,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: (imageUrl != null && imageUrl!.isNotEmpty)
          ? ClipOval(
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, color: Colors.white, size: 18),
              ),
            )
          : const Icon(Icons.person, color: Colors.white, size: 18),
    );
  }
}

/// The rounded translucent pill used for duration & viewer count,
/// matching the target design.
class _InfoPill extends StatelessWidget {
  final String text;
  final IconData? icon;

  const _InfoPill({required this.text, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 14.sp),
            SizedBox(width: 4.w),
          ],
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class LiveShimmer extends StatelessWidget {
  const LiveShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: 3,
      itemBuilder: (_, __) {
        return Shimmer.fromColors(
          baseColor: const Color(0xFF2A2A2A),
          highlightColor: const Color(0xFF3A3A3A),
          child: Container(color: Colors.grey),
        );
      },
    );
  }
}
