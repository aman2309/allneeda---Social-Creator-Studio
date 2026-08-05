import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class WalletCoinCard extends StatelessWidget {
  const WalletCoinCard({
    super.key,
    required this.coins,
    this.onTap,
  });

  final int coins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(100.r),
          child: Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: const Color(0xFF171717),
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(
                color: const Color(0xFF323232),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  "assets/images/coin.png",
                  width: 28.w,
                  height: 28.w,
                  fit: BoxFit.contain,
                ),

                SizedBox(width: 12.w),

                Text(
                  "Coins",
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xffBDBDBD),
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(width: 14.w),

                Container(
                  width: 1,
                  height: 24.h,
                  color: Colors.white24,
                ),

                SizedBox(width: 14.w),

                Text(
                  _formatCoins(coins),
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(width: 10.w),

                Icon(
                  Icons.chevron_right,
                  color: Colors.white,
                  size: 24.w,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatCoins(int value) {
    return value.toString();
  }
}