import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/notification.dart'
    as notification_entity;
import 'package:mr_amani_customer_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final NotificationProvider _notificationProvider;

  @override
  void initState() {
    super.initState();
    _notificationProvider = di.sl<NotificationProvider>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _notificationProvider.loadNotifications(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return ChangeNotifierProvider.value(
      value: _notificationProvider,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, localizations),
              Expanded(
                child: Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.notifications.isEmpty) {
                      return const Center(child: ThemedLoader());
                    }

                    if (provider.error != null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Error loading notifications',
                              style: AppTypography.bodyMedium.copyWith(
                                color: Colors.red,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: () => provider.refreshNotifications(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (provider.notifications.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: provider.refreshNotifications,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.6,
                              child: Center(
                                child: Text(
                                  'No notifications',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: provider.refreshNotifications,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 30.h),
                            ..._buildSections(context, provider, localizations),
                            SizedBox(height: 20.h),
                          ],
                        ),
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

  List<Widget> _buildSections(
    BuildContext context,
    NotificationProvider provider,
    AppLocalizations localizations,
  ) {
    final groupedNotifications = provider.notificationsByDay;
    return [
      for (final entry in groupedNotifications.entries) ...[
        _buildSection(context, title: entry.key, notifications: entry.value),
        SizedBox(height: 40.h),
      ],
    ];
  }

  Widget _buildHeader(BuildContext context, AppLocalizations localizations) {
    return Padding(
      padding: EdgeInsets.fromLTRB(15.w, 24.h, 15.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 24.w,
              height: 24.w,
              alignment: Alignment.center,
              child: SvgPicture.asset(
                'assets/icons/notifications_back_arrow.svg',
                width: 24.w,
                height: 24.w,
                colorFilter: const ColorFilter.mode(
                  Colors.black,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              localizations.notificationsTitle,
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => context.push(AppRoutes.notificationSettings),
            child: Container(
              width: 24.w,
              height: 24.w,
              alignment: Alignment.center,
              child: SvgPicture.asset(
                'assets/icons/notifications_settings.svg',
                width: 24.w,
                height: 24.w,
                colorFilter: const ColorFilter.mode(
                  Colors.black,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<notification_entity.Notification> notifications,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.h6.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 16.h),
        ...notifications.map(
          (notification) => Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: _NotificationCard(notification: notification),
          ),
        ),
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification});

  final notification_entity.Notification notification;

  static const _iconPaths = <int, String>{
    1: 'assets/icons/notifications_order.svg',
    2: 'assets/icons/notifications_delivery.svg',
    3: 'assets/icons/notifications_offer.svg',
    4: 'assets/icons/notifications_account.svg',
    5: 'assets/icons/notifications_payment_error.svg',
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.read<NotificationProvider>();

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(Icons.delete, color: Colors.white, size: 24.w),
      ),
      confirmDismiss: (_) =>
          provider.deleteNotificationById(notification.notificationId),
      child: GestureDetector(
        onTap: () async {
          if (!notification.isRead) {
            await provider.markAsRead(notification.notificationId);
          }

          if (context.mounted &&
              notification.routes.isNotEmpty &&
              notification.routes != '/') {
            context.push(notification.routes);
          }
        },
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: notification.isRead ? Colors.white : const Color(0xFFF1FAFF),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: notification.isRead
                  ? Colors.grey.withValues(alpha: 0.2)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: AppColors.brandBlue,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  _iconPaths[notification.notificationTypeId] ?? _iconPaths[1]!,
                  width: 24.w,
                  height: 24.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notification.notification,
                            style: AppTypography.h6.copyWith(
                              fontSize: 14.sp,
                              fontWeight: notification.isRead
                                  ? FontWeight.normal
                                  : FontWeight.bold,
                              color: const Color(0xFF1C0D0D),
                              height: 24 / 14,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: const BoxDecoration(
                              color: AppColors.brandRed,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatDate(notification.createdAt),
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.normal,
                        color: const Color(0xFF7C7C7C),
                        height: 21 / 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
