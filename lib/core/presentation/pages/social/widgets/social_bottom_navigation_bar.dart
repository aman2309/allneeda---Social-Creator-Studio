import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/constants/app_assets.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:provider/provider.dart';

class SocialBottomNavigationBar extends StatelessWidget {
  const SocialBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onItemTap,
    required this.localizations,
    this.createButtonKey,
  });

  final int currentIndex;
  final ValueChanged<int> onItemTap;
  final AppLocalizations localizations;
  final Key? createButtonKey;

  /// Index of the Profile tab (shows the logged-in user's photo).
  static const int _profileIndex = 4;

  static List<SocialNavItemConfig> get _items => [
    SocialNavItemConfig(
      iconAsset: AppAssets.socialNavHomeOff,
      activeIconAsset: AppAssets.socialNavHomeOn,
      labelKey: 'dashboardNavHome',
    ),
    SocialNavItemConfig(
      iconAsset: AppAssets.socialNavInboxOff,
      activeIconAsset: AppAssets.socialNavInboxOn,
      labelKey: 'dashboardNavMessenger',
    ),
    SocialNavItemConfig(
      icon: Icons.add,
      isPrimary: true,
      labelKey: 'dashboardNavCreate',
    ),
    SocialNavItemConfig(
      iconAsset: AppAssets.socialNavServicesOff,
      activeIconAsset: AppAssets.socialNavServicesOn,
      labelKey: 'dashboardNavRoom',
    ),
    SocialNavItemConfig(
      iconAsset: AppAssets.socialNavProfile,
      activeIconAsset: AppAssets.socialNavProfile,
      labelKey: 'dashboardNavProfile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Logged-in user's photo path ('' when unavailable) for the Profile tab.
    final profilePhotoPath = context.watch<ProfileProvider>().profileImagePath;

    return Container(
      color: Colors.black,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 74.h,
          child: Row(
            children: List.generate(_items.length, (index) {
              final config = _items[index];

              return Expanded(
                child: Center(
                  child: SizedBox(
                    key: config.isPrimary ? createButtonKey : null,
                    child: _buildItem(index, profilePhotoPath),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index, String profilePhotoPath) {
    final config = _items[index];

    if (config.isPrimary) {
      return _SocialPrimaryAction(
        icon: config.icon ?? Icons.add,
        onTap: () => onItemTap(index),
      );
    }

    final isActive = index == currentIndex;

    final label =
        localizations.translate(config.labelKey ?? '') ?? config.labelKey ?? '';

    if (index == _profileIndex) {
      return _SocialProfileTab(
        label: label,
        isActive: isActive,
        photoPath: profilePhotoPath,
        fallbackIconAsset: AppAssets.socialNavProfile,
        onTap: () => onItemTap(index),
      );
    }

    // ON asset when the tab is active, OFF asset when inactive. These assets
    // carry their own colors, so no ColorFilter/ShaderMask is applied.
    return _SocialNavButton(
      iconAsset: isActive
          ? (config.activeIconAsset ?? config.iconAsset!)
          : config.iconAsset!,
      label: label,
      isActive: isActive,
      onTap: () => onItemTap(index),
    );
  }
}

class _SocialNavButton extends StatelessWidget {
  const _SocialNavButton({
    required this.iconAsset,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64.w,
        height: 64.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 30.w,
              height: 30.w,
              // Asset provides its own ON/OFF color — no tint applied.
              child: SvgPicture.asset(iconAsset, width: 32.w, height: 32.w),
            ),
            SizedBox(height: 5.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 14.sp,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? Colors.white : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profile tab: shows the logged-in user's circular photo when available,
/// otherwise the person asset. Active state adds a gradient ring.
class _SocialProfileTab extends StatelessWidget {
  const _SocialProfileTab({
    required this.label,
    required this.isActive,
    required this.photoPath,
    required this.fallbackIconAsset,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final String photoPath;
  final String fallbackIconAsset;
  final VoidCallback onTap;

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  Widget build(BuildContext context) {
    final fixedUrl = UrlUtil.fixDigitalOceanUrl(photoPath);
    final hasPhoto = fixedUrl.startsWith('http');

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64.w,
        height: 64.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 34.w,
              height: 34.w,
              child: Center(
                child: hasPhoto ? _buildPhoto(fixedUrl) : _buildFallbackIcon(),
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? Colors.white : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto(String url) {
    final avatar = ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: 30.w,
        height: 30.w,
        fit: BoxFit.cover,
      ),
    );

    if (isActive) {
      // Selected: gradient border ring around the photo.
      return Container(
        width: 34.w,
        height: 34.w,
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(gradient: _gradient, shape: BoxShape.circle),
        child: Center(child: avatar),
      );
    }

    // Unselected: plain white border ring.
    return Container(
      width: 34.w,
      height: 34.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.w),
      ),
      child: avatar,
    );
  }

  Widget _buildFallbackIcon() {
    // The person asset carries its own color — no tint applied.
    return SvgPicture.asset(fallbackIconAsset, width: 30.w, height: 30.w);
  }
}

class _SocialPrimaryAction extends StatelessWidget {
  const _SocialPrimaryAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
    begin: Alignment.topCenter,
    end: Alignment.centerRight,
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 54.w,
        height: 54.w,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: _gradient,
        ),
        padding: EdgeInsets.all(2.w),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: ShaderMask(
              shaderCallback: (bounds) {
                return _gradient.createShader(bounds);
              },
              blendMode: BlendMode.srcIn,
              child: Icon(icon, size: 32.w, color: Colors.white),
            ),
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
  }) : assert(
         iconAsset != null || icon != null,
         'Either iconAsset or icon must be provided',
       );

  final String? iconAsset;
  final String? activeIconAsset;
  final IconData? icon;
  final String? labelKey;
  final bool isPrimary;
}
