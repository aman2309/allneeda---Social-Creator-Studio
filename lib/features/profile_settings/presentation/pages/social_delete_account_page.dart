import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/radio_indicator.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import '../utils/profile_settings_helpers.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';

class _Reason {
  const _Reason({required this.key, required this.label});

  final String key;
  final String label;
}

/// First step of the delete-account flow: pick a reason before continuing
/// on to the warning / verify / final-confirm steps.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  static const _defaultReasons = [
    _Reason(key: 'leaving_temporarily', label: 'I am leaving temporarily'),
    _Reason(key: 'too_much_time', label: 'I am on Allneeda too much'),
    _Reason(key: 'safety_privacy', label: 'Safety & privacy concerns'),
    _Reason(key: 'irrelevant_ads', label: 'Too many irrelevant ads'),
    _Reason(key: 'trouble_getting_started', label: 'Trouble getting started'),
    _Reason(key: 'multiple_accounts', label: 'I have multiple accounts'),
    _Reason(key: 'other', label: 'Another reason'),
  ];

  List<_Reason> _reasons = [];
  bool _isLoadingReasons = true;
  String? _selectedReasonKey;

  @override
  void initState() {
    super.initState();
    _loadReasons();
  }

  /// Reads `data.reasons` from the delete-account-info response.
  List<_Reason>? _parseReasons(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map) return null;
    final reasons = data['reasons'];
    if (reasons is! List || reasons.isEmpty) return null;

    final parsed = reasons
        .whereType<Map>()
        .map(
          (r) => _Reason(
            key: (r['key'] ?? '').toString().trim(),
            label: (r['label'] ?? '').toString().trim(),
          ),
        )
        .where((r) => r.key.isNotEmpty && r.label.isNotEmpty)
        .toList();
    return parsed.isNotEmpty ? parsed : null;
  }

  Future<void> _loadReasons() async {
    final reasons = await loadListWithFallback(
      fetch: () => sl<AuthRemoteDataSource>().getDeleteAccountInfo(),
      parse: _parseReasons,
      defaults: _defaultReasons,
    );
    if (!mounted) return;
    setState(() {
      _reasons = reasons;
      _isLoadingReasons = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          child: Column(
            children: [
              const SettingsHeader(title: 'Delete account'),
              SizedBox(height: 24.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Before you go, can we help ?',
                      style: AppTypography.h4.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Let us know why are you thinking of leaving so we can '
                      'help with common issues and improve the app for the '
                      'community. You can skip this step.',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        color: Colors.white.withValues(alpha: 0.6),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: _isLoadingReasons
                    ? const _ReasonsShimmer()
                    : ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        itemCount: _reasons.length,
                        separatorBuilder: (_, __) => SizedBox(height: 10.h),
                        itemBuilder: (context, index) {
                          final reason = _reasons[index];
                          final isSelected = reason.key == _selectedReasonKey;
                          return InkWell(
                            borderRadius: BorderRadius.circular(12.r),
                            onTap: () =>
                                setState(() => _selectedReasonKey = reason.key),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 16.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      reason.label,
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontSize: 14.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  RadioIndicator(selected: isSelected),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 20.h),
                child: SettingsActionButton(
                  label: 'Continue',
                  enabled: _selectedReasonKey != null,
                  onTap: () => context.push(
                    AppRoutes.socialDeleteAccountWarning,
                    extra: _selectedReasonKey,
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

/// Placeholder shown in place of the reason list while
/// `getDeleteAccountInfo()` is loading.
class _ReasonsShimmer extends StatelessWidget {
  const _ReasonsShimmer();

  @override
  Widget build(BuildContext context) {
    return ShimmerListLoader(
      itemCount: 7,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(bottom: 10.h),
        child: Container(
          height: 54.h,
          decoration: BoxDecoration(
            color: ShimmerListLoader.childColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }
}
