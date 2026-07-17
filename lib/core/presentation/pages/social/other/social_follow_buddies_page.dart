import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/providers/other_users_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/providers/people_you_may_know_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_bottom_navigation_bar.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/dashboard_header.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

/// Page showing user suggestions to follow
class SocialFollowBuddiesPage extends StatefulWidget {
  const SocialFollowBuddiesPage({super.key});

  @override
  State<SocialFollowBuddiesPage> createState() => _SocialFollowBuddiesPageState();
}

class _SocialFollowBuddiesPageState extends State<SocialFollowBuddiesPage> {
  void _onTabSelected(BuildContext context, int index) {
    // Handle location icon (index 5) - navigate to map page
    if (index == 5) {
      context.push(AppRoutes.socialMap);
      return;
    }
    // Navigate to dashboard with the selected tab index
    // The dashboard will handle showing the appropriate content
    context.go('${AppRoutes.dashboard}?tab=$index');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Column(
        children: [
          DashboardHeader(
            localizations: localizations,
            onServicesTap: () => context.push(AppRoutes.mainNavigation),
            onTabSelected: (index) => _onTabSelected(context, index),
            selectedTabIndex: 4,
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 7.h),
            decoration: BoxDecoration(
              color: Colors.black,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.32),
                  blurRadius: 15.r,
                  offset: Offset(0, -4.h),
                ),
              ],
            ),
            topSpacing: 36.h,
            separatorWidth: 10.w,
          ),
          Expanded(
            child: ChangeNotifierProvider<PeopleYouMayKnowProvider>.value(
              value: di.sl<PeopleYouMayKnowProvider>(),
              child: FollowBuddiesList(localizations: localizations),
            ),
          ),
          SocialBottomNavigationBar(
            currentIndex: 4,
            onItemTap: (index) {
              // Handle navigation
            },
            localizations: localizations,
          ),
        ],
      ),
    );
  }
}

class FollowBuddiesList extends StatefulWidget {
  const FollowBuddiesList({super.key, required this.localizations});

  final AppLocalizations localizations;

  @override
  State<FollowBuddiesList> createState() => _FollowBuddiesListState();
}

