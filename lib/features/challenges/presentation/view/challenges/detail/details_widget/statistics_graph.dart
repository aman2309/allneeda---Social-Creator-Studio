import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/models/graph.dart';

class StatisticsGraphWidget extends StatelessWidget {
  const StatisticsGraphWidget({
    super.key,
    this.data = const [
      GraphPoint("Mon", 18),
      GraphPoint("Tue", 42),
      GraphPoint("Wed", 30),
      GraphPoint("Thu", 55),
      GraphPoint("Fri", 36),
      GraphPoint("Sat", 70),
      GraphPoint("Sun", 60),
    ],
  });

  final List<GraphPoint> data;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280.h,
      padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 16.h),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: const Color(0xff2C2C2C),
        ),
      ),
      child: LineChart(
        _lineChartData(),
      ),
    );
  }

  LineChartData _lineChartData() {
    return LineChartData(
      minX: 0,
      maxX: (data.length - 1).toDouble(),
      minY: 0,
      maxY: _maxY(),

      clipData: const FlClipData.all(),

      borderData: FlBorderData(
        show: false,
      ),

      gridData: FlGridData(
        show: true,

        drawVerticalLine: false,

        horizontalInterval: 20,

        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.white.withOpacity(.06),
            strokeWidth: 1,
          );
        },
      ),

      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),

        rightTitles: const AxisTitles(),

        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: false,
          ),
        ),

        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 34,
            getTitlesWidget: (value, meta) {
              return _bottomTitle(value, meta, data);
            },
          ),
        ),
      ),

      lineTouchData: _touchData(data),


      lineBarsData: [
        _lineBar(),
      ],
    );
  }
  LineChartBarData _lineBar() {
    return LineChartBarData(
      spots: List.generate(
        data.length,
            (index) => FlSpot(
          index.toDouble(),
          data[index].value,
        ),
      ),

      isCurved: true,
      curveSmoothness: .35,
      color: Colors.white,
      barWidth: 3.5,
      isStrokeCapRound: true,
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(.28),
            Colors.white.withOpacity(.02),
          ],
        ),
      ),

      dotData: FlDotData(
        show: true,

        getDotPainter:
            (spot, percent, bar, index) {
          return FlDotCirclePainter(
            radius: 4.5,
            color: Colors.white,
            strokeWidth: 2,
            strokeColor: Colors.black,
          );
        },
      ),
    );
  }

  double _maxY() {
    if (data.isEmpty) return 100;

    double max = 0;

    for (final e in data) {
      if (e.value > max) {
        max = e.value;
      }
    }

    return (max + 20).ceilToDouble();
  }}
Widget _bottomTitle(
    double value,
    TitleMeta meta,
    List<GraphPoint> data,
    ) {
  final index = value.toInt();

  if (index < 0 || index >= data.length) {
    return const SizedBox();
  }

  return SideTitleWidget(
    meta: meta,
    space: 10.h,
    child: Text(
      data[index].day,
      style: GoogleFonts.poppins(
        color: const Color(0xff8E8E93),
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}


LineTouchData _touchData(
    List<GraphPoint> data,
    ){
  return LineTouchData(
    enabled: true,

    handleBuiltInTouches: true,

    touchTooltipData: LineTouchTooltipData(
      fitInsideHorizontally: true,
      fitInsideVertically: true,

      tooltipBorderRadius:
      BorderRadius.circular(12.r),
      tooltipPadding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: 8.h,
      ),

      tooltipMargin: 10,

      getTooltipColor: (_) => const Color(0xff242424),

      getTooltipItems: (spots) {
        return spots.map((spot) {
          final index = spot.x.toInt();

          return LineTooltipItem(
            "${data[index].day}\n${spot.y.toInt()} Views",
            GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          );
        }).toList();
      },
    ),

    getTouchedSpotIndicator:
        (barData, indexes) {
      return indexes.map((index) {
        return TouchedSpotIndicatorData(
          FlLine(
            color: Colors.white24,
            strokeWidth: 1.5,
            dashArray: [4, 4],
          ),
          FlDotData(
            getDotPainter:
                (spot, percent, bar, index) {
              return FlDotCirclePainter(
                radius: 6.r,
                color: Colors.white,
                strokeColor: Colors.black,
                strokeWidth: 3,
              );
            },
          ),
        );
      }).toList();
    },
  );
}