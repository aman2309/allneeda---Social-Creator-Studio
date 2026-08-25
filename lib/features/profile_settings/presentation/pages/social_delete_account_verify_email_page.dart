import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/error/exceptions.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import '../utils/profile_settings_helpers.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';

/// Third step of the delete-account flow: confirm the account email that
/// will receive the deletion verification code, then send it.
class SocialDeleteAccountVerifyEmailPage extends StatefulWidget {
  const SocialDeleteAccountVerifyEmailPage({
    super.key,
    required this.reasonKey,
  });

  /// Reason key selected on the first step, sent with the OTP request.
  final String reasonKey;

  @override
  State<SocialDeleteAccountVerifyEmailPage> createState() =>
      _SocialDeleteAccountVerifyEmailPageState();
}

class _SocialDeleteAccountVerifyEmailPageState
    extends State<SocialDeleteAccountVerifyEmailPage> {
  bool _isSending = false;

  Future<void> _sendOtp() async {
    setState(() => _isSending = true);
    try {
      final response = await sl<AuthRemoteDataSource>().sendDeleteAccountOtp(
        reason: widget.reasonKey,
      );
      if (!mounted) return;

      final data = response['data'];
      final maskedEmail = data is Map
          ? (data['maskedEmail'] ?? '').toString()
          : '';

      context.push(
        AppRoutes.socialDeleteAccountVerifyCode,
        extra: {'reasonKey': widget.reasonKey, 'maskedEmail': maskedEmail},
      );
      setState(() => _isSending = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      final message = e is AppException
          ? e.message
          : 'Failed to send verification code';
      AppSnackbar.showError(message, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullName = watchFullName(context);
    final email = context.watch<ProfileProvider>().userProfile?.email ?? '';
    final hasEmail = email.trim().isNotEmpty;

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
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    hasEmail ? email : 'No email address on file',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: hasEmail
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                if (!hasEmail) ...[
                  SizedBox(height: 10.h),
                  Text(
                    'You need to add an email address before you can '
                    'verify and delete your account.',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      color: AppColors.brandRed,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  SettingsActionButton(
                    label: 'Add email address',
                    height: 48.h,
                    outline: true,
                    onTap: () => context.push(AppRoutes.socialEmailAddress),
                  ),
                ],
                SizedBox(height: 24.h),
                SettingsActionButton(
                  label: 'Continue',
                  enabled: hasEmail,
                  loading: _isSending,
                  onTap: _sendOtp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
