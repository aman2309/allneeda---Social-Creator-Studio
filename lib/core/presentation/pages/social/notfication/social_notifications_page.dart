import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/constants/app_assets.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/app_text.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/system_notification.dart';
import 'package:mr_amani_customer_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SocialNotificationPage extends StatefulWidget {
  const SocialNotificationPage({super.key});

  @override
  State<SocialNotificationPage> createState() => _SocialNotificationPageState();
}

class _SocialNotificationPageState extends State<SocialNotificationPage> {
  late final NotificationProvider _provider;
  final ScrollController _scrollController = ScrollController();

  int _selectedFilterIndex = 0;
  static const _filterEntries = [
    ('All', 'all'),
    ('Report', 'report'),
    ('Allneeda', 'allneeda'),
    ('Account updates', 'account_update'),
  ];

  @override
  void initState() {
    super.initState();
    _provider = di.sl<NotificationProvider>();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.loadSystemNotifications(category: 'all');
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels < pos.maxScrollExtent - 200) return;
    _provider.loadMoreSystemNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildFilters(),
              Expanded(
                child: Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    if (provider.systemLoading &&
                        provider.systemNotifications.isEmpty) {
                      return _buildShimmer();
                    }

                    if (provider.systemError != null &&
                        provider.systemNotifications.isEmpty) {
                      return _buildError(provider);
                    }

                    if (provider.systemNotifications.isEmpty) {
                      return _buildEmpty();
                    }

                    return _buildList(provider);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(NotificationProvider provider) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              color: const Color(0xFF8E8E93),
              size: 48.r,
            ),
            SizedBox(height: 16.h),
            AppText(
              'Something went wrong',
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
            SizedBox(height: 8.h),
            AppText(
              provider.systemError?.message ?? 'Unknown error',
              textAlign: TextAlign.center,
              color: const Color(0xFF8E8E93),
              fontSize: 14.sp,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: provider.refreshSystemNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dashboardPink,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: AppText(
                'Retry',
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            color: const Color(0xFF1C1C1E),
            size: 64.r,
          ),
          SizedBox(height: 16.h),
          AppText(
            'No notifications yet',
            color: const Color(0xFF8E8E93),
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1A1A1A),
      highlightColor: const Color(0xFF2A2A2A),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0),
        itemCount: 6,
        itemBuilder: (_, __) => Container(
          margin: EdgeInsets.only(bottom: 16.h),
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1C1C1E),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 80.w,
                          height: 12.h,
                          color: const Color(0xFF1C1C1E),
                        ),
                        SizedBox(height: 6.h),
                        Container(
                          width: 60.w,
                          height: 10.h,
                          color: const Color(0xFF1C1C1E),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Container(
                width: 150.w,
                height: 16.h,
                color: const Color(0xFF1C1C1E),
              ),
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                height: 12.h,
                color: const Color(0xFF1C1C1E),
              ),
              SizedBox(height: 4.h),
              Container(
                width: 200.w,
                height: 12.h,
                color: const Color(0xFF1C1C1E),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(NotificationProvider provider) {
    final items = provider.systemNotifications;
    final showLoadMore =
        provider.systemHasNextPage || provider.systemLoadingMore;

    return RefreshIndicator(
      onRefresh: provider.refreshSystemNotifications,
      color: Colors.white,
      backgroundColor: const Color(0xFF111111),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0),
        itemCount: items.length + (showLoadMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: provider.systemLoadingMore
                  ? const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const SizedBox.shrink(),
            );
          }
          return _SystemNotificationCard(
            notification: items[index],
            onTap: () => _handleTap(context, items[index], provider),
          );
        },
      ),
    );
  }

  void _handleTap(
    BuildContext context,
    SystemNotification notification,
    NotificationProvider provider,
  ) {
    if (!notification.isRead) {
      provider.markSystemNotificationAsRead(notification.id);
    }

    if (notification.isReport) {
      _navigateToReport(context, notification);
    } else {
      context.push(AppRoutes.systemNotificationDetail, extra: notification);
    }
  }

  void _navigateToReport(
    BuildContext context,
    SystemNotification notification,
  ) {
    final reportId = notification.reportId;
    if (reportId != null) {
      context.push(
        AppRoutes.socialReportDetails,
        extra: {'reelReportsId': reportId},
      );
    } else {
      context.push(AppRoutes.socialReportDetails);
    }
  }

  List<String> get _filterCategories =>
      _filterEntries.map((e) => e.$2).toList();

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 24.r),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Expanded(
            child: AppText(
              'System notifications',
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
            ),
          ),
          GestureDetector(
            onTap: () => context.push(AppRoutes.socialChatNotificationSettings),
            child: Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.settings_outlined,
                color: Colors.white,
                size: 24.r,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 20.h),
      child: SizedBox(
        height: 42.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: _filterEntries.length,
          itemBuilder: (context, index) {
            final isSelected = _selectedFilterIndex == index;
            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: GestureDetector(
                onTap: () {
                  if (isSelected) return;
                  setState(() => _selectedFilterIndex = index);
                  _provider.loadSystemNotifications(
                    category: _filterCategories[index],
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.dashboardPink
                        : const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(10.r),
                    border: isSelected
                        ? null
                        : Border.all(color: const Color(0xFF333333), width: 1),
                  ),
                  alignment: Alignment.center,
                  child: AppText(
                    _filterEntries[index].$1,
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SystemNotificationCard extends StatelessWidget {
  const _SystemNotificationCard({
    required this.notification,
    required this.onTap,
  });

  final SystemNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIcon(),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        notification.categoryLabel ??
                            notification.category.toUpperCase(),
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      SizedBox(height: 2.h),
                      AppText(
                        _formatDate(notification.createdAt),
                        color: const Color(0xFF8E8E93),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.more_horiz, color: Colors.white, size: 24.r),
              ],
            ),
            SizedBox(height: 16.h),
            AppText(
              notification.title,
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: 6.h),
            AppText(
              notification.message,
              color: const Color(0xFFEBEBF5).withValues(alpha: 0.6),
              fontSize: 14.sp,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              height: 1.4,
            ),
            if (notification.actionLabel != null) ...[
              SizedBox(height: 14.h),
              AppText(
                notification.actionLabel!,
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    Widget icon;
    final category = notification.category.toLowerCase();

    if (category == 'report') {
      icon = Icon(Icons.flag, color: Colors.white, size: 24.r);
    } else if (category == 'allneeda' || category == 'system') {
      icon = SvgPicture.asset(
        AppAssets.systemNotification,
        width: 24.r,
        height: 24.r,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      );
    } else if (category == 'account_update') {
      icon = Icon(Icons.arrow_upward, color: Colors.white, size: 24.r);
    } else {
      icon = Icon(Icons.notifications, color: Colors.white, size: 24.r);
    }

    return Container(
      width: 48.r,
      height: 48.r,
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1E),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: icon,
    );
  }

  String _formatDate(DateTime date) {
    final months = [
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
    return '${months[date.month - 1]} ${date.day}';
  }
}
