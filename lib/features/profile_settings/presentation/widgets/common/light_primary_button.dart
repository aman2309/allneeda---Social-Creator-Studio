import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Full-width `ElevatedButton`-based CTA shared by the light-theme settings
/// pages (notification settings, choose app theme).
class LightPrimaryButton extends StatelessWidget {
  const LightPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color = AppColors.brandRed,
    this.height = 54,
    this.borderRadius = 12,
    this.elevation = 0,
    this.shadowColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  final double height;
  final double borderRadius;
  final double elevation;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height.h,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius.r),
          ),
          elevation: elevation,
          shadowColor: shadowColor,
        ),
        child: loading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
              )
            : Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
