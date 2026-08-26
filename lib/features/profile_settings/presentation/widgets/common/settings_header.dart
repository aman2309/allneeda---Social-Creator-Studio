import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Shared dark-theme back-button header used across the settings module.
///
/// Covers the three visual variants that were previously copy-pasted across
/// pages:
///  * [circleBackground] = false (default): bare back icon + inline title —
///    used by most single-purpose flow pages.
///  * [circleBackground] = true: 40x40 circular back button, used by the
///    settings sub-pages (account, app lock, security notifications, change
///    phone number, email address).
///  * [compact] = true: space-between layout with a smaller/lighter title
///    style, used by the top-level settings hubs (profile settings,
///    language selection).
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({
    super.key,
    this.title,
    this.circleBackground = false,
    this.compact = false,
    this.centerTitle = false,
    this.trailing,
    this.onBack,
    this.padding,
  });

  final String? title;
  final bool circleBackground;
  final bool compact;
  final bool centerTitle;
  final Widget? trailing;
  final VoidCallback? onBack;
  final EdgeInsetsGeometry? padding;

  void _defaultBack(BuildContext context) => context.pop();

  @override
  Widget build(BuildContext context) {
    final backButton = circleBackground
        ? _CircleBackButton(onTap: onBack ?? () => _defaultBack(context))
        : GestureDetector(
            onTap: onBack ?? () => _defaultBack(context),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: compact ? 22.w : 20.w,
            ),
          );

    if (compact) {
      return Padding(
        padding: padding ?? EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            backButton,
            if (title != null)
              Text(
                title!,
                style: AppTypography.h5.copyWith(
                  fontSize: 18.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            SizedBox(width: 22.w),
          ],
        ),
      );
    }

    final titleWidget = title == null
        ? null
        : Text(
            title!,
            textAlign: centerTitle ? TextAlign.center : TextAlign.start,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          );

    return Padding(
      padding:
          padding ??
          EdgeInsets.fromLTRB(18.w, circleBackground ? 24.h : 10.h, 18.w, 0),
      child: Row(
        children: [
          backButton,
          SizedBox(width: circleBackground ? 20.w : 16.w),
          if (centerTitle && titleWidget != null)
            Expanded(child: titleWidget)
          else if (titleWidget != null)
            titleWidget,
          if (centerTitle) trailing ?? SizedBox(width: 50.w),
        ],
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(1000.r),
        ),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 20.w,
        ),
      ),
    );
  }
}

/// Shared light-theme form header (white background pages): 40x40 ripple
/// back button, centered title, balancing spacer.
class LightFormHeader extends StatelessWidget {
  const LightFormHeader({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 40.w,
          height: 40.w,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12.r),
              onTap: onBack ?? () => context.pop(),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 20.w,
                color: Colors.black,
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Text(
              title,
              style: AppTypography.h4.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.lightBlack,
              ),
            ),
          ),
        ),
        SizedBox(width: 40.w),
      ],
    );
  }
}
