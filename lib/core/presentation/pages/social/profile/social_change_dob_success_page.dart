import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import '../../../../../core/navigation/app_routes.dart';

/// Success screen after DOB change appeal submission.
/// Matches Figma: "Appeal submitted" with success icon.
class SocialChangeDobSuccessPage extends StatelessWidget {
  const SocialChangeDobSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Stack(
          children: [
            // Content
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Success icon
                    Container(
                      width: 160.w,
                      height: 160.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.success.withOpacity(0.2),
                        border: Border.all(
                          color: AppColors.success,
                          width: 4.w,
                        ),
                      ),
                      child: Icon(
                        Icons.check,
                        size: 80.w,
                        color: AppColors.success,
                      ),
                    ),
                    SizedBox(height: 29.h),
                    Text(
                      'Appeal submitted',
                      style: AppTypography.h4.copyWith(
                        fontSize: 20.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Your request to change your date of birth has been submitted. We will review it and get back to you within 2-3 business days.',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            // Close button
            // Positioned(
            //   top: 16.h,
            //   left: 16.w,
            //   child: GestureDetector(
            //     onTap: () {
            //       context.go(AppRoutes.socialProfileEdit);
            //     },
            //     child: Container(
            //       width: 41.w,
            //       height: 41.w,
            //       decoration: BoxDecoration(
            //         color: Colors.white.withOpacity(0.25),
            //         shape: BoxShape.circle,
            //       ),
            //       child: Icon(
            //         Icons.close,
            //         size: 24.w,
            //         color: Colors.white,
            //       ),
            //     ),
            //   ),
            // ),
            Positioned(
              top: 16.h,
              left: 16.w,
              child: GestureDetector(
                onTap: () {
                  context.go(
                    '${AppRoutes.socialNavigation}?index=4',
                  );
                },
                child: Container(
                  width: 41.w,
                  height: 41.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 24.w,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
