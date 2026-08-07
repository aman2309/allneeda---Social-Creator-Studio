import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';


class PaymentSectionTitle extends StatelessWidget {
  const PaymentSectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onTap,
  });

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppTypography.bodyMedium.copyWith(
            color:Color(0xffAFAFAF),
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),

        const Spacer(),

        if (action != null)
          GestureDetector(
            onTap: onTap,
            child: Text(
              action!,
              style:
              AppTypography.bodyMedium.copyWith(
                color: const Color(0xffFF2F77),
                fontWeight: FontWeight.w700,
                fontSize: 16.sp,
              ),
            ),
          ),
      ],
    );
  }
}