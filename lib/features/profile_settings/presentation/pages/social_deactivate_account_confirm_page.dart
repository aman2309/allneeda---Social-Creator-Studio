import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/services/logout_service.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// Final step of the deactivate-account flow — the actual deactivation
/// happens here.
class SocialDeactivateAccountConfirmPage extends StatefulWidget {
  const SocialDeactivateAccountConfirmPage({super.key});

  @override
  State<SocialDeactivateAccountConfirmPage> createState() =>
      _SocialDeactivateAccountConfirmPageState();
}

class _SocialDeactivateAccountConfirmPageState
    extends State<SocialDeactivateAccountConfirmPage> {
  bool _isDeactivating = false;

  Future<void> _deactivateAccount() async {
    setState(() => _isDeactivating = true);
    try {
      // TODO(backend): deactivateVerify still requires reason/timeFrame/
      // howCanWeImprove, but this flow no longer collects them. Remove
      // these placeholders once the endpoint accepts an empty payload.
      await sl<AuthRemoteDataSource>().deactivateVerify(
        reason: '',
        timeFrame: '',
        howCanWeImprove: '',
      );
      if (!mounted) return;

      context.read<SocialReelProvider>().clearCacheOnLogout();
      context.read<StoryProvider>().clearCacheOnLogout();
      context.read<ProfileProvider>().clearCacheOnLogout();
      await LogoutService.clearAllOnLogout();

      if (mounted) context.go(AppRoutes.login);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeactivating = false);
      AppSnackbar.showError(
        'Deactivate failed: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = context.watch<ProfileProvider>().userProfile;
    final fullName = userProfile == null
        ? ''
        : '${userProfile.firstName} ${userProfile.lastName}'.trim();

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
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20.w,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Text(
                      'Deactivate account',
                      style: AppTypography.h3.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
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
                      const TextSpan(
                        text: 'Tapping "Deactivate account" will ',
                      ),
                      const TextSpan(text: 'deactivate Allneeda account\n'),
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
                GestureDetector(
                  onTap: _isDeactivating ? null : _deactivateAccount,
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: AppColors.brandRed,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: _isDeactivating
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Deactivate account',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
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
