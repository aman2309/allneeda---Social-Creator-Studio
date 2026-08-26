import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Animated pill toggle switch shared by the settings module. Track color
/// changes between [activeColor] and [inactiveColor] so the on/off state is
/// visually confirmed, and the thumb slides with an easing animation.
class SettingsToggleSwitch extends StatelessWidget {
  const SettingsToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = const Color(0xFF00B545),
    this.inactiveColor = const Color(0xFF4F4F4F),
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 60.w,
        height: 30.h,
        decoration: BoxDecoration(
          color: value ? activeColor : inactiveColor,
          borderRadius: BorderRadius.circular(60.r),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 30.w : 0,
              right: value ? 0 : 30.w,
              top: 0,
              bottom: 0,
              child: Container(
                margin: EdgeInsets.all(1.w),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark rounded card pairing a title + description with a trailing
/// [SettingsToggleSwitch] — the "toggle setting" row shape shared across the
/// module's single-preference pages.
class ToggleSettingCard extends StatelessWidget {
  const ToggleSettingCard({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
    this.titleFontSize = 16,
    this.descriptionFontSize = 10,
    this.height,
    this.maxLines,
    this.padding,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double titleFontSize;
  final double descriptionFontSize;
  final double? height;
  final int? maxLines;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: 12.5.w, vertical: 13.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: titleFontSize.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: descriptionFontSize.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF969696),
                    height: 1.4,
                  ),
                  maxLines: maxLines,
                  overflow: maxLines != null ? TextOverflow.ellipsis : null,
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          SettingsToggleSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
