import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../navigation/app_routes.dart';
import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import '../../../../localization/app_localizations.dart';

/// Studio Settings page - Ad settings, copyright check, inspiration, etc.
class StudioSettingsPage extends StatefulWidget {
  const StudioSettingsPage({super.key});

  @override
  State<StudioSettingsPage> createState() => _StudioSettingsPageState();
}

class _StudioSettingsPageState extends State<StudioSettingsPage> {
  bool _adSettingsEnabled = false;
  bool _videoCopyrightCheckEnabled = true;
  bool _creationInspirationEnabled = true;
  bool _announcementSettingsEnabled = true;
  bool _displayInCreatorSpotlightEnabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.cameraBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSettingToggle(
                      title:
                          l10n.translate('allneedaStudioSettingsAdTitle') ??
                          'Ad Settings',
                      description:
                          l10n.translate(
                            'allneedaStudioSettingsAdDescription',
                          ) ??
                          'With this settings on, you\'ll be able to allow advertisers to use your post in their ads. You can manage how advertisers can use your content under "..." > "Ad settings" on each of your posts.',
                      value: _adSettingsEnabled,
                      onChanged: (v) => setState(() => _adSettingsEnabled = v),
                    ),
                    SizedBox(height: 24.h),
                    _buildSettingToggle(
                      title:
                          l10n.translate(
                            'allneedaStudioSettingsCopyrightTitle',
                          ) ??
                          'Video sound copyright check',
                      description:
                          l10n.translate(
                            'allneedaStudioSettingsCopyrightDescription',
                          ) ??
                          'Your posts will be checked for copyright infringement. This can help prevent your posts from being muted.',
                      value: _videoCopyrightCheckEnabled,
                      onChanged: (v) =>
                          setState(() => _videoCopyrightCheckEnabled = v),
                    ),
                    SizedBox(height: 24.h),
                    _buildSettingToggle(
                      title:
                          l10n.translate(
                            'allneedaStudioSettingsInspirationTitle',
                          ) ??
                          'Creation Inspiration settings',
                      description:
                          l10n.translate(
                            'allneedaStudioSettingsInspirationDescription',
                          ) ??
                          'When this is turned on, your videos may appear in the Creation Inspiration section of Allneeda Studio.',
                      value: _creationInspirationEnabled,
                      onChanged: (v) =>
                          setState(() => _creationInspirationEnabled = v),
                    ),
                    SizedBox(height: 24.h),
                    _buildSettingToggle(
                      title:
                          l10n.translate(
                            'allneedaStudioSettingsAnnouncementsTitle',
                          ) ??
                          'Announcement settings',
                      description:
                          l10n.translate(
                            'allneedaStudioSettingsAnnouncementsDescription',
                          ) ??
                          'With this settings on, you\'ll see key announcements and updates within Allneeda Studio.',
                      value: _announcementSettingsEnabled,
                      onChanged: (v) =>
                          setState(() => _announcementSettingsEnabled = v),
                    ),
                    SizedBox(height: 32.h),
                    Text(
                      l10n.translate(
                            'allneedaStudioSettingsMonetizationSection',
                          ) ??
                          'Monetization',
                      style: AppTypography.h6.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _buildSettingRow(
                      title:
                          l10n.translate(
                            'allneedaStudioSettingsCurrencyTitle',
                          ) ??
                          'Currency',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.translate(
                                  'allneedaStudioSettingsCurrencyValueUsd',
                                ) ??
                                'USD',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondaryDark,
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          SvgPicture.asset(
                            'assets/icons/social/studio/chevron_right.svg',
                            width: 16.w,
                            height: 16.w,
                            colorFilter: const ColorFilter.mode(
                              AppColors.textSecondaryDark,
                              BlendMode.srcIn,
                            ),
                          ),
                        ],
                      ),
                      onTap: () => context.push(AppRoutes.studioCurrency),
                    ),
                    SizedBox(height: 24.h),
                    _buildSettingToggle(
                      title:
                          l10n.translate(
                            'allneedaStudioSettingsDisplaySpotlightTitle',
                          ) ??
                          'Display in creator spotlight',
                      description:
                          l10n.translate(
                            'allneedaStudioSettingsDisplaySpotlightDescription',
                          ) ??
                          'Allow Allneeda to feature you and the monetization programs you\'ve joined in the "Monetization" > "Creator spotlight" section.',
                      value: _displayInCreatorSpotlightEnabled,
                      onChanged: (v) =>
                          setState(() => _displayInCreatorSpotlightEnabled = v),
                    ),
                    SizedBox(height: 24.h),
                    _buildSettingRow(
                      title:
                          l10n.translate('allneedaStudioSettingsSubmit') ??
                          'Submit',
                      trailing: SvgPicture.asset(
                        'assets/icons/social/studio/chevron_right.svg',
                        width: 16.w,
                        height: 16.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.textSecondaryDark,
                          BlendMode.srcIn,
                        ),
                      ),
                      onTap: () {},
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
          Expanded(
            child: Text(
              AppLocalizations.of(
                    context,
                  )!.translate('allneedaStudioSettingsTitle') ??
                  'Settings',
              style: AppTypography.h5.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 48.w),
        ],
      ),
    );
  }

  Widget _buildSettingToggle({
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.h6.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Theme(
              data: Theme.of(context).copyWith(
                switchTheme: SwitchThemeData(
                  thumbColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.white;
                    }
                    return Colors.grey;
                  }),
                  trackColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppColors.dashboardPink;
                    }
                    return Colors.grey.withValues(alpha: 0.5);
                  }),
                ),
              ),
              child: Switch.adaptive(value: value, onChanged: onChanged),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          description,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondaryDark,
            fontSize: 13.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingRow({
    required String title,
    required Widget trailing,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Text(
            title,
            style: AppTypography.h6.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          trailing,
        ],
      ),
    );
  }
}
