import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/reason_selection_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/time_frame_selection_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import '../utils/profile_settings_helpers.dart';
import '../widgets/common/settings_action_button.dart';
import '../widgets/common/settings_header.dart';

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

  DeactivationReason? _selectedReason;
  DeactivationTimeFrame? _selectedTimeFrame =
      TimeFrameSelectionBottomSheet.timeFrames.last; // defaults to "Manual"

  final _customReasonController = TextEditingController();
  final _feedbackController = TextEditingController();

  @override
  void dispose() {
    _customReasonController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _pickReason() async {
    final reason = await ReasonSelectionBottomSheet.show(
      context,
      selectedReasonId: _selectedReason?.id,
    );
    if (reason != null) setState(() => _selectedReason = reason);
  }

  Future<void> _pickTimeFrame() async {
    final timeFrame = await TimeFrameSelectionBottomSheet.show(
      context,
      selectedTimeFrameId: _selectedTimeFrame?.id,
    );
    if (timeFrame != null) setState(() => _selectedTimeFrame = timeFrame);
  }

  Future<void> _deactivateAccount() async {
    final isOtherReason = _selectedReason?.id == 'other';
    final reason = isOtherReason
        ? _customReasonController.text.trim()
        : (_selectedReason?.text ?? '');

    setState(() => _isDeactivating = true);
    try {
      final result = await sl<AuthRemoteDataSource>().deactivateVerify(
        reason: reason,
        timeFrame: _selectedTimeFrame?.id ?? 'Manual',
        howCanWeImprove: _feedbackController.text.trim(),
      );
      if (!mounted) return;

      await clearProviderCachesAndLogout(context);

      final message = result['message']?.toString();
      if (message != null && message.isNotEmpty) {
        AppSnackbar.showSuccess(message);
      }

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
    final fullName = watchFullName(context);
    final isOtherReason = _selectedReason?.id == 'other';

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SettingsHeader(
                    title: 'Deactivate account',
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
                  _SelectionRow(
                    label: 'Reason',
                    value: _selectedReason?.text ?? 'Select a reason',
                    onTap: _pickReason,
                  ),
                  if (isOtherReason) ...[
                    SizedBox(height: 12.h),
                    _FeedbackField(
                      controller: _customReasonController,
                      hintText: 'Tell us why you\'re leaving',
                      maxLines: 2,
                    ),
                  ],
                  SizedBox(height: 16.h),
                  _SelectionRow(
                    label: 'Reactivate after',
                    value: _selectedTimeFrame?.text ?? "I'll reactivate myself",
                    onTap: _pickTimeFrame,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'How can we improve? (optional)',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _FeedbackField(
                    controller: _feedbackController,
                    hintText: 'Share your feedback with us',
                    maxLines: 3,
                  ),
                  SizedBox(height: 24.h),
                  SettingsActionButton(
                    label: 'Deactivate account',
                    color: AppColors.brandRed,
                    loading: _isDeactivating,
                    onTap: _deactivateAccount,
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionRow extends StatelessWidget {
  const _SelectionRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    value,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.6),
              size: 22.w,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackField extends StatelessWidget {
  const _FeedbackField({
    required this.controller,
    required this.hintText,
    required this.maxLines,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            color: Colors.white.withValues(alpha: 0.4),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 14.h,
          ),
        ),
      ),
    );
  }
}
