import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Shows a processing dialog while account deactivation is in progress.
/// Caller is responsible for closing the dialog (Navigator.pop) and navigating to login.
Future<void> showSocialDeactivateAccountProcessingDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (_) => const SocialDeactivateAccountProcessingDialog(),
  );
}

/// Processing dialog shown while account deactivation is in progress
class SocialDeactivateAccountProcessingDialog extends StatelessWidget {
  const SocialDeactivateAccountProcessingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 40.w,
              height: 40.w,
              child: ThemedLoader(
                color: const Color(0xFF2A2E55),
                strokeWidth: 4.w,
              ),
            ),
            SizedBox(width: 19.w),
            Text(
              'Deactivating',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 25.sp,
                fontWeight: FontWeight.w500,
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
