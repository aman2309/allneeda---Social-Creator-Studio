import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

/// Page indicator widget showing dots for onboarding pages
class PageIndicatorWidget extends StatelessWidget {
  const PageIndicatorWidget({
    super.key,
    required this.currentPage,
    required this.totalPages,
  });

  final int currentPage;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 7.407.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          totalPages,
          (index) => Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            width: index == currentPage ? 24.w : 8.w,
            height: 7.407.h,
            decoration: BoxDecoration(
              color: index == currentPage
                  ? AppColors.brandRed
                  : AppColors.brandRed.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ),
      ),
    );
  }
}
