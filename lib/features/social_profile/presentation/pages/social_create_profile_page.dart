import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Page for creating a new profile or page
/// Allows user to choose between Personal or Professional profile type
class SocialCreateProfilePage extends StatefulWidget {
  const SocialCreateProfilePage({super.key});

  @override
  State<SocialCreateProfilePage> createState() =>
      _SocialCreateProfilePageState();
}

class _SocialCreateProfilePageState extends State<SocialCreateProfilePage> {
  ProfileType _selectedType = ProfileType.personal;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialCreateProfileTitle') ?? 'Create';
    final question =
        localizations.translate('socialCreateProfileQuestion') ??
        'Which option is best for you?';
    final personalTitle =
        localizations.translate('socialCreateProfilePersonalTitle') ??
        'Personal';
    final personalSubtitle =
        localizations.translate('socialCreateProfilePersonalSubtitle') ??
        'Use another personal profile to explore Showtok.';
    final professionalTitle =
        localizations.translate('socialCreateProfileProfessionalTitle') ??
        'Professional';
    final professionalSubtitle =
        localizations.translate('socialCreateProfileProfessionalSubtitle') ??
        'Build a public presence of promote your brand or business.';
    final nextButtonLabel =
        localizations.translate('socialCreateProfileNext') ?? 'Next';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            _Header(title: title),
            SizedBox(height: 30.h),
            // Question
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  question,
                  style: AppTypography.h4.copyWith(
                    fontSize: 20.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            SizedBox(height: 26.h),
            // Profile type selection cards
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    // Personal option
                    _ProfileTypeCard(
                      profileType: ProfileType.personal,
                      title: personalTitle,
                      subtitle: personalSubtitle,
                      icon: Icons.person_add_rounded,
                      isSelected: _selectedType == ProfileType.personal,
                      onTap: () {
                        setState(() {
                          _selectedType = ProfileType.personal;
                        });
                      },
                    ),
                    SizedBox(height: 10.h),
                    // Professional option
                    _ProfileTypeCard(
                      profileType: ProfileType.professional,
                      title: professionalTitle,
                      subtitle: professionalSubtitle,
                      icon: Icons.business_center_rounded,
                      isSelected: _selectedType == ProfileType.professional,
                      onTap: () {
                        setState(() {
                          _selectedType = ProfileType.professional;
                        });
                      },
                    ),
                    const Spacer(),
                    // Next button
                    _GradientButton(
                      label: nextButtonLabel,
                      onTap: () {
                        if (_selectedType == ProfileType.personal) {
                          context.push(AppRoutes.socialPersonalProfileSetup);
                        } else {
                          context.push(
                            AppRoutes.socialProfessionalProfileSetup,
                          );
                        }
                      },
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

/// Profile type enum
enum ProfileType { personal, professional }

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
            style: AppTypography.h5.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Profile type selection card
class _ProfileTypeCard extends StatelessWidget {
  const _ProfileTypeCard({
    required this.profileType,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final ProfileType profileType;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 74.h,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Stack(
          children: [
            // Gradient border when selected
            if (isSelected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(1.w),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF353536),
                        borderRadius: BorderRadius.circular(17.r),
                      ),
                    ),
                  ),
                ),
              ),
            // Content
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 11.h, 10.w, 11.h),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.circular(80.r),
                    ),
                    child: Icon(icon, color: Colors.white, size: 20.w),
                  ),
                  SizedBox(width: 10.w),
                  // Title and subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: AppTypography.bodyLarge.copyWith(
                            fontSize: 15.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          subtitle,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 10.sp,
                            color: const Color(0xFFA4A4A4),
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.2,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  // Radio button indicator
                  _RadioIndicator(isSelected: isSelected),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Radio button indicator
class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14.w,
      height: 14.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? AppColors.dashboardPink
              : Colors.white.withValues(alpha: 0.5),
          width: 1.w,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.dashboardPink,
                ),
              ),
            )
          : null,
    );
  }
}

/// Gradient button widget
class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 350.w,
        height: 48.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ),
          borderRadius: BorderRadius.circular(14.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.bodyLarge.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
