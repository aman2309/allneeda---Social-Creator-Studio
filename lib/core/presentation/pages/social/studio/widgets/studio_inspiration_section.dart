import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../../localization/app_localizations.dart';
import '../../../../../navigation/app_routes.dart';
import '../../../../../themes/app_colors.dart';
import '../../../../../themes/app_typography.dart';
import 'studio_section_card.dart';

/// Inspiration section with trending topics, posts, and creators.
class StudioInspirationSection extends StatefulWidget {
  const StudioInspirationSection({super.key});

  @override
  State<StudioInspirationSection> createState() =>
      _StudioInspirationSectionState();
}

class _StudioInspirationSectionState extends State<StudioInspirationSection> {
  int _selectedInspirationTab = 0;

  /// Figma assets: trending_topic_1-5.png. Fallback: bring_friends_profile_1-5.png
  static const List<_TrendingItem> _trendingItems = [
    _TrendingItem(
      rank: 1,
      title: 'Grammy Awards Winners Discussed',
      engagement: '928.4M',
      imagePath: 'assets/images/social/studio/trending_topic_1.png',
      fallbackPath: 'assets/images/social/bring_friends_profile_1.png',
    ),
    _TrendingItem(
      rank: 2,
      title: 'Best Dressed at Met Gala',
      engagement: '456.2M',
      imagePath: 'assets/images/social/studio/trending_topic_2.png',
      fallbackPath: 'assets/images/social/bring_friends_profile_2.png',
    ),
    _TrendingItem(
      rank: 3,
      title: 'Summer Fashion Trends 2025',
      engagement: '312.8M',
      imagePath: 'assets/images/social/studio/trending_topic_3.png',
      fallbackPath: 'assets/images/social/bring_friends_profile_3.png',
    ),
    _TrendingItem(
      rank: 4,
      title: 'Sustainable Fashion Brands',
      engagement: '198.5M',
      imagePath: 'assets/images/social/studio/trending_topic_4.png',
      fallbackPath: 'assets/images/social/bring_friends_profile_4.png',
    ),
    _TrendingItem(
      rank: 5,
      title: 'Street Style Inspiration',
      engagement: '125.3M',
      imagePath: 'assets/images/social/studio/trending_topic_5.png',
      fallbackPath: 'assets/images/social/bring_friends_profile_5.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StudioSectionCard(
      title:
          l10n.translate('allneedaStudioSectionInspiration') ?? 'Inspiration',
      onTap: () {
        // Navigate to dashboard (For You tab) within social shell so bottom nav is visible
        context.go('${AppRoutes.socialNavigation}?index=0&tab=0');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                SizedBox(width: 16.w),
                _InspirationTab(
                  label: l10n
                          .translate('allneedaStudioInspirationTabTopics') ??
                      'Trending topics',
                  isSelected: _selectedInspirationTab == 0,
                  onTap: () => setState(() => _selectedInspirationTab = 0),
                ),
                SizedBox(width: 10.w),
                _InspirationTab(
                  label:
                      l10n.translate('allneedaStudioInspirationTabPosts') ??
                          'Trending posts',
                  isSelected: _selectedInspirationTab == 1,
                  onTap: () => setState(() => _selectedInspirationTab = 1),
                ),
                SizedBox(width: 10.w),
                _InspirationTab(
                  label:
                      l10n.translate('allneedaStudioInspirationTabCreators') ??
                          'Trending creators',
                  isSelected: _selectedInspirationTab == 2,
                  onTap: () => setState(() => _selectedInspirationTab = 2),
                ),
                SizedBox(width: 16.w),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          ..._trendingItems.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: _TrendingItemRow(
                item: item,
                onTap: () {
                  // Navigate to dashboard (For You tab) within social shell so bottom nav is visible
                  context.go('${AppRoutes.socialNavigation}?index=0&tab=0');
                },
              ),
            ),
          ),
          SizedBox(height: 12.h),
          GestureDetector(
            onTap: () {
              // Navigate to dashboard (For You tab) within social shell so bottom nav is visible
              context.go('${AppRoutes.socialNavigation}?index=0&tab=0');
            },
            child: Container(
              height: 40.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFDCDCDC),
                borderRadius: BorderRadius.circular(10.r),
              ),
              alignment: Alignment.center,
              child: Text(
                l10n.translate('allneedaStudioInspirationCtaMore') ??
                    'Get more inspiration',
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

class _InspirationTab extends StatelessWidget {
  const _InspirationTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.dashboardPink
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: Colors.white,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }
}

class _TrendingItem {
  const _TrendingItem({
    required this.rank,
    required this.title,
    required this.engagement,
    required this.imagePath,
    required this.fallbackPath,
  });

  final int rank;
  final String title;
  final String engagement;
  final String imagePath;
  final String fallbackPath;
}

class _TrendingItemRow extends StatelessWidget {
  const _TrendingItemRow({
    required this.item,
    required this.onTap,
  });

  final _TrendingItem item;
  final VoidCallback onTap;

  Color _getRankColor() {
    switch (item.rank) {
      case 1:
        return const Color(0xFFD4AF37); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppColors.surfaceDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              color: _getRankColor(),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${item.rank}',
              style: AppTypography.labelSmall.copyWith(
                color: item.rank <= 3 ? Colors.black : Colors.white,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 13.sp,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/social/studio/fire_popularity.svg',
                      width: 14.w,
                      height: 14.w,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      item.engagement,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondaryDark,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 48.w,
            height: 48.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.asset(
                item.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                  item.fallbackPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      color: AppColors.borderDark,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.image_outlined,
                      color: AppColors.textSecondaryDark,
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

