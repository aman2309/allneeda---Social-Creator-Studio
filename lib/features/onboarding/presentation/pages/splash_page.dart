import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/services/deep_link_service.dart';
import 'package:mr_amani_customer_app/core/services/firebase_push_notification_service.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/onboarding/data/onboarding_interest_storage.dart';

/// Splash screen page
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.initialDeepLinkPostId,
    this.initialDeepLinkLiveId,
  });

  final int? initialDeepLinkPostId;
  final String? initialDeepLinkLiveId;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
    _navigateToHome();
  }

  void _navigateToHome() async {
    bool isAuthenticated = false;
    int? deepLinkPostId;
    String? deepLinkLiveId;

    try {
      isAuthenticated = await TokenStorage.isAuthenticated();

      deepLinkPostId =
          widget.initialDeepLinkPostId ?? DeepLinkService.takeLaunchPostId();
      deepLinkLiveId =
          widget.initialDeepLinkLiveId ?? DeepLinkService.takeLaunchLiveId();

      if (deepLinkLiveId != null) {
        debugPrint('🔗 Splash: opening deep link live $deepLinkLiveId');
      } else if (deepLinkPostId != null) {
        debugPrint('🔗 Splash: opening deep link post $deepLinkPostId');
      } else {
        await DeepLinkService.clearAll();
      }
    } catch (e) {
      debugPrint('❌ Splash Screen: Error checking authentication: $e');
      isAuthenticated = false;
      deepLinkPostId = null;
      deepLinkLiveId = null;
      await DeepLinkService.clearAll();
    }

    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;

      if (isAuthenticated) {
        if (deepLinkLiveId != null) {
          await AppRouter.openSharedLive(deepLinkLiveId);
        } else if (deepLinkPostId != null) {
          AppRouter.openSharedPost(deepLinkPostId);
        } else {
          context.go(AppRoutes.socialNavigation);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            FirebasePushNotificationService.instance.handlePendingNavigation();
          });
        }
      } else {
        if (deepLinkLiveId != null) {
          await DeepLinkService.setPendingLiveId(deepLinkLiveId);
        } else if (deepLinkPostId != null) {
          await DeepLinkService.setPendingPostId(deepLinkPostId);
        }
        final route = await OnboardingInterestStorage.getNextRoute();
        AppRouter.router.go(route);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5F5F5), Color(0xFFFFFFFF)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(100.r),
                  child: Image.asset(
                    'assets/images/logo_ellipse.webp',
                    height: 120.715.h,
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Allneeda',
                  style: AppTypography.bodySmall.copyWith(
                    color: const Color(0xFFCF2027),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.777.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
