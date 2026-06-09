import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../themes/app_colors.dart';

/// Themed loading indicator used consistently across the app.
/// Uses app brand colors and supports light/dark background variants.
class ThemedLoader extends StatelessWidget {
  const ThemedLoader({
    super.key,
    this.size,
    this.color,
    this.useLightColor = false,
    this.strokeWidth,
    this.value,
  });

  /// Size of the circular indicator. Defaults to 40.w.
  final double? size;

  /// Override color. When null, uses [AppColors.dashboardPink] or white
  /// when [useLightColor] is true.
  final Color? color;

  /// When true, uses white color (for dark backgrounds like camera, overlays).
  final bool useLightColor;

  /// Stroke width. Defaults to 3.w.
  final double? strokeWidth;

  /// Optional progress value (0.0 to 1.0). When null, shows indeterminate.
  final double? value;

  /// Small loader for buttons (white on primary, primary on secondary).
  const ThemedLoader.small({
    super.key,
    this.color,
    this.strokeWidth = 2,
  })  : size = 20,
        useLightColor = false,
        value = null;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ??
        (useLightColor ? Colors.white : AppColors.dashboardPink);
    final indicatorSize = size ?? 40.w;
    final effectiveStrokeWidth = strokeWidth ?? 3.w;

    return SizedBox(
      width: indicatorSize,
      height: indicatorSize,
      child: CircularProgressIndicator(
        strokeWidth: effectiveStrokeWidth,
        value: value,
        valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
      ),
    );
  }
}

/// Themed linear progress indicator (e.g. for audio recording).
class ThemedLinearProgress extends StatelessWidget {
  const ThemedLinearProgress({
    super.key,
    this.value,
    this.color,
    this.backgroundColor,
    this.minHeight,
  });

  final double? value;
  final Color? color;
  final Color? backgroundColor;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: value,
      valueColor: AlwaysStoppedAnimation<Color>(
        color ?? AppColors.dashboardPink,
      ),
      backgroundColor: backgroundColor,
      minHeight: minHeight,
    );
  }
}
