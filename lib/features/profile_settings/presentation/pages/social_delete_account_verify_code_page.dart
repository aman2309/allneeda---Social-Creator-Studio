import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';

String _maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 2) return email;
  final visible = email.substring(at - 2);
  return '*' * (at - 2) + visible;
}

/// Fourth step of the delete-account flow: enter the verification code.
///
/// Placeholder gate only — see the note on
/// [SocialDeleteAccountVerifyEmailPage] for why no code is actually sent.
class SocialDeleteAccountVerifyCodePage extends StatefulWidget {
  const SocialDeleteAccountVerifyCodePage({super.key, required this.email});

  final String email;

  @override
  State<SocialDeleteAccountVerifyCodePage> createState() =>
      _SocialDeleteAccountVerifyCodePageState();
}

class _SocialDeleteAccountVerifyCodePageState
    extends State<SocialDeleteAccountVerifyCodePage> {
  final _codeController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 30;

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

  @override
  Widget build(BuildContext context) {
    final isValid = _codeController.text.trim().length == 6;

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
                  'We sent you an email with 6 digit verification code to '
                  '${_maskEmail(widget.email)}. Enter the code here to '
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
                GestureDetector(
                  onTap: isValid
                      ? () => context.push(AppRoutes.socialDeleteAccountConfirm)
                      : null,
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
                    child: Text(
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
