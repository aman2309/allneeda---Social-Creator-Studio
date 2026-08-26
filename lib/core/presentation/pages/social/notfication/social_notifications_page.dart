import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/system_notification.dart';
import 'package:mr_amani_customer_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SocialNotificationPage extends StatefulWidget {
  const SocialNotificationPage({super.key});

  @override
  State<SocialNotificationPage> createState() =>
      _SocialNotificationPageState();
}

class _SocialNotificationPageState extends State<SocialNotificationPage> {
  late final NotificationProvider _provider;
  final ScrollController _scrollController = ScrollController();

  int _selectedFilterIndex = 0;
  static const _filterEntries = [
    ('All', 'all'),
    ('Report', 'report'),
    ('Promotional', 'promotional'),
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
            Icon(Icons.wifi_off_rounded, color: Colors.white38, size: 48.r),
            SizedBox(height: 16.h),
            Text(
              'Something went wrong',
              style: GoogleFonts.sora(
                color: Colors.white70,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              provider.systemError?.message ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: GoogleFonts.sora(color: Colors.white38, fontSize: 13.sp),
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: provider.refreshSystemNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dashboardPink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: Text(
                'Retry',
                style: GoogleFonts.sora(color: Colors.white),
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
            color: Colors.white24,
            size: 56.r,
          ),
          SizedBox(height: 14.h),
          Text(
            'No notifications',
            style: GoogleFonts.sora(color: Colors.white54, fontSize: 15.sp),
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
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        itemCount: 6,
        itemBuilder: (_, __) => Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(16.w),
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
                    width: 40.r,
                    height: 40.r,
                    decoration: const BoxDecoration(
                      color: Color(0xFF222222),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 80.w,
                          height: 10.h,
                          color: const Color(0xFF222222),
                        ),
                        SizedBox(height: 6.h),
                        Container(
                          width: 50.w,
                          height: 8.h,
                          color: const Color(0xFF222222),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                height: 14.h,
                color: const Color(0xFF222222),
              ),
              SizedBox(height: 8.h),
              Container(
                width: 200.w,
                height: 12.h,
                color: const Color(0xFF222222),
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
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        itemCount: items.length + (showLoadMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: provider.systemLoadingMore
                  ? Center(
                      child: SizedBox(
                        width: 24.r,
                        height: 24.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white54,
                        ),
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
      context.push(
        AppRoutes.systemNotificationDetail,
        extra: notification,
      );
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          Expanded(
            child: Text(
              'System notifications',
              textAlign: TextAlign.center,
              style: GoogleFonts.sora(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: () =>
                context.push(AppRoutes.socialChatNotificationSettings),
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 40.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: _filterEntries.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedFilterIndex == index;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: ChoiceChip(
              label: Text(_filterEntries[index].$1),
              selected: isSelected,
              onSelected: (selected) {
                if (!selected) return;
                setState(() => _selectedFilterIndex = index);
                _provider.loadSystemNotifications(
                  category: _filterCategories[index],
                );
              },
              labelStyle: GoogleFonts.sora(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              backgroundColor: const Color(0xFF1A1A1A),
              selectedColor: AppColors.dashboardPink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
                side: BorderSide.none,
              ),
              showCheckmark: false,
            ),
          );
        },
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
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: notification.isRead
              ? const Color(0xFF111111)
              : const Color(0xFF161616),
          borderRadius: BorderRadius.circular(16.r),
          border: notification.isRead
              ? null
              : Border.all(
                  color: AppColors.dashboardPink.withValues(alpha: 0.2),
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildIcon(),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.categoryLabel ??
                            notification.category.toUpperCase(),
                        style: GoogleFonts.sora(
                          color: Colors.white54,
                          fontSize: 12.sp,
                        ),
                      ),
                      Text(
                        _formatDate(notification.createdAt),
                        style: GoogleFonts.sora(
                          color: Colors.white38,
                          fontSize: 10.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!notification.isRead)
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: const BoxDecoration(
                      color: AppColors.dashboardPink,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              notification.title,
              style: GoogleFonts.sora(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              notification.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.sora(
                color: Colors.white70,
                fontSize: 13.sp,
              ),
            ),
            if (notification.actionLabel != null) ...[
              SizedBox(height: 12.h),
              Text(
                notification.actionLabel!,
                style: GoogleFonts.sora(
                  color: AppColors.dashboardPink,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    IconData iconData;
    Color color;

    switch (notification.category.toLowerCase()) {
      case 'report':
        iconData = Icons.flag_outlined;
        color = Colors.amber;
        break;
      case 'promotional':
        iconData = Icons.local_offer_outlined;
        color = Colors.purple;
        break;
      case 'account_update':
        iconData = Icons.person_outline_rounded;
        color = Colors.white;
        break;
      case 'message':
        iconData = Icons.chat_bubble_outline;
        color = Colors.blue;
        break;
      case 'follow':
        iconData = Icons.person_add_outlined;
        color = Colors.purple;
        break;
      case 'live':
        iconData = Icons.videocam_outlined;
        color = Colors.red;
        break;
      default:
        iconData = Icons.notifications;
        color = Colors.teal;
    }

    return Container(
      width: 40.r,
      height: 40.r,
      decoration: const BoxDecoration(
        color: Color(0xFF222222),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: color, size: 24.r),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${local.day}/${local.month}/${local.year}';
  }
}
