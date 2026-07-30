import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/social_intro_overlay.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Configuration for a dashboard tab
class DashboardTab {
  const DashboardTab({required this.key, this.isSelected = false});

  final String key;
  final bool isSelected;
}

/// Dashboard header with top tabs (flex: icons tighter than text; no vertical dividers).
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.localizations,
    required this.onServicesTap,
    this.tabs,
    this.onTabSelected,
    this.selectedTabIndex,
    this.padding,
    this.decoration,
    this.topSpacing,
    this.separatorWidth,
    this.customHeaderItems,
    this.enableIntroShowcase = false,
  });

  final List<DashboardTab>? tabs;
  final AppLocalizations localizations;
  final VoidCallback onServicesTap;
  final ValueChanged<int>? onTabSelected;
  final int? selectedTabIndex;
  final EdgeInsetsGeometry? padding;
  final BoxDecoration? decoration;
  final double? topSpacing;
  final double? separatorWidth;
  final List<Widget>? customHeaderItems;
  final bool enableIntroShowcase;

  static const _searchIconPath =
      'assets/icons/dashboard/dashboard_search_icon.webp';
  static const _liveIconPath =
      'assets/icons/dashboard/dashboard_live_stream_icon.webp';
  static const _usersIconPath =
      'assets/icons/dashboard/dashboard_users_icon.webp';

  @override
  Widget build(BuildContext context) {
    assert(
      tabs == null || tabs!.isEmpty || customHeaderItems == null,
      'Cannot provide both tabs and customHeaderItems',
    );
    final headerItems = customHeaderItems ?? _buildDefaultHeaderItems(context);

    final defaultPadding =
        padding ?? EdgeInsets.symmetric(horizontal: 0.w, vertical: 12.h);
    final defaultDecoration =
        decoration ?? const BoxDecoration(color: Colors.black);

    int slotFlex(Widget item) {
      if (item is HeaderIconItem) return 1;
      if (item is HeaderTextItem) return 2;
      return 1;
    }

    final rowChildren = <Widget>[
      for (var i = 0; i < headerItems.length; i++)
        Expanded(
          flex: slotFlex(headerItems[i]),
          child: Center(child: headerItems[i]),
        ),
    ];

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 41.h,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rowChildren,
          ),
        ),
      ],
    );

    if (topSpacing != null) {
      content = Column(
        children: [
          SizedBox(height: topSpacing!),
          content,
        ],
      );
    }

    return Container(
      padding: defaultPadding,
      decoration: defaultDecoration,
      child: content,
    );
  }

  List<Widget> _buildDefaultHeaderItems(BuildContext context) {
    final tabsList = tabs ?? [];
    String labelOrDefault(int index, String fallback) {
      if (index >= tabsList.length) return fallback;
      return localizations.translate(tabsList[index].key) ??
          tabsList[index].key;
    }

    bool isSelected(int index) {
      if (index >= tabsList.length) return false;
      return tabsList[index].isSelected;
    }

    // return [
    //   HeaderTextItem(
    //     label: labelOrDefault(0, 'For Me'),
    //     isSelected: tabsList.isEmpty ? true : isSelected(0),
    //     onTap: () => onTabSelected?.call(0),
    //   ),
    //   HeaderIconItem(
    //     assetPath: _searchIconPath,
    //     width: 40,
    //     height: 50,
    //     onTap: () => context.push(AppRoutes.socialSearch),
    //   ),
    //   HeaderIconItem(
    //     assetPath: _liveIconPath,
    //     width: 40,
    //     height: 50,
    //     isSelected: selectedTabIndex == 6,
    //     onTap: () => onTabSelected?.call(6),
    //   ),
    //   HeaderTextItem(
    //     label: labelOrDefault(1, 'Explore'),
    //     isSelected: isSelected(1),
    //     onTap: () => onTabSelected?.call(1),
    //   ),
    //   HeaderIconItem(
    //     assetPath: _usersIconPath,
    //     width: 40,
    //     height: 50,
    //     isSelected: selectedTabIndex == 4,
    //     onTap: () => onTabSelected?.call(4),
    //   ),
    //   HeaderTextItem(
    //     label: labelOrDefault(2, 'Trending'),
    //     isSelected: isSelected(2),
    //     onTap: () => onTabSelected?.call(2),
    //   ),
    // ];
    return [
      HeaderTextItem(
        label: labelOrDefault(0, 'For Me'),
        isSelected: tabsList.isEmpty ? true : isSelected(0),
        onTap: () => onTabSelected?.call(0),
      ),
      _wrapLiveShowcase(
        HeaderTextItem(
          label: 'Live',
          isSelected: selectedTabIndex == 6,
          onTap: () {
            onTabSelected?.call(6);
            SocialIntroShowcase.onLiveOpened();
          },
        ),
      ),
      HeaderTextItem(
        label: 'Friends',
        isSelected: selectedTabIndex == 4,
        onTap: () => onTabSelected?.call(4),
      ),
      HeaderTextItem(
        label: labelOrDefault(1, 'Explore'),
        isSelected: isSelected(1),
        onTap: () => onTabSelected?.call(1),
      ),
      HeaderTextItem(
        label: labelOrDefault(2, 'Trending'),
        isSelected: isSelected(2),
        onTap: () => onTabSelected?.call(2),
      ),
      HeaderIconItem(
        assetPath: _searchIconPath,
        width: 24,
        height: 24,
        onTap: () => context.push(AppRoutes.socialSearch),
      ),
    ];
  }

  Widget _wrapLiveShowcase(Widget child) {
    if (!enableIntroShowcase) return child;
    return SocialIntroTargetAnchor(
      anchorKey: SocialIntroShowcase.liveKey,
      child: child,
    );
  }
}

