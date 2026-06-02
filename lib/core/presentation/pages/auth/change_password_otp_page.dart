import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/resend_otp.dart';

/// Change Password flow - OTP verification page
class ChangePasswordOtpPage extends StatefulWidget {
  const ChangePasswordOtpPage({super.key, this.phoneNumber = ''});

  final String phoneNumber;

  @override
  State<ChangePasswordOtpPage> createState() => _ChangePasswordOtpPageState();
}

class _ChangePasswordOtpPageState extends State<ChangePasswordOtpPage> {
  static const int _otpLength = 4;

  late final List<TextEditingController> _otpControllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );
  late final List<FocusNode> _focusNodes = List.generate(
    _otpLength,
    (_) => FocusNode(),
  );

  Timer? _timer;
  int _secondsRemaining = 45;
  bool _canResend = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes.first.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _canResend = false;
    _secondsRemaining = 45;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _canResend = true;
          _timer?.cancel();
        }
      });
    });
  }

  String _extractPhoneDigits(String formatted) {
    final digits = formatted.replaceAll(RegExp(r'[^\d]'), '');
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  String _extractCountryCode(String formatted) {
    final match = RegExp(r'\+(\d{1,3})').firstMatch(formatted);

    if (match != null) {
      return '+${match.group(1)}';
    }

    return '+1';
  }

  Future<void> _resendCode() async {
    if (!_canResend || _isResending) return;

    final phoneNumber = widget.phoneNumber;
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Phone number not available. Please go back and try again.',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.brandRed,
        ),
      );
      return;
    }

    setState(() => _isResending = true);

    try {
      // final phoneNo = _extractPhoneDigits(phoneNumber);
      // final resendOTP = sl<ResendOTP>();
      // final result = await resendOTP(
      //   ResendOtpParams(phoneNo: phoneNo, role: 'User'),
      // );
      //
      final phoneNo = _extractPhoneDigits(phoneNumber);

      final countryCode = _extractCountryCode(phoneNumber);

      final resendOTP = sl<ResendOTP>();

      final result = await resendOTP(
        ResendOtpParams(
          phoneNo: phoneNo,
          countryCode: countryCode,
          role: 'User',
        ),
      );
      if (!mounted) return;

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                failure.message ?? 'Failed to resend OTP',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.white,
                ),
              ),
              backgroundColor: AppColors.brandRed,
            ),
          );
        },
        (_) {
          _startTimer();
          for (final controller in _otpControllers) {
            controller.clear();
          }
          _focusNodes.first.requestFocus();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'OTP resent successfully.',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.white,
                ),
              ),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to resend OTP. Please try again.',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.brandRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  void _onOtpDigitChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < _otpLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        _checkOtpComplete();
      }
    }
  }

  void _checkOtpComplete() {
    if (_isOtpComplete()) {
      setState(() {});
    }
  }

  bool _isOtpComplete() {
    return _otpControllers.every(
      (controller) => controller.text.trim().isNotEmpty,
    );
  }

  void _verifyOtp() {
    if (_isOtpComplete()) {
      final otp = _otpControllers.map((c) => c.text).join();
      // TODO: Implement OTP verification logic
      debugPrint('OTP: $otp');
      context.push(AppRoutes.changePasswordNewPassword);
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 44.w,
                          height: 44.w,
                          child: IconButton(
                            icon: Icon(
                              Icons.arrow_back_ios_new,
                              size: 18.w,
                              color: Colors.grey,
                            ),
                            onPressed: () => context.pop(),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'OTP Verification',
                          style: AppTypography.h3.copyWith(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightBlack,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(width: 44.w),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 354.w,
                        padding: EdgeInsets.symmetric(
                          horizontal: 22.w,
                          vertical: 28.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDEDED),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF6F6F6F),
                                ),
                                children: [
                                  TextSpan(
                                    text: '* ',
                                    style: TextStyle(
                                      color: const Color(0xFFE80202),
                                      fontSize: 15.sp,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'Enter 4 Digit OTP sent to ',
                                  ),
                                  TextSpan(
                                    text: widget.phoneNumber.isNotEmpty
                                        ? widget.phoneNumber
                                        : '+91 9900227827',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.lightBlack,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(_otpLength, (index) {
                                final hasValue =
                                    _otpControllers[index].text.isNotEmpty;
                                return _buildOtpBox(index, hasValue);
                              }),
                            ),
                            SizedBox(height: 36.h),
                            Column(
                              children: [
                                Text(
                                  'Resend OTP',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFFA7A7A7),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                GestureDetector(
                                  onTap: (_canResend && !_isResending)
                                      ? _resendCode
                                      : null,
                                  child: _isResending
                                      ? SizedBox(
                                          width: 16.w,
                                          height: 16.h,
                                          child: ThemedLoader(strokeWidth: 2.w),
                                        )
                                      : Text(
                                          _canResend
                                              ? localizations.otpResendCode
                                              : 'In ${_formatTime(_secondsRemaining)}',
                                          style: AppTypography.bodyMedium.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: _canResend
                                                ? AppColors.brandRed
                                                : const Color(0xFFA7A7A7),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                            SizedBox(height: 32.h),
                            SizedBox(
                              width: double.infinity,
                              height: 54.h,
                              child: ElevatedButton(
                                onPressed: _isOtpComplete() ? _verifyOtp : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandRed,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: AppColors.brandRed
                                      .withOpacity(0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18.r),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  localizations.forgotPasswordOtpVerifyContinue,
                                  style: AppTypography.button.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpBox(int index, bool hasValue) {
    final focusNode = _focusNodes[index];
    final bool isFocused = focusNode.hasFocus;
    final Color borderColor = isFocused
        ? AppColors.lightBlack
        : const Color(0xFFDADADA);
    final Color fillColor = hasValue ? Colors.white : const Color(0xFFF3F3F3);

    return Container(
      width: 55.w,
      height: 55.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: borderColor, width: 1.2.w),
        color: fillColor,
      ),
      child: TextField(
        controller: _otpControllers[index],
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: AppTypography.h4.copyWith(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.lightBlack,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) => _onOtpDigitChanged(value, index),
        onTap: () {
          _otpControllers[index].selection = TextSelection.fromPosition(
            TextPosition(offset: _otpControllers[index].text.length),
          );
        },
        onEditingComplete: () {
          if (index < _otpLength - 1) {
            _focusNodes[index + 1].requestFocus();
          } else {
            _focusNodes[index].unfocus();
          }
        },
        onSubmitted: (_) {
          if (index < _otpLength - 1) {
            _focusNodes[index + 1].requestFocus();
          } else {
            _checkOtpComplete();
          }
        },
      ),
    );
  }
}

