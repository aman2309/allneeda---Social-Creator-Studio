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
import '../utils/profile_settings_helpers.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';

/// Final step of the delete-account flow — the actual deletion happens here.
class SocialDeleteAccountConfirmPage extends StatefulWidget {
  const SocialDeleteAccountConfirmPage({super.key});

  @override
  State<SocialDeleteAccountConfirmPage> createState() =>
      _SocialDeleteAccountConfirmPageState();
}

class _SocialDeleteAccountConfirmPageState
    extends State<SocialDeleteAccountConfirmPage> {
  bool _isDeleting = false;

  Future<void> _deleteAccount() async {
    setState(() => _isDeleting = true);
    try {
      final response = await sl<AuthRemoteDataSource>().confirmDeleteAccount();
      if (!mounted) return;

      final message =
          response['message'] as String? ?? 'Account deleted successfully';
      AppSnackbar.showSuccess(message, context: context);
      await clearProviderCachesAndLogout(context);

      if (mounted) context.go(AppRoutes.login);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      final message = e is AppException ? e.message : 'Delete failed: $e';
      AppSnackbar.showError(message, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullName = watchFullName(context);

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SettingsHeader(
                  title: 'Delete account',
                  padding: EdgeInsets.fromLTRB(0, 10.h, 0, 0),
                ),
                SizedBox(height: 24.h),
                Text.rich(
                  TextSpan(
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.7),
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(text: 'Tapping "Delete account" will '),
                      const TextSpan(text: 'delete Allneeda account\n'),
                      TextSpan(
                        text: fullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                SettingsActionButton(
                  label: 'Delete account',
                  loading: _isDeleting,
                  onTap: _deleteAccount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
