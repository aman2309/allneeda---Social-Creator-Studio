import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/email_verification_bottom_sheet.dart';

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
    setState(() {
      _isButtonEnabled = email.isNotEmpty;
    });
  }

  void _onEdit() {
    setState(() {
      _isVerified = false;
      _verifiedEmail = null;
      _emailController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(showEdit: _isVerified, onEdit: _onEdit),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    _ShieldIcon(),
                    SizedBox(height: 10.h),
                    _DescriptionText(),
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
                child: _NextButton(
                  isEnabled: _isButtonEnabled,
                  onTap: _isButtonEnabled
                      ? () async {
                          final email = _emailController.text.trim();
                          final emailError = Validators.validateEmail(email);
                          if (emailError != null) {
                            AppSnackbar.showError(emailError, context: context);
                            return;
                          }
                          final verified =
                              await EmailVerificationBottomSheet.show(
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
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({this.showEdit = false, this.onEdit});

  final bool showEdit;
  final VoidCallback? onEdit;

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
          Expanded(
            child: Text(
              'Add your email',
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          if (showEdit)
            GestureDetector(
              onTap: onEdit,
              child: Text(
                'Edit',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.promotionGreen,
                ),
              ),
            )
          else
            SizedBox(width: 50.w),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/icons/social/email_shield.webp',
        width: 70.w,
        height: 70.w,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.5.w),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp,
            color: Colors.white.withValues(alpha: 0.5),
            height: 1.4,
          ),
          children: [
            const TextSpan(
              text:
                  "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. ",
            ),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                ).createShader(bounds),
                child: Text(
                  'Learn more',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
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

class _NextButton extends StatelessWidget {
  const _NextButton({required this.isEnabled, required this.onTap});

  final bool isEnabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Container(
        width: double.infinity,
        height: 51.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10.r),
            child: Opacity(
              opacity: isEnabled ? 1.0 : 0.5,
              child: Center(
                child: Text(
                  'Next',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
