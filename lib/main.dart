// import 'package:ant_media_flutter/ant_media_flutter.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/onboarding/data/onboarding_interest_storage.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/social_reel_analytics/data/reel_analytics_provider.dart';

import 'package:camera/camera.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart' as di;
import 'core/localization/app_localizations.dart';
import 'core/navigation/app_router.dart';
import 'core/navigation/app_routes.dart';
import 'core/services/deep_link_service.dart';
import 'core/services/firebase_push_notification_service.dart';
import 'core/network/dio_client.dart';
import 'core/utils/token_storage.dart';
import 'core/presentation/pages/social/other/providers/other_users_provider.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/providers/change_dob_id_flow_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'core/presentation/providers/services_drawer_provider.dart';
import 'core/presentation/providers/theme_provider.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/providers/locale_provider.dart';
import 'core/themes/app_theme.dart';
import 'core/utils/upload_notification_service.dart';
import 'features/chat/presentation/providers/chat_provider.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';
import 'features/offline_media/presentation/providers/offline_media_provider.dart';
import 'features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'features/id_verification/presentation/providers/id_verification_provider.dart';
import 'features/social_reels/presentation/providers/social_reel_provider.dart';
import 'features/social_reels/presentation/providers/story_provider.dart';
import 'features/social_rooms/presentation/providers/room_category_provider.dart';
import 'features/search/providers/search_provider.dart';
import 'core/template_api/template_controller.dart';
import 'social_login/auth_controller.dart';
import 'social_login/social_auth_service.dart';
import 'features/challenges/presentation/controller/challenge_controller.dart';
import 'features/challenges/presentation/controller/challenge_preview_controller.dart';
import 'firebase_options.dart';

const MethodChannel _deepLinkIntentChannel = MethodChannel(
  'com.amani.group/deeplink',
);

Future<bool> _isLaunchDeepLink() async {
  if (kIsWeb) return false;
  try {
    final result = await _deepLinkIntentChannel.invokeMethod<bool>(
      'isLaunchDeepLink',
    );
    return result ?? false;
  } catch (_) {
    return false;
  }
}

Future<String?> _getLaunchDeepLinkUri() async {
  if (kIsWeb) return null;
  try {
    return await _deepLinkIntentChannel.invokeMethod<String>(
      'getLaunchDeepLink',
    );
  } catch (_) {
    return null;
  }
}

Future<void> _clearAndroidInitialDeepLinkIntent() async {
  if (kIsWeb) return;
  try {
    await _deepLinkIntentChannel.invokeMethod('clearInitialDeepLinkIntent');
  } catch (e) {
    debugPrint('🔗 Clear initial intent error: $e');
  }
}

void _handleDeepLinkUri(Uri uri, {bool fromColdStart = false}) {
  final postId = DeepLinkService.parsePostIdFromUri(uri);
  final liveId = DeepLinkService.parseLiveIdFromUri(uri);
  if (postId == null && liveId == null) return;

  debugPrint('🔗 Deep link: $uri (coldStart=$fromColdStart)');
  // Clear activity intent immediately after handling a deep link so
  // launcher restarts don't replay the last ACTION_VIEW intent.
  _clearAndroidInitialDeepLinkIntent();

  TokenStorage.isAuthenticated().then((isAuth) async {
    if (isAuth) {
      if (liveId != null) {
        await AppRouter.openSharedLive(liveId);
      } else {
        AppRouter.openSharedPost(postId!);
      }
      return;
    }

    if (liveId != null) {
      await DeepLinkService.setPendingLiveId(liveId);
    } else {
      await DeepLinkService.setPendingPostId(postId!);
    }
    final isInterestDone = await OnboardingInterestStorage.isInterestShown();
    if (isInterestDone) {
      AppRouter.router.go(AppRoutes.login);
    } else {
      AppRouter.router.go(AppRoutes.interestSelection);
    }
  });
}

void _initDeepLinkListener({String? skipInitialUri}) {
  final appLinks = AppLinks();
  var skipUri = skipInitialUri;

  appLinks.uriLinkStream.listen((uri) {
    if (skipUri != null && uri.toString() == skipUri) {
      skipUri = null;
      return;
    }
    _handleDeepLinkUri(uri);
  });
}

