import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import '../navigation/app_router.dart';
import '../navigation/app_routes.dart';
import '../network/api_endpoints.dart';
import '../network/dio_client.dart';
import '../utils/token_storage.dart';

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
    if (localPayload != null) _navigateFromPayload(localPayload);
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
            _navigateFromPayload(decoded);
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
    _navigateFromPayload(<String, dynamic>{
      ...message.data,
      '_notificationTitle': message.notification?.title,
    });
  }

  void _navigateFromPayload(Map<String, dynamic> data) {
    debugPrint('[PUSH][TAP] dataKeys=${data.keys.join(',')}');

    final backendRoute = (data['route'] ?? data['routes'])?.toString().trim();
    if (backendRoute != null && backendRoute.isNotEmpty) {
      if (_navigateFromBackendRoute(backendRoute)) return;
    }

    final conversationId =
        data['Conversation_id'] ??
        data['conversationId'] ??
        data['conversation_id'];
    if (conversationId != null && conversationId.toString().isNotEmpty) {
      // The current chat route expects an other-user ID, not a conversation ID.
      // Open the existing message inbox until backend supplies that user ID.
      AppRouter.router.go(AppRoutes.socialMessages);
      return;
    }

    final postId = _positiveInt(
      data['Real_Post_id'] ?? data['realPostId'] ?? data['postId'],
    );
    if (postId != null) {
      AppRouter.openSharedPost(postId);
      return;
    }

    final title = (data['_notificationTitle'] ?? data['title'])
        ?.toString()
        .toLowerCase();
    if (title != null && title.contains('follower')) {
      AppRouter.router.go(AppRoutes.socialFollowBuddies);
      return;
    }
    if (title != null && title.contains('live')) {
      AppRouter.router.go(AppRoutes.socialLiveStreams);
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
      AppRouter.router.go(AppRoutes.socialMessages);
      return true;
    }
    if (normalized.toLowerCase().startsWith('/live')) {
      AppRouter.router.go(AppRoutes.socialLiveStreams);
      return true;
    }
    if (normalized.toLowerCase().startsWith('/follow')) {
      AppRouter.router.go(AppRoutes.socialFollowBuddies);
      return true;
    }
    return false;
  }

  int? _positiveInt(Object? value) {
    final parsed = value is int ? value : int.tryParse(value?.toString() ?? '');
    return parsed != null && parsed > 0 ? parsed : null;
  }

  String _suffix(String token) =>
      token.length <= 6 ? '***' : '***${token.substring(token.length - 6)}';
}
