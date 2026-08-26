import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/error/exceptions.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';

/// Fourth step of the delete-account flow: enter the email verification code.
class SocialDeleteAccountVerifyCodePage extends StatefulWidget {
  const SocialDeleteAccountVerifyCodePage({
    super.key,
    required this.reasonKey,
    required this.maskedEmail,
  });

  /// Reason key selected on the first step, resent with a resend request.
  final String reasonKey;

  /// Server-masked email the code was sent to (e.g. `em***@gmail.com`).
  final String maskedEmail;

  @override
  State<SocialDeleteAccountVerifyCodePage> createState() =>
      _SocialDeleteAccountVerifyCodePageState();
}

class _SocialDeleteAccountVerifyCodePageState
    extends State<SocialDeleteAccountVerifyCodePage> {
  final _codeController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 30;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft == 0) return;
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    setState(() => _isVerifying = true);
    try {
      await sl<AuthRemoteDataSource>().verifyDeleteAccountOtp(
        otp: _codeController.text.trim(),
      );
      if (!mounted) return;
      context.push(AppRoutes.socialDeleteAccountConfirm);
      setState(() => _isVerifying = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isVerifying = false);
      final message = e is AppException ? e.message : 'Invalid or expired code';
      AppSnackbar.showError(message, context: context);
    }
  }

  Future<void> _resendOtp() async {
    setState(() => _isResending = true);
    try {
      await sl<AuthRemoteDataSource>().sendDeleteAccountOtp(
        reason: widget.reasonKey,
      );
      if (!mounted) return;
      setState(() => _isResending = false);
      _startTimer();
      AppSnackbar.showSuccess('Verification code resent', context: context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isResending = false);
      final message = e is AppException
          ? e.message
          : 'Failed to resend verification code';
      AppSnackbar.showError(message, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _codeController.text.trim().length == 6;

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SettingsHeader(padding: EdgeInsets.only(top: 10.h)),
                SizedBox(height: 24.h),
                Text(
                  'Enter verification code',
                  style: AppTypography.h4.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'We sent you an email with 6 digit verification code to '
                  '${widget.maskedEmail}. Enter the code here to '
                  'continue.',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    color: Colors.white.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 24.h),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TextField(
                    controller: _codeController,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 18.sp,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      border: InputBorder.none,
                      hintText: 'Enter the code here',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.5),
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                SettingsActionButton(
                  label: 'Continue',
                  enabled: isValid,
                  loading: _isVerifying,
                  onTap: _verifyOtp,
                ),
                SizedBox(height: 12.h),
                Center(
                  child: _secondsLeft > 0
                      ? Text(
                          'Expires in: 0:${_secondsLeft.toString().padLeft(2, '0')}s',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        )
                      : GestureDetector(
                          onTap: _isResending ? null : _resendOtp,
                          child: Text(
                            _isResending ? 'Resending...' : 'Resend code',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.socialPrimaryAction,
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
