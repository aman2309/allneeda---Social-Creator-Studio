import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';

class SocialEarningsDetailsPage extends StatefulWidget {
  const SocialEarningsDetailsPage({super.key});

  @override
  State<SocialEarningsDetailsPage> createState() =>
      _SocialEarningsDetailsPageState();
}

class _SocialEarningsDetailsPageState extends State<SocialEarningsDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            SizedBox(height: 20.h),
            _buildTabs(),
            SizedBox(height: 8.h),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildPostsTab(), _buildBrandDealsTab()],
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
            'Earning Details',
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

  Widget _buildTabs() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                _tabController.animateTo(0);
              },
              child: Container(
                width: 73.w,
                alignment: Alignment.center,
                child: Text(
                  'Posts',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    color: _selectedTabIndex == 0
                        ? Colors.white
                        : const Color(0xFF696969), // dimgrey
                    fontWeight: _selectedTabIndex == 0
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
            SizedBox(width: 107.w),
            GestureDetector(
              onTap: () {
                _tabController.animateTo(1);
              },
              child: Container(
                width: 102.w,
                alignment: Alignment.center,
                child: Text(
                  'Brand deals',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    color: _selectedTabIndex == 1
                        ? Colors.white
                        : const Color(0xFF696969), // dimgrey
                    fontWeight: _selectedTabIndex == 1
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: EdgeInsets.only(
              left: _selectedTabIndex == 0
                  ? 20.w
                  : (1.sw * 0.55), // Brand deals left edge
            ),
            width: 158.w,
            height: 4.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
              ),
              borderRadius: BorderRadius.circular(100.r),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPostsTab() {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      children: [
        _PostEarningsCard(
          imagePath: 'assets/images/privacy_policy_background.webp',
          totalRevenue: '\$50.00',
          accountReached: '2704',
          accountReachedChange: '+33%',
          likes: '230',
          shares: '230',
        ),
        SizedBox(height: 10.h),
        _PostEarningsCard(
          imagePath: 'assets/images/privacy_policy_background.webp',
          totalRevenue: '\$50.00',
          accountReached: '2704',
          accountReachedChange: '+33%',
          likes: '230',
          shares: '230',
        ),
        SizedBox(height: 10.h),
        _PostEarningsCard(
          imagePath: 'assets/images/privacy_policy_background.webp',
          totalRevenue: '\$50.00',
          accountReached: '2704',
          accountReachedChange: '+33%',
          likes: '230',
          shares: '230',
        ),
        SizedBox(height: 10.h),
        _PostEarningsCard(
          imagePath: 'assets/images/privacy_policy_background.webp',
          totalRevenue: '\$50.00',
          accountReached: '2704',
          accountReachedChange: '+33%',
          likes: '230',
          shares: '230',
        ),
        SizedBox(height: 10.h),
        _PostEarningsCard(
          imagePath: 'assets/images/privacy_policy_background.webp',
          totalRevenue: '\$50.00',
          accountReached: '2704',
          accountReachedChange: '+33%',
          likes: '230',
          shares: '230',
        ),
        SizedBox(height: 10.h),
        _PostEarningsCard(
          imagePath: 'assets/images/privacy_policy_background.webp',
          totalRevenue: '\$50.00',
          accountReached: '2704',
          accountReachedChange: '+33%',
          likes: '230',
          shares: '230',
        ),
        SizedBox(height: 40.h),
      ],
    );
  }

  Widget _buildBrandDealsTab() {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      children: [
        _BrandDealTransactionCard(
          date: '26/07/2024',
          brand: 'Nike',
          amount: '\$50.00',
          paymentMethod: 'Credit Card',
          transactionId: '1234567890',
        ),
        SizedBox(height: 10.h),
        _BrandDealTransactionCard(
          date: '26/07/2024',
          brand: 'Nike',
          amount: '\$15.75',
          paymentMethod: 'Credit Card',
          transactionId: '1234567890',
        ),
        SizedBox(height: 10.h),
        _BrandDealTransactionCard(
          date: '26/07/2024',
          brand: 'Nike',
          amount: '\$15.75',
          paymentMethod: 'Credit Card',
          transactionId: '1234567890',
        ),
        SizedBox(height: 10.h),
        _BrandDealTransactionCard(
          date: '26/07/2024',
          brand: 'Nike',
          amount: '\$15.75',
          paymentMethod: 'Credit Card',
          transactionId: '1234567890',
        ),
        SizedBox(height: 40.h),
      ],
    );
  }
}

class _PostEarningsCard extends StatelessWidget {
  const _PostEarningsCard({
    required this.imagePath,
    required this.totalRevenue,
    required this.accountReached,
    required this.accountReachedChange,
    required this.likes,
    required this.shares,
  });

  final String imagePath;
  final String totalRevenue;
  final String accountReached;
  final String accountReachedChange;
  final String likes;
  final String shares;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          Uri(
            path: '/social/analytics-insights',
            queryParameters: {
              'postImagePath': imagePath,
              'totalRevenue': totalRevenue,
              'accountReached': accountReached,
              'accountReachedChange': accountReachedChange,
              'likes': likes,
              'shares': shares,
            },
          ).toString(),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 73.r,
              offset: Offset(0, 73.h),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.01),
              blurRadius: 47.r,
              offset: Offset(0, 47.h),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 26.r,
              offset: Offset(0, 26.h),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.09),
              blurRadius: 12.r,
              offset: Offset(0, 12.h),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 3.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top section with image, revenue, and chart
            Padding(
              padding: EdgeInsets.all(12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Post image - Left side
                  Container(
                    width: 80.w,
                    height: 80.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(Icons.image, size: 40.w),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 15.w),
                  // Total Revenue - Center
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 15.h),
                        Text(
                          'Total Revenue',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            height: 1.0,
                          ),
                        ),
                        SizedBox(height: 15.h),
                        Text(
                          totalRevenue,
                          style: AppTypography.bodyLarge.copyWith(
                            fontSize: 24.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 15.w),
                  // Chart image - Right side
                  Container(
                    width: 99.w,
                    height: 90.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: Image.asset(
                        'assets/images/social/social_earnings_chart.webp',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom stats section
            SizedBox(
              height: 85.h,
              child: Row(
                children: [
                  // Left stats box - Account Reached
                  Container(
                    width: 127.w,
                    margin: EdgeInsets.only(left: 0.7.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C2C),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(10.r),
                        bottomRight: Radius.circular(5.r),
                        topLeft: Radius.circular(5.r),
                        topRight: Radius.circular(5.r),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          accountReached,
                          style: AppTypography.bodyLarge.copyWith(
                            fontSize: 20.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          'Account Reached',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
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
                  // Right stats box - Likes and Shares
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 5.w, right: 0.7.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C2C),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(5.r),
                          bottomRight: Radius.circular(10.r),
                          topLeft: Radius.circular(5.r),
                          topRight: Radius.circular(5.r),
                        ),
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
                                  fontSize: 16.sp,
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontWeight: FontWeight.w500,
                                  height: 1.0,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                likes,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 18.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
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
                                  fontSize: 16.sp,
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontWeight: FontWeight.w500,
                                  height: 1.0,
                                ),
                              ),

                              SizedBox(width: 4.w),
                              Text(
                                shares,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 18.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandDealTransactionCard extends StatelessWidget {
  const _BrandDealTransactionCard({
    required this.date,
    required this.brand,
    required this.amount,
    required this.paymentMethod,
    required this.transactionId,
  });

  final String date;
  final String brand;
  final String amount;
  final String paymentMethod;
  final String transactionId;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Format date from DD/MM/YYYY to "Month DD, YYYY"
        final dateParts = date.split('/');
        final formattedDate = dateParts.length == 3
            ? '${_getMonthName(int.parse(dateParts[1]))} ${dateParts[0]}, ${dateParts[2]}'
            : date;

        final brandHandle = '@${brand.toLowerCase()}official';

        context.push(
          Uri(
            path: '/social/transaction-detail',
            queryParameters: {
              'transactionId': transactionId,
              'brand': brand,
              'brandHandle': brandHandle,
              'amount': amount,
              'date': formattedDate,
              'time': '10:42 AM',
              'confirmationNumber': 'ABC22XYZ456',
            },
          ).toString(),
        );
      },
      child: Container(
        width: double.infinity,
        height: 100.h,
        padding: EdgeInsets.symmetric(horizontal: 16.1.w, vertical: 13.45.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Transaction ID
            Text(
              'Transaction ID: $transactionId',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                height: 1.0,
              ),
            ),
            SizedBox(height: 10.5.h),
            // Bottom row with image, date/brand, and amount/payment
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand image
                Container(
                  width: 42.191.w,
                  height: 42.191.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.asset(
                      'assets/images/social/brand_nike_logo.webp',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.business,
                          size: 24.w,
                          color: Colors.grey[600],
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                // Date and Brand
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        date,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          height: 1.0,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        brand,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.sp,
                          color: const Color(0xFF616161),
                          fontWeight: FontWeight.w400,
                          height: 1.22,
                        ),
                      ),
                    ],
                  ),
                ),
                // Amount and Payment Method
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      amount,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      paymentMethod,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        color: const Color(0xFF616161),
                        fontWeight: FontWeight.w400,
                        height: 1.22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
