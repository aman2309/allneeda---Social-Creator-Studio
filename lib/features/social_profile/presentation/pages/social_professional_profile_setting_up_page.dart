import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/utils/professional_profile_wizard_state.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/features/social_profile/domain/entities/social_profile.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';

/// Page for finishing professional profile setup
/// Shows form fields for bio, contact, and location information
class SocialProfessionalProfileSettingUpPage extends StatefulWidget {
  const SocialProfessionalProfileSettingUpPage({super.key, this.pageName});

  final String? pageName;

  @override
  State<SocialProfessionalProfileSettingUpPage> createState() =>
      _SocialProfessionalProfileSettingUpPageState();
}

class _SocialProfessionalProfileSettingUpPageState
    extends State<SocialProfessionalProfileSettingUpPage> {
  static const int _kBioMaxLength = 300;

  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _postcodeController = TextEditingController();

  String? _websiteError;
  String? _emailError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    void clearWebsite() {
      if (!mounted || _websiteError == null) return;
      setState(() => _websiteError = null);
    }

    void clearEmail() {
      if (!mounted || _emailError == null) return;
      setState(() => _emailError = null);
    }

    void clearPhone() {
      if (!mounted || _phoneError == null) return;
      setState(() => _phoneError = null);
    }

    _websiteController.addListener(clearWebsite);
    _emailController.addListener(clearEmail);
    _phoneController.addListener(clearPhone);
  }

  @override
  void dispose() {
    _bioController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _postcodeController.dispose();
    super.dispose();
  }

  bool _validateContactFields() {
    final websiteErr = Validators.validateOptionalWebsite(
      _websiteController.text,
    );
    final emailErr = Validators.validateEmail(_emailController.text);
    final phoneErr = Validators.validateOptionalPhone(_phoneController.text);
    setState(() {
      _websiteError = websiteErr;
      _emailError = emailErr;
      _phoneError = phoneErr;
    });
    return websiteErr == null && emailErr == null && phoneErr == null;
  }

  void _onNext() {
    if (!_validateContactFields()) {
      return;
    }
    final pageName = widget.pageName ?? 'page';
    final entries = <ProfileInfoEntry>[];
    if (_bioController.text.trim().isNotEmpty) {
      entries.add(
        ProfileInfoEntry(
          title: 'About',
          description: _bioController.text.trim(),
          emoji: '👤',
        ),
      );
    }
    final contactParts = <String>[];
    if (_websiteController.text.trim().isNotEmpty) {
      contactParts.add(_websiteController.text.trim());
    }
    if (_emailController.text.trim().isNotEmpty) {
      contactParts.add(_emailController.text.trim());
    }
    if (_phoneController.text.trim().isNotEmpty) {
      contactParts.add(_phoneController.text.trim());
    }
    if (contactParts.isNotEmpty) {
      entries.add(
        ProfileInfoEntry(
          title: 'Contact',
          description: contactParts.join('\n'),
          emoji: '📞',
        ),
      );
    }
    final locationParts = <String>[];
    if (_addressController.text.trim().isNotEmpty) {
      locationParts.add(_addressController.text.trim());
    }
    if (_cityController.text.trim().isNotEmpty) {
      locationParts.add(_cityController.text.trim());
    }
    if (_postcodeController.text.trim().isNotEmpty) {
      locationParts.add(_postcodeController.text.trim());
    }
    if (locationParts.isNotEmpty) {
      entries.add(
        ProfileInfoEntry(
          title: 'Location',
          description: locationParts.join(', '),
          emoji: '📍',
        ),
      );
    }
    ProfessionalProfileWizardState.instance.profileInfo = entries;
    context.push(
      '${AppRoutes.socialProfessionalProfileCustomise}?pageName=${Uri.encodeComponent(pageName)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfessionalProfileCompleteTitle') ??
        'Professional';
    final pageTitle =
        localizations.translate('socialProfessionalProfileCompletePageTitle') ??
        'Finish setting up your page';
    final pageName = widget.pageName ?? 'your page';
    final descriptionText =
        localizations.translate(
          'socialProfessionalProfileCompleteDescription',
        ) ??
        "Success! You've created {{name}}. Now add more details to help people connect with you.";
    final description = descriptionText.replaceAll('{{name}}', pageName);
    final nextButtonLabel =
        localizations.translate('socialProfessionalProfileCompleteNext') ??
        'Next';

    // Section labels
    final generalLabel =
        localizations.translate('socialProfessionalProfileCompleteGeneral') ??
        'General';
    final bioLabel =
        localizations.translate('socialProfessionalProfileCompleteBio') ??
        'Bio';
    final bioHint =
        localizations.translate('socialProfessionalProfileCompleteBioHint') ??
        'Describe what your Page is about';
    final contactLabel =
        localizations.translate('socialProfessionalProfileCompleteContact') ??
        'Contact';
    final websiteLabel =
        localizations.translate('socialProfessionalProfileCompleteWebsite') ??
        'Website';
    final emailLabel =
        localizations.translate('socialProfessionalProfileCompleteEmail') ??
        'Email';
    final phoneLabel =
        localizations.translate('socialProfessionalProfileCompletePhone') ??
        'Phone number';
    final locationLabel =
        localizations.translate('socialProfessionalProfileCompleteLocation') ??
        'Location';
    final addressLabel =
        localizations.translate('socialProfessionalProfileCompleteAddress') ??
        'Address';
    final cityLabel =
        localizations.translate('socialProfessionalProfileCompleteCity') ??
        'City/town';
    final postcodeLabel =
        localizations.translate('socialProfessionalProfileCompletePostcode') ??
        'Postcode';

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
                    SizedBox(height: 30.h),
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
                          fontSize: 13.sp,
                          color: const Color(0xFFA4A4A4),
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                    // General Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            generalLabel,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 15.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          AppTextField(
                            controller: _bioController,
                            hintText: bioLabel,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: const Color(0xFF2A2A2A),
                            focusedBorderColor: const Color(0xFF2A2A2A),
                            textColor: Colors.white,
                            maxLines: 3,
                            maxLength: _kBioMaxLength,
                            height: 73.h,
                            onChanged: (_) => setState(() {}),
                          ),
                          SizedBox(height: 6.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${_bioController.text.characters.length}/$_kBioMaxLength',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 10.sp,
                                color:
                                    _bioController.text.characters.length >=
                                        _kBioMaxLength
                                    ? AppColors.dashboardOrange
                                    : const Color(0xFFA4A4A4),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            bioHint,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 10.sp,
                              color: const Color(0xFFA4A4A4),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 30.h),
                    // Contact Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contactLabel,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 15.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          AppTextField(
                            controller: _websiteController,
                            hintText: websiteLabel,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: _websiteError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            focusedBorderColor: _websiteError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            textColor: Colors.white,
                            height: 51.h,
                          ),
                          if (_websiteError != null) ...[
                            SizedBox(height: 4.h),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _websiteError!,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 10.sp,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: 8.h),
                          AppTextField(
                            controller: _emailController,
                            hintText: emailLabel,
                            keyboardType: TextInputType.emailAddress,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: _emailError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            focusedBorderColor: _emailError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            textColor: Colors.white,
                            height: 51.h,
                          ),
                          if (_emailError != null) ...[
                            SizedBox(height: 4.h),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _emailError!,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 10.sp,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: 8.h),
                          AppTextField(
                            controller: _phoneController,
                            hintText: phoneLabel,
                            keyboardType: TextInputType.phone,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: _phoneError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            focusedBorderColor: _phoneError != null
                                ? Colors.red
                                : const Color(0xFF2A2A2A),
                            textColor: Colors.white,
                            height: 51.h,
                          ),
                          if (_phoneError != null) ...[
                            SizedBox(height: 4.h),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _phoneError!,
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
                    SizedBox(height: 30.h),
                    // Location Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            locationLabel,
                            style: AppTypography.bodyLarge.copyWith(
                              fontSize: 15.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          AppTextField(
                            controller: _addressController,
                            hintText: addressLabel,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: const Color(0xFF2A2A2A),
                            focusedBorderColor: const Color(0xFF2A2A2A),
                            textColor: Colors.white,
                            height: 51.h,
                          ),
                          SizedBox(height: 8.h),
                          AppTextField(
                            controller: _cityController,
                            hintText: cityLabel,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: const Color(0xFF2A2A2A),
                            focusedBorderColor: const Color(0xFF2A2A2A),
                            textColor: Colors.white,
                            height: 51.h,
                          ),
                          SizedBox(height: 8.h),
                          AppTextField(
                            controller: _postcodeController,
                            hintText: postcodeLabel,
                            keyboardType: TextInputType.number,
                            fillColor: const Color(0xFF2A2A2A),
                            borderColor: const Color(0xFF2A2A2A),
                            focusedBorderColor: const Color(0xFF2A2A2A),
                            textColor: Colors.white,
                            height: 51.h,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
            // Next button - fixed at bottom
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 40.h),
              child: GestureDetector(
                onTap: _onNext,
                child: Container(
                  width: double.infinity,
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
              fontSize: 15.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
