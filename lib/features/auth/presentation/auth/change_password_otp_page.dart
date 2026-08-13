import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/widgets/auth/otp_input_widget.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/otp_service.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/forgot_password_mobile_verify.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/forgot_password_otp_verify.dart';

/// Forgot password - OTP verification page (matches login OTP layout)
class ChangePasswordOtpPage extends StatefulWidget {
  const ChangePasswordOtpPage({super.key, this.email = '', this.otp});

  final String email;
  final String? otp;

  @override
  State<ChangePasswordOtpPage> createState() => _ChangePasswordOtpPageState();
}

class _ChangePasswordOtpPageState extends State<ChangePasswordOtpPage> {
  final GlobalKey<OtpInputWidgetState> _otpKey =
      GlobalKey<OtpInputWidgetState>();

  String _otp = '';
  int _remainingSeconds = 30;
  Timer? _timer;
  bool _isTimerActive = true;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startTimer();

    if (widget.otp != null && widget.otp!.isNotEmpty) {
      _autofillOtp(widget.otp!);
    } else {
      _loadSavedOtp();
    }
  }

  void _autofillOtp(String otp) {
    final digits = otp.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _otp = digits.length > 4 ? digits.substring(0, 4) : digits;
        _otpKey.currentState?.setOtp(_otp);
      });
    });
  }

  Future<void> _loadSavedOtp() async {
    final otp = await OtpService.getDebugOtp();
    if (!mounted || otp == null || otp.isEmpty) return;
    _autofillOtp(otp);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _remainingSeconds = 30;
    _isTimerActive = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _isTimerActive = false;
          timer.cancel();
        }
      });
    });
  }

  void _onOtpChanged(String value) {
    setState(() => _otp = value);
    if (value.length == 4) {
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _resendCode() async {
    if (_isTimerActive || _isResending) return;

    final email = widget.email;
    if (email.isEmpty) {
      AppSnackbar.showError(
        'Email not available. Please go back and try again.',
        context: context,
      );
      return;
    }

    setState(() => _isResending = true);

    try {
      final forgotPasswordMobileVerify = sl<ForgotPasswordMobileVerify>();
      final result = await forgotPasswordMobileVerify(
        ForgotPasswordMobileVerifyParams(email: email),
      );

      if (!mounted) return;

      result.fold(
        (failure) {
          AppSnackbar.showError(
            failure.message ?? 'Failed to resend OTP',
            context: context,
          );
        },
        (response) async {
          if (response.otp != null && response.otp!.isNotEmpty && kDebugMode) {
            await OtpService.saveDebugOtp(response.otp!);
          }

          _startTimer();
          _otpKey.currentState?.clearOtp();

          final newOtp = response.otp?.trim();
          if (mounted) {
            setState(() => _otp = '');
          }

          if (newOtp != null && newOtp.isNotEmpty) {
            _autofillOtp(newOtp);
          }

          if (mounted) {
            AppSnackbar.showSuccess(
              'OTP resent successfully.',
              context: context,
            );
          }
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.length != 4 || _isVerifying) return;

    final email = widget.email;
    if (email.isEmpty) {
      AppSnackbar.showError(
        'Email not available. Please go back and try again.',
        context: context,
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      final forgotPasswordOtpVerify = sl<ForgotPasswordOtpVerify>();
      final result = await forgotPasswordOtpVerify(
        ForgotPasswordOtpVerifyParams(email: email, otp: _otp),
      );

      if (!mounted) return;

      result.fold(
        (failure) {
          AppSnackbar.showError(
            failure.message ?? 'Invalid OTP. Please try again.',
            context: context,
          );
        },
        (_) async {
          await OtpService.clearDebugOtp();
          if (!mounted) return;
          final encodedEmail = Uri.encodeComponent(email);
          context.push(
            '${AppRoutes.changePasswordNewPassword}?email=$encodedEmail',
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  String _formatTimer(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final email = widget.email.isNotEmpty ? widget.email : 'your email';

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16.h,
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 39.w),
            child: Column(
              children: [
                SizedBox(height: 40.h),
                Container(
                  width: 143.w,
                  height: 140.928.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(84.r),
                  ),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(84.r),
                      child: Image.asset(
                        'assets/images/logo_ellipse.webp',
                        width: 143.w,
                        height: 140.928.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  localizations.forgotPasswordOtpTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
                SizedBox(height: 53.h),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF202020),
                    ),
                    children: [
                      TextSpan(
                        text: '${localizations.forgotPasswordOtpDescription}\n',
                      ),
                      TextSpan(
                        text: email,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 38.h),
                OtpInputWidget(
                  key: _otpKey,
                  onChanged: _onOtpChanged,
                  length: 4,
                ),
                SizedBox(height: 30.h),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFFB7BCCA),
                    ),
                    children: [
                      TextSpan(text: '${localizations.otpExpireIn} '),
                      TextSpan(
                        text: _isTimerActive
                            ? _formatTimer(_remainingSeconds)
                            : '00:00s',
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                TextButton(
                  onPressed: (_isTimerActive || _isResending)
                      ? null
                      : _resendCode,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: _isResending
                      ? SizedBox(
                          width: 16.w,
                          height: 16.h,
                          child: ThemedLoader(strokeWidth: 2.w),
                        )
                      : Text(
                          _isTimerActive
                              ? '${localizations.otpResendCode} (${_formatTimer(_remainingSeconds)})'
                              : localizations.otpResendCode,
                          style: GoogleFonts.poppins(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: (_isTimerActive || _isResending)
                                ? const Color(0xFFB7BCCA)
                                : AppColors.brandRed,
                          ),
                        ),
                ),
                SizedBox(height: 52.h),
                SizedBox(
                  width: 330.w,
                  height: 50.h,
                  child: IgnorePointer(
                    ignoring: _isVerifying,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _isVerifying ? 0.85 : 1,
                      child: ElevatedButton(
                        onPressed: _otp.length != 4
                            ? null
                            : () async {
                                if (_isVerifying) return;
                                FocusScope.of(context).unfocus();
                                await _verifyOtp();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandRed,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.brandRed
                              .withValues(alpha: 0.3),
                          disabledForegroundColor: Colors.white.withValues(
                            alpha: 0.5,
                          ),
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          splashFactory: NoSplash.splashFactory,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _isVerifying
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
                                  localizations.forgotPasswordOtpVerifyContinue,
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
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
