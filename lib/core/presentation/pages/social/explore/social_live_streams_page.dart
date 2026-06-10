import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/social_media_live/data/models/social_media_live_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/live_viewer_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:shimmer/shimmer.dart';

/// Live streaming browse page - shows all active live streams in full-screen vertical feed
class SocialLiveStreamsPage extends StatefulWidget {
  const SocialLiveStreamsPage({super.key});

  @override
  State<SocialLiveStreamsPage> createState() => _SocialLiveStreamsPageState();
}

class _SocialLiveStreamsPageState extends State<SocialLiveStreamsPage> {
  final PageController _pageController = PageController();

  // Live streams from API
  List<SocialMediaLiveModel> _liveStreams = [];
  bool _isLoading = true;
  String? _error;

  /// Incremented on each fetch so LiveViewerWidget gets a new key and re-joins
  /// (fixes tab return / pull-to-refresh not rejoining).
  int _fetchKey = 0;

  @override
  void initState() {
    super.initState();
    _initializeAndFetch();
  }

  /// Fetch live streams and ensure friends list is loaded for follow status
  Future<void> _initializeAndFetch() async {
    await _fetchLiveStreams();
    // Load friends list for follow status (needed for isFollowed check)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        try {
          final friendProvider = context.read<FriendRequestProvider>();
          if (friendProvider.friends.isEmpty) {
            await friendProvider.loadFriends();
          }
        } catch (_) {}
      }
    });
  }

  Future<void> _fetchLiveStreams() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final response = await ApiClient.instance.get(
        ApiEndpoints.getAllSocialMediaLives,
        queryParameters: {'page': 1, 'limit': 10},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List<dynamic> data = response.data['data'] ?? [];
        final allStreams = data
            .map(
              (e) => SocialMediaLiveModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();

        // Only show lives that are currently active on our app
        final activeStreams = allStreams
            .where((live) => live.status && live.platforms.ourApp)
            .toList();

        setState(() {
          _liveStreams = activeStreams;
          _isLoading = false;
          _fetchKey++;
        });

        // Auto-join first active stream if available
        if (_liveStreams.isNotEmpty) {
          // Note: Initial channel joining is now handled by LiveViewerWidget
        }
      } else {
        setState(() {
          _error = 'Failed to load live streams';
          _isLoading = false;
        });
      }
    } on DioException catch (e) {
      setState(() {
        _error = e.message ?? 'Network error';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onPageChanged(int index) {
    if (index >= 0 && index < _liveStreams.length) {
      // Note: Channel joining is now handled by LiveViewerWidget
    }
  }

  Future<void> _handleFollowHost(BuildContext context, String hostId) async {
    final friendProvider = context.read<FriendRequestProvider>();
    final reelProvider = context.read<SocialReelProvider>();
    final success = await friendProvider.sendRequest(hostId);
    if (context.mounted) {
      final alreadySent = friendProvider.isFriendRequestAlreadySent;
      if (success || alreadySent) {
        reelProvider.updateCreatorFollowed(hostId, true);
        await friendProvider.refreshFriends();
        setState(() {}); // Refresh so isFollowed updates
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
  }

  /// Called when the host goes offline - auto-refresh the live streams
  void _onHostOffline() {
    debugPrint(
      'SocialLiveStreamsPage: Host went offline, refreshing streams...',
    );

    // Show a snackbar to inform the user
    if (mounted) {
      AppSnackbar.showInfo(
        'Live stream ended. Refreshing...',
        context: context,
      );
    }

    // Wait a moment then refresh the streams list
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _fetchLiveStreams();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: true,
        bottom: false,
        child: Stack(
          children: [
            // if (_isLoading)
            //   const Center(
            //     child: ThemedLoader(useLightColor: true),
            //   )
            if (_isLoading)
              const LiveShimmer()
            else if (_error != null)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_error!, style: const TextStyle(color: Colors.white)),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: _fetchLiveStreams,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (_liveStreams.isEmpty)
              RefreshIndicator(
                onRefresh: _fetchLiveStreams,
                color: Colors.white,
                backgroundColor: Colors.black,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height - 100,
                    child: const Center(
                      child: Text(
                        'No live streams available',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              )
            else
              RefreshIndicator(
                onRefresh: _fetchLiveStreams,
                color: Colors.white,
                backgroundColor: Colors.black,
                child: Consumer2<FriendRequestProvider, SocialReelProvider>(
                  builder: (context, friendProvider, reelProvider, _) {
                    return PageView.builder(
                      controller: _pageController,
                      scrollDirection: Axis.vertical,
                      itemCount: _liveStreams.length,
                      onPageChanged: _onPageChanged,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final liveStream = _liveStreams[index];
                        final hostUserId = liveStream.createdBy?.userId;
                        final hostMongoId = liveStream.createdBy?.id;
                        final hostIdStr = hostMongoId?.isNotEmpty == true
                            ? hostMongoId
                            : hostUserId?.toString();
                        // Prefer API isFollowedByMe; check locally followed (reel); check friends
                        final isFollowed =
                            liveStream.isFollowedByMe == true ||
                            (hostIdStr != null &&
                                hostIdStr.isNotEmpty &&
                                reelProvider.isCreatorFollowed(hostIdStr)) ||
                            (hostUserId != null &&
                                reelProvider.isCreatorFollowed(
                                  hostUserId.toString(),
                                )) ||
                            (hostUserId != null &&
                                friendProvider.friends.any(
                                  (f) => f.userId == hostUserId,
                                )) ||
                            (hostMongoId != null &&
                                hostMongoId.isNotEmpty &&
                                friendProvider.friends.any(
                                  (f) =>
                                      f.userMongoId == hostMongoId ||
                                      f.id == hostMongoId,
                                ));

                        // Check if Ant Media stream (platform == "antmedia")
                        final platform = (liveStream.platform ?? '')
                            .trim()
                            .toLowerCase();
                        final isAntMedia =
                            platform == 'antmedia' &&
                            (liveStream.antmediaStreamId ?? '')
                                .trim()
                                .isNotEmpty;
                        // For conference streams, use roomId so the viewer
                        // sees the composite of all publishers in the room.
                        final antMediaRoomId = isAntMedia
                            ? (liveStream.antmediaRoomId ?? '').trim()
                            : null;
                        final antMediaStreamId = isAntMedia
                            ? (antMediaRoomId != null &&
                                      antMediaRoomId.isNotEmpty
                                  ? antMediaRoomId
                                  : (liveStream.antmediaStreamId ?? '').trim())
                            : null;

                        return LiveViewerWidget(
                          key: ValueKey('live_${liveStream.id}_$_fetchKey'),
                          liveId: liveStream.socialMediaLiveId.toString(),
                          liveMongoId: liveStream.id,
                          socialMediaLiveId: liveStream.socialMediaLiveId,
                          liveTitle: liveStream.liveSubject,
                          hostName: liveStream.createdBy != null
                              ? '${liveStream.createdBy!.firstName} ${liveStream.createdBy!.lastName}'
                              : 'Host',
                          audienceCount: liveStream.audienceCount,
                          channelName: liveStream.channelName,
                          token: liveStream.token,
                          remoteUid: liveStream.uid,
                          appId: liveStream.appId,
                          isAudioOnly: liveStream.isAudioOnly,
                          hostAvatarUrl: liveStream.createdBy?.userImage,
                          liveThumbnailUrl: liveStream.profilePic,
                          onHostOffline: _onHostOffline,
                          hostId: hostIdStr,
                          isFollowed: isFollowed,
                          onFollowTap: hostIdStr != null
                              ? () => _handleFollowHost(context, hostIdStr)
                              : null,
                          useAntMediaStream: isAntMedia,
                          antMediaStreamId: antMediaStreamId,
                        );
                      },
                    );
                  },
                ),
              ),
            // Header and bottom navigation are handled by parent DashboardPage
          ],
        ),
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
