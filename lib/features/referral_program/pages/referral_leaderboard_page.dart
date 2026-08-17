import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

import '../controller/referral_controller.dart';
import '../models/referral_leaderboard_model.dart';

class ReferralLeaderboardPage extends StatefulWidget {
  const ReferralLeaderboardPage({
    super.key,
  });

  @override
  State<ReferralLeaderboardPage> createState() =>
      _ReferralLeaderboardPageState();
}

class _ReferralLeaderboardPageState
    extends State<ReferralLeaderboardPage> {
  static const Color _pink =
  Color(0xffFF1D73);

  static const Color _darkCard =
  Color(0xff111111);


  static const Color _border =
  Color(0xff292929);

  static const Color _secondaryText =
  Color(0xffA0A0A0);


  final ScrollController _scrollController =
  ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (!mounted) return;

      context
          .read<ReferralController>()
          .loadReferralLeaderboard(
        period: 'this_month',
        refresh: true,
      );
    });

    _scrollController.addListener(
      _onScroll,
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(
      _onScroll,
    );

    _scrollController.dispose();

    super.dispose();
  }

  // ============================================================
  // PAGINATION
  // ============================================================

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position =
        _scrollController.position;

    if (position.pixels >=
        position.maxScrollExtent - 250) {
      final controller =
      context.read<ReferralController>();

      if (!controller.isLeaderboardLoading &&
          !controller
              .isLeaderboardPaginationLoading &&
          controller.leaderboardHasNextPage) {
        controller.loadReferralLeaderboard();
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Consumer<ReferralController>(
      builder: (
          context,
          controller,
          child,
          ) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: RefreshIndicator(
              color: _pink,
              backgroundColor: _darkCard,
              onRefresh:
              controller
                  .refreshReferralLeaderboard,
              child: CustomScrollView(
                controller:
                _scrollController,
                physics:
                const AlwaysScrollableScrollPhysics(
                  parent:
                  BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildHeader(),
                  ),

                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 16.h,
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: _buildPeriodTabs(
                      controller,
                    ),
                  ),

                  if (controller
                      .isLeaderboardLoading &&
                      controller
                          .referralLeaderboard
                          .isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child:
                      _buildLoadingState(),
                    )
                  else if (controller
                      .leaderboardErrorMessage !=
                      null &&
                      controller
                          .referralLeaderboard
                          .isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildErrorState(
                        controller,
                      ),
                    )
                  else if (controller
                        .referralLeaderboard
                        .isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child:
                        _buildEmptyState(),
                      )
                    else ...[
                        SliverToBoxAdapter(
                          child: _buildTopThree(
                            controller
                                .referralLeaderboard,
                          ),
                        ),

                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 28.h,
                          ),
                        ),

                        SliverToBoxAdapter(
                          child:
                          _buildLeaderboardList(
                            controller
                                .referralLeaderboard,
                            controller
                                .referralLeaderboardMe,
                          ),
                        ),

                        if (controller
                            .isLeaderboardPaginationLoading)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding:
                              EdgeInsets.symmetric(
                                vertical: 20.h,
                              ),
                              child:
                              const Center(
                                child:
                                CircularProgressIndicator(
                                  color: _pink,
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),

                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 30.h,
                          ),
                        ),
                      ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return SizedBox(
      height: 58.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment:
            Alignment.centerLeft,
            child: GestureDetector(
              behavior:
              HitTestBehavior.opaque,
              onTap: () {
                context.pop();
              },
              child: SizedBox(
                width: 52.w,
                height: 52.w,
                child: Align(
                  alignment:
                  Alignment.centerLeft,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 26.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Referral leaderboard',
            style:
            AppTypography.bodyMedium
                .copyWith(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight:
              FontWeight.w700,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PERIOD TABS
  // ============================================================

  Widget _buildPeriodTabs(
      ReferralController controller,
      ) {
    final bool isThisMonth =
        controller.selectedLeaderboardPeriod ==
            'this_month';

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: 18.w,
      ),
      height: 48.h,
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        borderRadius:
        BorderRadius.circular(15.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PeriodTab(
              title: 'This month',
              selected: isThisMonth,
              onTap: () {
                controller
                    .changeLeaderboardPeriod(
                  'this_month',
                );
              },
            ),
          ),
          Expanded(
            child: _PeriodTab(
              title: 'All time',
              selected: !isThisMonth,
              onTap: () {
                controller
                    .changeLeaderboardPeriod(
                  'all_time',
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TOP 3
  // ============================================================

  Widget _buildTopThree(
      List<ReferralLeaderboardUser>
      leaderboard,
      ) {
    final first =
    _findRank(leaderboard, 1);

    final second =
    _findRank(leaderboard, 2);

    final third =
    _findRank(leaderboard, 3);

    if (first == null &&
        second == null &&
        third == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
      ),
      child: SizedBox(
        height: 256.h,
        child: Row(
          crossAxisAlignment:
          CrossAxisAlignment.end,
          children: [
            Expanded(
              child: second == null
                  ? const SizedBox()
                  : _buildTopUser(
                user: second,
                isFirst: false,
                rank: 2,
              ),
            ),

            Expanded(
              child: first == null
                  ? const SizedBox()
                  : _buildTopUser(
                user: first,
                isFirst: true,
                rank: 1,
              ),
            ),

            Expanded(
              child: third == null
                  ? const SizedBox()
                  : _buildTopUser(
                user: third,
                isFirst: false,
                rank: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  ReferralLeaderboardUser?
  _findRank(
      List<ReferralLeaderboardUser>
      users,
      int rank,
      ) {
    for (final user in users) {
      if (user.rank == rank) {
        return user;
      }
    }

    return null;
  }

  // ============================================================
  // TOP USER
  // ============================================================

  Widget _buildTopUser({
    required ReferralLeaderboardUser user,
    required bool isFirst,
    required int rank,
  }) {
    return Column(
      mainAxisAlignment:
      MainAxisAlignment.end,
      children: [
        if (isFirst)
          SizedBox(
            height: 70.h,
            child: _buildCrown(),
          )
        else
          SizedBox(
            height: 58.h,
          ),

        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: isFirst
                  ? 80.w
                  : 64.w,
              height: isFirst
                  ? 80.w
                  : 64.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isFirst
                      ? const Color(
                    0xffffb300,
                  )
                      : Colors.transparent,
                  width: isFirst
                      ? 2
                      : 0,
                ),
              ),
              padding:
              EdgeInsets.all(
                isFirst ? 2.w : 0,
              ),
              child: _buildProfileImage(
                image: user.image,
                size: isFirst
                    ? 92.w
                    : 80.w,
              ),
            ),

            Positioned(
              bottom: -10.h,
              child: _buildRankBadge(
                rank,
              ),
            ),
          ],
        ),

        SizedBox(
          height: 18.h,
        ),

        SizedBox(
          width: 115.w,
          child: Text(
            user.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            style:
            AppTypography.bodyMedium
                .copyWith(
              color: Colors.white,
              fontSize: 17.sp,
              fontWeight:
              FontWeight.w700,
              height: 1,
            ),
          ),
        ),

        SizedBox(
          height: 8.h,
        ),

        Text(
          '${user.friendsCount} friends',
          style:
          AppTypography.bodyMedium
              .copyWith(
            color: _secondaryText,
            fontSize: 14.sp,
            fontWeight:
            FontWeight.w400,
            height: 1,
          ),
        ),

        SizedBox(
          height: 7.h,
        ),

        Text(
          _formatMoney(
            user.totalEarned,
          ),
          style:
          AppTypography.bodyMedium
              .copyWith(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight:
            FontWeight.w400,
            height: 1,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CROWN
  // ============================================================

  // Widget _buildCrown() {
  //   return Center(
  //     child: Text(
  //       '👑',
  //       style: TextStyle(
  //         fontSize: 52.sp,
  //         height: 1,
  //       ),
  //     ),
  //   );
  // }

  Widget _buildCrown() {
    return Center(
      child: Image.asset(
        'assets/images/social/crown.png',
        width: 88.w,
        height: 88.h,
        fit: BoxFit.contain,
      ),
    );
  }
  // ============================================================
  // PROFILE IMAGE
  // ============================================================

  Widget _buildProfileImage({
    required String image,
    required double size,
  }) {
    if (image.trim().isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration:
        const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xff222222),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.person,
          color: Colors.white54,
          size: size * .45,
        ),
      );
    }

    return ClipOval(
      child: Image.network(
        image,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) {
          return Container(
            width: size,
            height: size,
            decoration:
            const BoxDecoration(
              shape: BoxShape.circle,
              color:
              Color(0xff222222),
            ),
            alignment:
            Alignment.center,
            child: Icon(
              Icons.person,
              color:
              Colors.white54,
              size:
              size * .45,
            ),
          );
        },
        loadingBuilder:
            (
            context,
            child,
            loadingProgress,
            ) {
          if (loadingProgress ==
              null) {
            return child;
          }

          return Container(
            width: size,
            height: size,
            decoration:
            const BoxDecoration(
              shape: BoxShape.circle,
              color:
              Color(0xff222222),
            ),
            alignment:
            Alignment.center,
            child:
            SizedBox(
              width: size * .25,
              height: size * .25,
              child:
              const CircularProgressIndicator(
                strokeWidth: 1.5,
                color: Colors.white54,
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // RANK BADGE
  // ============================================================

  Widget _buildRankBadge(
      int rank,
      ) {
    Color background;

    switch (rank) {
      case 1:
        background =
        const Color(0xffffa000);
        break;

      case 2:
        background =
        const Color(0xff1478E8);
        break;

      case 3:
        background =
        const Color(0xffd66b08);
        break;

      default:
        background =
        const Color(0xff555555);
    }

    return Container(
      width: 31.w,
      height: 31.w,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        '$rank',
        style:
        AppTypography.bodyMedium
            .copyWith(
          color: Colors.white,
          fontSize: 16.sp,
          fontWeight:
          FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }

  // ============================================================
  // LIST
  // ============================================================

  Widget _buildLeaderboardList(
      List<ReferralLeaderboardUser>
      users,
      ReferralLeaderboardMe? me,
      ) {
    final List<
        ReferralLeaderboardUser>
    lowerUsers = users
        .where(
          (user) => user.rank > 3,
    )
        .toList();

    final bool meAlreadyInList =
        me != null &&
            lowerUsers.any(
                  (user) =>
              user.userId ==
                  me.userId,
            );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: _darkCard,
              borderRadius:
              BorderRadius.circular(
                20.r,
              ),
              border: Border.all(
                color: _border,
                width: 1,
              ),
            ),
            clipBehavior:
            Clip.antiAlias,
            child: Column(
              children: [
                for (
                int index = 0;
                index <
                    lowerUsers.length;
                index++
                )
                  _buildLeaderboardRow(
                    user:
                    lowerUsers[index],
                    showDivider:
                    index !=
                        lowerUsers.length -
                            1,
                  ),
              ],
            ),
          ),

          if (me != null &&
              !meAlreadyInList)
            Padding(
              padding:
              EdgeInsets.only(
                top: 14.h,
              ),
              child:
              _buildMyRankRow(
                me,
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // NORMAL ROW
  // ============================================================

  Widget _buildLeaderboardRow({
    required ReferralLeaderboardUser
    user,
    required bool showDivider,
  }) {
    return Column(
      children: [
        Container(
          height: 77.h,
          padding:
          EdgeInsets.symmetric(
            horizontal: 18.w,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 28.w,
                child: Text(
                  '${user.rank}',
                  style:
                  AppTypography
                      .bodyMedium
                      .copyWith(
                    color:
                    Colors.white,
                    fontSize: 18.sp,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ),

              SizedBox(
                width: 12.w,
              ),

              _buildProfileImage(
                image: user.image,
                size: 48.w,
              ),

              SizedBox(
                width: 12.w,
              ),

              Expanded(
                child: Text(
                  user.name,
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style:
                  AppTypography
                      .bodyMedium
                      .copyWith(
                    color:
                    Colors.white,
                    fontSize: 16.sp,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
              ),

              SizedBox(
                width: 10.w,
              ),

              SizedBox(
                width: 82.w,
                child: Text(
                  '${user.friendsCount} friends',
                  textAlign:
                  TextAlign.right,
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style:
                  AppTypography
                      .bodyMedium
                      .copyWith(
                    color:
                    _secondaryText,
                    fontSize: 14.sp,
                    fontWeight:
                    FontWeight.w400,
                  ),
                ),
              ),

              SizedBox(
                width: 14.w,
              ),

              SizedBox(
                width: 63.w,
                child: Text(
                  _formatMoney(
                    user.totalEarned,
                  ),
                  textAlign:
                  TextAlign.right,
                  style:
                  AppTypography
                      .bodyMedium
                      .copyWith(
                    color:
                    Colors.white,
                    fontSize: 17.sp,
                    fontWeight:
                    FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (showDivider)
          Container(
            height: 1,
            color: _border,
          ),
      ],
    );
  }

  // ============================================================
  // MY RANK
  // ============================================================

  Widget _buildMyRankRow(
      ReferralLeaderboardMe me,
      ) {
    final int rank =
        me.rank ?? 0;

    return Container(
      height: 78.h,
      decoration: BoxDecoration(
        color: _darkCard,
        borderRadius:
        BorderRadius.circular(
          20.r,
        ),
        border: const Border.fromBorderSide(
          BorderSide(
            width: 1.2,
            color: Color(0xff7B2CFF),
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius:
          BorderRadius.circular(
            20.r,
          ),
          border: const Border.fromBorderSide(
            BorderSide(
              width: 1.0,
              color: Color(0xffFF1D73),
            ),
          ),
        ),
        padding:
        EdgeInsets.symmetric(
          horizontal: 18.w,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 28.w,
              child: Text(
                rank > 0
                    ? '$rank'
                    : '-',
                style:
                AppTypography
                    .bodyMedium
                    .copyWith(
                  color:
                  Colors.white,
                  fontSize: 18.sp,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ),

            SizedBox(
              width: 12.w,
            ),

            _buildCurrentUserAvatar(
              size: 48.w,
            ),

            SizedBox(
              width: 12.w,
            ),

            Expanded(
              child: Text(
                'You',
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
                style:
                AppTypography
                    .bodyMedium
                    .copyWith(
                  color:
                  Colors.white,
                  fontSize: 16.sp,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),

            SizedBox(
              width: 10.w,
            ),

            SizedBox(
              width: 82.w,
              child: Text(
                '${me.friendsCount} friends',
                textAlign:
                TextAlign.right,
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
                style:
                AppTypography
                    .bodyMedium
                    .copyWith(
                  color:
                  _secondaryText,
                  fontSize: 14.sp,
                  fontWeight:
                  FontWeight.w400,
                ),
              ),
            ),

            SizedBox(
              width: 14.w,
            ),

            SizedBox(
              width: 63.w,
              child: Text(
                _formatMoney(
                  me.totalEarned,
                ),
                textAlign:
                TextAlign.right,
                style:
                AppTypography
                    .bodyMedium
                    .copyWith(
                  color:
                  Colors.white,
                  fontSize: 17.sp,
                  fontWeight:
                  FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CURRENT USER AVATAR
  // ============================================================

  Widget _buildCurrentUserAvatar({
    required double size,
  }) {
    // ----------------------------------------------------------
    // Keep the leaderboard independent from profile-controller.
    //
    // If you already have the current user's local profile image,
    // replace only this Image.asset() with that image source.
    //
    // This asset is inside the requested social assets folder.
    // ----------------------------------------------------------

    return ClipOval(
      child: Image.asset(
        'assets/images/social/profile_placeholder.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) {
          return Container(
            width: size,
            height: size,
            decoration:
            const BoxDecoration(
              shape: BoxShape.circle,
              color:
              Color(0xff292929),
            ),
            alignment:
            Alignment.center,
            child: Icon(
              Icons.person,
              color:
              Colors.white54,
              size:
              size * .45,
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: _pink,
      ),
    );
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
        EdgeInsets.symmetric(
          horizontal: 30.w,
        ),
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              color:
              Colors.white54,
              size: 48.w,
            ),

            SizedBox(
              height: 14.h,
            ),

            Text(
              'No leaderboard data yet',
              textAlign:
              TextAlign.center,
              style:
              AppTypography
                  .bodyMedium
                  .copyWith(
                color:
                Colors.white,
                fontSize: 16.sp,
                fontWeight:
                FontWeight.w600,
              ),
            ),

            SizedBox(
              height: 8.h,
            ),

            Text(
              'Invite your friends and start earning rewards.',
              textAlign:
              TextAlign.center,
              style:
              AppTypography
                  .bodyMedium
                  .copyWith(
                color:
                Colors.white54,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildErrorState(
      ReferralController controller,
      ) {
    return Center(
      child: Padding(
        padding:
        EdgeInsets.symmetric(
          horizontal: 30.w,
        ),
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color:
              Colors.white54,
              size: 44.w,
            ),

            SizedBox(
              height: 14.h,
            ),

            Text(
              'Unable to load leaderboard',
              textAlign:
              TextAlign.center,
              style:
              AppTypography
                  .bodyMedium
                  .copyWith(
                color:
                Colors.white,
                fontSize: 16.sp,
                fontWeight:
                FontWeight.w600,
              ),
            ),

            SizedBox(
              height: 8.h,
            ),

            Text(
              controller
                  .leaderboardErrorMessage ??
                  '',
              textAlign:
              TextAlign.center,
              maxLines: 3,
              overflow:
              TextOverflow.ellipsis,
              style:
              AppTypography
                  .bodyMedium
                  .copyWith(
                color:
                Colors.white54,
                fontSize: 13.sp,
              ),
            ),

            SizedBox(
              height: 20.h,
            ),

            GestureDetector(
              onTap: () {
                controller
                    .loadReferralLeaderboard(
                  period: controller
                      .selectedLeaderboardPeriod,
                  refresh: true,
                );
              },
              child: Container(
                padding:
                EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 11.h,
                ),
                decoration:
                BoxDecoration(
                  color: _pink,
                  borderRadius:
                  BorderRadius
                      .circular(
                    12.r,
                  ),
                ),
                child: Text(
                  'Try again',
                  style:
                  AppTypography
                      .bodyMedium
                      .copyWith(
                    color:
                    Colors.white,
                    fontSize: 14.sp,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MONEY
  // ============================================================

  String _formatMoney(
      double amount,
      ) {
    final String value =
    amount.toStringAsFixed(
      0,
    );

    final String formatted =
    _addCommas(value);

    return '\$$formatted';
  }

  String _addCommas(
      String value,
      ) {
    final StringBuffer result =
    StringBuffer();

    int count = 0;

    for (int i =
        value.length - 1;
    i >= 0;
    i--) {
      result.write(
        value[i],
      );

      count++;

      if (count == 3 &&
          i != 0) {
        result.write(',');
        count = 0;
      }
    }

    return result
        .toString()
        .split('')
        .reversed
        .join();
  }
}


// ==================================================================
// PERIOD TAB
// ==================================================================

class _PeriodTab
    extends StatelessWidget {
  const _PeriodTab({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  static const Color _pink =
  Color(0xffFF1D73);

  @override
  Widget build(
      BuildContext context,
      ) {
    return GestureDetector(
      behavior:
      HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration:
        const Duration(
          milliseconds: 180,
        ),
        margin:
        EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: selected
              ? _pink
              : Colors.transparent,
          borderRadius:
          BorderRadius.circular(
            13.r,
          ),
        ),
        alignment:
        Alignment.center,
        child: Text(
          title,
          style:
          AppTypography
              .bodyMedium
              .copyWith(
            color: selected
                ? Colors.white
                : const Color(
              0xff999999,
            ),
            fontSize: 16.sp,
            fontWeight:
            FontWeight.w500,
          ),
        ),
      ),
    );
  }
}