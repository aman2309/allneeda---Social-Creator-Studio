import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../navigation/app_routes.dart';
import '../themes/app_colors.dart';
import '../themes/app_typography.dart';

/// Configuration data for each bottom navigation item.
class BottomNavBarItem {
  const BottomNavBarItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.iconAsset,
    this.activeIconAsset,
    this.onTap,
    this.iconSize,
    this.navigateToMainNavigation = false,
    this.targetMainNavigationIndex,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final String? iconAsset;
  final String? activeIconAsset;
  final VoidCallback? onTap;
  final double? iconSize;
  final bool navigateToMainNavigation;
  final int? targetMainNavigationIndex;
}

/// Bottom navigation bar for main app navigation and other screens.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTap,
    this.height,
    this.padding,
    this.borderRadius,
    this.boxShadow,
    this.backgroundColor = Colors.white,
    this.activeColor = AppColors.brandRed,
    this.inactiveColor = Colors.black,
    this.inactiveOpacity = 0.3,
    this.enableSafeArea = true,
    this.showLabels = true,
    this.useExternalNavigation = false,
    this.items = _defaultItems,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;
  final List<BottomNavBarItem> items;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? boxShadow;
  final Color backgroundColor;
  final Color activeColor;
  final Color inactiveColor;
  final double inactiveOpacity;
  final bool enableSafeArea;
  final bool showLabels;
  final bool useExternalNavigation;

  static const List<BottomNavBarItem> _defaultItems = [
    BottomNavBarItem(
      icon: Icons.home_rounded,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      iconAsset: 'assets/icons/bottom_nav_home.svg',
      activeIconAsset: 'assets/icons/bottom_nav_home.svg',
    ),
    BottomNavBarItem(
      icon: Icons.chat_bubble_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      label: 'Messages',
      iconAsset: 'assets/icons/bottom_nav_messages.svg',
      activeIconAsset: 'assets/icons/bottom_nav_messages.svg',
    ),
    BottomNavBarItem(
      icon: Icons.add_rounded,
      activeIcon: Icons.add_rounded,
      label: 'Pro Biz',
      iconAsset: 'assets/icons/bottom_nav_pro_biz.svg',
      activeIconAsset: 'assets/icons/bottom_nav_pro_biz.svg',
    ),
    BottomNavBarItem(
      icon: Icons.assignment_rounded,
      activeIcon: Icons.assignment_rounded,
      label: 'Order',
      iconAsset: 'assets/icons/bottom_nav_order.svg',
      activeIconAsset: 'assets/icons/bottom_nav_order.svg',
    ),
    BottomNavBarItem(
      icon: Icons.percent_rounded,
      activeIcon: Icons.percent_rounded,
      label: 'Promotion',
      iconAsset: 'assets/icons/bottom_nav_promotion.svg',
      activeIconAsset: 'assets/icons/bottom_nav_promotion.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    assert(items.isNotEmpty, 'BottomNavBar requires at least one item.');
    final clampedIndex = currentIndex >= items.length ? 0 : currentIndex;
    final navHeight = height ?? 69.h;
    final navPadding =
        padding ?? EdgeInsets.symmetric(horizontal: 20.w, vertical: 5.h);
    final navBorderRadius =
        borderRadius ?? BorderRadius.vertical(top: Radius.circular(16.r));
    final navBoxShadow =
        boxShadow ??
        [
          BoxShadow(
            color: const Color(0xFF910D0D).withOpacity(0.23),
            blurRadius: 12.5.r,
            offset: Offset(0, -4.h),
          ),
        ];

    final content = Container(
      height: navHeight,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: navBorderRadius,
        boxShadow: navBoxShadow,
      ),
      child: Padding(
        padding: navPadding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            items.length,
            (index) => Expanded(
              child: _NavBarItem(
                item: items[index],
                isActive: index == clampedIndex,
                onTap: () => _handleTap(context, index),
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                inactiveOpacity: inactiveOpacity,
                showLabel: showLabels,
              ),
            ),
          ),
        ),
      ),
    );

    if (!enableSafeArea) {
      return content;
    }

    return SafeArea(top: false, child: content);
  }

  void _handleTap(BuildContext context, int index) {
    final item = items[index];
    item.onTap?.call();

    if (item.navigateToMainNavigation) {
      final targetIndex = item.targetMainNavigationIndex ?? index;
      context.go('${AppRoutes.mainNavigation}?index=$targetIndex');
      return;
    }

    onTap?.call(index);
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
    required this.inactiveOpacity,
    required this.showLabel,
  });

  final BottomNavBarItem item;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;
  final double inactiveOpacity;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final iconData = isActive ? (item.activeIcon ?? item.icon) : item.icon;
    final iconSize = (item.iconSize != null ? item.iconSize!.w : 24.w);

    Widget iconWidget;
    final assetPath = isActive
        ? (item.activeIconAsset ?? item.iconAsset)
        : item.iconAsset;
    if (assetPath != null) {
      iconWidget = SvgPicture.asset(
        assetPath,
        width: iconSize,
        height: iconSize,
        colorFilter: ColorFilter.mode(
          isActive ? activeColor : inactiveColor,
          BlendMode.srcIn,
        ),
      );
    } else {
      iconWidget = Icon(
        iconData,
        size: iconSize,
        color: isActive ? activeColor : inactiveColor,
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: isActive ? 1.0 : inactiveOpacity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconWidget,
            if (showLabel) ...[
              SizedBox(height: 2.h),
              Text(
                item.label,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: isActive ? activeColor : inactiveColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
