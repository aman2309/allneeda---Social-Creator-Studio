import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../themes/app_colors.dart';

/// A plain radio dot — filled [activeColor] (pink by default) when
/// [selected], outlined otherwise.
class RadioIndicator extends StatelessWidget {
  const RadioIndicator({
    super.key,
    required this.selected,
    this.activeColor,
    this.size,
    this.dotSize,
    this.borderWidth,
    this.unselectedBorderColor,
    this.backgroundColor,
  });

  final bool selected;
  final Color? activeColor;
  final double? size;
  final double? dotSize;
  final double? borderWidth;
  final Color? unselectedBorderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final effectiveActiveColor = activeColor ?? AppColors.dashboardPink;
    final effectiveSize = size ?? 18.w;
    final effectiveDotSize = dotSize ?? effectiveSize * (8 / 18);

    return Container(
      width: effectiveSize,
      height: effectiveSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? (selected ? null : Colors.transparent),
        border: Border.all(
          color: selected
              ? effectiveActiveColor
              : (unselectedBorderColor ?? Colors.white.withValues(alpha: 0.5)),
          width: borderWidth ?? 2.w,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: effectiveDotSize,
                height: effectiveDotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: effectiveActiveColor,
                ),
              ),
            )
          : null,
    );
  }
}
