
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/wallet_model.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.wallet,
    required this.hideBalance,
    required this.onEyeTap,
  });

  final WalletModel? wallet;
  final bool hideBalance;
  final VoidCallback onEyeTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 182.h,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 18.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff299FF1),
            Color(0xffB33BC2),
            Color(0xffF9246B),
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 11,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Total balance",
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    SizedBox(width: 8.w),

                    GestureDetector(
                      onTap: onEyeTap,
                      child: Icon(
                        hideBalance
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white,
                        size: 22.w,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12.h),

                Text(
                  hideBalance
                      ? "•••••••"
                      : "\$${wallet?.balance.toStringAsFixed(2)}",
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 9.h,),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.15),
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        wallet?.currency ??'',
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                        size: 18.w,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 12.w),

          Expanded(
            flex: 9,
            child: Align(
              alignment: Alignment.centerRight,
              child: Image.asset(
                "assets/images/wallet.png",
                fit: BoxFit.contain,
                height: 145.h,
              ),
            ),
          ),
        ],
      ),
    );
  }
}