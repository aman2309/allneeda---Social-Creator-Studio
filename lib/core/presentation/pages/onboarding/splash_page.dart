import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/services/deep_link_service.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';

/// Splash screen page
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.initialDeepLinkPostId});

  /// Post ID from deep link when app was opened from shared reel (e.g. from router redirect).
  /// Used when platform passes /post/123 to GoRouter before splash loads.
  final int? initialDeepLinkPostId;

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

    try {
      // Check if user is authenticated
      isAuthenticated = await TokenStorage.isAuthenticated();

      // Check for deep link (app opened from shared reel link)
      // 1) Router redirect (platform passed /post/123 to GoRouter)
      // 2) Cold start capture (getInitialLink in main)
      // 3) Fallback: getInitialLink() when called from splash
      deepLinkPostId = widget.initialDeepLinkPostId ??
          DeepLinkService.coldStartPostId;
      if (deepLinkPostId == null) {
        try {
          final appLinks = AppLinks();
          final uri = await appLinks.getInitialLink();
          if (uri != null) {
            deepLinkPostId = DeepLinkService.parsePostIdFromUri(uri);
          }
        } catch (e) {
          debugPrint('🔗 Splash: Error getting initial link: $e');
        }
      }
      // Clear cold start id after use so it's not reused
      if (DeepLinkService.coldStartPostId != null) {
        DeepLinkService.coldStartPostId = null;
      }
      if (deepLinkPostId != null) {
        debugPrint('🔗 Splash: Deep link post ID: $deepLinkPostId');
      }

      // Log token if it exists
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        debugPrint('🔑 Splash Screen: Token found');
      } else {
        debugPrint('⚠️ Splash Screen: No token found');
      }
    } catch (e) {
      debugPrint('❌ Splash Screen: Error checking authentication: $e');
      isAuthenticated = false;
    }

    // Navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;

      if (isAuthenticated) {
        if (deepLinkPostId != null) {
          // Navigate to social (me tab) and push single post
          context.go('${AppRoutes.socialNavigation}?tab=0&pendingPostId=$deepLinkPostId');
        } else {
          context.go(AppRoutes.socialNavigation);
        }
      } else {
        if (deepLinkPostId != null) {
          await DeepLinkService.setPendingPostId(deepLinkPostId);
        }
        // Always show onboarding/login when not authenticated (fixes black screen)
        // context.go(AppRoutes.onboarding);
        // context.go(AppRoutes.interestSelection);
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
        child: Stack(
          children: [
            // // Top image
            // Positioned(
            //   left: 1.sw / 2 - 167.w,
            //   top: 18.h,
            //   child: ClipRRect(
            //     borderRadius: BorderRadius.circular(50.r),
            //     child: Image.asset(
            //       'assets/images/top_image.png',
            //       width: 334.w,
            //       height: 20.h,
            //       fit: BoxFit.cover,
            //     ),
            //   ),
            // ),
            // Logo and App Name
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100.r),
                          child: Image.asset(
                            'assets/images/logo_ellipse.png',
                            height: 120.715.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    // App Name
                    Text(
                      'Allneeda',
                      style: AppTypography.bodySmall.copyWith(
                        color: const Color(0xFFCF2027), // Red color from design
                        fontWeight: FontWeight.w600,
                        fontSize: 13.777.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
