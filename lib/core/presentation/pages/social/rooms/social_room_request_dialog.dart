import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Dialog shown when user sends a request to join a private room
class SocialRoomRequestDialog extends StatelessWidget {
  const SocialRoomRequestDialog({super.key, required this.isRequestSent});

  final bool isRequestSent;

  /// Show the request sent dialog for 2 seconds, then show request accepted dialog
  static Future<void> showRequestFlow(BuildContext context) async {
    // Show first dialog (request sent)
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) =>
          const SocialRoomRequestDialog(isRequestSent: true),
    );

    // Wait 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    if (!context.mounted) return;

    // Close first dialog
    Navigator.of(context).pop();

    // Show second dialog (request accepted)
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) =>
          const SocialRoomRequestDialog(isRequestSent: false),
    );

    // Wait 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    if (!context.mounted) return;

    // Close second dialog
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 0.w),
      child: Container(
        width: 315.w,
        height: 280.h,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 75.w,
              top: isRequestSent ? 0 : 26.h,
              child: Image.asset(
                isRequestSent
                    ? 'assets/images/dialogs/request_sent_dialog.png'
                    : 'assets/images/dialogs/request_accepted_dialog.png',
                width: 165.w,
                height: 165.h,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 165.w,
                    height: 165.h,
                    color: Colors.grey[300],
                    child: Icon(
                      Icons.image_not_supported,
                      size: 50.w,
                      color: Colors.grey[600],
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: isRequestSent ? 175.h : 205.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isRequestSent
                        ? 'Request sent to Room Owner'
                        : 'Request Accepted',
                    style: AppTypography.h3.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.2.sp,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (isRequestSent) ...[
                    SizedBox(height: 4.h),
                    Text(
                      'Will notify you an update',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.61),
                        letterSpacing: 0.2.sp,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
