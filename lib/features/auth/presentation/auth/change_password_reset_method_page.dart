import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/otp_service.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/forgot_password_mobile_verify.dart';

/// Forgot password - enter registered email to receive OTP
class ChangePasswordResetMethodPage extends StatefulWidget {
  const ChangePasswordResetMethodPage({super.key});

  @override
  State<ChangePasswordResetMethodPage> createState() =>
      _ChangePasswordResetMethodPageState();
}

class _ChangePasswordResetMethodPageState
    extends State<ChangePasswordResetMethodPage> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleGetOtp() async {
    final email = _emailController.text.trim();
    final emailError = Validators.validateRequiredEmail(email);
    if (emailError != null) {
      setState(() => _emailError = emailError);
      return;
    }

    setState(() {
      _emailError = null;
      _isLoading = true;
    });

    try {
      final forgotPasswordMobileVerify = sl<ForgotPasswordMobileVerify>();
      final result = await forgotPasswordMobileVerify(
        ForgotPasswordMobileVerifyParams(email: email),
      );

      if (!mounted) return;

      result.fold(
        (failure) {
          AppSnackbar.showError(
            failure.message ?? 'Failed to send OTP. Please try again.',
            context: context,
          );
        },
        (response) async {
          if (response.otp != null && response.otp!.isNotEmpty && kDebugMode) {
            await OtpService.saveDebugOtp(response.otp!);
          }

          final encodedEmail = Uri.encodeComponent(email);
          final otpParam = response.otp != null && response.otp!.isNotEmpty
              ? '&otp=${Uri.encodeComponent(response.otp!)}'
              : '';
          if (!mounted) return;
          context.push(
            '${AppRoutes.changePasswordOtp}?email=$encodedEmail$otpParam',
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 39.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 8.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      size: 18.w,
                      color: Colors.black,
                    ),
                    onPressed: () => context.pop(),
                  ),
                ),
                SizedBox(height: 9.h),
                SizedBox(
                  width: 143.w,
                  height: 140.928.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100.r),
                    child: Image.asset(
                      'assets/images/logo_ellipse.webp',
                      width: 143.w,
                      height: 140.928.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 21.h),
                Text(
                  localizations.loginForgotPassword,
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Enter your registered email to receive a verification code',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF717171),
                  ),
                ),
                SizedBox(height: 32.h),
                AppTextField(
                  hintText: localizations.loginEmailAddress,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  height: 46.137.h,
                  fillColor: Colors.white,
                  borderColor: const Color(0xFFE3E3E3),
                  borderRadius: BorderRadius.circular(9.104.r),
                  errorText: _emailError,
                  onChanged: (value) {
                    setState(() {
                      _emailError = Validators.validateRequiredEmail(
                        value.trim(),
                      );
                    });
                  },
                ),
                SizedBox(height: 24.h),
                IgnorePointer(
                  ignoring: _isLoading,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _isLoading ? 0.85 : 1,
                    child: SizedBox(
                      width: 333.w,
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_isLoading) return;
                          FocusScope.of(context).unfocus();
                          await _handleGetOtp();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandRed,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.brandRed,
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          splashFactory: NoSplash.splashFactory,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _isLoading
                              ? SizedBox(
                                  key: const ValueKey('loader'),
                                  width: 20.w,
                                  height: 20.h,
                                  child: ThemedLoader(
                                    useLightColor: true,
                                    strokeWidth: 2.w,
                                  ),
                                )
                              : Text(
                                  'Get OTP',
                                  key: const ValueKey('text'),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
