import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class SocialInsightAnalyticsPage extends StatefulWidget {
  const SocialInsightAnalyticsPage({super.key});

  @override
  State<SocialInsightAnalyticsPage> createState() =>
      _SocialInsightAnalyticsPageState();
}

class _SocialInsightAnalyticsPageState extends State<SocialInsightAnalyticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = '7 days';
  final List<String> _periods = [
    '7 days',
    '15 days',
    '30 days',
    '60 days',
    '90 days',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Insight & Analytics',
          style: AppTypography.h3.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                const Center(
                  child: Text('Content', style: TextStyle(color: Colors.white)),
                ),
                const Center(
                  child: Text('Viewers', style: TextStyle(color: Colors.white)),
                ),
                const Center(
                  child: Text(
                    'Followers',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      indicatorColor: const Color(0xFFFF2D73),
      indicatorWeight: 3.h,
      labelColor: Colors.white,
      unselectedLabelColor: Colors.grey,
      labelStyle: AppTypography.bodyMedium.copyWith(
        fontWeight: FontWeight.w600,
      ),
      tabs: const [
        Tab(text: 'Overview'),
        Tab(text: 'Content'),
        Tab(text: 'Viewers'),
        Tab(text: 'Followers'),
      ],
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPeriodSelector(),
          SizedBox(height: 24.h),
          Text(
            'Key metrics',
            style: AppTypography.h4.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Jul 8 - Jul 15',
            style: AppTypography.caption.copyWith(color: Colors.grey),
          ),
          SizedBox(height: 16.h),
          _buildMetricsGrid(),
          SizedBox(height: 32.h),
          Text(
            'Views Insights',
            style: AppTypography.h4.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24.h),
          _buildViewsChart(),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _periods.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final period = _periods[index];
          final isSelected = _selectedPeriod == period;
          return GestureDetector(
            onTap: () => setState(() => _selectedPeriod = period),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFF2D73)
                    : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(18.r),
              ),
              alignment: Alignment.center,
              child: Text(
                period,
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricsGrid() {
    final metrics = [
      _MetricData(
        title: 'Views',
        value: '2.5K',
        percentage: '32%',
        isUp: true,
        icon: Icons.visibility_outlined,
      ),
      _MetricData(
        title: 'Profile views',
        value: '568',
        percentage: '26%',
        isUp: true,
        icon: Icons.person_search_outlined,
      ),
      _MetricData(
        title: 'Likes',
        value: '1.4K',
        percentage: '12%',
        isUp: false,
        icon: Icons.favorite_border,
      ),
      _MetricData(
        title: 'Comments',
        value: '667',
        percentage: '20%',
        isUp: true,
        icon: Icons.chat_bubble_outline,
      ),
      _MetricData(
        title: 'Shares',
        value: '334',
        percentage: '19%',
        isUp: true,
        icon: Icons.send_outlined,
      ),
      _MetricData(
        title: 'saved',
        value: '00',
        percentage: '00%',
        isUp: true,
        icon: Icons.bookmark_border,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 1.5,
      ),
      itemCount: metrics.length,
      itemBuilder: (context, index) {
        final metric = metrics[index];
        return Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFF000000),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFF1A1A1A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(metric.icon, color: Colors.white, size: 24.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metric.title,
                    style: AppTypography.bodySmall.copyWith(color: Colors.grey),
                  ),
                  Row(
                    children: [
                      Text(
                        metric.value,
                        style: AppTypography.h4.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        metric.isUp ? Icons.arrow_upward : Icons.arrow_downward,
                        color: metric.isUp ? Colors.green : Colors.red,
                        size: 14.w,
                      ),
                      Text(
                        metric.percentage,
                        style: AppTypography.caption.copyWith(
                          color: metric.isUp ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildViewsChart() {
    return SizedBox(
      height: 200.h,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 2000,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withValues(alpha: 0.1),
                strokeWidth: 1,
                dashArray: [5, 5],
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 2000,
                reservedSize: 40.w,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${(value / 1000).toInt()}k',
                    style: TextStyle(color: Colors.grey, fontSize: 10.sp),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0:
                      return Text(
                        'July 1',
                        style: TextStyle(color: Colors.grey, fontSize: 10.sp),
                      );
                    case 6:
                      return Text(
                        'July 8',
                        style: TextStyle(color: Colors.grey, fontSize: 10.sp),
                      );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 7,
          minY: 0,
          maxY: 6000,
          lineBarsData: [
            LineChartBarData(
              spots: const [
                FlSpot(0, 100),
                FlSpot(1, 150),
                FlSpot(2, 200),
                FlSpot(3, 180),
                FlSpot(4, 250),
                FlSpot(5, 200),
                FlSpot(6, 300),
                FlSpot(7, 5000),
              ],
              isCurved: true,
              color: const Color(0xFFFF2D73),
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFFF2D73).withValues(alpha: 0.3),
                    const Color(0xFFFF2D73).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricData {
  final String title;
  final String value;
  final String percentage;
  final bool isUp;
  final IconData icon;

  _MetricData({
    required this.title,
    required this.value,
    required this.percentage,
    required this.isUp,
    required this.icon,
  });
}
