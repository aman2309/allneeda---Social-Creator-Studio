import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/utils/professional_profile_wizard_state.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/social_profile/domain/usecases/create_social_profile.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// Page for notification settings for professional profile
class SocialProfessionalProfileNotificationsPage extends StatefulWidget {
  const SocialProfessionalProfileNotificationsPage({super.key});

  @override
  State<SocialProfessionalProfileNotificationsPage> createState() =>
      _SocialProfessionalProfileNotificationsPageState();
}

class _SocialProfessionalProfileNotificationsPageState
    extends State<SocialProfessionalProfileNotificationsPage> {
  bool _pageNotificationsEnabled = true;
  bool _marketingEmailsEnabled = false;
  bool _isSubmitting = false;

  Future<void> _createProfessionalProfile(BuildContext context) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) => const _ProfileLoadingDialog(),
    );

    final wizard = ProfessionalProfileWizardState.instance;
    final pageName = wizard.pageName?.trim().isNotEmpty == true
        ? wizard.pageName!.trim()
        : 'Professional Page';
    final savedImageUrl = wizard.profileImageUrl ?? '';

    final userIdString = await TokenStorage.getUserId();
    final userId = int.tryParse(userIdString ?? '');

    if (userId == null) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        setState(() => _isSubmitting = false);
      }
      return;
    }

    final create = sl<CreateSocialProfile>();
    final result = await create(
      CreateSocialProfileParams(
        userId: userId,
        pageType: 'Professional',
        name: pageName,
        profileImage: wizard.profileImageUrl,
        status: true,
        profileInfo: wizard.profileInfo,
        categoryId: wizard.categoryId,
        pageCoverImage: wizard.pageCoverImageUrl,
        inviteFriendsIds: wizard.inviteFriendsIds,
        pageNotification: _pageNotificationsEnabled,
        marketingPromotionalEmails: _marketingEmailsEnabled,
      ),
    );

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    setState(() => _isSubmitting = false);

    final response = result.fold((_) => null, (r) => r);
    if (response == null || !response.success) {
      return;
    }

    wizard.reset();
    if (!context.mounted) return;
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    await profileProvider.loadProfilePages();

    int? newPageId;
    final data = response.data;
    if (data != null) {
      final raw = data['ProfilePage_id'] ?? data['profilePage_id'];
      if (raw is int) {
        newPageId = raw;
      } else if (raw is num) {
        newPageId = raw.toInt();
      }
    }

    if (!context.mounted) return;
    await profileProvider.setSelectedProfile(
      name: pageName,
      imagePath: savedImageUrl,
      profilePageId: newPageId,
    );

    if (!context.mounted) return;
    context.go('${AppRoutes.socialNavigation}?index=4');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate(
          'socialProfessionalProfileNotificationsTitle',
        ) ??
        'Professional';
    final pageTitle =
        localizations.translate(
          'socialProfessionalProfileNotificationsPageTitle',
        ) ??
        'Stay informed about your page';
    final description =
        localizations.translate(
          'socialProfessionalProfileNotificationsDescription',
        ) ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final pageNotificationsTitle =
        localizations.translate(
          'socialProfessionalProfileNotificationsPageNotificationsTitle',
        ) ??
        'Page notifications on your profile';
    final pageNotificationsDescription =
        localizations.translate(
          'socialProfessionalProfileNotificationsPageNotificationsDescription',
        ) ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final marketingEmailsTitle =
        localizations.translate(
          'socialProfessionalProfileNotificationsMarketingEmailsTitle',
        ) ??
        'Marketing and promotional emails about your page';
    final marketingEmailsDescription =
        localizations.translate(
          'socialProfessionalProfileNotificationsMarketingEmailsDescription',
        ) ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final createButtonLabel =
        localizations.translate(
          'socialProfessionalProfileNotificationsCreate',
        ) ??
        'Create';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            _Header(title: title),
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 15.h),
                    // Page title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        pageTitle,
                        style: AppTypography.h5.copyWith(
                          fontSize: 20.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    // Description
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        description,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.sp,
                          color: const Color(0xFFA4A4A4),
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Page notifications setting
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: _NotificationSetting(
                        title: pageNotificationsTitle,
                        description: pageNotificationsDescription,
                        isEnabled: _pageNotificationsEnabled,
                        onChanged: (value) {
                          setState(() {
                            _pageNotificationsEnabled = value;
                          });
                        },
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Marketing emails setting
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: _NotificationSetting(
                        title: marketingEmailsTitle,
                        description: marketingEmailsDescription,
                        isEnabled: _marketingEmailsEnabled,
                        onChanged: (value) {
                          setState(() {
                            _marketingEmailsEnabled = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Create button - fixed at bottom
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 40.h),
              child: GestureDetector(
                onTap: _isSubmitting
                    ? null
                    : () => _createProfessionalProfile(context),
                child: Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: _isSubmitting
                        ? null
                        : const LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ),
                    color: _isSubmitting
                        ? Colors.grey.withValues(alpha: 0.5)
                        : null,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    createButtonLabel,
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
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
              fontSize: 17.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Notification setting widget with toggle
class _NotificationSetting extends StatelessWidget {
  const _NotificationSetting({
    required this.title,
    required this.description,
    required this.isEnabled,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title and description
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 9.sp,
                  color: Colors.white.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        // Toggle switch
        _CustomToggle(isEnabled: isEnabled, onChanged: onChanged),
      ],
    );
  }
}

/// Custom toggle switch widget matching the design
class _CustomToggle extends StatelessWidget {
  const _CustomToggle({required this.isEnabled, required this.onChanged});

  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isEnabled),
      child: Container(
        width: 60.w,
        height: 30.h,
        decoration: BoxDecoration(
          color: isEnabled ? const Color(0xFF00B545) : const Color(0xFF4F4F4F),
          borderRadius: BorderRadius.circular(60.r),
        ),
        child: Stack(
          children: [
            // White circle (knob)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: isEnabled ? 32.w : 2.w,
              top: 1.h,
              child: Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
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
