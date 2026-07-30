import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../localization/app_localizations.dart';
import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import '../other/request_payout_dialog.dart';

class SocialEarningsSummaryPage extends StatelessWidget {
  const SocialEarningsSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildHeader(context),
              SizedBox(height: 29.h),
              _buildDateFilter(),
              SizedBox(height: 40.h),
              _buildTotalEarnings(),
              SizedBox(height: 48.5.h),
              _buildChartWithCards(),
              SizedBox(height: 50.h),
              _buildMonetizationSection(localizations),
              SizedBox(height: 18.h),
              _buildActionButtons(context, localizations),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'Earning Summery',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilter() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(left: 18.w),
        child: Container(
          height: 25.h,
          padding: EdgeInsets.symmetric(horizontal: 13.w),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF353434), width: 1.w),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Last 30 Days',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 8.w),
              Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 10.w),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalEarnings() {
    return Column(
      children: [
        Text(
          '\$1,652.40',
          style: AppTypography.bodyLarge.copyWith(
            fontSize: 48.sp,
            color: Colors.white,
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 10.h),
        Text(
          'Earnings this month',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 20.sp,
            color: Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildChartWithCards() {
    // Bar chart data - heights in pixels
    final barData = [
      {'height': 36.0, 'left': 8.25, 'color': const Color(0xFFCB3A62)},
      {'height': 48.5, 'left': 54.25, 'color': const Color(0xFFCB3A62)},
      {'height': 45.0, 'left': 100.25, 'color': const Color(0xFFCB3A62)},
      {'height': 65.0, 'left': 146.25, 'color': const Color(0xFFCB3A62)},
      {'height': 80.5, 'left': 192.25, 'color': const Color(0xFFCB3A62)},
      {'height': 127.0, 'left': 238.25, 'color': const Color(0xFF2C69BE)},
      {'height': 103.5, 'left': 284.25, 'color': const Color(0xFF2C69BE)},
    ];

    final maxBarHeight = 127.0;

    return SizedBox(
      width: 318.5.w,
      height: 255.h,
      child: Stack(
        children: [
          // Chart bars
          ...barData.map((data) {
            final height = data['height'] as double;
            final left = data['left'] as double;
            final color = data['color'] as Color;
            final top = maxBarHeight - height;

            return Positioned(
              left: left.w,
              top: top.h,
              child: Container(
                width: 26.w,
                height: height.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color,
                      color == const Color(0xFFCB3A62)
                          ? const Color(0xFF64273C)
                          : const Color(0xFF183151),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4.r),
                    topRight: Radius.circular(4.r),
                  ),
                ),
              ),
            );
          }),
          // X-axis line
          Positioned(
            left: 0,
            right: 0,
            top: maxBarHeight.h,
            child: Container(height: 1.h, color: Colors.white.withOpacity(0.1)),
          ),
          // Earnings cards
          Positioned(
            left: 0,
            top: 151.h,
            child: _EarningsCard(
              iconColor: const Color(0xFFEA466C),
              icon: "assets/icons/social/gridicons_video.webp",
              label: 'Posts',
              amount: '\$870.20',
              backgroundColor: const Color(0xFF3B1320),
            ),
          ),
          Positioned(
            left: 162.5.w,
            top: 151.h,
            child: _EarningsCard(
              iconColor: const Color(0xFF3379D1),
              icon: "assets/icons/social/traced_image.webp",
              label: 'Brand deals',
              amount: '\$782.20',
              backgroundColor: const Color(0xFF101924),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonetizationSection(AppLocalizations localizations) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Better Creator Monetization',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          Text(
            'Access new opportunities and maximize your earnings',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: Colors.white.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            RequestPayoutDialog.show(context);
          },
          child: Container(
            width: 322.w,
            height: 48.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
              ),
              borderRadius: BorderRadius.circular(14.r),
            ),
            alignment: Alignment.center,
            child: Text(
              'Request Payout',
              style: AppTypography.h3.copyWith(
                fontSize: 20.sp,
                color: Colors.white,
                fontWeight: FontWeight.w400,
                height: 1.0,
              ),
            ),
          ),
        ),
        SizedBox(height: 16.h),
        GestureDetector(
          onTap: () {
            context.push('/social/earnings-details');
          },
          child: Container(
            width: 322.w,
            height: 48.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            alignment: Alignment.center,
            child: Text(
              'View earning details',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                color: Colors.white.withOpacity(0.56),
                fontWeight: FontWeight.w400,
                height: 1.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EarningsCard extends StatelessWidget {
  const _EarningsCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.amount,
    required this.backgroundColor,
  });

  final String icon;
  final Color iconColor;
  final String label;
  final String amount;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 156.w,
      height: 104.h,
      padding: EdgeInsets.all(9.75.w),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row with icon and label
          Row(
            children: [
              Image.asset(
                icon,
                width: 30.w,
                height: 30.w,
                color: iconColor,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 10.w),
              Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          // Amount at bottom
          Text(
            amount,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 28.sp,
              color: Colors.white,
              fontWeight: FontWeight.w400,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
