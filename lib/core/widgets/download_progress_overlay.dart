import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_colors.dart';
import '../widgets/loaders/themed_loader.dart';
import '../themes/app_typography.dart';
import '../utils/app_snackbar.dart';

import 'package:dio/dio.dart';

/// Global overlay for showing download progress with percentage.
/// Similar to Facebook/Instagram download notifications.
class DownloadProgressOverlay {
  DownloadProgressOverlay._();

  static OverlayEntry? _overlayEntry;
  static final ValueNotifier<int> _progressNotifier = ValueNotifier<int>(0);
  static Timer? _autoDismissTimer;
  static CancelToken? _cancelToken;

  /// Show the download progress overlay.
  /// Pass [cancelToken] to enable cancel button - caller must use it in dio.download().
  static void show(BuildContext? context, {CancelToken? cancelToken}) {
    _cancelToken = cancelToken;
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    _progressNotifier.value = 0;

    final overlayState = context != null
        ? (Overlay.maybeOf(context, rootOverlay: true) ??
              navigatorKey.currentState?.overlay)
        : navigatorKey.currentState?.overlay;

    if (overlayState == null) return;

    _overlayEntry?.remove();
    _overlayEntry = OverlayEntry(
      builder: (ctx) => _DownloadProgressBanner(
        progressNotifier: _progressNotifier,
        onCancel: _cancelToken != null
            ? () {
                _cancelToken?.cancel('User cancelled');
                dismiss();
              }
            : null,
      ),
    );
    overlayState.insert(_overlayEntry!);
  }

  /// Update the progress (0-100). Call this from onReceiveProgress.
  /// When progress reaches 100, overlay auto-dismisses after 1.5s.
  static void updateProgress(int progress) {
    final clamped = progress.clamp(0, 100);
    final wasComplete = _progressNotifier.value >= 100;
    _progressNotifier.value = clamped;

    if (clamped >= 100 && !wasComplete) {
      _autoDismissTimer?.cancel();
      _autoDismissTimer = Timer(const Duration(milliseconds: 1500), () {
        _autoDismissTimer = null;
        dismiss();
      });
    }
  }

  /// Dismiss the overlay and optionally show success message.
  static void dismissSuccess(BuildContext? context, {String? message}) {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    _overlayEntry?.remove();
    _overlayEntry = null;

    final ctx = context ?? navigatorKey.currentContext;
    if (ctx != null && message != null) {
      AppSnackbar.showSuccess(message, context: ctx);
    }
  }

  /// Dismiss the overlay without message.
  static void dismiss() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    _cancelToken = null;
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _DownloadProgressBanner extends StatelessWidget {
  const _DownloadProgressBanner({
    required this.progressNotifier,
    this.onCancel,
  });

  final ValueNotifier<int> progressNotifier;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: progressNotifier,
      builder: (context, progress, _) {
        // Position above main bottom nav (BottomNavBar ~69.h, SocialBottomNav ~65.h)
        final bottomNavHeight = 72.h;
        return Positioned(
          bottom:
              MediaQuery.of(context).padding.bottom + bottomNavHeight + 12.h,
          left: 24.w,
          right: 24.w,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: progress >= 100
                        ? Icon(
                            Icons.check_circle,
                            color: AppColors.dashboardPink,
                            size: 18.w,
                          )
                        : ThemedLoader(
                            size: 18.w,
                            strokeWidth: 2,
                            value: progress / 100,
                          ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          progress >= 100
                              ? 'Download complete'
                              : 'Downloading...',
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                          ),
                        ),
                        if (progress < 100)
                          Text(
                            '${100 - progress}% remaining',
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white70,
                              fontSize: 10.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onCancel != null && progress < 100)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: onCancel,
                      child: Text(
                        'Cancel',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.dashboardPink,
                          fontWeight: FontWeight.w600,
                          fontSize: 11.sp,
                        ),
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
