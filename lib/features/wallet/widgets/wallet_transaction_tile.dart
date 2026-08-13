import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';


class WalletTransactionTile extends StatelessWidget {
  const WalletTransactionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.date,
    required this.amount,
    required this.isCredit,
    this.onTap,
    this.showDivider = true,
  });

  final String icon;
  final String title;
  final String date;
  final String amount;
  final bool isCredit;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: 14.h,
              ),
              child: Row(
                children: [
                  /// Icon
                  Container(
                    width: 52.w,
                    height: 52.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B1B1B),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Center(
                      child: Image.asset(
                        icon,
                        width: 24.w,
                        height: 24.w,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) {
                          return Icon(
                            Icons.account_balance_wallet_outlined,
                            color: Colors.white,
                            size: 22.w,
                          );
                        },
                      ),
                    ),
                  ),

                  SizedBox(width: 14.w),

                  /// Title + Date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: 5.h),

                        Text(
                          date,
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white54,
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 10.w),

                  /// Amount
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        amount,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: isCredit
                              ? const Color(0xFF2ED573)
                              : const Color(0xFFFF5C5C),
                        ),
                      ),

                      SizedBox(height: 4.h),

                      Icon(
                        isCredit
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded,
                        size: 16.w,
                        color: isCredit
                            ? const Color(0xFF2ED573)
                            : const Color(0xFFFF5C5C),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (showDivider)
              Divider(
                color: Colors.white.withValues(alpha: .06),
                height: 1,
                thickness: 1,
              ),
          ],
        ),
      ),
    );
  }
}