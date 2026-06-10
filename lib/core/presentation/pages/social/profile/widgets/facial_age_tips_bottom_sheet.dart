import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../themes/app_colors.dart';
import '../../../../../themes/app_typography.dart';

/// Tips bottom sheet for facial age estimation - matches Figma 1728-61505
class FacialAgeTipsBottomSheet extends StatelessWidget {
  const FacialAgeTipsBottomSheet({
    super.key,
    required this.onTakeSelfie,
  });

  final VoidCallback onTakeSelfie;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onTakeSelfie,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => FacialAgeTipsBottomSheet(onTakeSelfie: onTakeSelfie),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 6.5.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF9B9B9B),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 24.h),
            Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'Tips',
                  style: AppTypography.h5.copyWith(
                    fontSize: 20.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
                Positioned(
                  right: 16.w,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      Icons.close,
                      size: 20.w,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  children: [
                    _TipRow(
                      icon: Icons.wb_sunny_outlined,
                      text: 'Find a well-lit area',
                    ),
                    SizedBox(height: 22.h),
                    _TipRow(
                      icon: Icons.dark_mode_outlined,
                      text: 'Remove your hat to reduce shadows',
                    ),
                    SizedBox(height: 22.h),
                    _TipRow(
                      icon: Icons.visibility_outlined,
                      text: 'Keep your glasses on',
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 21.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: GestureDetector(
                onTap: onTakeSelfie,
                child: Container(
                  width: double.infinity,
                  height: 52.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Take Salfie',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.96,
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

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20.w, color: Colors.white),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
