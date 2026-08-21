import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// First step of the deactivate-account flow: explains what deactivating
/// does and asks the user to confirm before moving on to identity
/// re-verification.
class SocialDeactivateAccountPage extends StatefulWidget {
  const SocialDeactivateAccountPage({super.key});

  @override
  State<SocialDeactivateAccountPage> createState() =>
      _SocialDeactivateAccountPageState();
}

class _SocialDeactivateAccountPageState
    extends State<SocialDeactivateAccountPage> {
  static const _defaultBullets = [
    'No one will see your account and content.',
    "Information that isn't stored in your account, such as direct "
        'messages, may still be visible to others.',
    'Allneeda will continue to keep your data so that you can recover it '
        'when you reactivate your account.',
    'You can reactivate your account and recover all content anytime by '
        'using the same login details.',
  ];

  List<String> _bullets = List<String>.from(_defaultBullets);

  @override
  void initState() {
    super.initState();
    _loadDeactivateInfo();
  }

  /// Picks a non-empty string list from common API shapes (`data` wrapper optional).
  List<String>? _parseBullets(Map<String, dynamic> json) {
    Map<String, dynamic> map = json;
    final nested = json['data'];
    if (nested is Map<String, dynamic>) {
      map = nested;
    }
    const keys = [
      'bullets',
      'items',
      'points',
      'messages',
      'infoItems',
      'keyPoints',
      'highlights',
    ];
    for (final key in keys) {
      final v = map[key];
      if (v is List && v.isNotEmpty) {
        final strings = v
            .map((e) => e.toString())
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (strings.isNotEmpty) {
          return strings;
        }
      }
    }
    return null;
  }

  Future<void> _loadDeactivateInfo() async {
    try {
      final raw = await sl<AuthRemoteDataSource>().getDeactivateInfo();
      if (!mounted) return;
      final bullets = _parseBullets(raw);
      if (bullets != null && bullets.isNotEmpty) {
        setState(() => _bullets = bullets);
      }
    } catch (_) {
      // Keep default copy on failure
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
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 0),
                child: Row(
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
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 20.h),
                  child: Column(
                    children: [
                      Icon(
                        Icons.block_rounded,
                        size: 64.w,
                        color: AppColors.brandRed,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        '$fullName: Deactivate this account?',
                        textAlign: TextAlign.center,
                        style: AppTypography.h4.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'If you deactivate your account:',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      for (final bullet in _bullets)
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '• ',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  bullet,
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontSize: 13.sp,
                                    color: Colors.white.withValues(alpha: 0.7),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 20.h),
                child: GestureDetector(
                  onTap: () => context.push(
                    AppRoutes.socialDeactivateAccountVerifyIdentity,
                  ),
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: AppColors.brandRed,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Proceed',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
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
