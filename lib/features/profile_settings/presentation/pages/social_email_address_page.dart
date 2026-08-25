import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/email_verification_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';
import '../widgets/common/shield_description_block.dart';

const _kEmailDescription =
    "Lorem Ipsum is simply dummy text of the printing and typesetting "
    "industry. Lorem Ipsum has been the industry's standard dummy text "
    "ever since the 1500s, when an unknown printer took a galley of type "
    "and scrambled it to make a type specimen book.";

/// Email address settings page
class SocialEmailAddressPage extends StatefulWidget {
  const SocialEmailAddressPage({super.key});

  @override
  State<SocialEmailAddressPage> createState() => _SocialEmailAddressPageState();
}

class _SocialEmailAddressPageState extends State<SocialEmailAddressPage> {
  final TextEditingController _emailController = TextEditingController();
  bool _isButtonEnabled = false;
  bool _isVerified = false;
  String? _verifiedEmail;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _emailController.dispose();
    super.dispose();
  }

  void _onEmailChanged() {
    final email = _emailController.text.trim();
    setState(() => _isButtonEnabled = email.isNotEmpty);
  }

  void _onEdit() {
    setState(() {
      _isVerified = false;
      _verifiedEmail = null;
      _emailController.clear();
    });
  }

  Future<void> _onNext() async {
    final email = _emailController.text.trim();
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      AppSnackbar.showError(emailError, context: context);
      return;
    }
    final verified = await EmailVerificationBottomSheet.show(
      context,
      email: email,
    );
    if (verified == true && mounted) {
      setState(() {
        _isVerified = true;
        _verifiedEmail = email;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              SettingsHeader(
                title: 'Add your email',
                circleBackground: true,
                centerTitle: true,
                trailing: _isVerified
                    ? GestureDetector(
                        onTap: _onEdit,
                        child: Text(
                          'Edit',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.promotionGreen,
                          ),
                        ),
                      )
                    : null,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),
                      const ShieldDescriptionBlock(
                        imageAsset: 'assets/icons/social/email_shield.webp',
                        description: _kEmailDescription,
                      ),
                      SizedBox(height: 32.h),
                      _isVerified
                          ? _VerifiedEmailSection(email: _verifiedEmail ?? '')
                          : _EmailInputSection(controller: _emailController),
                    ],
                  ),
                ),
              ),
              if (!_isVerified)
                Padding(
                  padding: EdgeInsets.all(10.h),
                  child: GradientActionButton(
                    label: 'Next',
                    enabled: _isButtonEnabled,
                    onTap: _isButtonEnabled ? _onNext : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmailInputSection extends StatelessWidget {
  const _EmailInputSection({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            letterSpacing: 0.2,
            height: 1.4,
          ),
        ),
        SizedBox(height: 11.h),
        Container(
          height: 53.h,
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.emailAddress,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
            decoration: InputDecoration(
              hintText: 'enter your email',
              hintStyle: AppTypography.bodyMedium.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.5),
                letterSpacing: 0.2,
                height: 1.4,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.7.w,
                vertical: 16.h,
              ),
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _VerifiedEmailSection extends StatelessWidget {
  const _VerifiedEmailSection({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            letterSpacing: 0.2,
            height: 1.4,
          ),
        ),
        SizedBox(height: 11.h),
        Container(
          height: 53.h,
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            borderRadius: BorderRadius.circular(16.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.7.w, vertical: 16.h),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              email,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: 0.2,
                height: 1.4,
              ),
            ),
          ),
        ),
        SizedBox(height: 11.h),
        Text(
          'verified',
          style: AppTypography.bodySmall.copyWith(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.promotionGreen,
            letterSpacing: 0.2,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
