import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// Third step of the delete-account flow: re-confirm the account email.
///
/// NOTE: there is no backend endpoint yet to email a verification code for
/// account deletion (only a phone-OTP endpoint exists, for deactivate). This
/// screen and the code-entry screen after it are UI-only placeholders for
/// that future check, not a real security gate.
class SocialDeleteAccountVerifyEmailPage extends StatefulWidget {
  const SocialDeleteAccountVerifyEmailPage({super.key});

  @override
  State<SocialDeleteAccountVerifyEmailPage> createState() =>
      _SocialDeleteAccountVerifyEmailPageState();
}

class _SocialDeleteAccountVerifyEmailPageState
    extends State<SocialDeleteAccountVerifyEmailPage> {
  late final _emailController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = context.watch<ProfileProvider>().userProfile;
    if (!_initialized && userProfile?.email != null) {
      _emailController.text = userProfile!.email!;
      _initialized = true;
    }
    final fullName = userProfile == null
        ? ''
        : '${userProfile.firstName} ${userProfile.lastName}'.trim();
    final isValid =
        Validators.validateEmail(_emailController.text.trim()) == null;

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
                  'Verify your email address',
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
                            'that you signed up with so we can confirm the '
                            'Allneeda account ',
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
                Text(
                  'Email',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TextField(
                    controller: _emailController,
                    onChanged: (_) => setState(() {}),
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
                      hintText: 'Enter your email address',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                GestureDetector(
                  onTap: isValid
                      ? () => context.push(
                          AppRoutes.socialDeleteAccountVerifyCode,
                          extra: _emailController.text.trim(),
                        )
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
