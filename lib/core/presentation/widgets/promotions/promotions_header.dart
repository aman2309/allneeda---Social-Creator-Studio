import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Shared header used on promotions list and detail screens.
class PromotionsHeader extends StatelessWidget {
  const PromotionsHeader({
    super.key,
    this.onMenuPressed,
    this.onLocationPressed,
    this.onFavoritePressed,
    this.onHelpPressed,
    this.onCartPressed,
    this.onNotificationPressed,
    this.onSettingsPressed,
  });

  final VoidCallback? onMenuPressed;
  final VoidCallback? onLocationPressed;
  final VoidCallback? onFavoritePressed;
  final VoidCallback? onHelpPressed;
  final VoidCallback? onCartPressed;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onSettingsPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF910D0D).withValues(alpha: 0.15),
            blurRadius: 14.8.r,
            offset: Offset(2.w, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onMenuPressed,
            padding: EdgeInsets.zero,
            icon: Icon(Icons.menu, size: 24.w, color: Colors.black),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: GestureDetector(
              onTap: onLocationPressed,
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 14.w,
                    color: AppColors.brandRed,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'New York',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.lightBlack,
                      letterSpacing: -0.28,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 14.w,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),
          _HeaderIcon(icon: Icons.favorite_border, onTap: onFavoritePressed),
          _HeaderIcon(icon: Icons.help_outline, onTap: onHelpPressed),
          _HeaderIcon(icon: Icons.shopping_cart_outlined, onTap: onCartPressed),
          _HeaderIcon(
            icon: Icons.notifications_outlined,
            onTap: onNotificationPressed,
          ),
          _HeaderIcon(icon: Icons.settings_outlined, onTap: onSettingsPressed),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 12.w),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Icon(icon, size: 20.w, color: Colors.black),
      ),
    );
  }
}
