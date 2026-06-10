import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class FoodTruckWhatHappensNextPage extends StatelessWidget {
  const FoodTruckWhatHappensNextPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Background with image
            Positioned.fill(
              child: Container(
                child: Opacity(
                  opacity: 0.32,
                  child: Image.asset(
                    'assets/images/food/food_truck_what_happens_next_background.png',
                    fit: BoxFit.cover,
                    width: 1.sw,
                    height: 1.sh,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: const Color(0xFFEEEEEE));
                    },
                  ),
                ),
              ),
            ),
            // Content
            SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 53.h),
                  // Logo
                  Center(
                    child: Container(
                      width: 85.235.w,
                      height: 84.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEEEEE),
                        borderRadius: BorderRadius.circular(50.068.r),
                      ),
                      child: Stack(
                        children: [
                          // Logo image
                          Positioned(
                            left: 0.w,
                            top: 0.h,
                            child: ClipOval(
                              child: SizedBox(
                                width: 85.235.w,
                                height: 84.h,
                                child: Image.asset(
                                  'assets/images/logo_ellipse.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const SizedBox();
                                  },
                                ),
                              ),
                            ),
                          ),
                          // Red overlay
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 21.h),
                  // Title
                  Text(
                    l10n.foodTruckWhatHappensNextTitle,
                    style: AppTypography.h3.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  // Steps list
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStep(
                          context: context,
                          l10n: l10n,
                          number: 1,
                          title: l10n.foodTruckWhatHappensNextStep1Title,
                          description:
                              l10n.foodTruckWhatHappensNextStep1Description,
                        ),
                        SizedBox(height: 16.h),
                        _buildStep(
                          context: context,
                          l10n: l10n,
                          number: 2,
                          title: l10n.foodTruckWhatHappensNextStep2Title,
                          description:
                              l10n.foodTruckWhatHappensNextStep2Description,
                        ),
                        SizedBox(height: 16.h),
                        _buildStep(
                          context: context,
                          l10n: l10n,
                          number: 3,
                          title: l10n.foodTruckWhatHappensNextStep3Title,
                          description:
                              l10n.foodTruckWhatHappensNextStep3Description,
                        ),
                        SizedBox(height: 16.h),
                        _buildStep(
                          context: context,
                          l10n: l10n,
                          number: 4,
                          title: l10n.foodTruckWhatHappensNextStep4Title,
                          description:
                              l10n.foodTruckWhatHappensNextStep4Description,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  // Need it faster section
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.foodTruckWhatHappensNextNeedItFaster,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.brandRed,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          l10n.foodTruckWhatHappensNextContactInfo,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF433C3C),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  // Back to Home button
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 34.h),
                    child: GestureDetector(
                      onTap: () {
                        context.go(AppRoutes.mainNavigation);
                      },
                      child: Container(
                        width: double.infinity,
                        height: 59.h,
                        decoration: BoxDecoration(
                          color: AppColors.brandRed,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Center(
                          child: Text(
                            l10n.foodTruckWhatHappensNextBackToHome,
                            style: AppTypography.h2.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep({
    required BuildContext context,
    required AppLocalizations l10n,
    required int number,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Number
        Text(
          '$number.',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(width: 8.w),
        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                description,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.normal,
                  color: AppColors.lightBlack,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
