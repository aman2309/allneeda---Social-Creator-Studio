import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Full-width dark action button shared by the settings flow pages
/// (delete/deactivate account steps, OTP verification, etc).
///
/// Pass `onTap: null` (or [enabled] = false) to render the disabled look.
/// While [loading] is true, the label is replaced by a spinner and taps are
/// ignored regardless of [onTap].
class SettingsActionButton extends StatelessWidget {
  const SettingsActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.loading = false,
    this.color,
    this.disabledColor,
    this.height,
    this.outline = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final bool loading;
  final Color? color;
  final Color? disabledColor;
  final double? height;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? AppColors.socialPrimaryAction;
    final isActive = enabled && !loading;

    final BoxDecoration decoration = outline
        ? BoxDecoration(
            border: Border.all(color: baseColor),
            borderRadius: BorderRadius.circular(12.r),
          )
        : BoxDecoration(
            color: isActive
                ? baseColor
                : (disabledColor ?? Colors.white.withValues(alpha: 0.1)),
            borderRadius: BorderRadius.circular(12.r),
          );

    final Color textColor = outline
        ? baseColor
        : (isActive ? Colors.white : Colors.white.withValues(alpha: 0.4));

    return GestureDetector(
      onTap: isActive ? onTap : null,
      child: Container(
        width: double.infinity,
        height: height ?? 50.h,
        decoration: decoration,
        alignment: Alignment.center,
        child: loading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: ThemedLoader(
                  color: textColor,
                  strokeWidth: 2,
                  size: 20.w,
                ),
              )
            : Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
      ),
    );
  }
}

/// Full-width gradient CTA button (pink -> orange) shared by the phone
/// number and email address pages.
class GradientActionButton extends StatelessWidget {
  const GradientActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.width,
    this.height,
  });

  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? 51.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
        ),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(10.r),
          child: Opacity(
            opacity: enabled ? 1.0 : 0.5,
            child: Center(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
