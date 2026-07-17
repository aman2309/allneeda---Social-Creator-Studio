import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/presentation/view/widget/analytics_card.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/presentation/view/widget/period_chip.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/presentation/view/widget/views_chart.dart';
import 'package:provider/provider.dart';

import '../../data/reel_analytics_provider.dart';

class ReelAnalyticsScreen extends StatefulWidget {
  final int realPostId;

  const ReelAnalyticsScreen({
    super.key,
    required this.realPostId,
  });

  @override
  State<ReelAnalyticsScreen> createState() =>
      _ReelAnalyticsScreenState();
}

class _ReelAnalyticsScreenState
    extends State<ReelAnalyticsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReelAnalyticsProvider>().fetchAnalytics(
        realPostId: widget.realPostId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReelAnalyticsProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: const Color(0xff000000),
          body: SafeArea(
            child: provider.isLoading
                ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF2D73),
              ),
            )
                : _buildContent(provider),
          ),
        );
      },
    );
  }

  Widget _buildContent(ReelAnalyticsProvider provider) {
    if (provider.hasError) {
      return Center(
        child: Text(
          provider.error ?? "Something went wrong",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
          ),
        ),
      );
    }

    if (!provider.hasData) {
      return Center(
        child: Text(
          "No analytics found",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFFFF2D73),
      backgroundColor: Colors.black,
      onRefresh: provider.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: 18.w,
          vertical: 8.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// HEADER
            SizedBox(height: 4.h),

            Row(
              children: [

                InkWell(
                  borderRadius: BorderRadius.circular(100.r),
                  onTap: () => Navigator.pop(context),
                  child: SizedBox(
                    height: 40.h,
                    width: 40.h,
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),

                Expanded(
                  child: Center(
                    child: Text(
                      "Post analytics",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 40.w),
              ],
            ),

            SizedBox(height: 16.h),

            /// PERIOD
            SizedBox(
              height: 32.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: provider.periods.length,
                separatorBuilder: (_, __) =>
                    SizedBox(width: 8.w),
                itemBuilder: (_, index) {
                  final period = provider.periods[index];

                  return PeriodChip(
                    title: "$period days",
                    selected:
                    provider.selectedPeriod == period,
                    onTap: () {
                      provider.changePeriod(period);
                    },
                  );
                },
              ),
            ),

            SizedBox(height: 22.h),

            /// CARDS
            const AnalyticsCardGrid(),

            SizedBox(height: 10.h),

            Text(
              "Views Insights",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 24.h),

            const ViewsChart(),

            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }
}