import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_typography.dart';

class SocialAnalyticsInsightsPage extends StatelessWidget {
  const SocialAnalyticsInsightsPage({
    super.key,
    required this.postImagePath,
    required this.totalRevenue,
    required this.accountReached,
    required this.accountReachedChange,
    required this.likes,
    required this.shares,
  });

  final String postImagePath;
  final String totalRevenue;
  final String accountReached;
  final String accountReachedChange;
  final String likes;
  final String shares;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),
                    _buildDateRangeSelector(),
                    SizedBox(height: 16.h),
                    _buildStatsCards(),
                    SizedBox(height: 12.h),
                    _buildTotalFollowersCard(),
                    SizedBox(height: 20.h),
                    _buildAITrendPredictor(),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ],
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
                color: Colors.white.withValues(alpha: 0.25),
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
            'Analytics & Insights',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Row(
      children: [
        Container(
          height: 25.h,
          padding: EdgeInsets.symmetric(horizontal: 13.w),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF353434)),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Last 30 Days',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 13.w),
              Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 10.w),
            ],
          ),
        ),
        Spacer(),
        Text(
          'Mar 13 - Apr 13',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            color: Colors.white.withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        // Account Reached Card
        Container(
          width: 127.w,
          height: 85.h,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2C),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                accountReached,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 20.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'Account Reached',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 11.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                accountReachedChange,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 12.sp,
                  color: const Color(0xFF14FF23),
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 5.w),
        // Likes and Shares Card
        Expanded(
          child: Container(
            height: 85.h,
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2C),
              borderRadius: BorderRadius.circular(5.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Like ',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        color: Colors.white.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      likes,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Share ',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        color: Colors.white.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      shares,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalFollowersCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Data source',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        color: const Color(0xFF9E9FAD),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      'Mar 13 - Apr 13',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        color: const Color(0xFF9E9FAD),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Container(
                      width: 3.w,
                      height: 56.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22CCEE),
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Followers',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              height: 1.0,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              Text(
                                'Entity',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Container(
                                width: 4.w,
                                height: 4.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Worldwide',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '1482',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 24.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          '+33%',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            color: const Color(0xFF14FF23),
                            fontWeight: FontWeight.w500,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Graph section
          Container(
            height: 320.h,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1B),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(8.r),
                bottomRight: Radius.circular(8.r),
              ),
            ),
            child: Stack(
              children: [
                // Grid lines
                // _buildGraphGrid(),
                // Graph image
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(left: 0, right: 0),
                    child: Image.asset(
                      'assets/images/social/social_earnings_chart.webp',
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

  // Widget _buildGraphGrid() {
  //   return Column(
  //     children: [
  //       // Top border
  //       Container(height: 1.h, color: const Color(0xFF3D3E48)),
  //       Expanded(
  //         child: Row(
  //           children: [
  //             // Y-axis labels
  //             SizedBox(width: 33.w),
  //             Expanded(
  //               child: Column(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   _buildYAxisLabel('400k'),
  //                   _buildYAxisLine(),
  //                   _buildYAxisLabel('300k'),
  //                   _buildYAxisLine(),
  //                   _buildYAxisLabel('200k'),
  //                   _buildYAxisLine(),
  //                   _buildYAxisLabel('100k'),
  //                   _buildYAxisLine(),
  //                 ],
  //               ),
  //             ),
  //             // X-axis labels
  //             Expanded(
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   Flexible(child: _buildXAxisLabel('13Mar')),
  //                   Flexible(child: _buildXAxisLabel('20Mar')),
  //                   Flexible(child: _buildXAxisLabel('25Mar')),
  //                   Flexible(child: _buildXAxisLabel('30Mar')),
  //                   Flexible(child: _buildXAxisLabel('10Apr')),
  //                   Flexible(child: _buildXAxisLabel('13Apr')),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       // Bottom border
  //       Container(height: 1.h, color: const Color(0xFF3D3E48)),
  //     ],
  //   );
  // }

  Widget buildYAxisLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          Container(
            width: 0.5.w,
            height: 0.5.h,
            color: const Color(0xFF25252C),
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              color: const Color(0xFF9E9FAD),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildYAxisLine() {
    return Container(height: 0.5.h, color: const Color(0xFF25252C));
  }

  Widget buildXAxisLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 1.w, height: 32.h, color: const Color(0xFF25252C)),
          SizedBox(height: 4.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              color: const Color(0xFF9E9FAD),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAITrendPredictor() {
    return Container(
      width: 352.w,
      height: 54.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI Trend Predictor',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
              ),
              Text(
                'Trending Sound / Hashtag',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 10.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 24.w),
        ],
      ),
    );
  }
}
