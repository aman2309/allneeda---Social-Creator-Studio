import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class WalletActionButton extends StatelessWidget {
  const WalletActionButton({
    super.key,
    required this.image,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final String image;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 122.h,
          padding: EdgeInsets.symmetric(
            horizontal: 8.w,
            vertical: 0.h,
          ),
          decoration: BoxDecoration(
            color: const Color(0xff111111),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              SizedBox(
                width: 58.w,
                height: 58.w,
                child: Image.asset(
                  image,
                  fit: BoxFit.contain,
                ),
              ),

              // SizedBox(height: 8.h),

              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.sp,
                  height: 1.2,
                ),
              ),

              // SizedBox(height: 7.h),

              // Subtitle
              if (subtitle != null)
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xffA6A6A6),
                    fontWeight: FontWeight.w400,
                    fontSize: 9.sp,
                    height: 1.2,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}