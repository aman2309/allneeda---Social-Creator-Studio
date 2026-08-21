import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../themes/app_colors.dart';

/// A plain radio dot — filled pink when [selected], outlined otherwise.
class RadioIndicator extends StatelessWidget {
  const RadioIndicator({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18.w,
      height: 18.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? null : Colors.transparent,
        border: Border.all(
          color: selected
              ? AppColors.dashboardPink
              : Colors.white.withValues(alpha: 0.5),
          width: 2.w,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.dashboardPink,
                ),
              ),
            )
          : null,
    );
  }
}
