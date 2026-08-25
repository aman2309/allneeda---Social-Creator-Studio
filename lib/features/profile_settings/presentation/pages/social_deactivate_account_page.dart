import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import '../utils/profile_settings_helpers.dart';
import '../widgets/common/bullet_list.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';

class _DeactivateWarning {
  const _DeactivateWarning({required this.title, required this.description});

  final String title;
  final String description;
}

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
  static const _defaultWarnings = [
    _DeactivateWarning(
      title: 'No One Will See Your Account',
      description:
          'Your profile and content will be hidden from everyone until '
          'you reactivate.',
    ),
    _DeactivateWarning(
      title: 'Some Content May Still Be Visible',
      description:
          "Information that isn't stored in your account, such as "
          "messages you've sent, may still be visible to others.",
    ),
    _DeactivateWarning(
      title: 'We Keep Your Data Safe',
      description:
          'Allneeda will keep your data so everything is exactly as you '
          'left it when you come back.',
    ),
    _DeactivateWarning(
      title: 'Reactivate Anytime',
      description:
          'Simply log back in with the same phone number or email to '
          'reactivate your account and restore your content.',
    ),
  ];

  List<_DeactivateWarning> _warnings = [];
  bool _isLoadingWarnings = true;

  @override
  void initState() {
    super.initState();
    _loadDeactivateInfo();
  }

  /// Reads `data.steps[0].warnings` from the deactivate-info response.
  List<_DeactivateWarning>? _parseWarnings(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map) return null;
    final steps = data['steps'];
    if (steps is! List || steps.isEmpty) return null;
    final firstStep = steps.first;
    if (firstStep is! Map) return null;
    final warnings = firstStep['warnings'];
    if (warnings is! List || warnings.isEmpty) return null;

    final parsed = warnings
        .whereType<Map>()
        .map(
          (w) => _DeactivateWarning(
            title: (w['title'] ?? '').toString().trim(),
            description: (w['description'] ?? '').toString().trim(),
          ),
        )
        .where((w) => w.title.isNotEmpty || w.description.isNotEmpty)
        .toList();
    return parsed.isNotEmpty ? parsed : null;
  }

  Future<void> _loadDeactivateInfo() async {
    final warnings = await loadListWithFallback(
      fetch: () => sl<AuthRemoteDataSource>().getDeactivateInfo(),
      parse: _parseWarnings,
      defaults: _defaultWarnings,
    );
    if (!mounted) return;
    setState(() {
      _warnings = warnings;
      _isLoadingWarnings = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fullName = watchFullName(context);

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          child: Column(
            children: [
              const SettingsHeader(title: 'Deactivate account'),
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
                      if (_isLoadingWarnings)
                        const _WarningsShimmer()
                      else
                        BulletList(
                          spacing: 14.h,
                          items: [
                            for (final warning in _warnings)
                              BulletItem(
                                title: warning.title.isEmpty
                                    ? null
                                    : warning.title,
                                body: warning.description,
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 20.h),
                child: SettingsActionButton(
                  label: 'Proceed',
                  color: AppColors.brandRed,
                  onTap: () =>
                      context.push(AppRoutes.socialDeactivateAccountConfirm),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder shown in place of the warning bullets while
/// `getDeactivateInfo()` is loading.
class _WarningsShimmer extends StatelessWidget {
  const _WarningsShimmer();

  @override
  Widget build(BuildContext context) {
    return ShimmerListLoader(
      itemCount: 4,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(bottom: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 6.w,
              height: 6.w,
              margin: EdgeInsets.only(top: 6.h, right: 8.w),
              decoration: BoxDecoration(
                color: ShimmerListLoader.childColor,
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 160.w,
                    height: 13.h,
                    decoration: BoxDecoration(
                      color: ShimmerListLoader.childColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Container(
                    width: double.infinity,
                    height: 11.h,
                    decoration: BoxDecoration(
                      color: ShimmerListLoader.childColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    width: 220.w,
                    height: 11.h,
                    decoration: BoxDecoration(
                      color: ShimmerListLoader.childColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