Future<void> _ensureFirebaseInitialized() async {
  if (Firebase.apps.isNotEmpty) return;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (error) {
    // Android may auto-create [DEFAULT] from google-services.json before Dart
    // Firebase.apps is hydrated. Reuse it instead of crashing app startup.
    if (error.code != 'duplicate-app') rethrow;
    Firebase.app();
    debugPrint('[FIREBASE][INIT] Reusing existing default app');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Warm up camera plugin to prevent CameraX "Observer.onChanged was null" assertion error
  // on some Android devices when initializing later in the app lifecycle.
  if (defaultTargetPlatform == TargetPlatform.android) {
    availableCameras().catchError((e) => <CameraDescription>[]);
  }

  String? launchUri;
  var launchDeepLink = await _isLaunchDeepLink();
  if (launchDeepLink) {
    launchUri = await _getLaunchDeepLinkUri();
  } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    final initialUri = await AppLinks().getInitialLink();
    launchUri = initialUri?.toString();
    launchDeepLink = launchUri != null;
  }
  if (launchDeepLink) {
    if (launchUri != null) {
      final uri = Uri.parse(launchUri);
      final postId = DeepLinkService.parsePostIdFromUri(uri);
      final liveId = DeepLinkService.parseLiveIdFromUri(uri);
      if (postId != null) {
        DeepLinkService.setLaunchPostId(postId);
        debugPrint('🔗 Launch deep link post: $postId');
      } else if (liveId != null) {
        DeepLinkService.setLaunchLiveId(liveId);
        debugPrint('🔗 Launch deep link live: $liveId');
      }
    }
    await _clearAndroidInitialDeepLinkIntent();
  } else {
    await DeepLinkService.clearAll();
    debugPrint('🔗 Normal launch — cleared deep-link state');
  }

  await _ensureFirebaseInitialized();

  try {
    await SocialAuthService.ensureGoogleSignInInitialized();
  } catch (e) {
    debugPrint('Google Sign-In init error: $e');
  }

  Stripe.publishableKey = AppConstants.stripePublishableKey;
  Stripe.merchantIdentifier = 'merchant.com.mramani';

  try {
    await di.init();
  } catch (e) {
    debugPrint('Dependency injection initialization error: $e');
  }

  try {
    await FirebasePushNotificationService.instance.initialize(
      dioClient: di.sl<DioClient>(),
    );
  } catch (e) {
    debugPrint('[PUSH][INIT_ERROR] $e');
  }

  try {
    await UploadNotificationService.initialize();
  } catch (e) {
    debugPrint('Upload notification init error: $e');
  }

  _initDeepLinkListener(skipInitialUri: launchUri);

  // if (!kIsWeb && ant_media_platform.isAntMediaAndroid) {
  //   try {
  //     AntMediaFlutter.startForegroundService();
  //   } catch (_) {}
  // }

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter error: ${details.exception}');
    debugPrint('Stack trace: ${details.stack}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Platform error: $error');
    debugPrint('Stack trace: $stack');
    return true;
  };

  runApp(const MyApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FirebasePushNotificationService.instance.handlePendingInitialMessage();
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => di.sl<LocaleProvider>()),
            ChangeNotifierProvider(create: (_) => di.sl<ProfileProvider>()),
            ChangeNotifierProvider(
              create: (_) => di.sl<ChangeDobIdFlowProvider>(),
            ),
            ChangeNotifierProvider(create: (_) => ServicesDrawerProvider()),
            ChangeNotifierProvider(create: (_) => IdVerificationProvider()),
            ChangeNotifierProvider(create: (_) => di.sl<ChatProvider>()),
            ChangeNotifierProvider(
              create: (_) => di.sl<NotificationProvider>(),
            ),
            ChangeNotifierProvider(
              create: (_) => di.sl<RoomCategoryProvider>(),
            ),
            ChangeNotifierProvider(
              create: (_) => di.sl<FriendRequestProvider>(),
            ),
            ChangeNotifierProvider(create: (_) => di.sl<OtherUsersProvider>()),
            ChangeNotifierProvider(create: (_) => di.sl<SocialReelProvider>()),
            ChangeNotifierProvider(create: (_) => di.sl<SearchProvider>()),
            ChangeNotifierProvider(create: (_) => ReelAnalyticsProvider()),
            ChangeNotifierProvider(create: (_) => di.sl<StoryProvider>()),

            /// 👇 ADD THIS
            ChangeNotifierProvider(
              create: (_) => di.sl<SocialMediaLiveProvider>(),
            ),

            ChangeNotifierProvider(create: (_) => OfflineMediaProvider()),
            ChangeNotifierProvider(create: (_) => AuthController()),
            ChangeNotifierProvider(create: (_) => ChallengeController()),
            ChangeNotifierProvider(create: (_) => ChallengePreviewController()),
            ChangeNotifierProvider(create: (_) => TemplateController()),
          ],
          child: Consumer2<ThemeProvider, LocaleProvider>(
            builder: (context, themeProvider, localeProvider, _) {
              return MaterialApp.router(
                title: 'Mr. Amani',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.themeMode,
                locale: localeProvider.appLocale,
                localizationsDelegates: [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                routerConfig: AppRouter.router,
              );
            },
          ),
        );
      },
    );
  }
}
