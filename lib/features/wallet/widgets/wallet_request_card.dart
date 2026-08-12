import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';


class WalletRequestCard extends StatelessWidget {
  const WalletRequestCard({
    super.key,
    required this.count,
    this.onTap,
  });

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Container(
          height: 64.h,
          padding: EdgeInsets.symmetric(
            horizontal: 18.w,
          ),
          decoration: BoxDecoration(
            color: const Color(0xff171717),
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: const Color(0xff303030),
            ),
          ),
          child: Row(
            children: [
              Image.asset(
                "assets/images/request.png",
                width: 36.w,
                height: 36.w,
                fit: BoxFit.contain,
              ),

              SizedBox(width: 16.w),

              Text(
                "Requests",
                style: AppTypography.bodyMedium.copyWith(
                  color: const Color(0xffBDBDBD),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),

              SizedBox(width: 14.w),

              if (count > 0)
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: const BoxDecoration(
                    color: Color(0xffFF246B),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    count.toString(),
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

              const Spacer(),

              Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 24.w,
              ),
            ],
          ),
        ),
      ),
    );
  }
}