import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/social_intro_overlay.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class SocialBottomNavigationBar extends StatelessWidget {
  const SocialBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onItemTap,
    required this.localizations,
    this.enableIntroShowcase = false,
  });

  final int currentIndex;
  final ValueChanged<int> onItemTap;
  final AppLocalizations localizations;

  /// When true, wraps Services with the first-time [Showcase] target.
  final bool enableIntroShowcase;

  static List<SocialNavItemConfig> get _items => [
    SocialNavItemConfig(
      iconAsset: 'assets/icons/social/home.svg',
      activeIconAsset: 'assets/icons/social/home.svg',
      labelKey: 'dashboardNavHome',
    ),
    SocialNavItemConfig(
      iconAsset: 'assets/icons/social/message.svg',
      activeIconAsset: 'assets/icons/social/message.svg',
      labelKey: 'dashboardNavMessenger',
    ),
    SocialNavItemConfig(
      icon: Icons.add,
      isPrimary: true,
      labelKey: 'dashboardNavCreate',
      iconSize: 40.w,
    ),
    SocialNavItemConfig(
      iconAsset: 'assets/icons/social/room.svg',
      activeIconAsset: 'assets/icons/social/room.svg',
      labelKey: 'dashboardNavRoom',
    ),
    SocialNavItemConfig(
      iconAsset: 'assets/icons/social/profile.svg',
      activeIconAsset: 'assets/icons/social/profile.svg',
      labelKey: 'dashboardNavProfile',
    ),
  ];

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65.h,
      decoration: BoxDecoration(
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                _items.length,
                (index) => SizedBox(
                  width: 60.w,
                  child: Center(child: _buildItem(index)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(int index) {
    final config = _items[index];

    Widget item;
    if (config.isPrimary) {
      item = _SocialPrimaryAction(
        icon: config.icon ?? Icons.add,
        onTap: () => onItemTap(index),
        iconSize: (config.iconSize ?? 26.0).w,
      );
    } else {
      final isActive = index == currentIndex;
      final label =
          localizations.translate(config.labelKey ?? '') ??
          config.labelKey ??
          '';

      item = _SocialNavButton(
        iconAsset: isActive
            ? (config.activeIconAsset ?? config.iconAsset!)
            : config.iconAsset!,
        label: label,
        isActive: isActive,
        onTap: () => onItemTap(index),
        gradient: _gradient,
      );
    }

    if (!enableIntroShowcase) return item;

    // 3 = Services
    if (index == 3) {
      return SocialIntroTargetAnchor(
        anchorKey: SocialIntroShowcase.servicesKey,
        child: item,
      );
    }

    return item;
  }
}

class _SocialNavButton extends StatelessWidget {
  const _SocialNavButton({
    required this.iconAsset,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.gradient,
  });

  final String iconAsset;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final LinearGradient gradient;

  @override
  Widget build(BuildContext context) {
    final iconWidget = SvgPicture.asset(
      iconAsset,
      width: 24.w,
      height: 24.w,
      colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: isActive
                  ? ShaderMask(
                      shaderCallback: (bounds) => gradient.createShader(bounds),
                      blendMode: BlendMode.srcIn,
                      child: iconWidget,
                    )
                  : SvgPicture.asset(
                      iconAsset,
                      width: 22.w,
                      height: 22.w,
                      colorFilter: ColorFilter.mode(
                        Colors.grey[500]!,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
          ),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialPrimaryAction extends StatelessWidget {
  const _SocialPrimaryAction({
    required this.icon,
    required this.onTap,
    required this.iconSize,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double iconSize;
  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: const BoxDecoration(
          gradient: _gradient,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            width: 48.w,
            height: 48.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: iconSize, color: Colors.black),
          ),
        ),
      ),
    );
  }
}

class SocialNavItemConfig {
  const SocialNavItemConfig({
    this.iconAsset,
    this.activeIconAsset,
    this.icon,
    this.labelKey,
    this.isPrimary = false,
    this.iconSize,
  }) : assert(
         iconAsset != null || icon != null,
         'Either iconAsset or icon must be provided',
       );

  final String? iconAsset;
  final String? activeIconAsset;
  final IconData? icon;
  final String? labelKey;
  final bool isPrimary;
  final double? iconSize;
}
