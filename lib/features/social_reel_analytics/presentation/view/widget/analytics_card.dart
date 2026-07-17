import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/data/reel_analytics_provider.dart';
import 'package:provider/provider.dart';


class AnalyticsCardGrid extends StatelessWidget {
  const AnalyticsCardGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReelAnalyticsProvider>();

    final stats = provider.stats;

    if (stats == null) {
      return const SizedBox();
    }

    return Wrap(
      spacing: 10.w,
      runSpacing: 8.h,
      children: [

        _AnalyticsCard(
          title: "Views",
          value: stats.views.count,
          percentage: stats.views.percentageChange,
          isUp: stats.views.isUp,
          icon: Icons.remove_red_eye_outlined,
        ),

        _AnalyticsCard(
          title: "Likes",
          value: stats.likes.count,
          percentage: stats.likes.percentageChange,
          isUp: stats.likes.isUp,
          icon: Icons.favorite_border,
        ),

        _AnalyticsCard(
          title: "Comments",
          value: stats.comments.count,
          percentage: stats.comments.percentageChange,
          isUp: stats.comments.isUp,
          icon: Icons.mode_comment_outlined,
        ),

        _AnalyticsCard(
          title: "Shares",
          value: stats.shares.count,
          percentage: stats.shares.percentageChange,
          isUp: stats.shares.isUp,
          icon: Icons.near_me_outlined,
        ),

        _AnalyticsCard(
          title: "Saved",
          value: stats.saved.count,
          percentage: stats.saved.percentageChange,
          isUp: stats.saved.isUp,
          icon: Icons.bookmark_border,
        ),
      ],
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  final String title;
  final int value;
  final double percentage;
  final bool isUp;
  final IconData icon;

  const _AnalyticsCard({
    required this.title,
    required this.value,
    required this.percentage,
    required this.isUp,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final width =
        (MediaQuery.of(context).size.width - 50.w) / 2;

    return Container(
      width: width,
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: 12.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff000000),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xff2D2D2D),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          Icon(
            icon,
            color: Colors.white70,
            size: 28.sp,
          ),

          SizedBox(height: 8.h),

          Text(
            title,
            style: TextStyle(
              color: const Color(0xffA7A7A7),
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
            ),
          ),

          SizedBox(height: 3.h),

          Row(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [

              Text(
                "$value",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(width: 10.w),

              Icon(
                isUp
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                color: isUp
                    ? const Color(0xff28C840)
                    : const Color(0xffFF4D4F),
                size: 17.sp,
              ),

              SizedBox(width: 3.w),

              Text(
                "${percentage.toStringAsFixed(0)}%",
                style: TextStyle(
                  color: isUp
                      ? const Color(0xff28C840)
                      : const Color(0xffFF4D4F),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}