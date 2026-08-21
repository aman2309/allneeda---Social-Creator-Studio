import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Page for personal profile completion
/// Shows important profile information and allows user to create profile
class SocialPersonalProfileCompletePage extends StatefulWidget {
  const SocialPersonalProfileCompletePage({super.key});

  @override
  State<SocialPersonalProfileCompletePage> createState() =>
      _SocialPersonalProfileCompletePageState();
}

class _SocialPersonalProfileCompletePageState
    extends State<SocialPersonalProfileCompletePage> {
  Future<void> _showLoadingDialog(BuildContext context) async {
    // Show loading dialog
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) => const _ProfileLoadingDialog(),
    );

    // Wait 6 seconds then navigate
    await Future.delayed(const Duration(seconds: 6));

    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop(); // Close dialog
      context.go('${AppRoutes.socialNavigation}?index=4');
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialPersonalProfileCompleteTitle') ??
        'Personal';
    final pageTitle =
        localizations.translate('socialPersonalProfileCompletePageTitle') ??
        'Important profile information';
    final info1Title =
        localizations.translate('socialPersonalProfileCompleteInfo1Title') ??
        'Control your settings';
    final info1Description =
        localizations.translate(
          'socialPersonalProfileCompleteInfo1Description',
        ) ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final info2Title =
        localizations.translate('socialPersonalProfileCompleteInfo2Title') ??
        'Be mindful of your activity';
    final info2Description =
        localizations.translate(
          'socialPersonalProfileCompleteInfo2Description',
        ) ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final info3Title =
        localizations.translate('socialPersonalProfileCompleteInfo3Title') ??
        'Accessing your profile';
    final info3Description =
        localizations.translate(
          'socialPersonalProfileCompleteInfo3Description',
        ) ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final info4Title =
        localizations.translate('socialPersonalProfileCompleteInfo4Title') ??
        'Hide your info is used';
    final info4Description =
        localizations.translate(
          'socialPersonalProfileCompleteInfo4Description',
        ) ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final createProfileButton =
        localizations.translate('socialPersonalProfileCompleteCreateProfile') ??
        'Create Profile';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header - fixed at top
            _Header(title: title),
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 30.h),
                    // Page title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        pageTitle,
                        style: AppTypography.h6.copyWith(
                          fontSize: 18.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 33.h),
                    // Information sections
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          _InfoCard(
                            icon: Icons.lock,
                            title: info1Title,
                            description: info1Description,
                          ),
                          SizedBox(height: 20.h),
                          _InfoCard(
                            icon: Icons.security,
                            title: info2Title,
                            description: info2Description,
                          ),
                          SizedBox(height: 20.h),
                          _InfoCard(
                            icon: Icons.person,
                            title: info3Title,
                            description: info3Description,
                          ),
                          SizedBox(height: 20.h),
                          _InfoCard(
                            icon: Icons.info,
                            title: info4Title,
                            description: info4Description,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 80.h),
                    // Progress indicators - both filled (showing completion)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 8.h,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.dashboardPink,
                                    AppColors.dashboardOrange,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Container(
                              height: 8.h,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.dashboardPink,
                                    AppColors.dashboardOrange,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Create Profile button
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: GestureDetector(
                        onTap: () {
                          _showLoadingDialog(context);
                        },
                        child: Container(
                          height: 48.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.dashboardPink,
                                AppColors.dashboardOrange,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            createProfileButton,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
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

/// Header widget with back button and title
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18.w,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            title,
            style: AppTypography.bodyLarge.copyWith(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Information card widget with icon, title, and description
class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon container
        Container(
          width: 28.w,
          height: 28.w,
          decoration: BoxDecoration(
            color: Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 28.w),
        ),
        SizedBox(width: 12.w),
        // Title and description
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: const Color(0xFFA4A4A4),
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Loading dialog for profile creation
class _ProfileLoadingDialog extends StatelessWidget {
  const _ProfileLoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Loading GIF
          Image.asset(
            'assets/gif/loading.gif',
            width: 250.w,
            height: 250.w,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
