import 'package:ant_media_flutter/ant_media_flutter.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';

import 'core/utils/ant_media_platform.dart'
    if (dart.library.io) 'core/utils/ant_media_platform_io.dart' as ant_media_platform;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart' as di;
import 'core/localization/app_localizations.dart';
import 'core/navigation/app_router.dart';
import 'core/navigation/app_routes.dart';
import 'core/services/deep_link_service.dart';
import 'core/utils/token_storage.dart';
import 'core/presentation/pages/social/other/providers/other_users_provider.dart';
import 'core/presentation/providers/profile/change_dob_id_flow_provider.dart';
import 'core/presentation/providers/profile/profile_provider.dart';
import 'core/presentation/providers/services_drawer_provider.dart';
import 'core/presentation/providers/theme_provider.dart';
import 'core/themes/app_theme.dart';
import 'core/utils/upload_notification_service.dart';
import 'features/chat/presentation/providers/chat_provider.dart';
import 'features/offline_media/presentation/providers/offline_media_provider.dart';
import 'features/food/presentation/providers/cart_provider.dart';
import 'features/food/presentation/providers/restaurant_item_category_provider.dart';
import 'features/food/presentation/providers/restaurant_item_provider.dart';
import 'features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'features/id_verification/presentation/providers/id_verification_provider.dart';
import 'features/services/presentation/providers/services_provider.dart';
import 'features/social_reels/presentation/providers/social_reel_provider.dart';
import 'features/social_reels/presentation/providers/story_provider.dart';
import 'features/social_rooms/presentation/providers/room_category_provider.dart';
import 'firebase_options.dart';

void _initDeepLinkListener() {
  final appLinks = AppLinks();
  appLinks.uriLinkStream.listen((uri) {
    final postId = DeepLinkService.parsePostIdFromUri(uri);
    if (postId == null) return;
    TokenStorage.isAuthenticated().then((isAuth) async {
      if (isAuth) {
        AppRouter.router.go(
          '${AppRoutes.socialNavigation}?tab=0&pendingPostId=$postId',
        );
      } else {
        DeepLinkService.setPendingPostId(postId);
        // Navigate to onboarding/login so user can sign in, then will be redirected to reel
        // AppRouter.router.go(AppRoutes.onboarding);
        // AppRouter.router.go(AppRoutes.interestSelection);
        final isInterestDone =  await OnboardingInterestStorage.isInterestShown();
        print("🚀 APP START InterestShown => $isInterestDone");

        if (isInterestDone) {
          AppRouter.router.go(AppRoutes.login);
        } else {
          AppRouter.router.go(AppRoutes.interestSelection);
        }
      }
    });
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Capture initial deep link as early as possible (improves cold start reliability)
  try {
    final uri = await AppLinks().getInitialLink();
    if (uri != null) {
      final postId = DeepLinkService.parsePostIdFromUri(uri);
      if (postId != null) {
        DeepLinkService.coldStartPostId = postId;
      }
    }
  } catch (_) {}

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Stripe
  Stripe.publishableKey = AppConstants.stripePublishableKey;
  Stripe.merchantIdentifier = 'merchant.com.mramani'; // Optional: for Apple Pay

  // Initialize dependency injection
  try {
    await di.init();
  } catch (e) {
    debugPrint('Dependency injection initialization error: $e');
  }

  // Initialize upload notifications (system notification for progress)
  try {
    await UploadNotificationService.initialize();
  } catch (e) {
    debugPrint('Upload notification init error: $e');
  }

  // Listen for deep links when app is in background/foreground
  _initDeepLinkListener();

  // Ant Media: start foreground service (Android). Permissions are requested
  // centrally in the permissions flow (after interest selection), not at startup.
  if (!kIsWeb && ant_media_platform.isAntMediaAndroid) {
    try {
      AntMediaFlutter.startForegroundService();
    } catch (_) {}
  }

  // Run app with error handling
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
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // iPh one X design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => ProfileProvider()),
            ChangeNotifierProvider(create: (_) => ChangeDobIdFlowProvider()),
            ChangeNotifierProvider(create: (_) => ServicesDrawerProvider()),
            ChangeNotifierProvider(create: (_) => IdVerificationProvider()),
            ChangeNotifierProvider(create: (_) => di.sl<ChatProvider>()),
            ChangeNotifierProvider(
              create: (_) => di.sl<RoomCategoryProvider>(),
            ),
            ChangeNotifierProvider(
              create: (_) => di.sl<RestaurantItemCategoryProvider>(),
            ),
            ChangeNotifierProvider(
              create: (_) => di.sl<RestaurantItemProvider>(),
            ),
            ChangeNotifierProvider(create: (_) => di.sl<CartProvider>()),
            ChangeNotifierProvider(create: (_) => di.sl<ServicesProvider>()),
            ChangeNotifierProvider(
              create: (_) => di.sl<FriendRequestProvider>(),
            ),
            ChangeNotifierProvider(create: (_) => di.sl<OtherUsersProvider>()),
            ChangeNotifierProvider(create: (_) => di.sl<SocialReelProvider>()),
            ChangeNotifierProvider(create: (_) => di.sl<StoryProvider>()),
            ChangeNotifierProvider(create: (_) => OfflineMediaProvider()),
          ],
          child: Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return MaterialApp.router(
                title: 'Mr. Amani',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.themeMode,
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
