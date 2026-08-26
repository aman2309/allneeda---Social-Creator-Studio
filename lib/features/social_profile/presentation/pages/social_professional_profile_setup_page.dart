import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/utils/professional_profile_wizard_state.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';

/// Page for setting up professional profile/page
/// Allows user to enter page name
class SocialProfessionalProfileSetupPage extends StatefulWidget {
  const SocialProfessionalProfileSetupPage({super.key});

  @override
  State<SocialProfessionalProfileSetupPage> createState() =>
      _SocialProfessionalProfileSetupPageState();
}

class _SocialProfessionalProfileSetupPageState
    extends State<SocialProfessionalProfileSetupPage> {
  final TextEditingController _nameController = TextEditingController();
  String? _nameError;

  @override
  void initState() {
    super.initState();
    ProfessionalProfileWizardState.instance.reset();
    _nameController.addListener(() {
      if (_nameError != null && _nameController.text.trim().isNotEmpty) {
        setState(() {
          _nameError = null;
        });
      }
    });
  }

  bool _validateForm() {
    var isValid = true;

    if (_nameController.text.trim().isEmpty) {
      setState(() {
        _nameError = 'Name is required';
      });
      isValid = false;
    } else if (_nameController.text.trim().length < 2) {
      setState(() {
        _nameError = 'Name must be at least 2 characters';
      });
      isValid = false;
    }

    return isValid;
  }

  void _onNext() {
    if (!_validateForm()) {
      return;
    }
    context.push(
      AppRoutes.socialProfessionalProfileCategory,
      extra: _nameController.text.trim(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _showProfileSelectionDialog(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) =>
          const _ProfileSelectionBottomSheet(defaultSelection: 'professional'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfessionalProfileSetupTitle') ??
        'Professional';
    final pageTitle =
        localizations.translate('socialProfessionalProfileSetupPageTitle') ??
        'Get started with a page';
    final description =
        localizations.translate('socialProfessionalProfileSetupDescription') ??
        'Use the name of your business, brand or organisations, or a name that helps explain your page.';
    final learnMore =
        localizations.translate('socialProfessionalProfileSetupLearnMore') ??
        'Learn more';
    final nameLabel =
        localizations.translate('socialProfessionalProfileSetupNameLabel') ??
        'Name';
    final nameHint =
        localizations.translate('socialProfessionalProfileSetupNameHint') ??
        'page name';
    final seeAllOptions =
        localizations.translate(
          'socialProfessionalProfileSetupSeeAllOptions',
        ) ??
        'See all options';
    final nextButtonLabel =
        localizations.translate('socialProfessionalProfileSetupNext') ?? 'Next';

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
                        style: AppTypography.h5.copyWith(
                          fontSize: 19.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Description with learn more link
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: RichText(
                        text: TextSpan(
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 11.5.sp,
                            color: const Color(0xFFA4A4A4),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            height: 1.4,
                          ),
                          children: [
                            TextSpan(text: description),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () {
                                  // TODO: Navigate to learn more page or show dialog
                                },
                                child: ShaderMask(
                                  shaderCallback: (bounds) =>
                                      const LinearGradient(
                                        colors: [
                                          AppColors.dashboardPink,
                                          AppColors.dashboardOrange,
                                        ],
                                      ).createShader(bounds),
                                  child: Text(
                                    ' $learnMore',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      color: Colors.white,
                                      decorationColor:
                                          AppColors.dashboardOrange,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    // Name input field
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nameLabel,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 16.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          AppTextField(
                            hintText: nameHint,
                            controller: _nameController,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: _nameError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            focusedBorderColor: _nameError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            textColor: const Color(0xFFA4A4A4),
                            height: 48.h,
                          ),
                          if (_nameError != null) ...[
                            SizedBox(height: 4.h),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _nameError!,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 10.sp,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom buttons - fixed at bottom
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 40.h),
              child: Row(
                children: [
                  // See all options button
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _showProfileSelectionDialog(context);
                      },
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.dashboardPink,
                            width: 1.w,
                          ),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        alignment: Alignment.center,
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ).createShader(bounds),
                          child: Text(
                            seeAllOptions,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  // Next button
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _onNext,
                        borderRadius: BorderRadius.circular(14.r),
                        child: Container(
                          height: 48.h,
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
                            nextButtonLabel,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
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
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for selecting profile type (Personal or Professional)
class _ProfileSelectionBottomSheet extends StatefulWidget {
  const _ProfileSelectionBottomSheet({this.defaultSelection = 'personal'});

  final String defaultSelection;

  @override
  State<_ProfileSelectionBottomSheet> createState() =>
      _ProfileSelectionBottomSheetState();
}

class _ProfileSelectionBottomSheetState
    extends State<_ProfileSelectionBottomSheet> {
  late String _selectedOption;

  @override
  void initState() {
    super.initState();
    _selectedOption = widget.defaultSelection;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfileSelectionDialogTitle') ??
        'Select an option to learn more';
    final personalTitle =
        localizations.translate('socialProfileSelectionPersonalTitle') ??
        'Create a personal profile';
    final personalDescription =
        localizations.translate('socialProfileSelectionPersonalDescription') ??
        'Start fresh with a new friends list.';
    final professionalTitle =
        localizations.translate('socialProfileSelectionProfessionalTitle') ??
        'Create a public page';
    final professionalDescription =
        localizations.translate(
          'socialProfileSelectionProfessionalDescription',
        ) ??
        'Start fresh and build a public presence.';
    final nextButtonLabel =
        localizations.translate('socialProfessionalProfileSetupNext') ?? 'Next';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Padding(
              padding: EdgeInsets.fromLTRB(135.w, 10.h, 135.w, 0),
              child: Container(
                height: 6.h,
                width: 120.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
            SizedBox(height: 17.h),
            // Title
            Text(
              title,
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(height: 23.h),
            // Options container
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Column(
                  children: [
                    // Personal profile option
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOption = 'personal';
                        });
                      },
                      child: Container(
                        height: 33.h,
                        padding: EdgeInsets.symmetric(horizontal: 0),
                        child: Row(
                          children: [
                            // Person icon
                            Container(
                              width: 24.w,
                              height: 24.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.dashboardPink.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              child: Icon(
                                Icons.person_outline,
                                size: 14.w,
                                color: AppColors.dashboardPink,
                              ),
                            ),
                            SizedBox(width: 14.w),
                            // Text content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    personalTitle,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    personalDescription,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 8.sp,
                                      color: const Color(0xFFA4A4A4),
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10.w),
                            // Radio button
                            Container(
                              width: 14.w,
                              height: 14.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedOption == 'personal'
                                      ? AppColors.dashboardPink
                                      : Colors.white.withValues(alpha: 0.3),
                                  width: 1.5.w,
                                ),
                                color: _selectedOption == 'personal'
                                    ? Colors.transparent
                                    : Colors.transparent,
                              ),
                              child: _selectedOption == 'personal'
                                  ? Container(
                                      margin: EdgeInsets.all(3.w),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.dashboardPink,
                                            AppColors.dashboardOrange,
                                          ],
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Divider
                    Container(height: 1.h, color: const Color(0xFF2A2A2A)),
                    SizedBox(height: 20.h),
                    // Professional profile option
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOption = 'professional';
                        });
                      },
                      child: Container(
                        height: 33.h,
                        padding: EdgeInsets.symmetric(horizontal: 0),
                        child: Row(
                          children: [
                            // Flag icon
                            Container(
                              width: 24.w,
                              height: 24.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.dashboardPink.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              child: Icon(
                                Icons.flag_outlined,
                                size: 14.w,
                                color: AppColors.dashboardPink,
                              ),
                            ),
                            SizedBox(width: 14.w),
                            // Text content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    professionalTitle,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    professionalDescription,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 8.sp,
                                      color: const Color(0xFFA4A4A4),
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10.w),
                            // Radio button
                            Container(
                              width: 14.w,
                              height: 14.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedOption == 'professional'
                                      ? AppColors.dashboardPink
                                      : Colors.white.withValues(alpha: 0.3),
                                  width: 1.5.w,
                                ),
                                color: _selectedOption == 'professional'
                                    ? Colors.transparent
                                    : Colors.transparent,
                              ),
                              child: _selectedOption == 'professional'
                                  ? Container(
                                      margin: EdgeInsets.all(3.w),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.dashboardPink,
                                            AppColors.dashboardOrange,
                                          ],
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 21.h),
            // Next button
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
                if (_selectedOption == 'personal') {
                  // Pop current route and push new one to replace it
                  context.pop();
                  context.push(AppRoutes.socialPersonalProfileSetup);
                }
                // If professional is selected, just close the dialog (user is already on professional page)
              },
              child: Container(
                width: 172.w,
                height: 51.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.dashboardPink,
                      AppColors.dashboardOrange,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  nextButtonLabel,
                  style: AppTypography.bodyLarge.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}
