import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import '../di/injection_container.dart' as di;
import '../error/exceptions.dart';
import '../navigation/app_router.dart';
import '../navigation/app_routes.dart';
import '../network/api_endpoints.dart';
import '../network/dio_client.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_detail_page.dart';
import '../utils/app_snackbar.dart';
import '../utils/token_storage.dart';
import '../../features/live/data/datasources/live_remote_data_source.dart';

/// Must remain top-level so Android can invoke it in a background isolate.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  debugPrint('[PUSH][BACKGROUND] messageId=${message.messageId}');
}

/// Owns FCM permission, token lifecycle, foreground display, and push taps.
class FirebasePushNotificationService {
  FirebasePushNotificationService._();

  static final FirebasePushNotificationService instance =
      FirebasePushNotificationService._();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'default',
    'General Notifications',
    description: 'Messages, social activity, and live notifications.',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final Set<String> _recentForegroundMessageIds = <String>{};

  DioClient? _dioClient;
  RemoteMessage? _pendingInitialMessage;
  Map<String, dynamic>? _pendingLocalNotificationPayload;
  Map<String, dynamic>? _pendingNavigationPayload;
  AuthorizationStatus? _authorizationStatus;
  bool _initialized = false;

  Future<void> initialize({required DioClient dioClient}) async {
    if (kIsWeb || _initialized) return;
    _initialized = true;
    _dioClient = dioClient;

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _initializeLocalNotifications();
    await _createAndroidChannel();

    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    _authorizationStatus = settings.authorizationStatus;
    debugPrint('[PUSH][PERMISSION] status=${settings.authorizationStatus}');

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: false,
          badge: true,
          sound: false,
        );

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessageTap);
    FirebaseMessaging.instance.onTokenRefresh.listen(
      (token) => registerCurrentToken(token: token),
      onError: (Object error) =>
          debugPrint('[PUSH][TOKEN_REFRESH_ERROR] $error'),
    );

    _pendingInitialMessage = await FirebaseMessaging.instance
        .getInitialMessage();

    if (settings.authorizationStatus != AuthorizationStatus.denied) {
      await registerCurrentToken();
    }
  }

  /// Call after the router is mounted so a terminated-state tap can navigate.
  void handlePendingInitialMessage() {
    final message = _pendingInitialMessage;
    _pendingInitialMessage = null;
    if (message != null) _handleRemoteMessageTap(message);

    final localPayload = _pendingLocalNotificationPayload;
    _pendingLocalNotificationPayload = null;
    if (localPayload != null) _dispatchOrQueueTap(localPayload);

    handlePendingNavigation();
  }

  /// Retries a notification tap after splash/login navigation has completed.
  void handlePendingNavigation() {
    final payload = _pendingNavigationPayload;
    if (payload == null || !_routerCanHandleTap) return;

    _pendingNavigationPayload = null;
    debugPrint('[PUSH][TAP_DEQUEUED] ${_tapDebugSummary(payload)}');
    _navigateFromPayload(payload);
  }

  /// Safe to call after every successful login; backend registration is idempotent.
  Future<bool> registerCurrentToken({String? token}) async {
    if (kIsWeb || _dioClient == null) return false;
    if (_authorizationStatus == AuthorizationStatus.denied) return false;
    if (!await TokenStorage.isAuthenticated()) return false;

    try {
      if (Platform.isIOS) {
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          debugPrint('[PUSH][REGISTER_SKIP] APNs token is not ready');
          return false;
        }
      }

      final effectiveToken =
          token ?? await FirebaseMessaging.instance.getToken();
      if (effectiveToken == null || effectiveToken.isEmpty) return false;

      await _dioClient!.post(
        ApiEndpoints.registerFirebaseToken,
        data: {'token': effectiveToken},
      );
      debugPrint('[PUSH][REGISTERED] tokenSuffix=${_suffix(effectiveToken)}');
      return true;
    } catch (error) {
      debugPrint('[PUSH][REGISTER_ERROR] $error');
      return false;
    }
  }

  /// Must run before auth storage is cleared during logout.
  Future<bool> unregisterCurrentToken() async {
    if (kIsWeb || _dioClient == null) return false;
    if (!await TokenStorage.isAuthenticated()) return false;

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return false;
      await _dioClient!.post(
        ApiEndpoints.unregisterFirebaseToken,
        data: {'token': token},
      );
      debugPrint('[PUSH][UNREGISTERED] tokenSuffix=${_suffix(token)}');
      return true;
    } catch (error) {
      debugPrint('[PUSH][UNREGISTER_ERROR] $error');
      return false;
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map<String, dynamic>) {
            _dispatchOrQueueTap(decoded);
          }
        } catch (error) {
          debugPrint('[PUSH][LOCAL_TAP_ERROR] $error');
        }
      },
    );

    final launchDetails = await _localNotifications
        .getNotificationAppLaunchDetails();
    final launchPayload = launchDetails?.notificationResponse?.payload;
    if ((launchDetails?.didNotificationLaunchApp ?? false) &&
        launchPayload != null &&
        launchPayload.isNotEmpty) {
      try {
        final decoded = jsonDecode(launchPayload);
        if (decoded is Map<String, dynamic>) {
          _pendingLocalNotificationPayload = decoded;
        }
      } catch (error) {
        debugPrint('[PUSH][LOCAL_LAUNCH_PAYLOAD_ERROR] $error');
      }
    }
  }

  Future<void> _createAndroidChannel() async {
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final title = notification.title?.toLowerCase() ?? '';
    final currentPath =
        AppRouter.router.routerDelegate.currentConfiguration.uri.path;
    if (title.contains('live') &&
        (currentPath == AppRoutes.socialLiveViewing ||
            currentPath == AppRoutes.socialCreate)) {
      debugPrint('[PUSH][FOREGROUND_SUPPRESSED] activeLiveRoute=$currentPath');
      return;
    }

    final dedupeKey =
        message.messageId ??
        '${notification.title}|${notification.body}|${message.sentTime}';
    if (!_recentForegroundMessageIds.add(dedupeKey)) return;
    Timer(const Duration(minutes: 2), () {
      _recentForegroundMessageIds.remove(dedupeKey);
    });

    final payload = <String, dynamic>{
      ...message.data,
      '_notificationTitle': notification.title,
    };
    await _localNotifications.show(
      dedupeKey.hashCode & 0x7fffffff,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'default',
          'General Notifications',
          channelDescription:
              'Messages, social activity, and live notifications.',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(payload),
    );
    debugPrint('[PUSH][FOREGROUND] messageId=${message.messageId}');
  }

  void _handleRemoteMessageTap(RemoteMessage message) {
    _dispatchOrQueueTap(<String, dynamic>{
      ..._normalizePayload(message.data),
      '_notificationTitle': message.notification?.title,
    });
  }

  void _dispatchOrQueueTap(Map<String, dynamic> rawData) {
    final data = _normalizePayload(rawData);
    debugPrint('[PUSH][TAP_RECEIVED] ${_tapDebugSummary(data)}');

    if (!_routerCanHandleTap) {
      _pendingNavigationPayload = data;
      final currentPath =
          AppRouter.router.routerDelegate.currentConfiguration.uri.path;
      debugPrint('[PUSH][TAP_QUEUED] currentPath=$currentPath');
      return;
    }

    _navigateFromPayload(data);
  }

  bool get _routerCanHandleTap {
    final path = AppRouter.router.routerDelegate.currentConfiguration.uri.path;
    return path != AppRoutes.splash &&
        path != AppRoutes.login &&
        path != AppRoutes.auth &&
        path != AppRoutes.onboarding &&
        path != AppRoutes.interestSelection;
  }

  Map<String, dynamic> _normalizePayload(Map<String, dynamic> rawData) {
    final normalized = <String, dynamic>{...rawData};
    final nested = rawData['data'];
    if (nested is Map) {
      normalized.addAll(
        nested.map((key, value) => MapEntry(key.toString(), value)),
      );
    } else if (nested is String && nested.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(nested);
        if (decoded is Map) {
          normalized.addAll(
            decoded.map((key, value) => MapEntry(key.toString(), value)),
          );
        }
      } catch (error) {
        debugPrint('[PUSH][PAYLOAD_NORMALIZE_ERROR] $error');
      }
    }
    return normalized;
  }

  String _tapDebugSummary(Map<String, dynamic> data) {
    const keys = <String>[
      'notificationId',
      'route',
      'routes',
      'actionType',
      'actionStatus',
      'Real_Post_id',
      'SocialMedia_Live_id',
      'Conversation_id',
      'otherUserId',
    ];
    return keys
        .where((key) => data[key]?.toString().trim().isNotEmpty == true)
        .map((key) => '$key=${data[key]}')
        .join(' ');
  }

  void _navigateFromPayload(Map<String, dynamic> data) {
    debugPrint('[PUSH][TAP] dataKeys=${data.keys.join(',')}');

    final actionType = data['actionType']?.toString().trim();
    final actionStatus = data['actionStatus']?.toString().trim();
    const actionableTypes = <String>{
      'guest_invite',
      'live_join_request',
      'moderator_invite',
      'friend_request',
    };

    // Pending actions must open the in-app notification list where their
    // Accept/Decline controls live. Backend live routes are not Flutter routes.
    if (actionStatus == 'pending' && actionableTypes.contains(actionType)) {
      _openNotificationInbox(data['notificationId']?.toString());
      return;
    }

    final otherUserId = _positiveInt(
      data['otherUserId'] ?? data['senderId'] ?? data['sender_id'],
    );
    final conversationId = _positiveInt(
      data['Conversation_id'] ??
          data['conversationId'] ??
          data['conversation_id'],
    );
    if (conversationId != null) {
      // Return to Social navigation tab first so 'Back' works correctly
      AppRouter.router.go('${AppRoutes.socialNavigation}?index=1');
      AppRouter.router.push(
        AppRoutes.socialMessageDetail,
        extra: SocialChatDetailArgs(
          contactName: data['senderName']?.toString().trim().isNotEmpty == true
              ? data['senderName'].toString().trim()
              : 'Chat',
          conversationId: conversationId,
          otherUserId: otherUserId,
        ),
      );
      return;
    }

    final postId = _positiveInt(
      data['Real_Post_id'] ?? data['realPostId'] ?? data['postId'],
    );
    if (postId != null) {
      AppRouter.openSharedPost(postId);
      return;
    }

    final liveId = (data['SocialMedia_Live_id'] ?? data['socialMediaLiveId'])
        ?.toString()
        .trim();
    if (liveId != null && liveId.isNotEmpty) {
      unawaited(_openLiveStream(liveId));
      return;
    }

    final backendRoute = (data['route'] ?? data['routes'])?.toString().trim();
    if (backendRoute != null && backendRoute.isNotEmpty) {
      if (_navigateFromBackendRoute(backendRoute)) return;
    }

    final title = (data['_notificationTitle'] ?? data['title'])
        ?.toString()
        .toLowerCase();
    if (title != null && title.contains('follower')) {
      AppRouter.router.go(AppRoutes.socialFollowBuddies);
      return;
    }
    if (title != null && title.contains('live')) {
      // Land inside the shell's Live tab, not the bare AppRoutes.socialLiveStreams
      // route — that route mounts SocialLiveStreamsPage with no onExitLiveFeed
      // callback and no SocialMainNavigationPage shell, so its close button is
      // inert and the bottom nav bar never comes back on any other tab.
      AppRouter.router.go('${AppRoutes.socialNavigation}?tab=6');
      return;
    }

    // The backend currently omits precise IDs for most social pushes. The
    // notification list retains the server route and provides safe navigation.
    AppRouter.router.go(AppRoutes.socialNotifications);
  }

  bool _navigateFromBackendRoute(String route) {
    final normalized = route.startsWith('/') ? route : '/$route';
    final postMatch = RegExp(
      r'^/(?:reel|post)/(\d+)',
      caseSensitive: false,
    ).firstMatch(normalized);
    final postId = postMatch == null ? null : int.tryParse(postMatch.group(1)!);
    if (postId != null && postId > 0) {
      AppRouter.openSharedPost(postId);
      return true;
    }

    if (normalized.toLowerCase().startsWith('/chat/')) {
      AppRouter.router.go('${AppRoutes.socialNavigation}?index=1');
      return true;
    }
    if (normalized.toLowerCase().startsWith('/friendrequest')) {
      _openNotificationInbox();
      return true;
    }
    if (normalized.toLowerCase().startsWith('/live')) {
      // See the comment above the other socialLiveStreams -> socialNavigation
      // switch: the bare route strands the user without a bottom nav bar.
      AppRouter.router.go('${AppRoutes.socialNavigation}?tab=6');
      return true;
    }
    if (normalized.toLowerCase().startsWith('/follow')) {
      AppRouter.router.go(AppRoutes.socialFollowBuddies);
      return true;
    }
    return false;
  }

  void _openNotificationInbox([String? notificationId]) {
    final refreshToken = notificationId?.trim().isNotEmpty == true
        ? notificationId!.trim()
        : DateTime.now().microsecondsSinceEpoch.toString();
    AppRouter.router.go(
      '${AppRoutes.socialNavigation}?index=1&inboxTab=1'
      '&notificationTap=${Uri.encodeQueryComponent(refreshToken)}',
    );
  }

  Future<void> _openLiveStream(String liveId) async {
    try {
      final liveStream = await di
          .sl<SocialMediaLiveRemoteDataSource>()
          .getSocialMediaLive(liveId);
      if (!liveStream.status) {
        AppRouter.router.go('${AppRoutes.socialNavigation}?tab=6');
        return;
      }

      AppRouter.router.go(
        AppRoutes.socialLiveViewing,
        extra: <String, dynamic>{
          'liveStream': liveStream,
          'isFollowed': liveStream.isFollowedByMe ?? false,
          'onHostOffline': () {
            if (AppRouter.router.canPop()) {
              AppRouter.router.pop();
            } else {
              AppRouter.router.go('${AppRoutes.socialNavigation}?tab=6');
            }
          },
        },
      );
    } on ServerException catch (error) {
      debugPrint('[PUSH][LIVE_TAP_ERROR] $error');
      if (error.statusCode == 403) {
        AppSnackbar.showWarning(
          error.message.isEmpty ? 'This live is private' : error.message,
        );
      }
      AppRouter.router.go('${AppRoutes.socialNavigation}?tab=6');
    } catch (error) {
      debugPrint('[PUSH][LIVE_TAP_ERROR] $error');
      AppRouter.router.go('${AppRoutes.socialNavigation}?tab=6');
    }
  }

  int? _positiveInt(Object? value) {
    final parsed = value is int ? value : int.tryParse(value?.toString() ?? '');
    return parsed != null && parsed > 0 ? parsed : null;
  }

  String _suffix(String token) =>
      token.length <= 6 ? '***' : '***${token.substring(token.length - 6)}';
}