class _FollowBuddiesListState extends State<FollowBuddiesList> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';


  /// Users removed from list
  final Set<String> _removedUsers = {};

  /// Users currently followed (UI State)
  final Set<String> _followedUsers = {};

  /// Expanded friend section
  final Set<String> _expandedUsers = {};


  bool _isFollowed(String id) => _followedUsers.contains(id);

  bool _isExpanded(String id) => _expandedUsers.contains(id);

  void _removeSuggestion(String id) {
    setState(() {
      _removedUsers.add(id);
    });
  }

  void _unfollowSuggestion(String id) {
    print("====================================");
    print("UNFOLLOW USER");
    print("UserId : $id");
    print("====================================");

    setState(() {
      _followedUsers.remove(id);
      _expandedUsers.remove(id);
    });
  }


  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    // Load both friend requests and other users on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  Future<void> _loadAllData() async {
    final friendRequestProvider = context.read<FriendRequestProvider>();
    final otherUsersProvider = context.read<OtherUsersProvider>();
    await Future.wait([
      friendRequestProvider.loadFriendRequests(),
      otherUsersProvider.loadOtherUsers(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<
      FriendRequestProvider,
      OtherUsersProvider,
      PeopleYouMayKnowProvider
    >(
      builder:
          (
            context,
            friendRequestProvider,
            otherUsersProvider,
            peopleYouMayKnowProvider,
            _,
          ) {
            // Show loading indicator only on initial load
            final isLoading =
                friendRequestProvider.isLoading || otherUsersProvider.isLoading;
            final hasData =
                friendRequestProvider.pendingFriendRequests.isNotEmpty ||
                otherUsersProvider.otherUsers.isNotEmpty;

            if (isLoading && !hasData) {
              return const FollowBuddiesShimmer();

              // return const Center(
              //   child: ThemedLoader(useLightColor: true),
              // );
            }

            // Show error state if both have errors
            final hasError =
                friendRequestProvider.error != null &&
                otherUsersProvider.error != null &&
                !hasData;
            if (hasError) {
              return _buildErrorState();
            }

            return RefreshIndicator(
              onRefresh: _loadAllData,
              color: Colors.white,
              backgroundColor: const Color(0xFF2A2623),
              child: _buildContent(
                friendRequestProvider,
                otherUsersProvider,
                peopleYouMayKnowProvider,
              ),
            );
          },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.84.w, vertical: 100.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.w,
              color: Colors.red.withOpacity(0.7),
            ),
            SizedBox(height: 16.h),
            Text(
              'Error loading data',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 8.h),
            TextButton(
              onPressed: _loadAllData,
              child: Text(
                'Retry',
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    FriendRequestProvider friendRequestProvider,
    OtherUsersProvider otherUsersProvider,
    PeopleYouMayKnowProvider peopleYouMayKnowProvider,
  ) {
    final friendRequests = friendRequestProvider.pendingFriendRequests;
    final otherUsers = otherUsersProvider.otherUsers;

    // Filter by search
    final filteredFriendRequests = _searchQuery.isEmpty
        ? friendRequests
        : friendRequests.where((r) {
            final name = '${r.sender.firstName} ${r.sender.lastName}'
                .toLowerCase();
            return name.contains(_searchQuery);
          }).toList();
    final filteredOtherUsers = _searchQuery.isEmpty
        ? otherUsers
        : otherUsers.where((u) {
            final name = '${u.firstName} ${u.lastName}'.toLowerCase();
            return name.contains(_searchQuery);
          }).toList();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title text
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              'Follow your buddies to\nwatch their videos',
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 12.h),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(
                  30.r,
                ), // 🔥 yaha control karo radius
              ),
              child: TextField(
                controller: _searchController,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: 'Search friends...',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    color: Colors.white.withOpacity(0.5),
                  ),

                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.white.withOpacity(0.6),
                    size: 22.w,
                  ),

                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: Colors.white.withOpacity(0.6),
                            size: 20.w,
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,

                  // 🔥 REMOVE ALL BORDERS
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,

                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          _buildFacebookFriendsSection(),

          if (filteredOtherUsers.isNotEmpty) ...[
            _buildOtherUsersList(
              otherUsersProvider,
              filteredOtherUsers,
              peopleYouMayKnowProvider,
            ),
            if (otherUsersProvider.hasNextPage && _searchQuery.isEmpty) ...[
              SizedBox(height: 16.h),
              _buildLoadMoreButton(otherUsersProvider),
              SizedBox(height: 24.h),
            ],
          ] else if (filteredFriendRequests.isEmpty &&
              filteredOtherUsers.isEmpty) ...[
            _buildEmptyState(isSearch: _searchQuery.isNotEmpty),
          ],
        ],
      ),
    );
  }


  Widget _buildFacebookFriendsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.r)),
      child: Row(
        children: [
          // Facebook icon
          Container(
            width: 50.w,
            height: 50.w,
            decoration: const BoxDecoration(
              color: Color(0xFF1877F2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.facebook, color: Colors.white, size: 32.w),
          ),
          SizedBox(width: 12.w),
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Facebook Friends',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Find friends on facebook',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                SizedBox(height: 8.h),
                // Find button
                SizedBox(
                  width: double.infinity,
                  height: 36.h,
                  child: ElevatedButton(
                    onPressed: () {
                      // Handle Facebook find friends
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF9246B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                    ),
                    child: Text(
                      'Find',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        height: 1,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({bool isSearch = false}) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 100.h),
        child: Column(
          children: [
            Icon(
              isSearch ? Icons.search_off : Icons.people_outline,
              size: 64.w,
              color: Colors.white.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              isSearch
                  ? 'No friends match your search'
                  : 'No suggestions available',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 8.h),
            if (!isSearch)
              Text(
                'Pull down to refresh',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherUsersList(
    OtherUsersProvider provider,
    List otherUsers,
    PeopleYouMayKnowProvider peopleYouMayKnowProvider,
  ) {

    return ListView.builder(
      key: ValueKey(_followedUsers.join(',')),
      shrinkWrap: true,
      // physics: const ClampingScrollPhysics(),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: otherUsers.length,
      itemBuilder: (context, index) {
        final user = otherUsers[index];
        final userName = '${user.firstName} ${user.lastName}';

        if (_removedUsers.contains(user.id)) {
          return const SizedBox.shrink();
        }

        return _FriendSuggestionItem(
          key: ValueKey(
            "${user.id}_${_isFollowed(user.id)}_${_isExpanded(user.id)}",
          ),
          userId: user.id,
          name: userName,
          userImage: user.userImage,

          isFollowed: _isFollowed(user.id),
          // isExpanded: _isExpanded(user.id),

          isExpanded:
          _isExpanded(user.id) &&
              peopleYouMayKnowProvider.sourceUserId ==
                  user.userId.toString(),
          onRemove: () {
            _removeSuggestion(user.id);
          },

          // onFollow: () {
          //   _followSuggestion(user.id);
          // },
          onFollow: () async {

            print("============= FOLLOW =============");
            print("User : $userName");
            print("Mongo Id : ${user.id}");
            print("User Id : ${user.userId}");
            print("==================================");

            await _handleFollow(
              provider,
              user.id,
              peopleYouMayKnowProvider,
              user.userId.toString(),
              userName,
            );

          },

          onUnfollow: () {
            _unfollowSuggestion(user.id);
          },

          onProfileTap: () {
            print("OPEN PROFILE ${user.id}");

            _navigateToUserProfile(
              context,
              userId: user.userId.toString(),
              userName: userName,
              userAvatar: user.userImage ?? "",
            );
          },


          friendsWidget: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: _isExpanded(user.id)
                ? Consumer<PeopleYouMayKnowProvider>(
              builder: (_, provider, __) {
                return provider.isLoading
                    ? const SizedBox(
                  height: 120,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
                    : _buildFriendsOfUserList(provider);
              },
            )
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }


  Widget _buildFriendsOfUserList(PeopleYouMayKnowProvider provider) {
    if (provider.isLoading) {
      return const FollowBuddiesShimmer();
    }

    final friends = provider.friendsOfUser;

    if (friends.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Text(
          "No friends found",
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white54,
            fontSize: 13.sp,
          ),
        ),
      );
    }

    return SizedBox(
      height: 140.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        primary: false,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: friends.length,
        separatorBuilder: (_, __) => SizedBox(width: 16.w),
        itemBuilder: (context, index) {
          final friend = friends[index];

          return _FriendsOfUserHorizontalItem(
            name:
            "${friend.firstName ?? ""} ${friend.lastName ?? ""}".trim(),
            userImage: friend.userImage,
            onFollow: () {
              _handleFollowFriendOfUser(
                provider,
                friend.id,
                "${friend.firstName ?? ""} ${friend.lastName ?? ""}",
              );
            },
            onProfileTap: () {
              _navigateToUserProfile(
                context,
                userId: friend.userId.toString(),
                userName:
                "${friend.firstName ?? ""} ${friend.lastName ?? ""}",
                userAvatar: friend.userImage ?? "",
              );
            },
          );
        },
      ),
    );
  }
  Future<void> _handleFollowFriendOfUser(
    PeopleYouMayKnowProvider peopleYouMayKnowProvider,
    String userId,
    String userName,
  ) async {
    final friendRequestProvider = context.read<FriendRequestProvider>();
    final success = await friendRequestProvider.sendRequest(userId);
    if (!mounted) return;
    final alreadySent = friendRequestProvider.isFriendRequestAlreadySent;

    if (success || alreadySent) {
      peopleYouMayKnowProvider.removeUser(userId);
      if (success) {
        // AppSnackbar.showSuccess('Friend request sent', context: context);
      } else {
        AppSnackbar.showInfo(
          friendRequestProvider.sendRequestFailureMessage,
          context: context,
        );
      }
    } else {
      AppSnackbar.showError(
        friendRequestProvider.sendRequestFailureMessage,
        context: context,
      );
    }
  }

  Widget _buildLoadMoreButton(OtherUsersProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: provider.isLoadingMore
              ? null
              : provider.loadMoreOtherUsers,
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            backgroundColor: const Color(0xFF2A2623),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
          ),
          child: provider.isLoadingMore
              ? SizedBox(
                  height: 20.h,
                  width: 20.w,
                  child: const ThemedLoader(
                    useLightColor: true,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  'Load more',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _handleAccept(
    FriendRequestProvider provider,
    String requestId,
    PeopleYouMayKnowProvider peopleYouMayKnowProvider,
    String followedUserId,
    String followedUserName,
  ) async {
    final success = await provider.acceptRequest(requestId);
    if (!mounted) return;

    if (success) {
      await peopleYouMayKnowProvider.loadFriendsOfUser(
        followedUserId,
        userName: followedUserName,
      );
      if (mounted) {
        // AppSnackbar.showSuccess('Now following', context: context);
      }
    } else {
      AppSnackbar.showError(
        provider.error?.message ?? 'Failed to follow',
        context: context,
      );
    }
  }

  Future<void> _handleReject(
    FriendRequestProvider provider,
    String requestId,
  ) async {
    final success = await provider.rejectRequest(requestId);
    if (!mounted) return;

    if (success) {
      AppSnackbar.showSuccess('Removed from requests', context: context);
    } else {
      AppSnackbar.showError(
        provider.error?.message ?? 'Failed to remove',
        context: context,
      );
    }
  }


  Future<void> _handleFollow(
      OtherUsersProvider provider,
      String mongoId,
      PeopleYouMayKnowProvider peopleProvider,
      String userId,
      String userName,
      ) async {

    final friendRequestProvider =
    context.read<FriendRequestProvider>();

    print("=========== SEND REQUEST ==========");
    print(userId);

    final success =
    await friendRequestProvider.sendRequest(mongoId);

    if (!mounted) return;

    final already =
        friendRequestProvider.isFriendRequestAlreadySent;

    if (success || already) {

      print("Friend Request Success");

      setState(() {
        _followedUsers.add(mongoId);
        _expandedUsers.add(mongoId);
      });

      await peopleProvider.loadFriendsOfUser(
        userId,
        userName: userName,
      );
      if (!mounted) return;

      setState(() {});
      print("============= AFTER LOAD =============");
      print("Source User : ${peopleProvider.sourceUserId}");
      print("Friends : ${peopleProvider.friendsOfUser.length}");

      for (final friend in peopleProvider.friendsOfUser) {
        print("${friend.firstName} ${friend.lastName}");
      }

      print("======================================");

      print(
        "Friends Loaded : ${peopleProvider.friendsOfUser.length}",
      );
      print(_expandedUsers);
      print(mongoId);
      print(userId);
      print(peopleProvider.sourceUserId);

    } else {

      AppSnackbar.showError(
        friendRequestProvider.sendRequestFailureMessage,
        context: context,
      );

    }
  }
  void _navigateToUserProfile(
    BuildContext context, {
    required String userId,
    required String userName,
    required String userAvatar,
  }) {
    context.push(
      AppRoutes.socialUserProfile,
      extra: {'userId': userId, 'userName': userName, 'userAvatar': userAvatar},
    );
  }
}

// class _FriendsOfUserHorizontalItem extends StatefulWidget {
//   const _FriendsOfUserHorizontalItem({
//     required this.name,
//     this.userImage,
//     required this.onFollow,
//     this.onProfileTap,
//     this.isRequestSent = false,
//   });
//
//   final String name;
//   final String? userImage;
//   final VoidCallback onFollow;
//   final VoidCallback? onProfileTap;
//   final bool isRequestSent;
//
//   @override
//   State<_FriendsOfUserHorizontalItem> createState() => _FriendsOfUserHorizontalItemState();
// }
//
// class _FriendsOfUserHorizontalItemState extends State<_FriendsOfUserHorizontalItem> {
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 76.w,
//       child: Column(
//         children: [
//           SizedBox(
//             width: 62.w,
//             height: 62.w,
//             child: Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 /// Avatar
//                 GestureDetector(
//                   onTap: widget.onProfileTap,
//                   child: Container(
//                     width: 56.w,
//                     height: 56.w,
//                     decoration: const BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Color(0xFF5A5A5A),
//                     ),
//                     child: ClipOval(
//                       child: widget.userImage != null && widget.userImage!.isNotEmpty
//                           ? Image.network(
//                         widget.userImage!,
//                         fit: BoxFit.cover,
//                         errorBuilder: (_, __, ___) =>
//                             _buildPlaceholderAvatar(),
//                       )
//                           : _buildPlaceholderAvatar(),
//                     ),
//                   ),
//                 ),
//
//                 /// Follow Button (same as Figma)
//                 Positioned(
//                   left: 0,
//                   right: 0,
//                   bottom: -2,
//                   child: Center(
//                     child: GestureDetector(
//                       onTap: widget.onFollow,
//                       child: Container(
//                         width: 26.w,
//                         height: 26.w,
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFFF2D73),
//                           shape: BoxShape.circle,
//                           border: Border.all(
//                             color: Colors.black,
//                             width: 2,
//                           ),
//                         ),
//                         child: Icon(
//                           Icons.add,
//                           color: Colors.white,
//                           size: 16.sp,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           SizedBox(height: 4.h),
//
//           SizedBox(
//             height: 34.h,
//             child: Text(
//               widget.name,
//               textAlign: TextAlign.center,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//               style: AppTypography.bodyMedium.copyWith(
//                 color: Colors.white,
//                 fontSize: 12.sp,
//                 fontWeight: FontWeight.w500,
//                 height: 1.2,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPlaceholderAvatar() {
//     return Container(
//       color: const Color(0xFF5A5A5A),
//       child: Icon(
//         Icons.person,
//         color: Colors.white54,
//         size: 26.sp,
//       ),
//     );
//   }
// }

class _FriendsOfUserHorizontalItem extends StatefulWidget {
  const _FriendsOfUserHorizontalItem({
    required this.name,
    this.userImage,
    required this.onFollow,
    this.onProfileTap,
    this.isRequestSent = false,
  });

  final String name;
  final String? userImage;
  final VoidCallback onFollow;
  final VoidCallback? onProfileTap;
  final bool isRequestSent;

  @override
  State<_FriendsOfUserHorizontalItem> createState() =>
      _FriendsOfUserHorizontalItemState();
}

class _FriendsOfUserHorizontalItemState
    extends State<_FriendsOfUserHorizontalItem> {

  late bool _requestSent;

  @override
  void initState() {
    super.initState();
    _requestSent = widget.isRequestSent;
  }

  void _onFollowTap() {
    if (_requestSent) return;

    setState(() {
      _requestSent = true;
    });

    widget.onFollow();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76.w,
      child: Column(
        children: [
          SizedBox(
            width: 62.w,
            height: 62.w,
            child: Stack(
              clipBehavior: Clip.none,
              children: [

                GestureDetector(
                  onTap: widget.onProfileTap,
                  child: Container(
                    width: 56.w,
                    height: 56.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF5A5A5A),
                    ),
                    child: ClipOval(
                      child: widget.userImage != null &&
                          widget.userImage!.isNotEmpty
                          ? Image.network(
                        widget.userImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildPlaceholderAvatar(),
                      )
                          : _buildPlaceholderAvatar(),
                    ),
                  ),
                ),

                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -2,
                  child: Center(
                    child: GestureDetector(
                      onTap: _onFollowTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 26.w,
                        height: 26.w,
                        decoration: BoxDecoration(
                          color: _requestSent
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFFFF2D73),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _requestSent
                              ? Icons.check
                              : Icons.add,
                          color: Colors.white,
                          size: 16.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 4.h),

          SizedBox(
            height: 34.h,
            child: Text(
              widget.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderAvatar() {
    return Container(
      color: const Color(0xFF5A5A5A),
      child: Icon(
        Icons.person,
        color: Colors.white54,
        size: 26.sp,
      ),
    );
  }
}
class _FriendSuggestionItem extends StatefulWidget {
  const _FriendSuggestionItem({
    super.key,
    required this.name,
    this.userImage,
    this.onRemove,
    required this.onFollow,
    this.showRemoveButton = true,
    this.acceptLabel = 'Follow',
    this.rejectLabel = 'Remove',
    this.onProfileTap,

    required this.userId,
    this.onUnfollow,
    required this.isFollowed,
    required this.isExpanded,
    this.friendsWidget,
  });

  final String name;
  final String? userImage;
  final VoidCallback? onRemove;
  final VoidCallback onFollow;
  final bool showRemoveButton;
  final String acceptLabel;
  final String rejectLabel;
  final VoidCallback? onProfileTap;


  final String userId;
  final bool isFollowed;
  final bool isExpanded;
  final Widget? friendsWidget;
  final VoidCallback? onUnfollow;

  @override
  State<_FriendSuggestionItem> createState() => _FriendSuggestionItemState();
}

class _FriendSuggestionItemState extends State<_FriendSuggestionItem> {
  @override
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onProfileTap,
                child: Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Color(0xFFF9246B),
                      width: 2.w,
                    ),
                  ),
                  child: ClipOval(
                    child: widget.userImage != null &&
                        widget.userImage!.isNotEmpty
                        ? Image.network(
                      widget.userImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildPlaceholderAvatar(),
                    )
                        : _buildPlaceholderAvatar(),
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onProfileTap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'People you may know',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),

                    if (widget.isFollowed)
                      GestureDetector(
                        onTap: widget.onUnfollow,
                        child: Container(
                          height: 36.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF141414),
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(
                              color: const Color(0xFF2D2D2D),
                            ),
                          ),
                          child: Text(
                            "Unfollow",
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: widget.onRemove,
                              child: Container(
                                height: 36.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF141414),
                                  borderRadius: BorderRadius.circular(24.r),
                                  border: Border.all(
                                    color: const Color(0xFF2D2D2D),
                                  ),
                                ),
                                child: Text(
                                  widget.rejectLabel,
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(width: 12.w),

                          Expanded(
                            child: GestureDetector(
                              onTap: widget.onFollow,
                              child: Container(
                                height: 36.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9246B),
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                                child: Text(
                                  "Follow",
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),

          if (widget.isFollowed) ...[
            SizedBox(height: 16.h),

            Padding(
              padding: EdgeInsets.only(left: 62.w),
              child: Text(
                "Friends of ${widget.name}",
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),

            SizedBox(height: 12.h),

            Padding(
              padding: EdgeInsets.only(left: 30.w),
              child: widget.friendsWidget ?? const SizedBox(),
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildPlaceholderAvatar() {
    return Container(
      color: Colors.grey[700],
      child: Icon(Icons.person, size: 28.w, color: Colors.grey[400]),
    );
  }
}

class FollowBuddiesShimmer extends StatelessWidget {
  const FollowBuddiesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: 8,
      itemBuilder: (_, __) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              // Avatar
              Shimmer.fromColors(
                baseColor: Color(0xFF2A2A2A),
                highlightColor: Color(0xFF3A3A3A),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Text + Button
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    shimmerBox(width: 120, height: 14),
                    const SizedBox(height: 6),
                    shimmerBox(width: 180, height: 12),
                    const SizedBox(height: 10),
                    shimmerBox(width: double.infinity, height: 32),
                  ],
                ),
              ),
            ],
          ),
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
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
