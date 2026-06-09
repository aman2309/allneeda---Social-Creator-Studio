import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../themes/app_colors.dart';
import '../themes/app_typography.dart';

/// Global navigator key for showing snackbars from anywhere
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// When false, HTTP error snackbars (status outside 200–300) from the network interceptor are suppressed.
bool showServerErrorToasts = true;

/// Snackbar utility class for showing error and success messages
class AppSnackbar {
  AppSnackbar._();

  /// Show server/API error snackbar (gated by [showServerErrorToasts]).
  static void showServerError(String message, {BuildContext? context}) {
    if (!showServerErrorToasts) {
      debugPrint('AppSnackbar (server error suppressed): $message');
      return;
    }
    showError(message, context: context);
  }

  /// Show error snackbar
  static void showError(String message, {BuildContext? context}) {
    _show(
      message: message,
      backgroundColor: AppColors.lightBlack,
      icon: Icons.error_outline,
      context: context,
    );
  }
  /// Show error snackbar
  static void showErrorBottom(String message, {BuildContext? context}) {
    _showBottom(
      message: message,
      backgroundColor: AppColors.lightBlack,
      icon: Icons.error_outline,
      context: context,
    );
  }

  /// Show success snackbar
  static void showSuccess(String message, {BuildContext? context}) {
    _show(
      message: message,
      backgroundColor: AppColors.lightBlack,
      icon: Icons.check_circle_outline,
      context: context,
    );
  }

  /// Show warning snackbar
  static void showWarning(String message, {BuildContext? context}) {
    _show(
      message: message,
      backgroundColor: AppColors.lightBlack,
      icon: Icons.warning_amber_rounded,
      context: context,
    );
  }

  /// Show info snackbar
  static void showInfo(String message, {BuildContext? context}) {
    _show(
      message: message,
      backgroundColor: AppColors.lightBlack,
      icon: Icons.info_outline,
      context: context,
    );
  }

  /// Internal method to show snackbar
  static void _show({
    required String message,
    required Color backgroundColor,
    required IconData icon,
    BuildContext? context,
  }) {
    BuildContext? ctx = context ?? navigatorKey.currentContext;
    if (ctx == null) {
      debugPrint('AppSnackbar: No context available to show snackbar');
      return;
    }

    // Try to use the provided context, but fall back to navigatorKey if it fails
    try {
      _showSnackBarWithContext(ctx, message, backgroundColor, icon);
    } catch (e) {
      // If the provided context is deactivated, try using navigatorKey context
      if (context != null && context != navigatorKey.currentContext) {
        final fallbackCtx = navigatorKey.currentContext;
        if (fallbackCtx != null) {
          try {
            _showSnackBarWithContext(fallbackCtx, message, backgroundColor, icon);
          } catch (_) {
            debugPrint('AppSnackbar: Failed to show snackbar - context is deactivated');
          }
        } else {
          debugPrint('AppSnackbar: Failed to show snackbar - no fallback context available');
        }
      } else {
        debugPrint('AppSnackbar: Failed to show snackbar - context is deactivated');
      }
    }
  }
  /// Internal method to show snackbar bottom
  static void _showBottom({
    required String message,
    required Color backgroundColor,
    required IconData icon,
    BuildContext? context,
  }) {
    BuildContext? ctx = context ?? navigatorKey.currentContext;
    if (ctx == null) {
      debugPrint('AppSnackbar: No context available to show snackbar');
      return;
    }

    // Try to use the provided context, but fall back to navigatorKey if it fails
    try {
      _showSnackBarBottom(ctx, message, backgroundColor, icon);
    } catch (e) {
      // If the provided context is deactivated, try using navigatorKey context
      if (context != null && context != navigatorKey.currentContext) {
        final fallbackCtx = navigatorKey.currentContext;
        if (fallbackCtx != null) {
          try {
            _showSnackBarBottom(fallbackCtx, message, backgroundColor, icon);
          } catch (_) {
            debugPrint('AppSnackbar: Failed to show snackbar - context is deactivated');
          }
        } else {
          debugPrint('AppSnackbar: Failed to show snackbar - no fallback context available');
        }
      } else {
        debugPrint('AppSnackbar: Failed to show snackbar - context is deactivated');
      }
    }
  }

  /// Helper method to show snackbar with a specific context
  // static void _showSnackBarWithContext(
  //   BuildContext ctx,
  //   String message,
  //   Color backgroundColor,
  //   IconData icon,
  // ) {
  //   ScaffoldMessenger.of(ctx).clearSnackBars();
  //   ScaffoldMessenger.of(ctx).showSnackBar(
  //     SnackBar(
  //       content: Row(
  //         children: [
  //           Icon(
  //             icon,
  //             color: AppColors.brandRed,
  //             size: 20.w,
  //           ),
  //           SizedBox(width: 12.w),
  //           Expanded(
  //             child: Text(
  //               message,
  //               style: AppTypography.bodyMedium.copyWith(
  //                 color: Colors.white,
  //                 fontSize: 14.sp,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       backgroundColor: backgroundColor,
  //       behavior: SnackBarBehavior.floating,
  //       margin: EdgeInsets.all(16.w),
  //       duration: const Duration(seconds: 3),
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(8.r),
  //       ),
  //     ),
  //   );
  // }

  static void _showSnackBarWithContext(
      BuildContext ctx,
      String message,
      Color backgroundColor,
      IconData icon,
      ) {
    ScaffoldMessenger.of(ctx).clearSnackBars();

    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: AppColors.brandRed, size: 20.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,

        // 🔥 FINAL FIX
        margin: EdgeInsets.fromLTRB(
          16.w,
          MediaQuery.of(ctx).padding.top + 16,
          16.w,
          MediaQuery.of(ctx).size.height * 0.76,
        ),

        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }

  static void _showSnackBarBottom(
      BuildContext ctx,
      String message,
      Color backgroundColor,
      IconData icon,
      ) {
    ScaffoldMessenger.of(ctx).clearSnackBars();

    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: AppColors.brandRed, size: 20.w),

            SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,

        /// 🔥 IMPORTANT (BOTTOM POSITION)
        margin: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: 0, // 👈 adjust if needed
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

