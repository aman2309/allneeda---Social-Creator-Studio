import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';


class WalletActionButton extends StatelessWidget {
  const WalletActionButton({
    super.key,
    required this.image,
    required this.title,
    required this.onTap,
  });

  final String image;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(50.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60.w,
                height: 60.w,
                decoration: BoxDecoration(
                  color: const Color(0xff171717),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xff313131),
                    width: 1.4,
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    image,
                    width: 24.w,
                    height: 24.w,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              SizedBox(height: 12.h),

              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.sp,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}