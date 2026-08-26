import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_try_option_pill.dart';

/// Try options banner - one glass container for all pills
class SocialTryOptionsBanner extends StatelessWidget {
  const SocialTryOptionsBanner({
    super.key,
    required this.options,
    this.selectedIndex,
    required this.onOptionTap,
  });

  final List<String> options;
  final int? selectedIndex;
  final ValueChanged<int> onOptionTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45.25.h,
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < options.length; i++) ...[
            SocialTryOptionPill(
              text: options[i],
              isSelected: selectedIndex == i,
              onTap: () => onOptionTap(i),
            ),
            if (i < options.length - 1) SizedBox(width: 15.w),
          ],
        ],
      ),
    );
  }
}
