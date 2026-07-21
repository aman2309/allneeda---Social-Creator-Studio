import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/widgets/onboarding_screen_widget.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/widgets/page_indicator_widget.dart';
import 'package:provider/provider.dart';

/// Onboarding page with dynamic screens from API
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ChangeNotifierProvider(
        create: (_) {
          final provider = OnboardingProvider();
          provider.loadSliders();
          return provider;
        },
        child: Consumer<OnboardingProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return Center(child: ThemedLoader());
            }

            if (provider.error != null) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 48.w, color: Colors.red),
                      SizedBox(height: 16.h),
                      Text(
                        'Failed to load onboarding',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        provider.error!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      TextButton(
                        onPressed: () => provider.loadSliders(),
                        child: Text(
                          'Retry',
                          style: GoogleFonts.poppins(color: AppColors.brandRed),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (provider.sliders.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'No onboarding content',
                      style: GoogleFonts.poppins(fontSize: 16.sp),
                    ),
                    SizedBox(height: 16.h),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.interestSelection),
                      child: Text(
                        'Continue',
                        style: GoogleFonts.poppins(color: AppColors.brandRed),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Stack(
              children: [
                // Page content
                PageView(
                  controller: provider.pageController,
                  onPageChanged: provider.updatePage,
                  children: provider.sliders.asMap().entries.map((entry) {
                    final index = entry.key;
                    final slider = entry.value;
                    final isLast = index == provider.sliders.length - 1;
                    return OnboardingScreenWidget(
                      title: slider.title,
                      description: slider.description,
                      imageUrl: slider.image,
                      onNext: () {
                        if (isLast) {
                          context.go(AppRoutes.interestSelection);
                        } else {
                          provider.nextPage();
                        }
                      },
                    );
                  }).toList(),
                ),
                // Page indicator - dynamic based on slider count
                if (provider.totalPages > 1)
                  Positioned(
                    left: 1.sw / 2 - 24.074.w,
                    top: 702.h,
                    child: PageIndicatorWidget(
                      currentPage: provider.currentPage,
                      totalPages: provider.totalPages,
                    ),
                  ),
                // Skip button
                Positioned(
                  top: 55.h,
                  right: 20.w,
                  child: TextButton(
                    onPressed: () {
                      provider.skip();
                      context.go(AppRoutes.interestSelection);
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      localizations.onboardingSkip,
                      style: GoogleFonts.poppins(
                        color: AppColors.lightBlack,
                        fontWeight: FontWeight.w600,
                        fontSize: 11.sp,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
