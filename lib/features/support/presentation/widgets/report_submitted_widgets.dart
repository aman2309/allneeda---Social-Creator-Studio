import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class ReportCloseButton extends StatelessWidget {
  const ReportCloseButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: BoxDecoration(
          color: AppColors.skeletonBase,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Icon(Icons.close, size: 26.w, color: Colors.white),
      ),
    );
  }
}

class SuccessCircle extends StatelessWidget {
  const SuccessCircle({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 124.w,
      height: 124.w,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(Icons.check_rounded, size: 68.w, color: Colors.white),
    );
  }
}

class ReportActionCard extends StatelessWidget {
  const ReportActionCard({
    super.key,
    required this.leading,
    required this.content,
    required this.trailing,
    this.onTap,
  });
  final Widget leading;
  final Widget content;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.reportCardBg,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            leading,
            SizedBox(width: 12.w),
            Expanded(child: content),
            SizedBox(width: 12.w),
            trailing,
          ],
        ),
      ),
    );
  }
}

class ReportDoneButton extends StatelessWidget {
  const ReportDoneButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.buttonGradient,
          borderRadius: BorderRadius.circular(32.r),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(32.r),
            child: Center(
              child: Text(
                'Done',
                style: AppTypography.button.copyWith(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
