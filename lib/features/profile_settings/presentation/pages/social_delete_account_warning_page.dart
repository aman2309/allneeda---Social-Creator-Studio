import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import '../utils/profile_settings_helpers.dart';
import '../widgets/common/bullet_list.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';

const _kBullets = [
  "You won't be able to login and use any Allneeda services with that "
      "account.",
  'You will loose access to all your videos.',
  "Information that isn't stored in your account, such as direct "
      "messages, may still be visible to others.",
  "Information that isn't stored on Allneeda servers, such as drafts, "
      "will be removed. You won't be able to download such information "
      "after deleting your account.",
  "You won't be able to get a refund on any items you purchased or "
      "received.",
];

/// Second step of the delete-account flow: explains what deleting does and
/// asks the user to confirm before moving on to identity re-verification.
class SocialDeleteAccountWarningPage extends StatelessWidget {
  const SocialDeleteAccountWarningPage({super.key, required this.reasonKey});

  /// Reason key selected on the previous step, carried forward so it can be
  /// sent with the delete-account OTP request.
  final String reasonKey;

  @override
  Widget build(BuildContext context) {
    final fullName = watchFullName(context);

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          child: Column(
            children: [
              const SettingsHeader(title: 'Delete account'),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$fullName: Delete this account?',
                        style: AppTypography.h4.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text.rich(
                        TextSpan(
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            color: Colors.white.withValues(alpha: 0.7),
                            height: 1.5,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Your account will be deactivated for ',
                            ),
                            TextSpan(
                              text: '30 days',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(
                              text:
                                  " and won't be visible to the public. During "
                                  'deactivation, you can reactivate your '
                                  'Allneeda account anytime. After ',
                            ),
                            TextSpan(
                              text: '30 days',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(
                              text:
                                  ', your account and data will be deleted '
                                  'permanently.',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        'If you delete your account:',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      BulletList(
                        items: [
                          for (final bullet in _kBullets)
                            BulletItem(body: bullet),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Do you want to continue ?',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 20.h),
                child: SettingsActionButton(
                  label: 'Continue',
                  onTap: () => context.push(
                    AppRoutes.socialDeleteAccountVerifyEmail,
                    extra: reasonKey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
