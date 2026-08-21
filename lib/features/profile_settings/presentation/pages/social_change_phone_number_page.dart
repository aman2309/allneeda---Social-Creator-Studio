import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/country_selection_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/email_verification_bottom_sheet.dart';

/// Change phone number page for social messaging
class SocialChangePhoneNumberPage extends StatefulWidget {
  const SocialChangePhoneNumberPage({super.key, this.email});

  final String? email;

  @override
  State<SocialChangePhoneNumberPage> createState() =>
      _SocialChangePhoneNumberPageState();
}

class _SocialChangePhoneNumberPageState
    extends State<SocialChangePhoneNumberPage> {
  final TextEditingController _currentPhoneController = TextEditingController();
  final TextEditingController _newPhoneController = TextEditingController();

  String _currentCountryCode = '+1';
  String _currentCountry = 'United States';
  String _currentFlagAsset = 'assets/icons/flag_us.svg';

  String _newCountryCode = '+1';
  String _newCountry = 'United States';
  String _newFlagAsset = 'assets/icons/flag_us.svg';

  @override
  void dispose() {
    _currentPhoneController.dispose();
    _newPhoneController.dispose();
    super.dispose();
  }

  Future<void> _showCountrySelector({required bool isCurrent}) async {
    final selectedCode = isCurrent ? _currentCountryCode : _newCountryCode;
    final country = await CountrySelectionBottomSheet.show(
      context,
      selectedCountryCode: selectedCode,
    );

    if (country != null && mounted) {
      setState(() {
        if (isCurrent) {
          _currentCountryCode = country.code;
          _currentCountry = country.name;
          _currentFlagAsset = country.flagAsset;
        } else {
          _newCountryCode = country.code;
          _newCountry = country.name;
          _newFlagAsset = country.flagAsset;
        }
      });
    }
  }

  void _onNextPressed() async {
    // Show email verification bottom sheet
    final email =
        widget.email ??
        'user@example.com'; // TODO: Get from user service/provider
    final result = await EmailVerificationBottomSheet.show(
      context,
      email: email,
    );

    if (result == true) {
      // Email verified, proceed with phone number change
      // TODO: Implement phone number change logic
      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 30.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 17.w),
                child: Column(
                  children: [
                    _PhoneInputSection(
                      label: 'Confirm current number',
                      hintText: 'current phone number',
                      controller: _currentPhoneController,
                      countryCode: _currentCountryCode,
                      country: _currentCountry,
                      flagAsset: _currentFlagAsset,
                      onCountryTap: () => _showCountrySelector(isCurrent: true),
                    ),
                    SizedBox(height: 30.h),
                    _PhoneInputSection(
                      label: 'New phone number',
                      hintText: 'new phone number',
                      controller: _newPhoneController,
                      countryCode: _newCountryCode,
                      country: _newCountry,
                      flagAsset: _newFlagAsset,
                      onCountryTap: () =>
                          _showCountrySelector(isCurrent: false),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(17.w, 0, 17.w, 34.h),
              child: _GradientButton(label: 'Next', onTap: _onNextPressed),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Change phone number',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneInputSection extends StatelessWidget {
  const _PhoneInputSection({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.countryCode,
    required this.country,
    required this.flagAsset,
    required this.onCountryTap,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final String countryCode;
  final String country;
  final String flagAsset;
  final VoidCallback onCountryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 29.h),
        Container(
          height: 115.5.h,
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12.75.w, 13.h, 12.75.w, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: onCountryTap,
                      child: Row(
                        children: [
                          Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: SvgPicture.asset(
                                flagAsset,
                                fit: BoxFit.cover,
                                width: 34.w,
                                height: 34.w,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                AppColors.dashboardPink,
                                AppColors.dashboardOrange,
                              ],
                            ).createShader(bounds),
                            child: Text(
                              country,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                letterSpacing: 0.2,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onCountryTap,
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 18.w,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 1.h,
                margin: EdgeInsets.symmetric(horizontal: 12.75.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              Expanded(
                child: Container(
                  padding: EdgeInsets.fromLTRB(12.75.w, 0, 12.75.w, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        countryCode,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 2.5.w),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: TextInputType.phone,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            letterSpacing: 0.2,
                            height: 1.4,
                          ),
                          decoration: InputDecoration(
                            hintText: hintText,
                            hintStyle: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.5),
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                            border: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 354.w,
        height: 51.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
