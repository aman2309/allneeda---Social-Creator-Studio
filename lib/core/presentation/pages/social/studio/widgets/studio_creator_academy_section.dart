import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../themes/app_colors.dart';
import '../../../../../themes/app_typography.dart';
import '../../../../../localization/app_localizations.dart';
import 'studio_section_card.dart';

/// Creator Academy section with horizontal scrollable course cards.
/// Uses Figma images only: creator_academy_film_tv, creator_academy_creator_spotlight,
/// creator_academy_monetization. video_badge.svg for lesson count.
class StudioCreatorAcademySection extends StatelessWidget {
  const StudioCreatorAcademySection({super.key});

  static const List<_CourseItem> _courses = [
    _CourseItem(
      title: 'Film & TV Content',
      lessonCount: 6,
      imagePath: 'assets/images/social/studio/creator_academy_film_tv.webp',
    ),
    _CourseItem(
      title: 'Creator Spotlight',
      lessonCount: 6,
      imagePath:
          'assets/images/social/studio/creator_academy_creator_spotlight.webp',
    ),
    _CourseItem(
      title: 'Monetization on Allneeda',
      lessonCount: 6,
      imagePath:
          'assets/images/social/studio/creator_academy_monetization.webp',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StudioSectionCard(
      title:
          l10n.translate('allneedaStudioSectionCreatorAcademy') ??
          'Creator Academy',
      onTap: () {
        // TODO: Navigate to Creator Academy
      },
      child: SizedBox(
        height: 160.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _courses.length,
          separatorBuilder: (_, __) => SizedBox(width: 12.w),
          itemBuilder: (context, index) {
            return _CourseCard(item: _courses[index]);
          },
        ),
      ),
    );
  }
}

class _CourseItem {
  const _CourseItem({
    required this.title,
    required this.lessonCount,
    required this.imagePath,
  });

  final String title;
  final int lessonCount;
  final String imagePath;
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.item});

  final _CourseItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: 140.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    item.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.borderDark,
                      child: Icon(
                        Icons.movie_outlined,
                        color: AppColors.textSecondaryDark,
                        size: 40.sp,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/social/studio/video_badge.svg',
                            width: 14.w,
                            height: 14.w,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${item.lessonCount}',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/studio/video_solid.svg',
                      width: 40.w,
                      height: 40.w,
                      colorFilter: ColorFilter.mode(
                        Colors.white.withValues(alpha: 0.9),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            _localizedTitle(l10n),
            style: AppTypography.labelMedium.copyWith(
              color: Colors.white,
              fontSize: 12.sp,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _localizedTitle(AppLocalizations l10n) {
    switch (item.title) {
      case 'Film & TV Content':
        return l10n.translate('allneedaStudioCourseFilmTv') ?? item.title;
      case 'Creator Spotlight':
        return l10n.translate('allneedaStudioCourseSpotlight') ?? item.title;
      case 'Monetization on Allneeda':
        return l10n.translate('allneedaStudioCourseMonetization') ?? item.title;
      default:
        return item.title;
    }
  }
}