/// Header text item for dashboard tabs
class HeaderTextItem extends StatelessWidget {
  const HeaderTextItem({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final baseStyle = AppTypography.button.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2.sp,
      color: Colors.white,
    );

    Widget content = LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        if (maxW <= 0) {
          return SizedBox(height: 33.h);
        }

        // Full label, no ellipsis: scale down uniformly to fit cell (Figma-style).
        // final labelStyle = baseStyle.copyWith(fontSize: 16.sp);
        // final labelStyle = baseStyle.copyWith(fontSize: 13.sp);
        final labelStyle = TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w400,
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.55),
          letterSpacing: 0,
        );

        final tp = TextPainter(
          text: TextSpan(text: label, style: labelStyle),
          textDirection: Directionality.of(context),
          maxLines: 1,
          textScaler: textScaler,
        )..layout(maxWidth: double.infinity);
        final intrinsicW = tp.width;
        // final underlineW =
        //     isSelected ? math.min(intrinsicW, maxW) * 0.98 : 0.0;

        final underlineW = isSelected ? 46.w : 0.0;
        return SizedBox(
          height: 33.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: maxW,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.center,
                    style: labelStyle,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 4.h,
                width: underlineW,

                // decoration: BoxDecoration(
                //   borderRadius: BorderRadius.circular(2.r),
                //   gradient: isSelected
                //       ? const LinearGradient(
                //           colors: [
                //             Color(0xFF51A2FF),
                //             Color(0xFFAD46FF),
                //           ],
                //         )
                //       : null,
                // ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}

/// Header icon item for dashboard tabs
class HeaderIconItem extends StatelessWidget {
  const HeaderIconItem({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.onTap,
    this.isSelected = false,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final resolvedWidth = (35).w;
    final resolvedHeight = (35).w;
    // Constrain icon height to fit within container (41.h) minus spacing (4.h) and indicator (2.h)
    // Max available height: 41 - 4 - 2 = 35
    final maxIconHeight = 35.h;
    final constrainedHeight = resolvedHeight > maxIconHeight
        ? maxIconHeight
        : resolvedHeight;

    Widget content = SizedBox(
      height: 41.h, // Match container height
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              assetPath,
              width: resolvedWidth,
              height: constrainedHeight,
              color: Colors.white,
            ),
            SizedBox(height: 4.h),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2.h,
              width: resolvedWidth,
              // decoration: BoxDecoration(
              //   color: isSelected ? Colors.white : Colors.transparent,
              //   borderRadius: BorderRadius.circular(1.r),
              // ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2.r),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [
                          Color(0xFF51A2FF), // blue
                          Color(0xFFAD46FF), // purple
                        ],
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}

/// Services button for dashboard header
class ServicesButton extends StatelessWidget {
  const ServicesButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 41.h,
        width: 98.w,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFF6E6E6E), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.center,
              child: Text(
                label,
                style: AppTypography.button.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Positioned(
              top: 6.h,
              left: 8.w,
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: 6.h,
              right: 8.w,
              child: Container(
                width: 6.w,
                height: 6.w,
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
