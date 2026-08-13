import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

/// Square toolbar icon button
class SocialToolbarIconButton extends StatelessWidget {
  const SocialToolbarIconButton({
    super.key,
    this.iconPath,
    this.icon,
    this.onTap,
    this.isCircular = false,
  });

  final String? iconPath;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        width: isCircular ? 51.w : 50.w,
        height: isCircular ? 51.w : 50.h,
        decoration: BoxDecoration(
          color: isCircular
              ? Colors.white.withValues(alpha: 0.23)
              : AppColors.cameraSemiTransparentWhite23,
          borderRadius: BorderRadius.circular(isCircular ? 14.r : 10.r),
        ),
        child: Center(
          child: iconPath != null
              ? SvgPicture.asset(
                  iconPath!,
                  width: 24.w,
                  height: 24.h,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                  errorBuilder: (context, error, stackTrace) => Icon(
                    icon ?? Icons.help_outline,
                    color: Colors.white,
                    size: 24.w,
                  ),
                )
              : Icon(
                  icon ?? Icons.help_outline,
                  color: Colors.white,
                  size: 24.w,
                ),
        ),
      ),
    );
  }
}
