import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/inbox/widgets/inbox_notification_card.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/services/live_streaming_service.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/notification.dart'
    as NotificationEntity;
import 'package:mr_amani_customer_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/user_block_provider.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

/// Inbox screen matching Figma design (Social-Media-With-Changes).
/// Displays notifications from API with Accept/Reject for live invitations.
class SocialInboxPage extends StatefulWidget {
  const SocialInboxPage({super.key});

  @override
  State<SocialInboxPage> createState() => _SocialInboxPageState();
}

class _SocialInboxPageState extends State<SocialInboxPage> {
  late final NotificationProvider _notificationProvider;
  final LiveStreamingService _liveStreamingService =
      LiveStreamingService.instance;

  @override
  void initState() {
    super.initState();
    _notificationProvider = di.sl<NotificationProvider>();
  }

  /// Called when this page becomes visible (e.g. from bottom nav).
  void loadPageData() {
    _notificationProvider.loadNotifications();
  }

  /// Get numeric user_id for accept/reject API (backend expects numeric string).
  Future<String> _getNumericUserId(BuildContext context) async {
    final profileProvider = context.read<ProfileProvider>();
    final userId = profileProvider.userProfile?.userId;
    if (userId != null && userId > 0) {
      return userId.toString();
    }
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        final parts = token.split('.');
        if (parts.length == 3) {
          var payload = parts[1];
          switch (payload.length % 4) {
            case 1:
              payload += '===';
              break;
            case 2:
              payload += '==';
              break;
            case 3:
              payload += '=';
              break;
          }
          final decoded = utf8.decode(base64Url.decode(payload));
          final json = jsonDecode(decoded) as Map<String, dynamic>;
          final uid = json['user_id'] as int?;
          if (uid != null) return uid.toString();
        }
      }
    } catch (_) {}
    final stored = await TokenStorage.getUserId();
    if (stored != null && stored.isNotEmpty) {
      if (RegExp(r'^\d+$').hasMatch(stored)) return stored;
    }
    return '';
  }

  /// Called when user navigates to this tab to refresh list.
  void refreshData() {
    _notificationProvider.refreshNotifications();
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

  String _getAvatarInitials(String message) {
    final words = message.trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return '??';
    if (words.length == 1) {
      final w = words.first;
      return w.length >= 2 ? w.substring(0, 2).toUpperCase() : w.toUpperCase();
    }
    final first = words.first;
    final last = words.last;
    return '${first.isNotEmpty ? first[0] : ''}${last.isNotEmpty ? last[0] : ''}'
        .toUpperCase();
  }

  List<InboxNotificationAction> _buildActionsForNotification(
    BuildContext context,
    NotificationEntity.Notification notification,
  ) {
    final l10n = AppLocalizations.of(context);

    if (notification.isLiveNotification &&
        notification.socialMediaLiveId != null &&
        notification.socialMediaLiveId!.isNotEmpty) {
      return [
        InboxNotificationAction(
          label: l10n?.translate('inboxAccept') ?? 'Accept',
          style: InboxActionStyle.primary,
          onPressed: () => _handleAcceptLive(context, notification),
        ),
        InboxNotificationAction(
          label: l10n?.translate('inboxReject') ?? 'Reject',
          style: InboxActionStyle.outline,
          onPressed: () => _handleRejectLive(context, notification),
        ),
      ];
    }

    if (notification.friendRequestId != null) {
      return [
        InboxNotificationAction(
          label: l10n?.translate('inboxAccept') ?? 'Accept',
          style: InboxActionStyle.primary,
          onPressed: () => _handleAcceptFriendRequest(context, notification),
        ),
        InboxNotificationAction(
          label: l10n?.translate('inboxReject') ?? 'Reject',
          style: InboxActionStyle.outline,
          onPressed: () => _handleRejectFriendRequest(context, notification),
        ),
      ];
    }

    return [];
  }

  Future<void> _handleAcceptLive(
    BuildContext context,
    NotificationEntity.Notification notification,
  ) async {
    final liveMongoId = notification.socialMediaLiveId;

    if (liveMongoId == null || liveMongoId.isEmpty) {
      if (context.mounted) {
        AppSnackbar.showError('Unable to accept invitation', context: context);
      }
      return;
    }

    // Accept API expects numeric user_id (e.g. "47"), not Mongo _id
    final effectiveUserId = await _getNumericUserId(context);
    if (effectiveUserId.isEmpty) {
      if (context.mounted) {
        AppSnackbar.showError('Please sign in to accept', context: context);
      }
      return;
    }

    try {
      final success = await _liveStreamingService.joinAsCohost(
        liveMongoId,
        effectiveUserId,
      );

      if (!context.mounted) return;

      if (success) {
        context.push(
          AppRoutes.socialCreate,
          extra: {
            'cohost': true,
            'liveMongoId': liveMongoId,
            'isAudioOnly': _liveStreamingService.isCohostAudioOnly,
            'isAntMedia': _liveStreamingService.isAntMediaCohost,
            'antMediaRoomId': _liveStreamingService.antMediaRoomId,
            'antMediaStreamId': _liveStreamingService.antMediaStreamId,
          },
        );
      } else {
        AppSnackbar.showError('Failed to join live', context: context);
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError('Error: $e', context: context);
      }
    }
  }

  Future<void> _handleRejectLive(
    BuildContext context,
    NotificationEntity.Notification notification,
  ) async {
    final liveMongoId = notification.socialMediaLiveId;

    if (liveMongoId == null || liveMongoId.isEmpty) return;

    // Reject API expects numeric user_id (e.g. "47"), not Mongo _id
    final effectiveUserId = await _getNumericUserId(context);
    if (effectiveUserId.isEmpty) return;

    final success =
        await _liveStreamingService.rejectLiveInvitation(liveMongoId, effectiveUserId);
    if (context.mounted) {
      if (success) {
        _notificationProvider.refreshNotifications();
        AppSnackbar.showSuccess('Invitation rejected', context: context);
      } else {
        AppSnackbar.showError('Failed to reject', context: context);
      }
    }
  }

  Future<void> _handleAcceptFriendRequest(
    BuildContext context,
    NotificationEntity.Notification notification,
  ) async {
    final friendRequestId = notification.friendRequestId;
    if (friendRequestId == null || friendRequestId.isEmpty) return;

    final friendRequestProvider = context.read<FriendRequestProvider>();
    final success = await friendRequestProvider.acceptRequest(friendRequestId);

    if (!context.mounted) return;

    if (success) {
      await _notificationProvider.markAsRead(notification.notificationId);
      await _notificationProvider.refreshNotifications();
      AppSnackbar.showSuccess('Now following', context: context);
    } else {
      AppSnackbar.showError(
        friendRequestProvider.error?.message ?? 'Failed to follow',
        context: context,
      );
    }
  }

  Future<void> _handleRejectFriendRequest(
    BuildContext context,
    NotificationEntity.Notification notification,
  ) async {
    final friendRequestId = notification.friendRequestId;
    if (friendRequestId == null || friendRequestId.isEmpty) return;

    final friendRequestProvider = context.read<FriendRequestProvider>();
    final success = await friendRequestProvider.rejectRequest(friendRequestId);

    if (!context.mounted) return;

    if (success) {
      await _notificationProvider.markAsRead(notification.notificationId);
      await _notificationProvider.refreshNotifications();
      AppSnackbar.showSuccess('Removed from requests', context: context);
    } else {
      AppSnackbar.showError(
        friendRequestProvider.error?.message ?? 'Failed to remove',
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final title = localizations.translate('socialInboxTitle') ?? 'Inbox';

    return ChangeNotifierProvider<NotificationProvider>.value(
      value: _notificationProvider,
      child: Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(title),
              Expanded(
                child: Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    // if (provider.isLoading && provider.notifications.isEmpty) {
                    //   return const Center(
                    //     child: LoadingIndicator(),
                    //   );
                    // }
                    if (provider.isLoading && provider.notifications.isEmpty) {
                      return const InboxShimmer();
                    }
                    if (provider.error != null && provider.notifications.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.all(16.w),
                        child: AppErrorWidget(
                          failure: provider.error!,
                          onRetry: () => provider.loadNotifications(),
                        ),
                      );
                    }
                    if (provider.notifications.isEmpty) {
                      return Center(
                        child: Text(
                          localizations.translate('dashboardNoPosts') ??
                              'No notifications',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondaryDark,
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => provider.refreshNotifications(),
                      color: Colors.white,
                      backgroundColor: AppColors.inboxCardBackground,
                      // child: ListView.builder(
                      //   padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      //   itemCount: provider.notifications.length,
                      //   itemBuilder: (context, index) {
                      //     final notification = provider.notifications[index];
                      //     final actions =
                      //         _buildActionsForNotification(context, notification);
                      //     return Padding(
                      //       padding: EdgeInsets.only(bottom: 12.h),
                      //       child: InboxNotificationCard(
                      //         avatarInitials:
                      //             _getAvatarInitials(notification.notification),
                      //         message: notification.notification,
                      //         timeAgo: _formatTimeAgo(notification.createdAt),
                      //         actions: actions,
                      //         onKebabTap: () =>
                      //             _showCardOptions(context, notification),
                      //         onAvatarTap: notification.userId.isNotEmpty
                      //             ? () {
                      //           print("tapped Here>>>>${notification.id}");
                      //           print("tapped Here>>>>${notification.userId}");
                      //           print("tapped Main user Id>>>>${notification.mainUserId}");
                      //           print("tapped Main user Id>>>>${notification.notification}");
                      //           print("tapped Main user Id>>>>${notification.createdBy}");
                      //           print("tapped Main user Id>>>>${notification.friendRequestId}");
                      //           print("tapped Main user Id>>>>${notification.friendRequestId}");
                      //                 context.push(
                      //                   AppRoutes.socialUserProfile,
                      //                   extra: {
                      //                     'userId': "${notification.mainUserId}",
                      //                     'userName': '',
                      //                     'userAvatar': '',
                      //                   },
                      //                 );
                      //               }
                      //             : null,
                      //       ),
                      //     );
                      //   },
                      // ),
                      child: Builder(
                        builder: (context) {
                          final filteredNotifications = provider.notifications.where((notification) {
                            // ❌ hide started live sessions
                            return !(notification.isLiveNotification &&
                                (notification.notification.toLowerCase().contains('started') ||
                                    notification.notification.toLowerCase().contains('live started')));
                          }).toList();

                          return ListView.builder(
                            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                            itemCount: filteredNotifications.length,
                            itemBuilder: (context, index) {
                              final notification = filteredNotifications[index];
                              final actions =
                              _buildActionsForNotification(context, notification);

                              return Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: InboxNotificationCard(
                                  avatarInitials:
                                  _getAvatarInitials(notification.notification),
                                  message: notification.notification,
                                  timeAgo: _formatTimeAgo(notification.createdAt),
                                  actions: actions,
                                  onKebabTap: () =>
                                      _showCardOptions(context, notification),
                                  onAvatarTap: notification.userId.isNotEmpty
                                      ? () {
                                    print("tapped Here>>>>${notification.id}");
                                    print("tapped Here>>>>${notification.userId}");
                                    print("tapped Main user Id>>>>${notification.mainUserId}");
                                    print("tapped Main user Id>>>>${notification.notification}");
                                    print("tapped Main user Id>>>>${notification.createdBy}");
                                    print("tapped Main user Id>>>>${notification.friendRequestId}");
                                    print("tapped Main user Id>>>>${notification.friendRequestId}");

                                    context.push(
                                      AppRoutes.socialUserProfile,
                                      extra: {
                                        'userId': "${notification.mainUserId}",
                                        'userName': '',
                                        'userAvatar': '',
                                      },
                                    );
                                  }
                                      : null,
                                ),
                              );
                            },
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

  Widget _buildHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
      child: Text(
        title,
        style: AppTypography.h3.copyWith(
          color: AppColors.textPrimaryDark,
          fontWeight: FontWeight.bold,
          fontSize: 24.sp,
        ),
      ),
    );
  }

  void _showCardOptions(
    BuildContext scaffoldContext,
    NotificationEntity.Notification notification,
  ) {
    showModalBottomSheet<void>(
      context: scaffoldContext,
      backgroundColor: AppColors.inboxCardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (modalContext) {
        final l10n = AppLocalizations.of(modalContext);
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.visibility_off_outlined,
                      color: Colors.white, size: 22.r),
                  title: Text(
                    l10n?.translate('inboxHide') ?? 'Hide',
                    style: AppTypography.bodyMedium.copyWith(color: Colors.white),
                  ),
                  onTap: () async {
                    Navigator.pop(modalContext);
                    final success = await _notificationProvider
                        .deleteNotificationById(notification.notificationId);
                    if (!mounted) return;
                    if (success) {
                      AppSnackbar.showSuccess(
                        'Notification hidden',
                        context: scaffoldContext,
                      );
                    } else {
                      AppSnackbar.showError(
                        _notificationProvider.error?.message ?? 'Failed to hide',
                        context: scaffoldContext,
                      );
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.block_outlined, color: Colors.white, size: 22.r),
                  title: FutureBuilder<bool>(
                    future: di.sl<UserBlockProvider>().isUserBlocked(notification.userId),
                    builder: (_, snapshot) {
                      final isBlocked = snapshot.data ?? false;
                      final label = isBlocked ? 'Unblock' : 'Block';
                      return Text(
                        l10n?.translate(isBlocked ? 'inboxUnblock' : 'inboxBlock') ??
                            label,
                        style: AppTypography.bodyMedium.copyWith(color: Colors.white),
                      );
                    },
                  ),
                  onTap: () async {
                    Navigator.pop(modalContext);
                    final blockProvider = di.sl<UserBlockProvider>();
                    final isBlocked = await blockProvider.isUserBlocked(notification.userId);
                    final success = isBlocked
                        ? await blockProvider.unblockUser(notification.userId)
                        : await blockProvider.blockUser(notification.userId);
                    if (!mounted) return;
                    if (success) {
                      await _notificationProvider
                          .deleteNotificationById(notification.notificationId);
                      _notificationProvider.refreshNotifications();
                      AppSnackbar.showSuccess(
                        isBlocked ? 'User unblocked' : 'User blocked',
                        context: scaffoldContext,
                      );
                    } else {
                      AppSnackbar.showError(
                        blockProvider.error ?? 'Failed to ${isBlocked ? 'unblock' : 'block'}',
                        context: scaffoldContext,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


class InboxShimmer extends StatelessWidget {
  const InboxShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (_, __) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade800,
            highlightColor: Colors.grey.shade700,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 24, backgroundColor: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 12, width: double.infinity, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(height: 10, width: 150, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}