import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../localization/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import 'widgets/studio_analytics_section.dart';
import 'widgets/studio_creator_academy_section.dart';
import 'widgets/studio_inspiration_section.dart';
import '../../../../../features/live/presentation/widgets/studio_live_tab_content.dart';
import 'widgets/studio_monetization_section.dart';
import 'widgets/studio_more_tools_section.dart';
import 'widgets/studio_start_creating_button.dart';

/// Allneeda Studio screen - Creator hub for analytics, inspiration,
/// monetization, tools, and Creator Academy.
class AllneedaStudioPage extends StatefulWidget {
  const AllneedaStudioPage({super.key});

  @override
  State<AllneedaStudioPage> createState() => _AllneedaStudioPageState();
}

class _AllneedaStudioPageState extends State<AllneedaStudioPage> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cameraBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildAppBar(context),
            _buildTabBar(),
            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildPostsTabContent()
                  : const StudioLiveTabContent(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _selectedTabIndex == 0
          ? const StudioStartCreatingButton()
          : const StudioStartLiveButton(),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(1000.r),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/social/studio/back_arrow.svg',
                  width: 20.w,
                  height: 20.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.black,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            AppLocalizations.of(context)!.translate('allneedaStudioTitle') ??
                'Allneeda Studio',
            style: AppTypography.h5.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => context.push(AppRoutes.studioSettings),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: SvgPicture.asset(
                'assets/icons/social/studio/settings_gear.svg',
                width: 24.w,
                height: 24.w,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsTabContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 16.h,
        bottom: 140.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StudioAnalyticsSection(),
          SizedBox(height: 12.h),
          const StudioInspirationSection(),
          SizedBox(height: 12.h),
          const StudioMonetizationSection(),
          SizedBox(height: 12.h),
          const StudioMoreToolsSection(),
          SizedBox(height: 12.h),
          const StudioCreatorAcademySection(),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final postsLabel =
        AppLocalizations.of(context)!.translate('allneedaStudioTabPosts') ??
        'Posts';
    final liveLabel =
        AppLocalizations.of(context)!.translate('allneedaStudioTabLive') ??
        'LIVE';

    final isPostsSelected = _selectedTabIndex == 0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.w),
      child: SizedBox(
        height: 50.h,
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedTabIndex = 0),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      postsLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        color: isPostsSelected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.5),
                        fontWeight: isPostsSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      height: 1.5.h,
                      width: double.infinity,
                      color: isPostsSelected
                          ? Colors.white
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedTabIndex = 1),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      liveLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        color: isPostsSelected
                            ? Colors.white.withValues(alpha: 0.5)
                            : Colors.white,
                        fontWeight: isPostsSelected
                            ? FontWeight.w500
                            : FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      height: 1.5.h,
                      width: double.infinity,
                      color: isPostsSelected
                          ? Colors.transparent
                          : Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
