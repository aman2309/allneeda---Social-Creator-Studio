import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/data/reel_analytics_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:fl_chart/fl_chart.dart';

class ViewsChart extends StatelessWidget {
  const ViewsChart({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReelAnalyticsProvider>();

    final insights = provider.insights;

    if (insights.isEmpty) {
      return SizedBox(
        height: 270.h,
        child: const Center(
          child: Text(
            "No Data",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final maxValue = insights
        .map((e) => e.views.toDouble())
        .reduce(max);

    double maxY = 6000;

    if (maxValue > 6000) {
      maxY = ((maxValue / 1000).ceil() * 1000).toDouble();
    }

    return SizedBox(
      height: 206.h,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (insights.length - 1).toDouble(),
          minY: 0,
          maxY: maxY,

          clipData: const FlClipData.all(),

          backgroundColor: Colors.transparent,

          borderData: FlBorderData(
            show: false,
          ),

          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: maxY / 3,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.white12,
                strokeWidth: 1,
                dashArray: [5, 5],
              );
            },
          ),

          titlesData: FlTitlesData(

            topTitles: const AxisTitles(),

            leftTitles: const AxisTitles(),

            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40.w,
                interval: maxY / 3,
                getTitlesWidget: (value, meta) {

                  if (value == 0) {
                    return _rightTitle("0");
                  }

                  return _rightTitle(
                    "${(value / 1000).toInt()}k",
                  );
                },
              ),
            ),

            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28.h,

                getTitlesWidget: (value, meta) {

                  if (value.toInt() == 0) {
                    return _bottomTitle(
                      insights.first.label,
                    );
                  }

                  if (value.toInt() ==
                      insights.length - 1) {
                    return _bottomTitle(
                      insights.last.label,
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ),

          lineBarsData: [

            LineChartBarData(

              isCurved: false,

              barWidth: 2,

              color: const Color(0xffFF2D73),

              isStrokeCapRound: true,

              spots: List.generate(
                insights.length,
                    (index) => FlSpot(
                  index.toDouble(),
                  insights[index]
                      .views
                      .toDouble(),
                ),
              ),

              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [

                    const Color(0xffFF2D73)
                        .withOpacity(.35),

                    const Color(0xffFF2D73)
                        .withOpacity(.02),
                  ],
                ),
              ),

              dotData: FlDotData(
                show: true,

                getDotPainter:
                    (spot, percent, bar, index) {

                  if (index ==
                      insights.length - 1) {
                    return FlDotCirclePainter(
                      radius: 3.5.r,
                      color: const Color(
                          0xffFF2D73),
                      strokeWidth: 0,
                    );
                  }

                  return FlDotCirclePainter(
                    radius: 2.r,
                    color: const Color(
                        0xffFF2D73),
                    strokeWidth: 0,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white60,
          fontSize: 13.sp,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _rightTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 10.w),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white60,
          fontSize: 13.sp,
        ),
      ),
    );
  }
}