import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_colors.dart';
import '../widgets/loaders/themed_loader.dart';
import '../themes/app_typography.dart';
import '../utils/app_snackbar.dart';

/// Overlay for showing upload progress (reel, story, profile picture, etc.).
/// Similar to Facebook/Instagram upload notifications.
class UploadProgressOverlay {
  UploadProgressOverlay._();

  static OverlayEntry? _overlayEntry;
  static final ValueNotifier<int?> _progressNotifier = ValueNotifier<int?>(
    null,
  );

  /// Show indeterminate upload overlay (no percentage).
  static void showIndeterminate(BuildContext? context, {String? message}) {
    _progressNotifier.value = null;

    final overlayState = context != null
        ? Overlay.of(context)
        : (navigatorKey.currentState?.overlay);

    if (overlayState == null) return;

    _overlayEntry?.remove();
    _overlayEntry = OverlayEntry(
      builder: (ctx) => _UploadProgressBanner(
        progressNotifier: _progressNotifier,
        message: message ?? 'Uploading...',
      ),
    );
    overlayState.insert(_overlayEntry!);
  }

  /// Update progress (0-100). Use null for indeterminate.
  static void updateProgress(int? progress) {
    _progressNotifier.value = progress;
  }

  /// Dismiss overlay and optionally show success message.
  static void dismissSuccess(BuildContext? context, {String? message}) {
    _overlayEntry?.remove();
    _overlayEntry = null;

    final ctx = context ?? navigatorKey.currentContext;
    if (ctx != null && message != null) {
      AppSnackbar.showSuccess(message, context: ctx);
    }
  }

  /// Dismiss overlay without message.
  static void dismiss() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _UploadProgressBanner extends StatelessWidget {
  const _UploadProgressBanner({
    required this.progressNotifier,
    this.message = 'Uploading...',
  });

  final ValueNotifier<int?> progressNotifier;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: progressNotifier,
      builder: (context, progress, _) {
        return Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16.w,
          right: 16.w,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: ThemedLoader(
                      size: 24.w,
                      strokeWidth: 2,
                      value: progress != null && progress < 100
                          ? progress / 100
                          : null,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          progress != null && progress >= 100
                              ? 'Upload complete'
                              : message,
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                        if (progress != null && progress < 100)
                          Text(
                            '$progress%',
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white70,
                              fontSize: 12.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
