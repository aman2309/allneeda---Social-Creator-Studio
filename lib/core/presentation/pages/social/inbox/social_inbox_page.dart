import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/network/dio_client.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/inbox/widgets/inbox_notification_card.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_messages_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/live/data/datasources/live_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/notification.dart'
    as notification_entity;
import 'package:mr_amani_customer_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/datasources/social_reel_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_response_model.dart';
import 'package:mr_amani_customer_app/features/user_profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/user_block_provider.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

/// Inbox screen matching Figma design (Social-Media-With-Changes).
/// Displays notifications from API with Accept/Reject for live invitations.
class SocialInboxPage extends StatefulWidget {
  const SocialInboxPage({
    super.key,
    this.initialTab = 0,
    this.notificationRefreshToken,
  });

  /// 0 = messages, 1 = notifications.
  final int initialTab;
  final String? notificationRefreshToken;

  @override
  State<SocialInboxPage> createState() => _SocialInboxPageState();
}

class _SocialInboxPageState extends State<SocialInboxPage> {
  late final NotificationProvider _notificationProvider;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _notificationSearchController =
      TextEditingController();
  final GlobalKey _messagesKey = GlobalKey();
  late int _selectedTab;
  bool _notificationsLoaded = false;
  _ActivityVisibility _activityVisibility = _ActivityVisibility.public;

