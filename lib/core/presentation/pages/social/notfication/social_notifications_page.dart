import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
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
  late FriendRequestProvider _friendRequestProvider;

  @override
  void initState() {
    super.initState();
    _notificationProvider = di.sl<NotificationProvider>();
    _friendRequestProvider = di.sl<FriendRequestProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notificationProvider.loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _notificationProvider),
        ChangeNotifierProvider.value(value: _friendRequestProvider),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.notifications.isEmpty) {
                      return const Center(child: ThemedLoader());
                    }

                    if (provider.error != null) {
                      return AppErrorWidget(
                        failure: provider.error!,
                        onRetry: () => provider.loadNotifications(),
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
                                    color: Colors.white,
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
                        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
                        child: Column(
                          children: [
                            ...provider.notifications.map(
                              (notification) => Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _NotificationRow(
                                  notification: notification,
                                  notificationProvider: provider,
                                  onTap: () async {
                                    // Mark as read when tapped
                                    if (!notification.isRead) {
                                      await provider.markAsRead(
                                        notification.notificationId,
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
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

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 24.w,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Notifications',
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.notification,
    required this.notificationProvider,
    this.onTap,
  });

  final notification_entity.Notification notification;
  final NotificationProvider notificationProvider;
  final VoidCallback? onTap;

  static const _ellipsisIconPath = 'assets/icons/social/more_options.svg';

  bool get _isFriendRequest =>
      notification.routes == '/friendRequest' &&
      notification.friendRequestId != null &&
      !notification.isRead;

  @override
  Widget build(BuildContext context) {
    final message = _buildMessage();
    final timeAgo = _formatTimeAgo(notification.createdAt);
    final avatarInitials = _getAvatarInitials(notification.notification);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(8.w, 12.h, 8.w, 12.h),
        decoration: BoxDecoration(
          color: notification.isRead
              ? const Color(0xFF2A2A2A)
              : const Color(0xFF2A2A2A).withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(14.r),
          border: notification.isRead
              ? null
              : Border.all(
                  color: const Color(0xFF880084).withValues(alpha: 0.3),
                  width: 1,
                ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(200.r),
              ),
              child: Center(
                child: Text(
                  avatarInitials,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF73839B),
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  message,
                  if (_isFriendRequest) ...[
                    SizedBox(height: 8.h),
                    _buildActionButtons(context),
                  ],
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SvgPicture.asset(
                  _ellipsisIconPath,
                  width: 24.w,
                  height: 24.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  timeAgo,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage() {
    return Text(
      notification.notification,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        fontFamily: 'Inter',
      ),
    );
  }

  String _getAvatarInitials(String notificationText) {
    // Extract initials from notification text
    // For "Friend Request Received", return "FR"
    // For "Payment received", return "PR"
    // For "Your order has been shipped", return "OS"
    final words = notificationText.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else if (words.isNotEmpty) {
      return words[0]
          .substring(0, words[0].length > 2 ? 2 : words[0].length)
          .toUpperCase();
    }
    return 'N';
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    return Consumer<FriendRequestProvider>(
      builder: (context, friendRequestProvider, _) {
        final isProcessing = friendRequestProvider.isLoading;
        return Row(
          children: [
            _ActionButton(
              label: 'Follow Back',
              isPrimary: true,
              onTap: isProcessing
                  ? null
                  : () async {
                      if (notification.friendRequestId != null) {
                        final success = await friendRequestProvider
                            .acceptRequest(notification.friendRequestId!);
                        if (success && context.mounted) {
                          notificationProvider.removeNotificationLocally(
                            notification.notificationId,
                          );
                          await notificationProvider.refreshNotifications();
                        }
                      }
                    },
            ),
            SizedBox(width: 8.w),
            _ActionButton(
              label: 'Decline',
              isPrimary: false,
              onTap: isProcessing
                  ? null
                  : () async {
                      if (notification.friendRequestId != null) {
                        final success = await friendRequestProvider
                            .rejectRequest(notification.friendRequestId!);
                        if (success && context.mounted) {
                          notificationProvider.removeNotificationLocally(
                            notification.notificationId,
                          );
                          await notificationProvider.refreshNotifications();
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.isPrimary,
    this.onTap,
  });

  final String label;
  final bool isPrimary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFF880084) : const Color(0xFF0D0D0D),
          border: isPrimary
              ? null
              : Border.all(color: const Color(0xFFEFEFEF), width: 1.w),
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ),
    );
  }
}
