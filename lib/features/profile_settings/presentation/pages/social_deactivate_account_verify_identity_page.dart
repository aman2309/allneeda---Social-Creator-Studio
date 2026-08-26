import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/country_selection_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// Second step of the deactivate-account flow: re-confirm identity via
/// phone or email before moving on to code entry.
///
/// NOTE: only the phone path has a real backend contract
/// (sendOtpForDeactivate / verifyOTPForDeactivate). The email path mirrors
/// the same UI-only placeholder already used by the delete-account flow —
/// see [SocialDeleteAccountVerifyEmailPage] — since no email-OTP endpoint
/// exists yet for deactivate.
class SocialDeactivateAccountVerifyIdentityPage extends StatefulWidget {
  const SocialDeactivateAccountVerifyIdentityPage({super.key});

  @override
  State<SocialDeactivateAccountVerifyIdentityPage> createState() =>
      _SocialDeactivateAccountVerifyIdentityPageState();
}

class _SocialDeactivateAccountVerifyIdentityPageState
    extends State<SocialDeactivateAccountVerifyIdentityPage> {
  bool _usePhone = true;
  bool _isSending = false;
  bool _initialized = false;

  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  String _selectedCountryCode = '+1';
  String _selectedCountry = 'United States';
  String _selectedFlagAsset = 'assets/icons/flag_us.svg';

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _showCountrySelector() async {
    final country = await CountrySelectionBottomSheet.show(
      context,
      selectedCountryCode: _selectedCountryCode,
    );
    if (country != null && mounted) {
      setState(() {
        _selectedCountryCode = country.code;
        _selectedCountry = country.name;
        _selectedFlagAsset = country.flagAsset;
      });
    }
  }

  bool get _isValid {
    if (_usePhone) {
      return _phoneController.text.replaceAll(RegExp(r'[^\d]'), '').isNotEmpty;
    }
    return Validators.validateEmail(_emailController.text.trim()) == null;
  }

  Future<void> _onContinuePressed() async {
    if (!_isValid || _isSending) return;

    if (!_usePhone) {
      context.push(
        AppRoutes.socialDeactivateAccountVerifyCode,
        extra: <String, dynamic>{
          'type': 'email',
          'target': _emailController.text.trim(),
        },
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final phoneDigits = _phoneController.text.replaceAll(
        RegExp(r'[^\d]'),
        '',
      );
      await sl<AuthRemoteDataSource>().sendOtpForDeactivate(
        phoneDigits,
        _selectedCountryCode,
      );
      if (mounted) {
        context.push(
          AppRoutes.socialDeactivateAccountVerifyCode,
          extra: <String, dynamic>{
            'type': 'phone',
            'target': _phoneController.text.trim(),
            'countryCode': _selectedCountryCode,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = context.watch<ProfileProvider>().userProfile;
    if (!_initialized) {
      if (userProfile?.email != null) {
        _emailController.text = userProfile!.email!;
      }
      if (userProfile?.phoneNo != null) {
        _phoneController.text = userProfile!.phoneNo;
      }
      _initialized = true;
    }
    final fullName = userProfile == null
        ? ''
        : '${userProfile.firstName} ${userProfile.lastName}'.trim();
    final isValid = _isValid;

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20.w,
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  "Verify it's you",
                  style: AppTypography.h4.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text.rich(
                  TextSpan(
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.6),
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(
                        text:
                            'To continue, please verify the email address '
                            'or phone number that you signed up with so we '
                            'can confirm the Allneeda account ',
                      ),
                      TextSpan(
                        text: fullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(text: ' belongs to you.'),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    _IdentityTab(
                      icon: Icons.call_outlined,
                      label: 'Phone number',
                      selected: _usePhone,
                      onTap: () => setState(() => _usePhone = true),
                    ),
                    SizedBox(width: 24.w),
                    _IdentityTab(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email',
                      selected: !_usePhone,
                      onTap: () => setState(() => _usePhone = false),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                if (_usePhone)
                  _PhoneInputSection(
                    phoneController: _phoneController,
                    selectedCountryCode: _selectedCountryCode,
                    selectedCountry: _selectedCountry,
                    flagAsset: _selectedFlagAsset,
                    onCountryTap: _showCountrySelector,
                    onChanged: () => setState(() {}),
                  )
                else
                  _EmailInputSection(
                    controller: _emailController,
                    onChanged: () => setState(() {}),
                  ),
                SizedBox(height: 24.h),
                GestureDetector(
                  onTap: isValid && !_isSending ? _onContinuePressed : null,
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: isValid
                          ? AppColors.socialPrimaryAction
                          : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: _isSending
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const ThemedLoader(
                              useLightColor: true,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Continue',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: isValid
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.4),
                            ),
                          ),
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

class _IdentityTab extends StatelessWidget {
  const _IdentityTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.white.withValues(alpha: 0.5);
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 18.w, color: color),
          SizedBox(width: 6.w),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneInputSection extends StatelessWidget {
  const _PhoneInputSection({
    required this.phoneController,
    required this.selectedCountryCode,
    required this.selectedCountry,
    required this.flagAsset,
    required this.onCountryTap,
    required this.onChanged,
  });

  final TextEditingController phoneController;
  final String selectedCountryCode;
  final String selectedCountry;
  final String flagAsset;
  final VoidCallback onCountryTap;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onCountryTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
              child: Row(
                children: [
                  SvgPicture.asset(
                    flagAsset,
                    width: 22.w,
                    height: 22.w,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 22.w,
                      height: 22.w,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(11.r),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18.w,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1.w,
            height: 20.h,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          SizedBox(width: 12.w),
          Text(
            selectedCountryCode,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: phoneController,
              onChanged: (_) => onChanged(),
              keyboardType: TextInputType.phone,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: Colors.white,
              ),
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                border: InputBorder.none,
                hintText: 'Phone number',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }
}

class _EmailInputSection extends StatelessWidget {
  const _EmailInputSection({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TextField(
        controller: controller,
        onChanged: (_) => onChanged(),
        keyboardType: TextInputType.emailAddress,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
          border: InputBorder.none,
          hintText: 'Enter your email',
          hintStyle: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
