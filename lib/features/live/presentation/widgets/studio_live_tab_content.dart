import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_routes.dart';

/// Live tab content: AS hero, Ready for LIVE, LIVE Academy, Suggested creators.
class StudioLiveTabContent extends StatelessWidget {
  const StudioLiveTabContent({super.key});

  static const List<String> _suggestedCreatorImages = [
    'assets/images/social/studio/live_creator_1.png',
    'assets/images/social/studio/live_creator_2.png',
    'assets/images/social/studio/live_creator_3.png',
    'assets/images/social/studio/live_creator_4.png',
    'assets/images/social/studio/live_creator_5.png',
    'assets/images/social/studio/live_creator_6.png',
  ];

  static const List<String> _fallbackCreatorImages = [
    'assets/images/social/bring_friends_profile_1.webp',
    'assets/images/social/bring_friends_profile_2.webp',
    'assets/images/social/bring_friends_profile_3.webp',
    'assets/images/social/bring_friends_profile_4.webp',
    'assets/images/social/bring_friends_profile_5.webp',
    'assets/images/social/bring_friends_profile_6.webp',
  ];

  static const List<String> _asHeroImages = [
    'assets/images/social/studio/live_as_letter_a.webp',
    'assets/images/social/studio/live_as_letter_s.webp',
  ];

  static const List<String> _asHeroFallbacks = [
    'assets/images/social/bring_friends_profile_1.webp',
    'assets/images/social/bring_friends_profile_2.webp',
  ];