  /// Blocks duplicate taps while a notification is opening.
  int? _processingNotificationId;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab == 1 ? 1 : 0;
    _notificationProvider = di.sl<NotificationProvider>();
    _scrollController.addListener(_onScroll);
    _notificationSearchController.addListener(_onNotificationSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedTab != 1) return;
      _notificationsLoaded = true;
      _notificationProvider.loadNotifications();
    });
  }

  @override
  void didUpdateWidget(covariant SocialInboxPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final tabChanged = oldWidget.initialTab != widget.initialTab;
    final refreshRequested =
        oldWidget.notificationRefreshToken != widget.notificationRefreshToken;
    if (!tabChanged && !refreshRequested) return;

    _selectedTab = widget.initialTab == 1 ? 1 : 0;
    if (_selectedTab == 1) {
      _notificationsLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _notificationProvider.refreshNotifications();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _notificationSearchController.removeListener(_onNotificationSearchChanged);
    _notificationSearchController.dispose();
    super.dispose();
  }

  void _onNotificationSearchChanged() => setState(() {});

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;
    _notificationProvider.loadMoreNotifications();
  }

  /// Called when this page becomes visible (e.g. from bottom nav).
  void loadPageData() {
    print('[INBOX_PAGE] loadPageData() called. selectedTab: $_selectedTab');
    (_messagesKey.currentState as dynamic)?.loadPageData();
    if (_selectedTab == 1 && !_notificationsLoaded) {
      _notificationsLoaded = true;
      _notificationProvider.loadNotifications();
    }
  }

  /// Called when user navigates to this tab to refresh list.
  void refreshData() {
    if (_selectedTab == 0) {
      (_messagesKey.currentState as dynamic)?.refreshData();
    } else {
      _notificationProvider.refreshNotifications();
    }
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

  /// Strips the action suffix so only the sender display name remains.
  String _extractSenderNameFromNotification(String message) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return '';

    final lower = trimmed.toLowerCase();
    const suffixPatterns = [
      ' shared a post with you',
      ' liked your post',
      ' liked your video',
      ' liked your reel',
      ' added a new post',
      ' added a new video',
      ' added a new reel',
      ' created a new post',
      ' created a new video',
      ' created a new reel',
      ' posted a new post',
      ' posted a new video',
      ' posted a new reel',
      ' commented on your post',
      ' commented on your video',
      ' followed you',
      ' started a live',
      ' live started',
      ' invited you to',
      ' invited you',
      ' sent you a friend request',
      ' wants to be your friend',
      ' accepted your friend request',
      ' rejected your friend request',
    ];

    for (final pattern in suffixPatterns) {
      final index = lower.indexOf(pattern);
      if (index > 0) {
        return trimmed.substring(0, index).trim();
      }
    }

    final verbMatch = RegExp(
      r'\s+(shared|liked|added|created|posted|commented|followed|started|invited|sent|accepted|rejected|joined|mentioned)\b',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (verbMatch != null && verbMatch.start > 0) {
      return trimmed.substring(0, verbMatch.start).trim();
    }

    return trimmed;
  }

  /// First letter of first name + first letter of last name (e.g. "Liaqat Paindah" → "LP").
  String _getAvatarInitials(String message) {
    final name = _extractSenderNameFromNotification(message);
    final words = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '??';

    if (words.length == 1) {
      final w = words.first;
      if (w.length >= 2) {
        return '${w[0]}${w[w.length - 1]}'.toUpperCase();
      }
      return w.toUpperCase();
    }

    final firstName = words.first;
    final lastName = words.last;
    return '${firstName[0]}${lastName[0]}'.toUpperCase();
  }

  List<InboxNotificationAction> _buildActionsForNotification(
    BuildContext context,
    notification_entity.Notification notification,
  ) {
    final l10n = AppLocalizations.of(context);

    if (notification.hasPendingAction &&
        (notification.actionType == 'guest_invite' ||
            notification.actionType == 'live_join_request' ||
            notification.actionType == 'moderator_invite')) {
      return [
        InboxNotificationAction(
          label: l10n?.translate('inboxDecline') ?? 'Decline',
          style: InboxActionStyle.outline,
          onPressed: () =>
              _respondToLiveAction(context, notification, accept: false),
        ),
        InboxNotificationAction(
          label: l10n?.translate('inboxAccept') ?? 'Accept',
          style: InboxActionStyle.primary,
          onPressed: () =>
              _respondToLiveAction(context, notification, accept: true),
        ),
      ];
    }

    if (notification.friendRequestId?.isNotEmpty ?? false) {
      return [
        InboxNotificationAction(
          label: l10n?.translate('inboxDecline') ?? 'Decline',
          style: InboxActionStyle.outline,
          onPressed: () => _handleRejectFriendRequest(context, notification),
        ),
        InboxNotificationAction(
          label: l10n?.translate('inboxAccept') ?? 'Accept',
          style: InboxActionStyle.primary,
          onPressed: () => _handleAcceptFriendRequest(context, notification),
        ),
      ];
    }

    return [];
  }

  /// Notification tap targets based on message content.
  _InboxNotificationTapAction _tapActionForNotification(
    notification_entity.Notification notification,
  ) {
    final message = notification.notification.toLowerCase();

    if (notification.isLiveNotification) {
      if (message.contains('started a live') ||
          message.contains('live started')) {
        return _InboxNotificationTapAction.openLive;
      }
      // For other live notifications, allow opening profile as a basic action
      return _InboxNotificationTapAction.openProfile;
    }

    if (notification.friendRequestId != null) {
      return _InboxNotificationTapAction.none;
    }
    if (message.contains('liked your post') ||
        message.contains('liked your video') ||
        message.contains('liked your reel')) {
      return _InboxNotificationTapAction.openPost;
    }
    if (message.contains('added a new post') ||
        message.contains('added a new video') ||
        message.contains('added a new reel') ||
        message.contains('created a new post') ||
        message.contains('created a new video') ||
        message.contains('created a new reel') ||
        message.contains('posted a new post') ||
        message.contains('posted a new video') ||
        message.contains('posted a new reel')) {
      return _InboxNotificationTapAction.openPost;
    }
    if (message.contains('shared a post with you') ||
        message.contains('shared a video with you') ||
        message.contains('shared a reel with you')) {
      return _InboxNotificationTapAction.openPost;
    }
    if (message.contains('commented on your post') ||
        message.contains('commented on your video') ||
        message.contains('commented on your reel') ||
        message.contains('commented on your')) {
      return _InboxNotificationTapAction.openPostComments;
    }
    return _InboxNotificationTapAction.openProfile;
  }

  int? _postIdFromNotification(notification_entity.Notification notification) {
    if (notification.realPostId != null && notification.realPostId! > 0) {
      return notification.realPostId;
    }

    final routes = notification.routes.trim();
    if (routes.isEmpty || routes == '/') return null;

    final uri = routes.startsWith('/')
        ? Uri.parse('https://app$routes')
        : (Uri.tryParse(routes) ?? Uri());

    final fromQuery =
        uri.queryParameters['postId'] ??
        uri.queryParameters['realPostId'] ??
        uri.queryParameters['Real_Post_id'];
    if (fromQuery != null) {
      final parsed = int.tryParse(fromQuery);
      if (parsed != null) return parsed;
    }

    final postPathMatch = RegExp(r'/post/(\d+)').firstMatch(routes);
    if (postPathMatch != null) {
      return int.tryParse(postPathMatch.group(1)!);
    }

    final reelPathMatch = RegExp(
      r'/Reel/(?:getById|view)/(\d+)',
      caseSensitive: false,
    ).firstMatch(routes);
    if (reelPathMatch != null) {
      return int.tryParse(reelPathMatch.group(1)!);
    }

    final reelIdPathMatch = RegExp(
      r'/getById/(\d+)',
      caseSensitive: false,
    ).firstMatch(routes);
    if (reelIdPathMatch != null) {
      return int.tryParse(reelIdPathMatch.group(1)!);
    }

    if (RegExp(r'^\d+$').hasMatch(routes)) {
      return int.tryParse(routes);
    }

    return null;
  }

  String? _reelMongoIdFromNotification(
    notification_entity.Notification notification,
  ) {
    final reelMongoId = notification.reelMongoId;
    if (reelMongoId != null && reelMongoId.isNotEmpty) return reelMongoId;

    final routes = notification.routes.trim();
    if (routes.isEmpty) return null;

    if (RegExp(r'^[a-f0-9]{24}$', caseSensitive: false).hasMatch(routes)) {
      return routes;
    }

    final uri = routes.startsWith('/')
        ? Uri.parse('https://app$routes')
        : (Uri.tryParse(routes) ?? Uri());
    final fromQuery =
        uri.queryParameters['reelId'] ??
        uri.queryParameters['Reel_id'] ??
        uri.queryParameters['_id'];
    if (fromQuery != null &&
        RegExp(r'^[a-f0-9]{24}$', caseSensitive: false).hasMatch(fromQuery)) {
      return fromQuery;
    }

    final mongoPathMatch = RegExp(
      r'/Reel/(?:getById|view)/([a-f0-9]{24})',
      caseSensitive: false,
    ).firstMatch(routes);
    if (mongoPathMatch != null) return mongoPathMatch.group(1);

    return null;
  }

  int? _profileUserIdFromNotification(
    notification_entity.Notification notification,
  ) {
    if (notification.isLiveNotification) {
      final hostId = notification.liveHostUserId ?? notification.senderUserId;
      if (hostId != null && hostId > 0) return hostId;

      final actorId = notification.createdBy;
      if (actorId != null &&
          actorId > 0 &&
          actorId != notification.mainUserId) {
        return actorId;
      }
    }

    final senderId = notification.senderUserId;
    if (senderId != null && senderId > 0) return senderId;

    final actorId = notification.createdBy;
    if (actorId != null && actorId > 0 && actorId != notification.mainUserId) {
      return actorId;
    }

    final numericUserId = int.tryParse(notification.userId);
    if (numericUserId != null &&
        numericUserId > 0 &&
        numericUserId != notification.mainUserId) {
      return numericUserId;
    }

    return null;
  }

  String? _profileUserIdStringFromNotification(
    notification_entity.Notification notification,
  ) {
    if (notification.isLiveNotification) {
      final hostMongo = notification.liveHostMongoUserId?.trim();
      if (hostMongo != null && hostMongo.isNotEmpty) return hostMongo;
    }

    final numericId = _profileUserIdFromNotification(notification);
    if (numericId != null && numericId > 0) return '$numericId';

    final mongoUserId = notification.userId.trim();
    if (mongoUserId.isNotEmpty &&
        RegExp(r'^[a-f0-9]{24}$', caseSensitive: false).hasMatch(mongoUserId)) {
      return mongoUserId;
    }
    return null;
  }

  Future<String?> _resolveLiveHostProfileId(
    notification_entity.Notification notification,
  ) async {
    final liveMongoId = notification.socialMediaLiveId;
    if (liveMongoId == null || liveMongoId.isEmpty) return null;

    try {
      final response = await di.sl<DioClient>().get(
        ApiEndpoints.getSocialMediaLiveByMongoId(liveMongoId),
      );
      if (response.statusCode != 200) return null;

      final data = response.data;
      if (data is! Map<String, dynamic> || data['success'] != true) {
        return null;
      }

      final liveData = data['data'] as Map<String, dynamic>?;
      if (liveData == null) return null;

      final createdBy = liveData['created_by'];
      if (createdBy is! Map<String, dynamic>) return null;

      final mongoId = createdBy['_id'] ?? createdBy['id'];
      if (mongoId is String && mongoId.isNotEmpty) return mongoId;

      final uid = createdBy['user_id'] ?? createdBy['userId'];
      if (uid is int && uid > 0) return '$uid';
      if (uid is String && uid.isNotEmpty) return uid;
    } catch (_) {}

    return null;
  }

  Future<void> _handleLiveTap(
    BuildContext context,
    notification_entity.Notification notification,
  ) async {
    final liveMongoId = notification.socialMediaLiveId;
    if (liveMongoId == null || liveMongoId.isEmpty) return;

    try {
      final liveStream = await di
          .sl<SocialMediaLiveRemoteDataSource>()
          .getSocialMediaLive(liveMongoId);

      if (!context.mounted) return;

      if (!liveStream.status) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This live stream has ended')),
        );
        return;
      }

      context.push(
        AppRoutes.socialLiveViewing,
        extra: {
          'liveStream': liveStream,
          'isFollowed': liveStream.isFollowedByMe ?? false,
          'onHostOffline': () {
            if (context.mounted && context.canPop()) context.pop();
          },
        },
      );
    } catch (e) {
      debugPrint('[INBOX][LIVE_TAP_ERROR] $e');
    }
  }

  Future<void> _handleAvatarTap(
    BuildContext context,
    notification_entity.Notification notification,
  ) async {
    var profileUserId = _profileUserIdStringFromNotification(notification);

    if ((profileUserId == null || profileUserId.isEmpty) &&
        notification.isLiveNotification) {
      profileUserId = await _resolveLiveHostProfileId(notification);
    }

    if (!context.mounted) return;

    if (profileUserId == null || profileUserId.isEmpty) {
      return;
    }

    context.push(
      AppRoutes.socialUserProfile,
      extra: {
        'userId': profileUserId,
        'userName': _extractSenderNameFromNotification(
          notification.notification,
        ),
        'userAvatar': '',
      },
    );
  }

  int? _realPostIdFromReelList(ReelResponseModel response, String mongoId) {
    for (final reel in response.data) {
      if (reel.id == mongoId) {
        final id = reel.realPostId;
        if (id != null && id > 0) return id;
      }
    }
    return null;
  }

  Future<int?> _resolvePostIdFromApi(
    SocialReelRemoteDataSource reelDataSource,
    String mongoId,
  ) async {
    try {
      final single = await reelDataSource.getReelByIdentifier(mongoId);
      final id = single.data.realPostId;
      if (id != null && id > 0) return id;
    } catch (_) {}
    return null;
  }

  Future<int?> _resolvePostIdFromOwnFeed(
    SocialReelRemoteDataSource reelDataSource,
    int userId,
    String mongoId,
  ) async {
    try {
      final ownReels = await reelDataSource.getAllReels(
        createdBy: userId,
        limit: 30,
      );
      return _realPostIdFromReelList(ownReels, mongoId);
    } catch (_) {}
    return null;
  }

  Future<int?> _resolvePostIdFromNotification(
    notification_entity.Notification notification,
  ) async {
    final direct = _postIdFromNotification(notification);
    if (direct != null) return direct;

    final mongoId = _reelMongoIdFromNotification(notification);
    if (mongoId == null || mongoId.isEmpty) return null;

    final reelDataSource = di.sl<SocialReelRemoteDataSource>();

    final parallelFutures = <Future<int?>>[
      _resolvePostIdFromApi(reelDataSource, mongoId),
      if (notification.mainUserId > 0)
        _resolvePostIdFromOwnFeed(
          reelDataSource,
          notification.mainUserId,
          mongoId,
        ),
    ];

    final parallelResults = await Future.wait(parallelFutures);
    for (final id in parallelResults) {
      if (id != null) return id;
    }

    try {
      final explore = await reelDataSource.getAllExploreReels(limit: 30);
      return _realPostIdFromReelList(explore, mongoId);
    } catch (_) {}

    return null;
  }

  Future<void> _handleNotificationTap(
    BuildContext context,
    notification_entity.Notification notification,
  ) async {
    if (_processingNotificationId != null) return;

    setState(() {
      _processingNotificationId = notification.notificationId;
    });

    try {
      if (!notification.isRead) {
        unawaited(
          _notificationProvider.markAsRead(notification.notificationId),
        );
      }

      final action = _tapActionForNotification(notification);
      switch (action) {
        case _InboxNotificationTapAction.none:
          return;
        case _InboxNotificationTapAction.openProfile:
          await _handleAvatarTap(context, notification);
          return;
        case _InboxNotificationTapAction.openPost:
        case _InboxNotificationTapAction.openPostComments:
          final postId = await _resolvePostIdFromNotification(notification);
          if (!context.mounted) return;
          if (postId == null) {
            return;
          }
          if (action == _InboxNotificationTapAction.openPostComments) {
            context.push(
              '${AppRoutes.socialSinglePost}?postId=$postId&openComments=true',
            );
          } else {
            context.push('${AppRoutes.socialSinglePost}?postId=$postId');
          }
          return;
        case _InboxNotificationTapAction.openLive:
          await _handleLiveTap(context, notification);
          return;
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingNotificationId = null;
        });
      }
    }
  }

  Future<void> _respondToLiveAction(
    BuildContext context,
    notification_entity.Notification notification, {
    required bool accept,
  }) async {
    final liveMongoId = notification.socialMediaLiveId;
    if (liveMongoId == null || liveMongoId.isEmpty) return;

    if (_processingNotificationId != null) return;
    setState(() => _processingNotificationId = notification.notificationId);

    try {
      final liveProvider = context.read<SocialMediaLiveProvider>();
      late final bool success;
      if (notification.actionType == 'moderator_invite') {
        success = accept
            ? await liveProvider.acceptModeratorInvite(liveId: liveMongoId)
            : await liveProvider.declineModeratorInvite(liveId: liveMongoId);
        if (success && accept && context.mounted) {
          await _openAcceptedModeratorLive(
            context,
            liveProvider: liveProvider,
            liveMongoId: liveMongoId,
          );
        }
      } else if (notification.actionType == 'live_join_request') {
        final requesterMongoId = await _resolveRequesterMongoId(notification);
        if (requesterMongoId == null) return;
        success = accept
            ? await liveProvider.acceptGuestRequest(
                liveId: liveMongoId,
                userId: requesterMongoId,
              )
            : await liveProvider.rejectGuestRequest(
                liveId: liveMongoId,
                userId: requesterMongoId,
              );
      } else if (notification.actionType == 'guest_invite') {
        success = await _respondToHostGuestInvitation(
          context,
          liveProvider,
          liveMongoId,
          accept: accept,
        );
      } else {
        return;
      }

      if (success && context.mounted) {
        await _notificationProvider.refreshNotifications();
      }
    } finally {
      if (mounted) setState(() => _processingNotificationId = null);
    }
  }

  Future<void> _openAcceptedModeratorLive(
    BuildContext context, {
    required SocialMediaLiveProvider liveProvider,
    required String liveMongoId,
  }) async {
    final profile = context.read<ProfileProvider>();
    final userMongoId = profile.userProfile?.id.trim();
    if (userMongoId == null || userMongoId.isEmpty) {
      throw StateError('Unable to identify the moderator account');
    }

    liveProvider.clearModeratorControls();
    await liveProvider.getModeratorControls(
      liveId: liveMongoId,
      userId: userMongoId,
    );
    final controls = liveProvider.moderatorControls;
    if (controls == null) {
      throw StateError(
        liveProvider.error ?? 'Unable to load moderator permissions',
      );
    }

    final liveStream = await di
        .sl<SocialMediaLiveRemoteDataSource>()
        .getSocialMediaLive(liveMongoId);
    if (!context.mounted) return;
    if (!liveStream.status) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This live stream has ended')),
      );
      return;
    }

    context.push(
      AppRoutes.socialLiveViewing,
      extra: {
        'liveStream': liveStream,
        'isFollowed': liveStream.isFollowedByMe ?? false,
        'moderatorControls': controls,
        'onHostOffline': () {
          if (context.mounted && context.canPop()) context.pop();
        },
      },
    );
  }

  Future<bool> _respondToHostGuestInvitation(
    BuildContext context,
    SocialMediaLiveProvider liveProvider,
    String liveMongoId, {
    required bool accept,
  }) async {
    if (!accept) {
      return liveProvider.declineLiveGuestInvite(liveId: liveMongoId);
    }

    final credentials = await liveProvider.acceptLiveGuestInvite(
      liveId: liveMongoId,
    );
    if (credentials == null || !context.mounted) return false;

    final liveStream = await di
        .sl<SocialMediaLiveRemoteDataSource>()
        .getSocialMediaLive(liveMongoId);
    if (!context.mounted || !liveStream.status) return false;

    context.push(
      AppRoutes.socialLiveViewing,
      extra: {
        'liveStream': liveStream,
        'isFollowed': liveStream.isFollowedByMe ?? false,
        'invitedCohostCredentials': credentials,
        'onHostOffline': () {
          if (context.mounted && context.canPop()) context.pop();
        },
      },
    );
    return true;
  }

  Future<String?> _resolveRequesterMongoId(
    notification_entity.Notification notification,
  ) async {
    final direct = notification.senderMongoUserId?.trim();
    final mongoPattern = RegExp(r'^[a-f0-9]{24}$', caseSensitive: false);
    if (direct != null && mongoPattern.hasMatch(direct)) return direct;

    final numericId = notification.senderUserId ?? notification.createdBy;
    if (numericId == null || numericId <= 0) return null;
    try {
      final response = await di
          .sl<UserProfileRemoteDataSource>()
          .getUserProfileById('$numericId');
      final mongoId = response.data?.id.trim();
      return mongoId != null && mongoPattern.hasMatch(mongoId) ? mongoId : null;
    } catch (error) {
      debugPrint(
        '[INBOX][LIVE_REQUESTER_RESOLVE_ERROR] userId=$numericId error=$error',
      );
      return null;
    }
  }

  Future<void> _handleAcceptFriendRequest(
    BuildContext context,
    notification_entity.Notification notification,
  ) async {
    final friendRequestId = notification.friendRequestId;
    if (friendRequestId == null || friendRequestId.isEmpty) return;

    final friendRequestProvider = context.read<FriendRequestProvider>();
    final success = await friendRequestProvider.acceptRequest(friendRequestId);

    if (!context.mounted) return;

    if (success) {
      _notificationProvider.removeNotificationLocally(
        notification.notificationId,
      );
      await _notificationProvider.refreshNotifications();
    }
  }

  Future<void> _handleRejectFriendRequest(
    BuildContext context,
    notification_entity.Notification notification,
  ) async {
    final friendRequestId = notification.friendRequestId;
    if (friendRequestId == null || friendRequestId.isEmpty) return;

    final friendRequestProvider = context.read<FriendRequestProvider>();
    final success = await friendRequestProvider.rejectRequest(friendRequestId);

    if (!context.mounted) return;

    if (success) {
      _notificationProvider.removeNotificationLocally(
        notification.notificationId,
      );
      await _notificationProvider.refreshNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final title = localizations.translate('socialInboxTitle') ?? 'Inbox';

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(title),
            _buildTabs(),
            // Divider
            SizedBox(height: 5.h),
            Container(
              height: 1.h,
              width: double.infinity,
              color: AppColors.borderDark1,
            ),
            Expanded(
              child: IndexedStack(
                index: _selectedTab,
                children: [
                  SocialMessagesPage(key: _messagesKey, embedded: true),
                  Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
                        child: SizedBox(
                          height: 56.h,
                          child: TextField(
                            controller: _notificationSearchController,
                            style: GoogleFonts.sora(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search notifications',
                              hintStyle: GoogleFonts.sora(
                                color: Colors.white38,
                                fontSize: 14.sp,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: Colors.white,
                              ),
                              filled: true,
                              fillColor: const Color(0xFF111111),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                              prefixIconConstraints: BoxConstraints(
                                minWidth: 48.w,
                              ),
                              border: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFF1E1E1E),
                                ),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFF1E1E1E),
                                ),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFF303030),
                                ),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // System Notifications entry
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: GestureDetector(
                          onTap: () =>
                              context.push(AppRoutes.socialNotifications),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 15.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111111),
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 50.r,
                                  height: 50.r,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF222222),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.notifications_none,
                                    color: Colors.white,
                                    size: 24.w,
                                  ),
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'System notifications',
                                            style: GoogleFonts.sora(
                                              color: Colors.white,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right,
                                            color: Colors.white54,
                                            size: 20.w,
                                          ),
                                        ],
                                      ),
                                      Text(
                                        'Last notification preview here...',
                                        style: GoogleFonts.sora(
                                          color: Colors.white54,
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Expanded(
                        child: Consumer<NotificationProvider>(
                          builder: (context, provider, _) {
                            if (provider.isLoading &&
                                provider.notifications.isEmpty) {
                              return const InboxShimmer();
                            }
                            if (provider.error != null &&
                                provider.notifications.isEmpty) {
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
                                  style: GoogleFonts.sora(
                                    color: AppColors.textSecondaryDark,
                                  ),
                                ),
                              );
                            }

                            return RefreshIndicator(
                              onRefresh: () => provider.refreshNotifications(),
                              color: Colors.white,
                              backgroundColor: AppColors.inboxCardBackground,
                              child: Builder(
                                builder: (context) {
                                  final query = _notificationSearchController
                                      .text
                                      .trim()
                                      .toLowerCase();
                                  final filteredNotifications = provider
                                      .notifications
                                      .where((notification) {
                                        return query.isEmpty ||
                                            notification.notification
                                                .toLowerCase()
                                                .contains(query);
                                      })
                                      .toList();

                                  final showLoadMoreFooter =
                                      provider.hasNextPage ||
                                      provider.isLoadingMore;

                                  return ListView.builder(
                                    controller: _scrollController,
                                    padding: EdgeInsets.fromLTRB(
                                      16.w,
                                      8.h,
                                      16.w,
                                      28.h,
                                    ),
                                    itemCount:
                                        filteredNotifications.length +
                                        (showLoadMoreFooter ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      if (index >=
                                          filteredNotifications.length) {
                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 16.h,
                                          ),
                                          child: Center(
                                            child: provider.isLoadingMore
                                                ? SizedBox(
                                                    width: 24.w,
                                                    height: 24.w,
                                                    child:
                                                        const CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Colors.white54,
                                                        ),
                                                  )
                                                : const SizedBox.shrink(),
                                          ),
                                        );
                                      }

                                      final notification =
                                          filteredNotifications[index];
                                      final actions =
                                          _buildActionsForNotification(
                                            context,
                                            notification,
                                          );

                                      final tapAction =
                                          _tapActionForNotification(
                                            notification,
                                          );
                                      final isBusy =
                                          _processingNotificationId != null;
                                      final isProcessing =
                                          _processingNotificationId ==
                                          notification.notificationId;
                                      final canOpenProfile =
                                          _profileUserIdStringFromNotification(
                                            notification,
                                          ) !=
                                          null;
                                      final canOpenLiveAvatar =
                                          notification.isLiveNotification &&
                                          (notification
                                                  .socialMediaLiveId
                                                  ?.isNotEmpty ??
                                              false);

                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 12.h),
                                        child: InboxNotificationCard(
                                          avatarInitials: _getAvatarInitials(
                                            notification.notification,
                                          ),
                                          message: notification.notification,
                                          timeAgo: _formatTimeAgo(
                                            notification.createdAt,
                                          ),
                                          actions: actions,
                                          isLoading: isProcessing,
                                          onAvatarTap:
                                              !isBusy &&
                                                  (canOpenProfile ||
                                                      canOpenLiveAvatar)
                                              ? () => _handleAvatarTap(
                                                  context,
                                                  notification,
                                                )
                                              : null,
                                          onKebabTap: isBusy
                                              ? null
                                              : () => _showCardOptions(
                                                  context,
                                                  notification,
                                                ),
                                          onCardTap:
                                              tapAction ==
                                                      _InboxNotificationTapAction
                                                          .none ||
                                                  isBusy
                                              ? null
                                              : () => _handleNotificationTap(
                                                  context,
                                                  notification,
                                                ),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      child: Center(
        child: Semantics(
          button: true,
          label: 'Change activity visibility',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showActivityVisibilitySheet,
            child: Container(
              height: 36.h,
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              decoration: BoxDecoration(
                color: const Color(0xFF242424),
                borderRadius: BorderRadius.circular(13.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.sora(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.sp,
                    ),
                  ),
                  SizedBox(width: 7.w),
                  Container(
                    width: 7.r,
                    height: 7.r,
                    decoration: const BoxDecoration(
                      color: Color(0xFF35C759),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.arrow_drop_down_outlined,
                    size: 18.r,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showActivityVisibilitySheet() async {
    final profile = context.read<ProfileProvider>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.7,
        child: _ActivityVisibilitySheet(
          profileName: profile.profileName,
          profileImage: profile.profileImagePath,
          selected: _activityVisibility,
          onChanged: (visibility) {
            if (!mounted) return;
            setState(() => _activityVisibility = visibility);
          },
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final unreadMessages = context
        .watch<ChatProvider>()
        .conversations
        .fold<int>(0, (sum, item) => sum + item.unreadCount);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
      child: Row(
        children: [
          Expanded(
            child: _InboxTabButton(
              label: 'Messages',
              count: unreadMessages,
              selected: _selectedTab == 0,
              onTap: () => _selectTab(0),
              leftRadius: 30.r,
              rightRadius: 12.r,
            ),
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: _InboxTabButton(
              label: 'Notifications',
              count: 0,
              selected: _selectedTab == 1,
              onTap: () => _selectTab(1),
              leftRadius: 12.r,
              rightRadius: 30.r,
            ),
          ),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    if (_selectedTab == index) return;
    setState(() => _selectedTab = index);
    if (index == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        (_messagesKey.currentState as dynamic)?.loadPageData();
      });
    } else if (!_notificationsLoaded) {
      _notificationsLoaded = true;
      _notificationProvider.loadNotifications();
    }
  }

  void _showCardOptions(
    BuildContext scaffoldContext,
    notification_entity.Notification notification,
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
                  leading: Icon(
                    Icons.visibility_off_outlined,
                    color: Colors.white,
                    size: 22.r,
                  ),
                  title: Text(
                    l10n?.translate('inboxHide') ?? 'Hide',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(modalContext);
                    final success = await _notificationProvider
                        .deleteNotificationById(notification.notificationId);
                    if (!mounted || !success) return;
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.block_outlined,
                    color: Colors.white,
                    size: 22.r,
                  ),
                  title: FutureBuilder<bool>(
                    future: _isNotificationSenderBlocked(notification),
                    builder: (_, snapshot) {
                      final isBlocked = snapshot.data ?? false;
                      final label = isBlocked ? 'Unblock' : 'Block';
                      return Text(
                        l10n?.translate(
                              isBlocked ? 'inboxUnblock' : 'inboxBlock',
                            ) ??
                            label,
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                  onTap: () async {
                    Navigator.pop(modalContext);
                    final targetMongoId = await _resolveBlockTargetMongoId(
                      notification,
                    );
                    if (!mounted) return;
                    if (targetMongoId == null) {
                      return;
                    }
                    final blockProvider = di.sl<UserBlockProvider>();
                    final isBlocked = await blockProvider.isUserBlocked(
                      targetMongoId,
                    );
                    final success = isBlocked
                        ? await blockProvider.unblockUser(targetMongoId)
                        : await blockProvider.blockUser(targetMongoId);
                    if (!mounted) return;
                    if (success) {
                      await _notificationProvider.deleteNotificationById(
                        notification.notificationId,
                      );
                      _notificationProvider.refreshNotifications();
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

  Future<bool> _isNotificationSenderBlocked(
    notification_entity.Notification notification,
  ) async {
    final mongoId = await _resolveBlockTargetMongoId(notification);
    if (mongoId == null) return false;
    return di.sl<UserBlockProvider>().isUserBlocked(mongoId);
  }

  Future<String?> _resolveBlockTargetMongoId(
    notification_entity.Notification notification,
  ) async {
    final directCandidates = <String?>[
      notification.liveHostMongoUserId,
      notification.senderMongoUserId,
      notification.userId,
    ];
    final mongoPattern = RegExp(r'^[a-f0-9]{24}$', caseSensitive: false);
    for (final candidate in directCandidates) {
      final value = candidate?.trim();
      if (value != null && mongoPattern.hasMatch(value)) return value;
    }

    final numericId = _profileUserIdFromNotification(notification);
    if (numericId == null || numericId <= 0) return null;
    try {
      final response = await di
          .sl<UserProfileRemoteDataSource>()
          .getUserProfileById('$numericId');
      final mongoId = response.data?.id.trim();
      if (mongoId != null && mongoPattern.hasMatch(mongoId)) return mongoId;
    } catch (error) {
      debugPrint(
        '[INBOX][BLOCK_TARGET_RESOLVE_ERROR] userId=$numericId error=$error',
      );
    }
    return null;
  }
}

class _InboxTabButton extends StatelessWidget {
  const _InboxTabButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    required this.leftRadius,
    required this.rightRadius,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  final double leftRadius;
  final double rightRadius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.topRight,
                  colors: [
                    Color(0xFF299FF1),
                    Color(0xFFB33BC2),
                    Color(0xFFF9246B),
                  ],
                )
              : null,
          color: selected ? null : const Color(0xFF111111),

          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(leftRadius),
            bottomLeft: Radius.circular(leftRadius),
            topRight: Radius.circular(rightRadius),
            bottomRight: Radius.circular(rightRadius),
          ),

          border: selected
              ? null
              : Border.all(color: const Color(0xFF353535), width: 1.5),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.sora(
                  fontSize: 16.sp,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: Colors.white,
                ),
              ),

              if (count > 0) ...[
                SizedBox(width: 10.w),
                Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: GoogleFonts.sora(
                      fontSize: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _InboxNotificationTapAction {
  none,
  openPost,
  openPostComments,
  openProfile,
  openLive,
}

enum _ActivityVisibility { public, friends, noOne }

class _ActivityVisibilitySheet extends StatefulWidget {
  const _ActivityVisibilitySheet({
    required this.profileName,
    required this.profileImage,
    required this.selected,
    required this.onChanged,
  });

  final String profileName;
  final String profileImage;
  final _ActivityVisibility selected;
  final ValueChanged<_ActivityVisibility> onChanged;

  @override
  State<_ActivityVisibilitySheet> createState() =>
      _ActivityVisibilitySheetState();
}

class _ActivityVisibilitySheetState extends State<_ActivityVisibilitySheet> {
  late _ActivityVisibility _selected = widget.selected;

  void _select(_ActivityVisibility visibility) {
    if (_selected == visibility) return;
    setState(() => _selected = visibility);
    widget.onChanged(visibility);
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.profileName.trim().isEmpty
        ? 'U'
        : widget.profileName.trim()[0].toUpperCase();

    return Material(
      color: Colors.black,
      borderRadius: BorderRadius.vertical(top: Radius.circular(36.r)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 70.w,
            height: 5.h,
            decoration: BoxDecoration(
              color: const Color(0xFF282828),
              borderRadius: BorderRadius.circular(20.r),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22.w, 28.h, 22.w, 24.h),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipOval(
                        child: SizedBox.square(
                          dimension: 92.r,
                          child: widget.profileImage.trim().isEmpty
                              ? ColoredBox(
                                  color: const Color(0xFF252525),
                                  child: Center(
                                    child: Text(
                                      initial,
                                      style: AppTypography.h2.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                              : AppCachedNetworkImage(
                                  imageUrl: widget.profileImage,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      Positioned(
                        right: 1.r,
                        bottom: 1.r,
                        child: Container(
                          width: 20.r,
                          height: 20.r,
                          decoration: BoxDecoration(
                            color: const Color(0xFF34C759),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 3.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 30.h),
                  Text(
                    'Choose who can see when\nyou are active',
                    textAlign: TextAlign.center,
                    style: AppTypography.h2.copyWith(
                      color: Colors.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  SizedBox(height: 28.h),
                  _ActivityVisibilityOption(
                    title: 'Public',
                    description:
                        'Anyone on Allneeda can see your activity status.',
                    selected: _selected == _ActivityVisibility.public,
                    onTap: () => _select(_ActivityVisibility.public),
                  ),
                  SizedBox(height: 10.h),
                  _ActivityVisibilityOption(
                    title: 'Friends',
                    description:
                        'Followers you follow back can see your activity status. You will see each others activity status only if both of you set it to public or friends.',
                    selected: _selected == _ActivityVisibility.friends,
                    onTap: () => _select(_ActivityVisibility.friends),
                  ),
                  SizedBox(height: 10.h),
                  _ActivityVisibilityOption(
                    title: 'No one',
                    description:
                        'No one can see your activity status, but you can see the activity status of users who set it to public.',
                    selected: _selected == _ActivityVisibility.noOne,
                    onTap: () => _select(_ActivityVisibility.noOne),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityVisibilityOption extends StatelessWidget {
  const _ActivityVisibilityOption({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Ink(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      description,
                      style: AppTypography.bodySmall.copyWith(
                        color: const Color(0xFFAAAAAA),
                        fontSize: 13.sp,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 14.w),
              _ActivityVisibilityIndicator(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityVisibilityIndicator extends StatelessWidget {
  const _ActivityVisibilityIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (!selected) {
      return Container(
        width: 22.r,
        height: 22.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white54, width: 1.2),
        ),
      );
    }
    return Container(
      width: 22.r,
      height: 22.r,
      padding: EdgeInsets.all(6.r),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.dashboardPink,
            AppColors.dashboardOrange,
            AppColors.socialPrimaryAction,
          ],
        ),
      ),
      child: const DecoratedBox(
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      ),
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
                        Container(
                          height: 12,
                          width: double.infinity,
                          color: Colors.white,
                        ),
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
