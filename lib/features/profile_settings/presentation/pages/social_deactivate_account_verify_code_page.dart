import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';

String _maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 2) return email;
  final visible = email.substring(at - 2);
  return '*' * (at - 2) + visible;
}

String _maskPhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
  if (digits.length <= 2) return phone;
  return '${'*' * (digits.length - 2)}${digits.substring(digits.length - 2)}';
}

/// Third step of the deactivate-account flow: enter the verification code.
///
/// For the phone path this calls the real [verifyOTPForDeactivate] endpoint
/// (4-digit code). For the email path there is no backend endpoint yet, so
/// it's a UI-only placeholder — see the note on
/// [SocialDeactivateAccountVerifyIdentityPage].
class SocialDeactivateAccountVerifyCodePage extends StatefulWidget {
  const SocialDeactivateAccountVerifyCodePage({
    super.key,
    required this.identityType,
    required this.target,
  });

  final String identityType; // 'phone' or 'email'
  final String target;

  @override
  State<SocialDeactivateAccountVerifyCodePage> createState() =>
      _SocialDeactivateAccountVerifyCodePageState();
}

class _SocialDeactivateAccountVerifyCodePageState
    extends State<SocialDeactivateAccountVerifyCodePage> {
  final _codeController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 30;
  bool _isVerifying = false;

  bool get _isPhone => widget.identityType == 'phone';
  int get _codeLength => _isPhone ? 4 : 6;

  @override
  void initState() {
    super.initState();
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

  Future<void> _onContinuePressed() async {
    final code = _codeController.text.trim();
    if (code.length != _codeLength || _isVerifying) return;

    if (!_isPhone) {
      context.push(AppRoutes.socialDeactivateAccountConfirm);
      return;
    }

    setState(() => _isVerifying = true);
    try {
      await sl<AuthRemoteDataSource>().verifyOTPForDeactivate(code);
      if (mounted) {
        context.push(AppRoutes.socialDeactivateAccountConfirm);
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _codeController.text.trim().length == _codeLength;
    final maskedTarget = _isPhone
        ? _maskPhone(widget.target)
        : _maskEmail(widget.target);
    final channel = _isPhone ? 'an SMS' : 'an email';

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
                  'Enter verification code',
                  style: AppTypography.h4.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'We sent you $channel with $_codeLength digit '
                  'verification code to $maskedTarget. Enter the code here '
                  'to continue.',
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
                    maxLength: _codeLength,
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
                GestureDetector(
                  onTap: isValid && !_isVerifying ? _onContinuePressed : null,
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
                    child: _isVerifying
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
                SizedBox(height: 12.h),
                Center(
                  child: Text(
                    'Expires in: 0:${_secondsLeft.toString().padLeft(2, '0')}s',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: Colors.white.withValues(alpha: 0.5),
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
