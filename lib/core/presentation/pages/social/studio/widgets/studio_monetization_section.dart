import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../themes/app_colors.dart';
import '../../../../../themes/app_typography.dart';
import '../../../../../localization/app_localizations.dart';
import 'studio_section_card.dart';

/// Monetization section with Creator Marketplace, Rewards, and more.
/// Uses Figma assets only: creator_lock_solid, video_solid, subscription_youtube,
/// ai_music, gift_filled, shop_bold.
class StudioMonetizationSection extends StatelessWidget {
  const StudioMonetizationSection({super.key});

  static const List<_MonetizationIcon> _moreWaysIcons = [
    _MonetizationIcon(
      iconPath: 'assets/icons/social/studio/subscription_youtube.svg',
      label: 'Subscription',
    ),
    _MonetizationIcon(
      iconPath: 'assets/icons/social/studio/ai_music.svg',
      label: 'Work with Artists',
    ),
    _MonetizationIcon(
      iconPath: 'assets/icons/social/studio/gift_filled.svg',
      label: 'Video Gifts',
    ),
    _MonetizationIcon(
      iconPath: 'assets/icons/social/studio/shop_bold.svg',
      label: 'Allneeda Shop for Seller',
    ),
    _MonetizationIcon(
      iconPath: 'assets/icons/social/studio/shop_bold.svg',
      label: 'Allneeda Shop for Creator',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StudioSectionCard(
      title:
          l10n.translate('allneedaStudioSectionMonetization') ?? 'Monetization',
      onTap: () {
        // TODO: Navigate to monetization
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MonetizationCard(
                  iconPath: 'assets/icons/social/studio/creator_lock_solid.svg',
                  title: l10n
                          .translate(
                              'allneedaStudioMonetizationCardMarketplaceTitle') ??
                      'Creator Marketplace',
                  description: l10n.translate(
                          'allneedaStudioMonetizationCardMarketplaceDescription') ??
                      'Collaborate with brands on paid campaigns on t.',
                  onLearnMore: () {},
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _MonetizationCard(
                  iconPath: 'assets/icons/social/studio/video_solid.svg',
                  title: l10n
                          .translate(
                              'allneedaStudioMonetizationCardRewardsTitle') ??
                      'Creator Rewards Program',
                  description: l10n.translate(
                          'allneedaStudioMonetizationCardRewardsDescription') ??
                      'Create videos that are 1 minute or longer to get...',
                  onLearnMore: () {},
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 76.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _moreWaysIcons.length,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final item = _moreWaysIcons[index];
                return _MonetizationIconItem(
                  iconPath: item.iconPath,
                  label: item.label,
                );
              },
            ),
          ),
          SizedBox(height: 12.h),
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 40.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFDCDCDC),
                borderRadius: BorderRadius.circular(10.r),
              ),
              alignment: Alignment.center,
              child: Text(
                l10n.translate('allneedaStudioMonetizationCtaMoreWays') ??
                    'More ways to get paid',
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.black,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonetizationIcon {
  const _MonetizationIcon({
    required this.iconPath,
    required this.label,
  });

  final String iconPath;
  final String label;
}

class _MonetizationCard extends StatelessWidget {
  const _MonetizationCard({
    required this.iconPath,
    required this.title,
    required this.description,
    required this.onLearnMore,
  });

  final String iconPath;
  final String title;
  final String description;
  final VoidCallback onLearnMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.dashboardPink,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            iconPath,
            width: 24.w,
            height: 24.w,
            colorFilter: const ColorFilter.mode(
              Colors.white,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            title,
            style: AppTypography.h6.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12.sp,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2.h),
          Text(
            description,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 10.sp,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: onLearnMore,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(100.r),
                border: Border.all(color: AppColors.dashboardPink, width: 1),
              ),
              child: Text(
                l10n.translate('allneedaStudioMonetizationLearnMore') ??
                    'Learn more',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.dashboardPink,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonetizationIconItem extends StatelessWidget {
  const _MonetizationIconItem({
    required this.iconPath,
    required this.label,
  });

  final String iconPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56.w,
          height: 36.h,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white),
          ),
          alignment: Alignment.center,
          child: SvgPicture.asset(
            iconPath,
            width: 18.w,
            height: 18.w,
            colorFilter: const ColorFilter.mode(
              Colors.white,
              BlendMode.srcIn,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        SizedBox(
          width: 56.w,
          child: Text(
            _localizedLabel(l10n),
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondaryDark,
              fontSize: 9.sp,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _localizedLabel(AppLocalizations l10n) {
    switch (label) {
      case 'Subscription':
        return l10n
                .translate('allneedaStudioMonetizationIconSubscription') ??
            label;
      case 'Work with Artists':
        return l10n
                .translate('allneedaStudioMonetizationIconWorkWithArtists') ??
            label;
      case 'Video Gifts':
        return l10n
                .translate('allneedaStudioMonetizationIconVideoGifts') ??
            label;
      case 'Allneeda Shop for Seller':
        return l10n
                .translate('allneedaStudioMonetizationIconShopSeller') ??
            label;
      case 'Allneeda Shop for Creator':
        return l10n
                .translate('allneedaStudioMonetizationIconShopCreator') ??
            label;
      default:
        return label;
    }
  }
}

