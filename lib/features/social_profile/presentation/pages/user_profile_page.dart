import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_bottom_navigation_bar.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_detail_page.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_rooms/data/models/room_model.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/entities/user_profile.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/usecases/get_user_profile_by_id.dart';
import 'package:mr_amani_customer_app/loader/custom_loader.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({
    super.key,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    this.userBio,
    this.userPersona,
    this.isInfluencer = false,
    this.totalEarn,
    this.isFollowed = false,
    this.isOwnProfile = false,
  });

  final String userId;
  final String userName;
  final String userAvatar;
  final String? userBio;
  final String? userPersona;
  final bool isInfluencer;
  final String? totalEarn;
  final bool isFollowed;
  final bool isOwnProfile;

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage>
    with SingleTickerProviderStateMixin {
  final int _currentNavIndex = 4;
  late bool _isFollowed;
  bool _isFollowLoading = false;

  UserProfile? _profile;
  bool _isLoadingProfile = true;
  String? _profileError;

  List<ReelModel> _posts = [];
  bool _isLoadingPosts = false;
  String? _postsError;

  int _currentPage = 1;
  bool _hasMorePosts = true;
  bool _isLoadingMore = false;

  final ScrollController _scrollController = ScrollController();

  final List<RoomModel> _rooms = [];
  final bool _isLoadingRooms = false;
  String? _roomsError;

  final GetUserProfileById _getUserProfileById = sl<GetUserProfileById>();
  final SocialReelRepository _reelRepository = sl<SocialReelRepository>();

  late final TabController _tabController;

  bool isRepost(ReelModel p) {
    return p.reShare != null && p.reShare != 0;
  }

  @override
  void initState() {
    super.initState();
    _isFollowed = widget.isFollowed;
    // _tabController = TabController(length: 2, vsync: this);
    // _tabController = TabController(length: 3, vsync: this);
    _tabController = TabController(length: 6, vsync: this);
    _scrollController.addListener(_onScroll); // 👈 ADD THIS

    _loadData();
    if (widget.isFollowed && !widget.isOwnProfile) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<FriendRequestProvider>().loadFriends();
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMorePosts();
    }
  }

  void _openChat(String name, String avatar) {
    final otherUserId = _profile?.userId ?? int.tryParse(widget.userId.trim());
    if (otherUserId == null || otherUserId <= 0) {
      AppSnackbar.showError(
        'Unable to start a chat with this user.',
        context: context,
      );
      return;
    }
    context.push(
      AppRoutes.socialMessageDetail,
      extra: SocialChatDetailArgs(
        contactName: name,
        otherUserId: otherUserId,
        avatarAsset: avatar,
      ),
    );
  }

  Future<void> _loadMorePosts() async {
    if (_isLoadingMore || _isLoadingPosts || !_hasMorePosts) return;

    _isLoadingMore = true;
    _currentPage++;

    await _loadPosts();

    _isLoadingMore = false;
  }

  @override
  void didUpdateWidget(covariant UserProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFollowed != widget.isFollowed) {
      _isFollowed = widget.isFollowed;
    }
    if (oldWidget.userId != widget.userId) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    if (widget.userId.isEmpty) {
      setState(() {
        _isLoadingProfile = false;
        _profileError = 'User ID is required';
      });
      return;
    }
    // await Future.wait([_loadProfile(), _loadPosts(), _loadRooms()]);
    await Future.wait([_loadProfile(), _loadPosts()]);
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoadingProfile = true;
      _profileError = null;
    });

    final result = await _getUserProfileById(widget.userId);

    if (mounted) {
      result.fold(
        (failure) {
          setState(() {
            _isLoadingProfile = false;
            _profileError = _mapFailureToMessage(failure);
          });
        },
        (response) {
          setState(() {
            _isLoadingProfile = false;
            _profile = response.data;
          });
        },
      );
    }
  }

  Future<void> _loadPosts() async {
    final userIdInt = int.tryParse(widget.userId);
    if (userIdInt == null) {
      if (!mounted) return;
      setState(() {
        _isLoadingPosts = false;
        _posts = [];
      });
      return;
    }

    // setState(() {
    //   _isLoadingPosts = true;
    //   _postsError = null;
    // });
    if (_currentPage == 1) {
      setState(() {
        _isLoadingPosts = true; // only first load
        _postsError = null;
      });
    }

    final params = GetAllReelsParams(
      page: _currentPage,
      limit: 20,
      status: true,
      sortBy: 'created_at',
      sortOrder: 'desc',
      createdBy: userIdInt,
    );

    final result = await _reelRepository.getAllReels(params);

    if (mounted) {
      result.fold(
        (failure) {
          setState(() {
            _isLoadingPosts = false;
            _postsError = _mapFailureToMessage(failure);
          });
        },
        (response) {
          // setState(() {
          //   _isLoadingPosts = false;
          //   _posts = response.data;
          // });
          setState(() {
            _isLoadingPosts = false;

            if (_currentPage == 1) {
              _posts = response.data;
            } else {
              _posts.addAll(response.data);
            }

            // अगर 20 से कम आया → no more data
            if (response.data.length < 20) {
              _hasMorePosts = false;
            }
          });
        },
      );
    }
  }

  String? _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message;
    } else if (failure is NetworkFailure) {
      return failure.message;
    }
    return 'An unexpected error occurred';
  }

  /// Numeric creator id used on reels (`createdBy`); prefer loaded profile over route id.
  String _creatorIdForFeedSync() {
    final profileUserId = _profile?.userId;
    if (profileUserId != null) return profileUserId.toString();
    return widget.userId;
  }

  /// Sync follow state to home feed for every id that may be stored locally.
  void _syncFollowStateToFeed(BuildContext context, bool isFollowed) {
    final reelProvider = context.read<SocialReelProvider>();
    final ids = <String>{
      _creatorIdForFeedSync(),
      widget.userId.trim(),
      if (_profile?.id != null) _profile!.id.trim(),
    }.where((id) => id.isNotEmpty);
    for (final id in ids) {
      reelProvider.updateCreatorFollowed(id, isFollowed);
    }
  }

  Future<void> _handleFollow(BuildContext context) async {
    final routeUserId = widget.userId.trim();
    if (routeUserId.isEmpty) return;

    setState(() => _isFollowLoading = true);
    final followingMongoId = await _ensureFollowingMongoId(context);
    if (mounted) setState(() => _isFollowLoading = false);

    final apiUserId = followingMongoId?.trim() ?? routeUserId;
    if (apiUserId.isEmpty) return;

    setState(() => _isFollowed = true);
    final provider = context.read<FriendRequestProvider>();
    final success = await provider.followUser(apiUserId);
    if (mounted) {
      final alreadySent = provider.isFriendRequestAlreadySent;
      if (success || alreadySent) {
        _syncFollowStateToFeed(context, true);
        if (alreadySent) {
          AppSnackbar.showInfo(
            provider.sendRequestFailureMessage,
            context: context,
          );
        }
      } else {
        setState(() => _isFollowed = false);
        AppSnackbar.showError(
          provider.sendRequestFailureMessage,
          context: context,
        );
      }
    }
  }

  static final RegExp _mongoObjectIdPattern = RegExp(r'^[a-fA-F0-9]{24}$');

  /// Mongo _id of the profile user (entry in auth user's followings) for delete API.
  String? _resolveFollowingMongoId(BuildContext context) {
    final profileMongoId = _profile?.id.trim();
    if (profileMongoId != null &&
        profileMongoId.isNotEmpty &&
        _mongoObjectIdPattern.hasMatch(profileMongoId)) {
      return profileMongoId;
    }

    final routeUserId = widget.userId.trim();
    if (routeUserId.isNotEmpty && _mongoObjectIdPattern.hasMatch(routeUserId)) {
      return routeUserId;
    }

    final numericUserId = int.tryParse(routeUserId);
    if (numericUserId != null) {
      for (final friend in context.read<FriendRequestProvider>().friends) {
        if (friend.userId == numericUserId) {
          final mongoId = friend.userMongoId.trim();
          if (mongoId.isNotEmpty && _mongoObjectIdPattern.hasMatch(mongoId)) {
            return mongoId;
          }
        }
      }
    }

    return null;
  }

  /// Resolves the id for unfollow API; loads profile/friends first when needed.
  Future<String?> _ensureFollowingMongoId(BuildContext context) async {
    var id = _resolveFollowingMongoId(context);
    if (id != null && id.isNotEmpty) return id;

    if (_profile == null) {
      if (_isLoadingProfile) {
        while (_isLoadingProfile && mounted) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      } else {
        await _loadProfile();
      }
      id = _resolveFollowingMongoId(context);
      if (id != null && id.isNotEmpty) return id;
    }

    final friendProvider = context.read<FriendRequestProvider>();
    if (friendProvider.friends.isEmpty && !friendProvider.isLoadingFriends) {
      await friendProvider.loadFriends();
    } else if (friendProvider.isLoadingFriends) {
      while (friendProvider.isLoadingFriends && mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }

    id = _resolveFollowingMongoId(context);
    if (id != null && id.isNotEmpty) return id;

    final profileId = _profile?.id.trim();
    if (profileId != null && profileId.isNotEmpty) return profileId;

    final routeUserId = widget.userId.trim();
    if (routeUserId.isNotEmpty) return routeUserId;

    return null;
  }

  Future<void> _handleUnfollow(BuildContext context) async {
    final loc = AppLocalizations.of(context);

    setState(() => _isFollowLoading = true);
    final followingMongoId = await _ensureFollowingMongoId(context);
    if (mounted) setState(() => _isFollowLoading = false);

    final apiUserId = followingMongoId?.trim() ?? '';
    if (apiUserId.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          loc?.translate('socialProfileUnfollowConfirmTitle') ?? 'Unfollow?',
        ),
        content: Text(
          loc?.translate('socialProfileUnfollowConfirmMessage') ??
              'Are you sure you want to unfollow ${widget.userName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(loc?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(loc?.translate('socialProfileUnfollow') ?? 'Unfollow'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final friendProvider = context.read<FriendRequestProvider>();
    final reelProvider = context.read<SocialReelProvider>();
    final numericCreatorId = _creatorIdForFeedSync();
    final creatorIdsForRevert = <String>{
      numericCreatorId,
      widget.userId.trim(),
      if (_profile?.id != null) _profile!.id.trim(),
    }.where((id) => id.isNotEmpty).toList();

    // Optimistic UI: update profile, feed, and friends list immediately.
    setState(() => _isFollowed = false);
    _syncFollowStateToFeed(context, false);
    friendProvider.markFriendUnfollowed(
      mongoId: apiUserId,
      numericUserId: numericCreatorId,
    );

    // API runs in background; revert only if it fails.
    unawaited(
      _runUnfollowInBackground(
        friendProvider: friendProvider,
        reelProvider: reelProvider,
        followingMongoId: apiUserId,
        creatorIdsForRevert: creatorIdsForRevert,
      ),
    );
  }

  Future<void> _runUnfollowInBackground({
    required FriendRequestProvider friendProvider,
    required SocialReelProvider reelProvider,
    required String followingMongoId,
    required List<String> creatorIdsForRevert,
  }) async {
    final success = await friendProvider.unfollowUser(
      followingMongoId,
      updateLocalList: false,
    );

    if (success) return;

    for (final id in creatorIdsForRevert) {
      reelProvider.updateCreatorFollowed(id, true);
    }
    await friendProvider.refreshFriends();

    if (!mounted) return;
    setState(() => _isFollowed = true);
    final loc = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          loc?.translate('socialProfileUnfollowFailed') ??
              'Could not unfollow. Please try again.',
        ),
      ),
    );
  }

  Future<void> _navigateToSinglePost(
    BuildContext context,
    ReelModel post,
    int index,
    List<ReelModel> posts,
  ) async {
    if (post.realPostId == null) return;
    await GlobalFeedPlayback.suspendHomeFeed();
    if (!context.mounted) return;
    final result = await context.push<Object?>(
      AppRoutes.socialPostsScroll,
      extra: {'posts': posts, 'initialIndex': index},
    );
    if (!mounted) return;
    _applyPostEngagementUpdates(result);
    unawaited(_loadProfile());
  }

  int? _intFromEngagementUpdate(Map<dynamic, dynamic> update, String key) {
    final value = update[key];
    return value is int ? value : null;
  }

  void _applyPostEngagementUpdates(Object? result) {
    if (result is! Map) return;

    var hasChanges = false;
    final updatedPosts = _posts.map((post) {
      final realPostId = post.realPostId;
      if (realPostId == null) return post;

      final rawUpdate = result[realPostId];
      if (rawUpdate is! Map) return post;

      hasChanges = true;
      return post.copyWith(
        totalLike: _intFromEngagementUpdate(rawUpdate, 'likes'),
        totalComment: _intFromEngagementUpdate(rawUpdate, 'comments'),
        totalSaves: _intFromEngagementUpdate(rawUpdate, 'saves'),
        likedByMe: rawUpdate['isLiked'] is bool
            ? rawUpdate['isLiked'] as bool
            : post.likedByMe,
        realPostLikeId: rawUpdate['realPostLikeId'] as int?,
      );
    }).toList();

    if (!hasChanges || !mounted) return;
    setState(() => _posts = updatedPosts);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose(); // 👈 ADD

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    // Show a skeleton until the profile API responds; never render
    // partial/fallback user data while loading. A background refresh
    // (e.g. after returning from a post) keeps the loaded UI on screen.
    final bool showProfileSkeleton = _isLoadingProfile && _profile == null;

    final name = _profile != null
        ? '${_profile!.firstName} ${_profile!.lastName}'.trim()
        : widget.userName;
    // When viewing other users: respect privacy policies - hide bio/persona if "Only Me"
    // Use only _profile data when viewing others (never widget.userBio) to respect privacy
    final bool canShowBio =
        widget.isOwnProfile ||
        (_profile?.bioPolicies == null || _profile!.bioPolicies != 'Only Me');
    final bool canShowPersona =
        widget.isOwnProfile ||
        (_profile?.personTypePolicies == null ||
            _profile!.personTypePolicies != 'Only Me');
    final bio = widget.isOwnProfile
        ? (_profile?.bio ??
              widget.userBio ??
              localizations.translate('socialProfileBio'))
        : (canShowBio ? (_profile?.bio ?? '') : '');
    final persona = widget.isOwnProfile
        ? (_profile?.personType ??
              widget.userPersona ??
              localizations.translate('socialProfilePersona'))
        : (canShowPersona ? (_profile?.personType ?? '') : '');
    final profileImagePath = _profile?.userImage ?? widget.userAvatar;
    final followLabel = localizations.translate('dashboardFollow') ?? 'Follow';
    final unfollowLabel =
        localizations.translate('socialProfileUnfollow') ?? 'Unfollow';
    final messageLabel =
        localizations.translate('socialProfileMessage') ?? 'Message';

    final stats = [
      _ProfileStatData(
        value: '${_profile?.postCount ?? _posts.length}',
        label: localizations.translate('socialProfileStatPosts') ?? 'Post',
      ),
      _ProfileStatData(
        value: _formatCount(_profile?.likeCount ?? 0),
        label: localizations.translate('socialProfileStatLiked') ?? 'Liked',
      ),
      _ProfileStatData(
        value: _formatCount(_profile?.followersCount ?? 0),
        label:
            localizations.translate('socialProfileStatFollowers') ??
            'Followers',
        onTap: _profile == null
            ? null
            : () => context.push(
                AppRoutes.socialConnections,
                extra: {
                  'userMongoId': _profile!.id,
                  'followersCount': _profile!.followersCount ?? 0,
                  'followingCount': _profile!.followingCount ?? 0,
                  'initialTab': 1,
                },
              ),
      ),
      _ProfileStatData(
        value: _formatCount(_profile?.followingCount ?? 0),
        label:
            localizations.translate('socialProfileStatFollowings') ??
            'Followings',
        onTap: _profile == null
            ? null
            : () => context.push(
                AppRoutes.socialConnections,
                extra: {
                  'userMongoId': _profile!.id,
                  'followersCount': _profile!.followersCount ?? 0,
                  'followingCount': _profile!.followingCount ?? 0,
                  'initialTab': 0,
                },
              ),
      ),
    ];
    String? firstName;
    String? lastName;
    if (_profile != null) {
      firstName = _profile!.firstName;
      lastName = _profile!.lastName;
    } else {
      final parts = widget.userName.trim().split(RegExp(r'\s+'));
      firstName = parts.isNotEmpty ? parts.first : null;
      lastName = parts.length > 1 ? parts.sublist(1).join(' ') : null;
    }

    if (_profileError != null && _profile == null && widget.userId.isNotEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xff111111),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _profileError!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => _loadProfile(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dashboardPink,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    // bool isVideoPost(ReelModel p) {
    //   return p.videoUrl.isNotEmpty &&
    //       (p.image.isEmpty || _isVideoUrl(p.videoUrl.first));
    // }

    // bool isVideoPost(ReelModel p) {
    //   final isAudio = p.songImage != null &&
    //       p.songImage!.startsWith('#');
    //
    //   return p.videoUrl.isNotEmpty && !isAudio;
    // }

    bool isAudioPost(ReelModel p) => AudioPostUtils.isReelAudioPost(
      songImage: p.songImage,
      postType: p.postType,
      songs: p.songs,
      videoUrls: p.videoUrl,
      imageUrls: p.image,
    );
    bool isVideoPost(ReelModel p) {
      return p.videoUrl.isNotEmpty && !isAudioPost(p);
    }

    return Scaffold(
      backgroundColor: const Color(0xff111111),
      body: SafeArea(
        bottom: false,
        child: showProfileSkeleton
            ? const _ProfileSkeleton()
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      // controller: _scrollController,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 10.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ProfileHeader(username: name),
                            SizedBox(height: 24.h),
                            _ProfileOverviewSection(
                              profileImagePath: profileImagePath,
                              firstName: firstName,
                              lastName: lastName,
                              name: name,
                              bio: bio ?? '',
                              persona: persona ?? '',
                              followLabel: followLabel,
                              unfollowLabel: unfollowLabel,
                              messageLabel: messageLabel,
                              isInfluencer:
                                  (_profile?.influencer != null) ||
                                  widget.isInfluencer,
                              totalEarn:
                                  _profile?.influencer?['totalEarn']
                                      ?.toString() ??
                                  widget.totalEarn,
                              isFollowed: _isFollowed,
                              isOwnProfile: widget.isOwnProfile,
                              isLoading: _isFollowLoading,
                              onFollowTap: () => _handleFollow(context),
                              onUnfollowTap: () => _handleUnfollow(context),
                              onMessageTap: () =>
                                  _openChat(name, profileImagePath),
                              stats: stats,
                            ),
                            SizedBox(height: 24.h),
                            _ProfileTabBar(controller: _tabController),
                            SizedBox(height: 16.h),
                            SizedBox(
                              height: 600.h,
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  /// ALL POSTS
                                  _ProfileGalleryGrid(
                                    posts: _posts,
                                    isLoading: _isLoadingPosts,
                                    error: _postsError,
                                    onRetry: _loadPosts,
                                    onPostTap: (post, index) =>
                                        _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          _posts,
                                        ),
                                    controller: _scrollController,
                                  ),

                                  /// 🎥 VIDEO POSTS
                                  _ProfileGalleryGrid(
                                    posts: _posts
                                        .where((p) => isVideoPost(p))
                                        .toList(),
                                    isLoading: _isLoadingPosts,
                                    error: _postsError,
                                    onRetry: _loadPosts,
                                    onPostTap: (post, index) =>
                                        _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          _posts
                                              .where((p) => isVideoPost(p))
                                              .toList(),
                                        ),
                                    controller: _scrollController,
                                  ),

                                  /// 🖼 IMAGES
                                  _ProfileGalleryGrid(
                                    posts: _posts
                                        .where(
                                          (p) =>
                                              p.image.isNotEmpty &&
                                              p.videoUrl.isEmpty &&
                                              !isAudioPost(p),
                                        )
                                        .toList(),
                                    isLoading: _isLoadingPosts,
                                    error: _postsError,
                                    onRetry: _loadPosts,
                                    onPostTap: (post, index) =>
                                        _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          _posts
                                              .where(
                                                (p) =>
                                                    p.image.isNotEmpty &&
                                                    p.videoUrl.isEmpty &&
                                                    !isAudioPost(p),
                                              )
                                              .toList(),
                                        ),
                                    controller: _scrollController,
                                  ),

                                  /// 🎵 AUDIO
                                  _ProfileGalleryGrid(
                                    posts: _posts.where(isAudioPost).toList(),
                                    isLoading: _isLoadingPosts,
                                    error: _postsError,
                                    onRetry: _loadPosts,
                                    onPostTap: (post, index) =>
                                        _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          _posts.where(isAudioPost).toList(),
                                        ),
                                    controller: _scrollController,
                                  ),

                                  /// 🟢 ROOMS
                                  _RoomGrid(
                                    rooms: _rooms,
                                    isLoading: _isLoadingRooms,
                                    error: _roomsError,
                                  ),

                                  /// 💾 SAVED (Placeholder for now as this is another user's profile)
                                  _ProfileGalleryGrid(
                                    posts: const [],
                                    isLoading: false,
                                    error: null,
                                    controller: _scrollController,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: widget.isOwnProfile
          ? SocialBottomNavigationBar(
              currentIndex: _currentNavIndex,
              onItemTap: (index) {
                if (index != _currentNavIndex) {
                  context.go('${AppRoutes.socialNavigation}?index=$index');
                }
              },
              localizations: localizations,
            )
          : null,
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.username});

  final String username;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 24.w),
            ),
          ),
        ),
        Text(
          "User details",
          style: AppTypography.h3.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _ProfileOverviewSection extends StatelessWidget {
  const _ProfileOverviewSection({
    required this.profileImagePath,
    this.firstName,
    this.lastName,
    required this.name,
    required this.bio,
    required this.persona,
    required this.followLabel,
    required this.unfollowLabel,
    required this.messageLabel,
    this.isInfluencer = false,
    this.totalEarn,
    this.isFollowed = false,
    this.isOwnProfile = false,
    this.isLoading = false,
    this.onFollowTap,
    this.onUnfollowTap,
    this.onMessageTap,
    required this.stats,
  });

  final String profileImagePath;
  final String? firstName;
  final String? lastName;
  final String name;
  final String bio;
  final String persona;
  final String followLabel;
  final String unfollowLabel;
  final String messageLabel;
  final bool isInfluencer;
  final String? totalEarn;
  final bool isFollowed;
  final bool isOwnProfile;
  final bool isLoading;
  final VoidCallback? onFollowTap;
  final VoidCallback? onUnfollowTap;
  final VoidCallback? onMessageTap;
  final List<_ProfileStatData> stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Column(
        children: [
          UserInitialsAvatar(
            firstName: firstName,
            lastName: lastName,
            size: 96.w,
            imageUrl: profileImagePath.isNotEmpty ? profileImagePath : null,
          ),
          SizedBox(height: 16.h),
          Text(
            name,
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 20.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (persona.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              persona,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 14.sp,
                color: const Color(0xFF9E9E9E),
              ),
            ),
          ],
          if (isInfluencer && totalEarn != null) ...[
            SizedBox(height: 4.h),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
              ).createShader(bounds),
              child: Text(
                'Total Earn: $totalEarn',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          SizedBox(height: 20.h),
          _ProfileStatsRow(stats: stats),
          if (!isOwnProfile) ...[
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: _ProfileMiniButton(
                    label: isFollowed ? unfollowLabel : followLabel,
                    backgroundColor: const Color(0xFFFF2D7A),
                    isLoading: isLoading,
                    onTap: isFollowed ? onUnfollowTap : onFollowTap,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _ProfileMiniButton(
                    label: messageLabel,
                    backgroundColor: const Color(0xFF2A2A2A),
                    onTap: onMessageTap,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Shimmer placeholder shown while the profile API response is loading.
///
/// Mirrors the real layout ([_ProfileHeader] + [_ProfileOverviewSection] +
/// tab bar + gallery grid) so the page does not jump when data arrives.
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  static const Color _baseColor = Color(0xFF232323);
  static const Color _highlightColor = Color(0xFF373737);
  static const Color _shapeColor = Color(0xFF2C2C2C);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmer(
              child: Row(
                children: [
                  _box(width: 48.w, height: 48.w, radius: 12),
                  const Spacer(),
                  _box(width: 120.w, height: 18.h, radius: 6),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(32.r),
              ),
              child: Column(
                children: [
                  _shimmer(
                    child: Column(
                      children: [
                        _circle(96.w),
                        SizedBox(height: 16.h),
                        _box(width: 150.w, height: 16.h, radius: 6),
                        SizedBox(height: 8.h),
                        _box(width: 100.w, height: 12.h, radius: 6),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  _shimmer(
                    child: Row(
                      children: [
                        for (int i = 0; i < 4; i++) ...[
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _box(width: 40.w, height: 22.h, radius: 6),
                                SizedBox(height: 6.h),
                                _box(width: 52.w, height: 11.h, radius: 6),
                              ],
                            ),
                          ),
                          if (i < 3)
                            Container(
                              width: 1.w,
                              height: 28.h,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  _shimmer(
                    child: Row(
                      children: [
                        Expanded(child: _box(height: 36.h, radius: 100)),
                        SizedBox(width: 10.w),
                        Expanded(child: _box(height: 36.h, radius: 100)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            _shimmer(
              child: Row(
                children: [
                  for (final tabWidth in [52.0, 62.0, 58.0, 48.0]) ...[
                    _box(width: tabWidth.w, height: 18.h, radius: 6),
                    SizedBox(width: 18.w),
                  ],
                ],
              ),
            ),
            SizedBox(height: 16.h),
            _shimmer(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8.h,
                  crossAxisSpacing: 8.w,
                  childAspectRatio: 0.68,
                ),
                itemCount: 9,
                itemBuilder: (_, __) => _box(radius: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmer({required Widget child}) {
    return Shimmer.fromColors(
      baseColor: _baseColor,
      highlightColor: _highlightColor,
      child: child,
    );
  }

  Widget _box({double? width, double? height, double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _shapeColor,
        borderRadius: BorderRadius.circular(radius.r),
      ),
    );
  }

  Widget _circle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: _shapeColor,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _ProfileMiniButton extends StatelessWidget {
  const _ProfileMiniButton({
    required this.label,
    required this.backgroundColor,
    this.isLoading = false,
    this.onTap,
  }) : textColor = Colors.white;

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 36.h,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(100.r),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? SizedBox(
                width: 18.w,
                height: 18.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: textColor,
                ),
              )
            : Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

class _ProfileStatsRow extends StatelessWidget {
  const _ProfileStatsRow({required this.stats});

  final List<_ProfileStatData> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        for (int index = 0; index < stats.length; index++) ...[
          Expanded(child: _StatTile(stat: stats[index])),
          if (index < stats.length - 1)
            Container(
              width: 1.w,
              height: 28.h, // Slightly shorter divider
              color: Colors.white.withValues(alpha: 0.1),
            ),
        ],
      ],
    );
  }
}

class _ProfileStatData {
  const _ProfileStatData({
    required this.value,
    required this.label,
    this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback? onTap;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final _ProfileStatData stat;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: stat.onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Scale down instead of wrapping/overflowing on narrow screens.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat.value,
                maxLines: 1,
                softWrap: false,
                style: AppTypography.h2.copyWith(
                  fontSize: 20.sp, // Slightly larger value
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 4.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat.label,
                maxLines: 1,
                softWrap: false,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  color: const Color(0xFF9E9E9E),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class _ProfileTabBar extends StatelessWidget {
//   const _ProfileTabBar({required this.controller});
//
//   final TabController controller;
//
//   @override
//   Widget build(BuildContext context) {
//     final localizations = AppLocalizations.of(context)!;
//
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         TabBar(
//           controller: controller,
//           isScrollable: false,
//           indicator: const BoxDecoration(),
//           labelPadding: EdgeInsets.zero,
//           labelColor: Colors.white,
//           indicatorColor: Colors.transparent,
//           dividerColor: Colors.transparent,
//           unselectedLabelColor: Colors.white.withOpacity(0.45),
//           labelStyle: AppTypography.bodyMedium.copyWith(
//             fontSize: 13.sp,
//             fontWeight: FontWeight.w600,
//           ),
//           unselectedLabelStyle: AppTypography.bodyMedium.copyWith(
//             fontSize: 13.sp,
//             fontWeight: FontWeight.w500,
//           ),
//           tabs: [
//             Tab(
//               child: Text(
//                 localizations.translate('socialProfileTabPosts') ?? 'Your Post',
//                 style: AppTypography.bodyMedium.copyWith(
//                   fontSize: 13.sp,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//             Tab(
//               child: Text(
//                 localizations.translate('socialProfileTabRooms') ?? 'Room',
//                 style: AppTypography.bodyMedium.copyWith(
//                   fontSize: 13.sp,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         Container(
//           height: 3.h,
//           margin: EdgeInsets.symmetric(horizontal: 40.w),
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
//             ),
//             borderRadius: BorderRadius.circular(100.r),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _ProfileTabBar extends StatelessWidget {
//   const _ProfileTabBar({required this.controller});
//
//   final TabController controller;
//
//   @override
//   Widget build(BuildContext context) {
//     return TabBar(
//       controller: controller,
//       isScrollable: true,
//       indicatorColor: Colors.white,
//       tabs: const [
//         Tab(text: "Video"),
//         Tab(text: "Images"),
//         Tab(text: "Audio"),
//         Tab(text: "Rooms"),
//         Tab(text: "All"),
//       ],
//     );
//   }
// }
class _ProfileTabBar extends StatelessWidget {
  const _ProfileTabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: EdgeInsets.zero,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(width: 2.w, color: Colors.white),
        insets: EdgeInsets.symmetric(horizontal: 16.w),
      ),
      labelColor: Colors.white,
      unselectedLabelColor: const Color(0xFF9E9E9E),
      labelStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
      ),
      dividerColor: Colors.transparent,
      tabs: const [
        Tab(text: 'Posts'),
        Tab(text: 'Videos'),
        Tab(text: 'Images'),
        Tab(text: 'Audio'),
        Tab(text: 'LIVE'),
        Tab(text: 'Saved'),
      ],
    );
  }
}

bool _isVideoUrl(String url) {
  final lowerUrl = url.toLowerCase();
  return lowerUrl.endsWith('.mp4') ||
      lowerUrl.endsWith('.mov') ||
      lowerUrl.endsWith('.webm') ||
      lowerUrl.endsWith('.m3u8');
}

class _ProfileGalleryGrid extends StatelessWidget {
  const _ProfileGalleryGrid({
    required this.posts,
    this.isLoading = false,
    this.error,
    this.onRetry,
    this.onPostTap,
    this.controller, // ✅ ADD
  });

  final List<ReelModel> posts;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;
  final void Function(ReelModel post, int index)? onPostTap;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    // if (isLoading) {
    //   return const Center(
    //     child: ThemedLoader(),
    //   );
    // }

    // if (isLoading) {
    //   return Center(child: const CustomGifLoader());
    // }
    if (isLoading && posts.isEmpty) {
      return Center(child: const CustomGifLoader());
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              error!,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: 12.h),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dashboardPink,
                ),
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      );
    }

    if (posts.isEmpty) {
      // return Center(
      //   child: Text(
      //     'No posts yet',
      //     style: AppTypography.bodyMedium.copyWith(
      //       color: Colors.white.withOpacity(0.6),
      //     ),
      //   ),
      // );
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 40.h),
          child: Text("No posts yet", style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return GridView.builder(
      controller: controller, // ✅ IMPORTANT
      padding: EdgeInsets.zero,
      shrinkWrap: false,
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        // mainAxisSpacing: 18.h,
        // crossAxisSpacing: 18.w,
        mainAxisSpacing: 8.h,
        crossAxisSpacing: 8.w,
        childAspectRatio: 0.68,
      ),
      itemCount: posts.length,
      // itemCount: posts.length + 1,
      itemBuilder: (_, index) {
        // if (index == posts.length) {
        //   return const Center(
        //     child: Padding(
        //       padding: EdgeInsets.all(10),
        //       child: CustomGifLoader(),
        //     ),
        //   );
        // }

        if (index >= posts.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: CustomGifLoader(),
            ),
          );
        }
        final post = posts[index];
        // final post = posts[index];
        String? imageUrl = post.coverImage.isNotEmpty
            ? post.coverImage
            : (post.image.isNotEmpty ? post.image.first : null);
        final isAudioPost = AudioPostUtils.isReelAudioPost(
          songImage: post.songImage,
          postType: post.postType,
          songs: post.songs,
          videoUrls: post.videoUrl,
          imageUrls: post.image,
        );
        // bool isVideoThumbnail = false;
        // String? videoUrl;
        // if (!isAudioPost &&
        //     imageUrl != null &&
        //     _isVideoUrl(imageUrl) &&
        //     post.videoUrl.isNotEmpty) {
        //   isVideoThumbnail = true;
        //   videoUrl = post.videoUrl.first;
        //   imageUrl = null;
        // }
        bool isVideoThumbnail = false;
        String? videoUrl;

        if (!isAudioPost && post.videoUrl.isNotEmpty) {
          final hasOverlayImage =
              post.image.isNotEmpty && post.image.first.isNotEmpty;
          final coverLooksLikeVideo =
              post.coverImage.isNotEmpty && _isVideoUrl(post.coverImage);

          if (coverLooksLikeVideo && hasOverlayImage) {
            imageUrl = post.image.first;
          } else if (imageUrl == null || _isVideoUrl(imageUrl)) {
            isVideoThumbnail = true;
            videoUrl = post.videoUrl.first;
            imageUrl = null;
          }
        }
        return _GalleryTile(
          imageUrl: imageUrl,
          videoUrl: videoUrl,
          isVideoThumbnail: isVideoThumbnail,
          isAudioPost: isAudioPost,
          post: post,
          onTap: onPostTap != null ? () => onPostTap!(post, index) : null,
        );
      },
    );
  }
}

class _GalleryTile extends StatelessWidget {
  _GalleryTile({
    this.imageUrl,
    this.videoUrl,
    this.isVideoThumbnail = false,
    this.isAudioPost = false,
    required this.post,
    this.onTap,
  });

  final String? imageUrl;
  final String? videoUrl;
  final bool isVideoThumbnail;
  final bool isAudioPost;
  final ReelModel post;
  final VoidCallback? onTap;

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  Widget _buildAudioProfileTile(ReelModel post) {
    final coverUrl = AudioPostUtils.resolveAudioCoverImageUrl(
      coverImage: post.coverImage,
      imageUrls: post.image,
    );
    final bgColor = AudioPostUtils.parseBackgroundColor(post.songImage);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (coverUrl != null)
          Image.network(
            coverUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => ColoredBox(color: bgColor),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return ColoredBox(color: bgColor);
            },
          )
        else
          ColoredBox(color: bgColor),
        Center(
          child: Icon(Icons.mic_rounded, color: Colors.white, size: 40.w),
        ),
      ],
    );
  }

  final Map<String, Uint8List> _thumbnailCache = {};
  Future<Uint8List?> getVideoThumbnail(String videoUrl) async {
    try {
      if (_thumbnailCache.containsKey(videoUrl)) {
        return _thumbnailCache[videoUrl];
      }

      final bytes = await VideoThumbnail.thumbnailData(
        video: videoUrl,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 300,
        quality: 75,
      );

      if (bytes != null) {
        _thumbnailCache[videoUrl] = bytes;
      }

      return bytes;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          color: const Color(0xFF1A1A1A),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isAudioPost)
                _buildAudioProfileTile(post)
              else if (isVideoThumbnail && videoUrl != null)
                FutureBuilder<Uint8List?>(
                  future: getVideoThumbnail(videoUrl!),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done &&
                        snapshot.data != null) {
                      return Image.memory(
                        snapshot.data!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      );
                    }
                    return Container(color: Colors.grey[800]);
                  },
                )
              else if (imageUrl != null && imageUrl!.isNotEmpty)
                Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                )
              else
                Container(color: Colors.grey[800]),

              /// 🎥 VIDEO PLAY ICON IN CENTER
              if (isVideoThumbnail)
                Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32.w,
                  ),
                ),

              /// VIEW COUNT AT BOTTOM LEFT
              Positioned(
                left: 10.w,
                bottom: 10.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      color: Colors.white,
                      size: 14.w,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _formatCount(post.viewCount ?? 0),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomGrid extends StatelessWidget {
  const _RoomGrid({required this.rooms, this.isLoading = false, this.error})
    : onRetry = null;

  final List<RoomModel> rooms;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: ThemedLoader());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              error!,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: 12.h),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dashboardPink,
                ),
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      );
    }

    if (rooms.isEmpty) {
      return Center(
        child: Text(
          'No rooms yet',
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: false,
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 18.h,
        crossAxisSpacing: 18.w,
        childAspectRatio: 0.68,
      ),
      itemCount: rooms.length,
      itemBuilder: (_, index) => _RoomCard(room: rooms[index]),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});

  final RoomModel room;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Stack(
        children: [
          Positioned.fill(child: Container(color: Colors.white)),
          Positioned.fill(
            child: room.coverImage.isNotEmpty
                ? Image.network(
                    room.coverImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.withValues(alpha: 0.3),
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.white.withValues(alpha: 0.5),
                          size: 24.w,
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey.withValues(alpha: 0.3),
                    child: Icon(
                      Icons.image,
                      color: Colors.white.withValues(alpha: 0.5),
                      size: 24.w,
                    ),
                  ),
          ),
          if (room.roomName.isNotEmpty || room.title.isNotEmpty)
            Positioned(
              left: 5.w,
              bottom: 10.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (room.roomName.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 11.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2623),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        room.roomName,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
