import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/notification.dart'
    as notification_entity;
import 'package:mr_amani_customer_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

class SocialNotificationPage extends StatefulWidget {
  const SocialNotificationPage({super.key});

  @override
  State<SocialNotificationPage> createState() => _SocialNotificationPageState();
}

class _SocialNotificationPageState extends State<SocialNotificationPage> {
  late NotificationProvider _notificationProvider;
  int _selectedFilterIndex = 0;
  final List<String> _filters = [
    'All',
    'Report',
    'Allneeda',
    'Account updates',
  ];

  @override
  void initState() {
    super.initState();
    _notificationProvider = di.sl<NotificationProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notificationProvider.loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _notificationProvider,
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
                    if (provider.isLoading && provider.notifications.isEmpty) {
                      return const Center(child: ThemedLoader());
                    }

                    final notifications = _getFilteredNotifications(
                      provider.notifications,
                    );

                    if (notifications.isEmpty) {
                      return Center(
                        child: Text(
                          'No notifications',
                          style: GoogleFonts.sora(color: Colors.white54),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: provider.refreshNotifications,
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          return _NotificationCard(
                            notification: notifications[index],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<notification_entity.Notification> _getFilteredNotifications(
    List<notification_entity.Notification> all,
  ) {
    if (_selectedFilterIndex == 0) return all;
    final filter = _filters[_selectedFilterIndex].toLowerCase();
    return all
        .where((n) => n.notification.toLowerCase().contains(filter))
        .toList();
  }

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
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedFilterIndex == index;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: ChoiceChip(
              label: Text(_filters[index]),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedFilterIndex = index);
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification});

  final notification_entity.Notification notification;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              _buildIcon(),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTypeLabel(),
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
              const Icon(Icons.more_horiz, color: Colors.white54),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            _getTitle(),
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            notification.notification,
            style: GoogleFonts.sora(color: Colors.white70, fontSize: 13.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            'View more',
            style: GoogleFonts.sora(
              color: AppColors.dashboardPink,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    IconData iconData = Icons.notifications;
    Color color = Colors.blue;

    if (notification.notification.toLowerCase().contains('report')) {
      iconData = Icons.flag_outlined;
      color = Colors.white54;
    } else if (notification.notification.toLowerCase().contains('allneeda')) {
      iconData = Icons.blur_on_rounded;
      color = Colors.purple;
    } else if (notification.notification.toLowerCase().contains('account')) {
      iconData = Icons.arrow_upward_rounded;
      color = Colors.white;
    }

    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        color: const Color(0xFF222222),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: color, size: 24.r),
    );
  }

  String _getTypeLabel() {
    if (notification.notification.toLowerCase().contains('report'))
      return 'Report';
    if (notification.notification.toLowerCase().contains('allneeda'))
      return 'Allneeda';
    if (notification.notification.toLowerCase().contains('account'))
      return 'Account updates';
    return 'Notification';
  }

  String _getTitle() {
    if (notification.notification.toLowerCase().contains('report'))
      return 'Report result updated';
    if (notification.notification.toLowerCase().contains('allneeda'))
      return 'About visual search tags';
    if (notification.notification.toLowerCase().contains('account'))
      return 'About visual search tags';
    return 'System Notification';
  }

  String _formatDate(DateTime date) {
    return 'June 23'; // Static for UI matching, or use intl
  }
}
