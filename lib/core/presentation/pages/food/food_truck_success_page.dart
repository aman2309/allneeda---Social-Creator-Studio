import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/food_truck_flow_pages.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class FoodTruckSuccessPage extends StatelessWidget {
  const FoodTruckSuccessPage({super.key, this.data});

  final FoodTruckWizardData? data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 56.h),
            Center(
              child: Container(
                width: 80.h,
                height: 80.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEEEE),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logo_ellipse.png',
                      width: 80.h,
                      height: 80.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 71.h),
            Center(
              child: SizedBox(
                width: 350.w,
                height: 249.h,
                child: Image.asset(
                  'assets/images/food/services/food_truck_success_image.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: 85.h),
            Text(
              l10n.foodTruckSuccessTitle,
              style: AppTypography.h2.copyWith(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF303030),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 23.w),
              child: Text(
                l10n.foodTruckSuccessSubtitle,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  height: 28 / 15,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 23.w),
              child: SizedBox(
                width: 344.w,
                height: 59.h,
                child: ElevatedButton(
                  onPressed: () {
                    context.push(AppRoutes.scheduleMeeting);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    l10n.foodTruckSuccessScheduleMeeting,
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}
