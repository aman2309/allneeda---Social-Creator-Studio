import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../themes/app_colors.dart';
import '../../../../../themes/app_typography.dart';
import '../../../../../localization/app_localizations.dart';
import '../../../../../navigation/app_routes.dart';

/// Full-width gradient CTA button for "Start creating" at bottom of Allneeda Studio.
class StudioStartCreatingButton extends StatelessWidget {
  const StudioStartCreatingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.cameraBackground,
      ),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () {
            // Navigate to create/camera page to pick media first (skip empty post screen)
            context.push(AppRoutes.socialCreate);
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 14.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.dashboardPink,
                  AppColors.dashboardOrange,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(12.r),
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
                  AppLocalizations.of(context)!
                          .translate('allneedaStudioStartCreating') ??
                      'Start creating',
                  style: AppTypography.button.copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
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
