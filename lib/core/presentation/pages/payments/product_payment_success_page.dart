import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class ProductPaymentSuccessPage extends StatelessWidget {
  const ProductPaymentSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                color: Colors.white,
                child: Opacity(
                  opacity: 0.45,
                  child: Image.asset(
                    'assets/images/payments/product_payment_success_background.webp',
                    fit: BoxFit.cover,
                    width: 1.sw,
                    height: 1.sh,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: Colors.white);
                    },
                  ),
                ),
              ),
            ),
            Column(
              children: [
                SizedBox(height: 165.h),
                Center(
                  child: Container(
                    width: 250.w,
                    height: 278.h,
                    decoration: BoxDecoration(),
                    child: Image.asset(
                      'assets/images/payments/product_payment_success_illustration.webp',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 250.w,
                          height: 278.h,
                          color: Colors.transparent,
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
                Text(
                  'Congratulations!',
                  style: AppTypography.h3.copyWith(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF303030),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    'Thank you! Your payment was successful. We hope you enjoy our service',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black.withOpacity(0.6),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Spacer(),
                Padding(
                  padding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 34.h),
                  child: GestureDetector(
                    onTap: () {
                      context.push(AppRoutes.trackOrder);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 55.h,
                      decoration: BoxDecoration(
                        color: AppColors.brandRed,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          'TRACK ORDER',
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
          ],
        ),
      ),
    );
  }
}
