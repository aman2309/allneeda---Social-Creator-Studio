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
class SocialFollowBuddiesPage extends StatelessWidget {
  const SocialFollowBuddiesPage({super.key});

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


  bool _isRemoved(String id) => _removedUsers.contains(id);

  bool _isFollowed(String id) => _followedUsers.contains(id);

  bool _isExpanded(String id) => _expandedUsers.contains(id);

  void _removeSuggestion(String id) {
    print("====================================");
    print("REMOVE USER");
    print("UserId : $id");
    print("====================================");

    setState(() {
      _removedUsers.add(id);
    });
  }

  void _followSuggestion(String id) {
    print("====================================");
    print("FOLLOW USER");
    print("UserId : $id");
    print("====================================");

    setState(() {
      _followedUsers.add(id);
      _expandedUsers.add(id);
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
          // Friends of [Name] section (after follow/follow back)
          if (peopleYouMayKnowProvider.hasFriendsOfUser) ...[
            _buildSectionTitle(
              'Friends of ${peopleYouMayKnowProvider.sourceUserName ?? 'user'}',
            ),
            SizedBox(height: 12.h),
            _buildFriendsOfUserList(peopleYouMayKnowProvider),
            SizedBox(height: 24.h),
          ],
          // Facebook Friends Section
          _buildFacebookFriendsSection(),
          // if (peopleYouMayKnowProvider.hasFriendsOfUser) ...[
          //   _buildSectionTitle(
          //     'Friends of ${peopleYouMayKnowProvider.sourceUserName ?? 'user'}',
          //   ),
          //   SizedBox(height: 12.h),
          //   _buildFriendsOfUserList(peopleYouMayKnowProvider),
          //   SizedBox(height: 24.h),
          // ],

          // My Friend Requests Section
          if (filteredFriendRequests.isNotEmpty) ...[
            _buildSectionTitle('Friend Requests'),
            SizedBox(height: 12.h),
            _buildFriendRequestsList(
              friendRequestProvider,
              filteredFriendRequests,
              peopleYouMayKnowProvider,
            ),
            SizedBox(height: 24.h),
          ],
          // Other Profiles Section
          if (filteredOtherUsers.isNotEmpty) ...[
            // _buildSectionTitle('May Know'),
            // SizedBox(height: 12.h),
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Text(
        title,
        style: AppTypography.bodyLarge.copyWith(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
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

  Widget _buildFriendRequestsList(
    FriendRequestProvider provider,
    List friendRequests,
    PeopleYouMayKnowProvider peopleYouMayKnowProvider,
  ) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: friendRequests.length,
      itemBuilder: (context, index) {
        final request = friendRequests[index];
        final userToShow = request.sender;
        final userName = '${userToShow.firstName} ${userToShow.lastName}';

        final localizations = AppLocalizations.of(context)!;
        return _FriendSuggestionItem(
          name: userName,
          userImage: userToShow.userImage,
          onRemove: () => _handleReject(provider, request.id),
          onFollow: () => _handleAccept(
            provider,
            request.id,
            peopleYouMayKnowProvider,
            userToShow.userId.toString(),
            userName,
          ),
          acceptLabel: localizations.translate('inboxAccept') ?? 'Accept',
          rejectLabel: localizations.translate('inboxReject') ?? 'Reject',
          onProfileTap: () => _navigateToUserProfile(
            context,
            userId: userToShow.userId.toString(),
            userName: userName,
            userAvatar: userToShow.userImage ?? '',
          ), userId: '', isFollowed: true, isExpanded: true,
        );
      },
    );
  }

  // Widget _buildOtherUsersList(
  //   OtherUsersProvider provider,
  //   List otherUsers,
  //   PeopleYouMayKnowProvider _,
  // ) {
  //   return ListView.builder(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     itemCount: otherUsers.length,
  //     itemBuilder: (context, index) {
  //       final user = otherUsers[index];
  //       final userName = '${user.firstName} ${user.lastName}';
  //
  //       return _FriendSuggestionItem(
  //         name: userName,
  //         userImage: user.userImage,
  //         onFollow: () => _handleFollow(provider, user.id),
  //         showRemoveButton: false,
  //       );
  //     },
  //   );
  // }

  Widget _buildOtherUsersList(
    OtherUsersProvider provider,
    List otherUsers,
    PeopleYouMayKnowProvider peopleYouMayKnowProvider,
  ) {

    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: otherUsers.length,
      itemBuilder: (context, index) {
        final user = otherUsers[index];
        final userName = '${user.firstName} ${user.lastName}';

        if (_removedUsers.contains(user.id)) {
          return const SizedBox.shrink();
        }
        // return _FriendSuggestionItem(
        //   name: userName,
        //   userImage: user.userImage,
        //
        //   // ✅ MAIN FIX (DON'T MISS THIS)
        //   onProfileTap: () {
        //     print("✅ CALLING NAVIGATION FROM OTHER USERS");
        //     print("✅ Mongo ID ========>${user.id.toString()}");
        //     print("✅  ID ========>${user.userId.toString()}");
        //
        //     _navigateToUserProfile(
        //       context,
        //       userId: user.userId.toString(),
        //       userName: userName,
        //       userAvatar: user.userImage ?? '',
        //     );
        //   },
        //
        //   onFollow: () => _handleFollow(provider, user.id),
        //   showRemoveButton: false,
        // );
        return _FriendSuggestionItem(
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

          // friendsWidget: _isExpanded(user.id)
          //     ? _buildFriendsOfUserList(peopleYouMayKnowProvider)
          //     : null,

          // friendsWidget:
          // _isExpanded(user.id) &&
          //     peopleYouMayKnowProvider.sourceUserId ==
          //         user.userId.toString()
          //     ? _buildFriendsOfUserList(peopleYouMayKnowProvider)
          //     : null,
          friendsWidget:
          _isExpanded(user.id) &&
              peopleYouMayKnowProvider.sourceUserId ==
                  user.userId.toString()
              ? Consumer<PeopleYouMayKnowProvider>(
            builder: (context, provider, child) {
              print(
                  "FRIENDS REBUILD -> ${provider.friendsOfUser.length}");

              return _buildFriendsOfUserList(provider);
            },
          )
              : null,

        );
      },
    );
  }

  // Widget _buildFriendsOfUserList(PeopleYouMayKnowProvider provider) {
  //   if (provider.isLoading) {
  //     // return const Padding(
  //     //   padding: EdgeInsets.all(24.0),
  //     //   child: Center(
  //     //     child: ThemedLoader(useLightColor: true),
  //     //   ),
  //     // );
  //     return const FollowBuddiesShimmer();
  //   }
  //   final friends = provider.friendsOfUser;
  //   return SizedBox(
  //     height: 130.h,
  //     child: ListView.builder(
  //       scrollDirection: Axis.horizontal,
  //       padding: EdgeInsets.symmetric(horizontal: 16.w),
  //       itemCount: friends.length,
  //       itemBuilder: (context, index) {
  //         final user = friends[index];
  //         final userName = '${user.firstName} ${user.lastName}';
  //         return _FriendsOfUserHorizontalItem(
  //           name: userName,
  //           userImage: user.userImage,
  //           onFollow: () =>
  //               _handleFollowFriendOfUser(provider, user.id, userName),
  //           onProfileTap: () => _navigateToUserProfile(
  //             context,
  //             userId: user.userId.toString(),
  //             userName: userName,
  //             userAvatar: user.userImage ?? '',
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }

  Widget _buildFriendsOfUserList(PeopleYouMayKnowProvider provider) {
    print("================================");
    print("BUILD FRIEND LIST");
    print("Loading : ${provider.isLoading}");
    print("Friends : ${provider.friendsOfUser.length}");
    print("================================");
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
      height: 125.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: friends.length,
        separatorBuilder: (_, __) => SizedBox(width: 14.w),
        itemBuilder: (context, index) {
          final friend = friends[index];
          final friendName =
          "${friend.firstName ?? ""} ${friend.lastName ?? ""}".trim();

          print("========== FRIEND ==========");
          print("Name : $friendName");
          print("Id   : ${friend.id}");
          print("============================");

          return _FriendsOfUserHorizontalItem(
            name: friendName,
            userImage: friend.userImage,
            onFollow: () {
              print("FOLLOW FRIEND -> ${friend.id}");
              _handleFollowFriendOfUser(
                provider,
                friend.id,
                friendName,
              );
            },
            onProfileTap: () {
              print("OPEN FRIEND PROFILE -> ${friend.userId}");

              _navigateToUserProfile(
                context,
                userId: friend.userId.toString(),
                userName: friendName,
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
        AppSnackbar.showSuccess('Friend request sent', context: context);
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

  // Future<void> _handleFollow(OtherUsersProvider provider, String userId) async {
  //   final friendRequestProvider = context.read<FriendRequestProvider>();
  //   final success = await friendRequestProvider.sendRequest(userId);
  //   if (!mounted) return;
  //   final alreadySent = friendRequestProvider.isFriendRequestAlreadySent;
  //
  //   if (success || alreadySent) {
  //     // Remove user from suggestions list after successful friend request
  //     provider.removeUser(userId);
  //     if (alreadySent) {
  //       AppSnackbar.showInfo(
  //         friendRequestProvider.sendRequestFailureMessage,
  //         context: context,
  //       );
  //     }
  //     // AppSnackbar.showSuccess('Friend request sent', context: context);
  //   } else {
  //     AppSnackbar.showError(
  //       friendRequestProvider.sendRequestFailureMessage,
  //       context: context,
  //     );
  //   }
  // }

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

class _FriendsOfUserHorizontalItem extends StatelessWidget {
  const _FriendsOfUserHorizontalItem({
    required this.name,
    this.userImage,
    required this.onFollow,
    this.onProfileTap,
  });

  final String name;
  final String? userImage;
  final VoidCallback onFollow;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onProfileTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red, width: 2.w),
              ),
              child: ClipOval(
                child: userImage != null && userImage!.isNotEmpty
                    ? Image.network(
                        userImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholderAvatar();
                        },
                      )
                    : _buildPlaceholderAvatar(),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          SizedBox(
            width: 70.w,
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 6.h),
          GestureDetector(
            onTap: onFollow,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.person_add_alt_1,
                size: 14.w,
                color: Colors.white,
              ),
            ),
          ),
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

class _FriendSuggestionItem extends StatelessWidget {
  const _FriendSuggestionItem({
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
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          // User avatar - tappable to open profile
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onProfileTap,
            child: Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red, width: 2.w),
              ),
              child: ClipOval(
                child: userImage != null && userImage!.isNotEmpty
                    ? Image.network(
                        userImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholderAvatar();
                        },
                      )
                    : _buildPlaceholderAvatar(),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // User info - name/description tappable to open profile
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onProfileTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'PeopleYou may know',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                // // Buttons row
                // showRemoveButton && onRemove != null
                //     ? Row(
                //   children: [
                //     // Remove Button
                //     Expanded(
                //       child: GestureDetector(
                //         onTap: onRemove,
                //         child: Container(
                //           height: 36.h,
                //           alignment: Alignment.center,
                //           decoration: BoxDecoration(
                //             color: const Color(0xFF141414),
                //             borderRadius: BorderRadius.circular(24.r),
                //             border: Border.all(
                //               color: const Color(0xFF2D2D2D),
                //               width: 1,
                //             ),
                //           ),
                //           child: Text(
                //             rejectLabel,
                //             style: AppTypography.bodyMedium.copyWith(
                //               fontSize: 16.sp,
                //               fontWeight: FontWeight.w600,
                //               color: Colors.white,
                //             ),
                //           ),
                //         ),
                //       ),
                //     ),
                //
                //     SizedBox(width: 12.w),
                //
                //     // Follow Button
                //     Expanded(
                //       child: GestureDetector(
                //         onTap: onFollow,
                //         child: Container(
                //           height: 36.h,
                //           alignment: Alignment.center,
                //           decoration: BoxDecoration(
                //             color: const Color(0xFFFF2D73), // Pink like design
                //             borderRadius: BorderRadius.circular(24.r),
                //           ),
                //           child: Text(
                //             acceptLabel,
                //             style: AppTypography.bodyMedium.copyWith(
                //               fontSize: 16.sp,
                //               fontWeight: FontWeight.w600,
                //               color: Colors.white,
                //             ),
                //           ),
                //         ),
                //       ),
                //     ),
                //   ],
                // )
                //     : GestureDetector(
                //         onTap: onFollow,
                //         child: Container(
                //           padding: EdgeInsets.symmetric(vertical: 8.h),
                //           decoration: BoxDecoration(
                //             color: const Color(0xFFE53935),
                //             borderRadius: BorderRadius.circular(20.r),
                //           ),
                //           child: Center(
                //             child: Text(
                //               acceptLabel,
                //               style: AppTypography.bodyMedium.copyWith(
                //                 fontSize: 13.sp,
                //                 fontWeight: FontWeight.w500,
                //                 color: Colors.white,
                //               ),
                //             ),
                //           ),
                //         ),
                //       ),
                // Buttons
                if (isFollowed) ...[
                  GestureDetector(
                    onTap: onUnfollow,
                    child: Container(
                      height: 36.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF141414),
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(
                          color: const Color(0xFF2D2D2D),
                          width: 1,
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
                  ),

                  SizedBox(height: 14.h),

                  Text(
                    "Friends of $name",
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 12.h),

                  if (friendsWidget != null) friendsWidget!,
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onRemove,
                          child: Container(
                            height: 36.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF141414),
                              borderRadius: BorderRadius.circular(24.r),
                              border: Border.all(
                                color: const Color(0xFF2D2D2D),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              rejectLabel,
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
                          onTap: onFollow,
                          child: Container(
                            height: 36.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF2D73),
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
                ]
              ],
            ),
          ),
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
