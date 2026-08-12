import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';


class AmountChip extends StatelessWidget {
  const AmountChip({
    super.key,
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  final double amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 220),
        alignment: Alignment.center,
        width: 70.w,
        height: 40.h,
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xffFF2F77)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: selected
                ? const Color(0xffFF2F77)
                : const Color(0xff2A2A2A),
          ),
        ),
        child: Text(
          "\$${amount.toInt()}",
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16.sp,
          ),
        ),
      ),
    );
  }
}