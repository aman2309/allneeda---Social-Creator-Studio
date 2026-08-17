import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

import '../models/referral_model.dart';

class ReferralRewardsPage extends StatelessWidget {
  const ReferralRewardsPage({
    super.key,
    required this.rewards,
  });

  final ReferralRewardsModel? rewards;

  @override
  Widget build(BuildContext context) {
    if (rewards == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: _buildEmptyState(context),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  top: 20.h,
                  bottom: 30.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWalletBalanceCard(),

                    SizedBox(height: 18.h),

                    _buildStatsGrid(),

                    SizedBox(height: 18.h),

                    _buildThisMonth(),

                    SizedBox(height: 20.h),

                    _buildEarningHistoryCard(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 54.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                context.pop();
              },
              child: SizedBox(
                width: 42.w,
                height: 42.w,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24.w,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Your rewards',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // WALLET BALANCE
  // =========================================================

  Widget _buildWalletBalanceCard() {
    return Container(
      width: double.infinity,
      height: 88.h,
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xff303030),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Center(
              child: Icon(
                Icons.credit_card_outlined,
                color: Colors.white,
                size: 27.w,
              ),
            ),
          ),

          SizedBox(width: 14.w),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your wallet balance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xff9B9B9B),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.0,
                  ),
                ),

                SizedBox(height: 6.h),

                Text(
                  _formatMoney(
                    rewards!.walletBalance,
                    rewards!.currency,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // STATS GRID
  // =========================================================

  Widget _buildStatsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSmallStatCard(
                icon: Icons.person_outline_rounded,
                value: rewards!.friendsJoined.toString(),
                label: 'Friends joined',
              ),
            ),

            SizedBox(width: 8.w),

            Expanded(
              child: _buildSmallStatCard(
                icon: Icons.person_search_outlined,
                value: rewards!.pending.toString(),
                label: 'Pending',
              ),
            ),
          ],
        ),

        SizedBox(height: 8.h),

        Row(
          children: [
            Expanded(
              child: _buildSmallStatCard(
                icon: Icons.credit_card_outlined,
                value: _formatMoney(
                  rewards!.withdrawn,
                  rewards!.currency,
                ),
                label: 'Withdrawn',
              ),
            ),

            SizedBox(width: 8.w),

            Expanded(
              child: _buildSmallStatCard(
                icon: Icons.attach_money_rounded,
                value: _formatMoney(
                  rewards!.totalEarned,
                  rewards!.currency,
                ),
                label: 'Total earned',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      height: 76.h,
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xff303030),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 25.w,
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),

                SizedBox(height: 6.h),

                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xff9B9B9B),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // THIS MONTH
  // =========================================================

  Widget _buildThisMonth() {
    final month = rewards!.thisMonth;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'This month',
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 12.h),

        Container(
          width: double.infinity,
          height: 82.h,
          padding: EdgeInsets.symmetric(
            horizontal: 10.w,
          ),
          decoration: BoxDecoration(
            color: const Color(0xff111111),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xff303030),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildMonthItem(
                  title: 'Earned',
                  value: _formatMoney(
                    month.earned,
                    rewards!.currency,
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 42.h,
                color: const Color(0xff292929),
              ),

              Expanded(
                child: _buildMonthItem(
                  title: 'Joined',
                  value: month.joined.toString(),
                ),
              ),

              Container(
                width: 1,
                height: 42.h,
                color: const Color(0xff292929),
              ),

              Expanded(
                child: _buildMonthItem(
                  title: 'Withdrawn',
                  value: _formatMoney(
                    month.withdrawn,
                    rewards!.currency,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthItem({
    required String title,
    required String value,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            color: const Color(0xff9B9B9B),
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
          ),
        ),

        SizedBox(height: 5.h),

        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // EARNING HISTORY
  // =========================================================

  Widget _buildEarningHistoryCard(
      BuildContext context,
      ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push(
          AppRoutes.referralEarningHistory,
        );
      },
      child: Container(
        width: double.infinity,
        height: 88.h,
        padding: EdgeInsets.symmetric(
          horizontal: 14.w,
        ),
        decoration: BoxDecoration(
          color: const Color(0xff111111),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Center(
                child: Icon(
                  Icons.history_rounded,
                  color: Colors.white,
                  size: 27.w,
                ),
              ),
            ),

            SizedBox(width: 14.w),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Earning history',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                    ),
                  ),

                  SizedBox(height: 7.h),

                  Text(
                    'See all your rewards',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(
                      color: const Color(0xff9B9B9B),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
              size: 26.w,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY
  // =========================================================

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: Colors.white54,
            size: 42.w,
          ),

          SizedBox(height: 12.h),

          Text(
            'Unable to load rewards.',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 18.h),

          GestureDetector(
            onTap: () {
              context.pop();
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 22.w,
                vertical: 11.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xffFF1D73),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Go back',
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MONEY FORMAT
  // =========================================================

  String _formatMoney(
      double amount,
      String currency,
      ) {
    final symbol = currency.toUpperCase() == 'USD'
        ? '\$'
        : '${currency.toUpperCase()} ';

    return '$symbol${amount.toStringAsFixed(2)}';
  }
}