  @override
  Widget build(BuildContext context) {
    AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 16.h,
        bottom: 100.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildASHero(context),
          SizedBox(height: 24.h),
          _buildReadyForLive(context),
          SizedBox(height: 24.h),
          _buildLiveAcademy(context),
          SizedBox(height: 24.h),
          _buildSuggestedCreators(context),
        ],
      ),
    );
  }

  Widget _buildASHero(BuildContext context) {
    return SizedBox(
      height: 200.h,
      child: Row(
        children: [
          Expanded(
            child: _buildASHeroLetter(
              context,
              'A',
              _asHeroImages[0],
              _asHeroFallbacks[0],
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _buildASHeroLetter(
              context,
              'S',
              _asHeroImages[1],
              _asHeroFallbacks[1],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildASHeroLetter(
    BuildContext context,
    String letter,
    String imagePath,
    String fallbackPath,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            imagePath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Image.asset(
              fallbackPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.surfaceDark,
                child: Center(
                  child: Text(
                    letter,
                    style: AppTypography.h1.copyWith(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 64.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadyForLive(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(
                  context,
                )!.translate('allneedaStudioLiveReadyTitle') ??
                'Ready for LIVE?',
            style: AppTypography.h6.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(
                  context,
                )!.translate('allneedaStudioLiveReadyBody') ??
                'Lorem Ipsum is simply dummy text',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondaryDark,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 16.h),
          _buildCheckItem(
            AppLocalizations.of(
                  context,
                )!.translate('allneedaStudioLiveReadyBullet') ??
                'Lorem Ipsum is simply dummy text',
          ),
          SizedBox(height: 8.h),
          _buildCheckItem(
            AppLocalizations.of(
                  context,
                )!.translate('allneedaStudioLiveReadyBullet') ??
                'Lorem Ipsum is simply dummy text',
          ),
          SizedBox(height: 8.h),
          _buildCheckItem(
            AppLocalizations.of(
                  context,
                )!.translate('allneedaStudioLiveReadyBullet') ??
                'Lorem Ipsum is simply dummy text',
          ),
          SizedBox(height: 8.h),
          _buildCheckItem(
            AppLocalizations.of(
                  context,
                )!.translate('allneedaStudioLiveReadyBullet') ??
                'Lorem Ipsum is simply dummy text',
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 18.w,
          height: 18.w,
          decoration: BoxDecoration(
            color: Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderDark, width: 1.2.w),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 8.w,
            height: 8.w,
            decoration: const BoxDecoration(
              color: AppColors.dashboardPink,
              shape: BoxShape.circle,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondaryDark,
              fontSize: 13.sp,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLiveAcademy(BuildContext context) {
    return StudioSectionCard(
      title:
          AppLocalizations.of(
            context,
          )!.translate('allneedaStudioLiveSectionLiveAcademy') ??
          'LIVE Academy',
      onTap: () => context.go('${AppRoutes.socialNavigation}?index=0&tab=6'),
      child: SizedBox(
        height: 160.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          separatorBuilder: (_, __) => SizedBox(width: 12.w),
          itemBuilder: (context, index) {
            const titles = [
              'Film & TV Content',
              'Creator Spotlight',
              'Monetization on Allneeda',
            ];
            const images = [
              'assets/images/social/studio/creator_academy_film_tv.webp',
              'assets/images/social/studio/creator_academy_creator_spotlight.webp',
              'assets/images/social/studio/creator_academy_monetization.webp',
            ];
            return _LiveAcademyCard(
              title: titles[index],
              imagePath: images[index],
              lessonCount: 6,
            );
          },
        ),
      ),
    );
  }

  Widget _buildSuggestedCreators(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(
                context,
              )!.translate('allneedaStudioLiveSectionSuggestedCreators') ??
              'Suggested creators',
          style: AppTypography.h6.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 0.85,
          ),
          itemCount: 6,
          itemBuilder: (context, index) {
            return _SuggestedCreatorCard(
              imagePath: _suggestedCreatorImages[index],
              fallbackPath: _fallbackCreatorImages[index],
              viewerCount: '${index + 3}',
            );
          },
        ),
      ],
    );
  }
}

/// Reusable dark card container for Allneeda Studio sections.
class StudioSectionCard extends StatelessWidget {
  const StudioSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.onTap,
  });

  final String title;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: AppTypography.h6.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 12.sp,
                  ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }
}

class _LiveAcademyCard extends StatelessWidget {
  const _LiveAcademyCard({
    required this.title,
    required this.imagePath,
    required this.lessonCount,
  });

  final String title;
  final String imagePath;
  final int lessonCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.borderDark,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/studio/video_solid.svg',
                          width: 32.w,
                          height: 32.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textSecondaryDark,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6.h,
                    right: 6.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/social/studio/video_badge.svg',
                            width: 16.w,
                            height: 16.w,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '$lessonCount',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            title,
            style: AppTypography.labelMedium.copyWith(
              color: Colors.white,
              fontSize: 14.sp,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SuggestedCreatorCard extends StatelessWidget {
  const _SuggestedCreatorCard({
    required this.imagePath,
    required this.fallbackPath,
    required this.viewerCount,
  });

  final String imagePath;
  final String fallbackPath;
  final String viewerCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('${AppRoutes.socialNavigation}?index=0&tab=6'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Image.asset(
                fallbackPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.surfaceDark,
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/studio/user_check.svg',
                      width: 32.w,
                      height: 32.w,
                      colorFilter: const ColorFilter.mode(
                        AppColors.textSecondaryDark,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8.h,
              left: 8.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.dashboardPink,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  AppLocalizations.of(
                        context,
                      )!.translate('allneedaStudioLiveBadgeLive') ??
                      'Live',
                  style: AppTypography.caption.copyWith(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8.h,
              right: 8.w,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/social/studio/user_check.svg',
                    width: 14.w,
                    height: 14.w,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    viewerCount,
                    style: AppTypography.caption.copyWith(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
                child: Text(
                  AppLocalizations.of(
                        context,
                      )!.translate('allneedaStudioLiveSuggestedDescription') ??
                      'Lorem Ipsum is simply dummy text',
                  style: AppTypography.caption.copyWith(
                    color: Colors.white,
                    fontSize: 11.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Start Live CTA button for Live tab.
class StudioStartLiveButton extends StatelessWidget {
  const StudioStartLiveButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16.w,
        16.h,
        16.w,
        16.h + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(color: AppColors.cameraBackground),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          // Navigate to create/camera screen for Start Live
          onTap: () => context.push(AppRoutes.socialCreate),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 14.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(14.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.dashboardPink.withValues(alpha: 0.3),
                  blurRadius: 12.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/social/studio/video_solid.svg',
                  width: 22.w,
                  height: 22.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  AppLocalizations.of(
                        context,
                      )!.translate('allneedaStudioStartLive') ??
                      'Start Live',
                  style: AppTypography.button.copyWith(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
