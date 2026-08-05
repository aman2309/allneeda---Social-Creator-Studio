import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/coin_transaction_model.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class CoinBreakdownCard extends StatelessWidget {
  const CoinBreakdownCard({
    super.key,
    required this.transactions,
    required this.isLoading,
  });

  final List<CoinTransactionModel> transactions;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xff2F2F2F),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18,vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Coins breakdown",
              style: AppTypography.bodyMedium.copyWith(
                color: const Color(0xffBDBDBD),
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 20.h),

            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (transactions.isEmpty)
              SizedBox(
                height: 120.h,
                child: Center(
                  child: Text(
                    "No transactions found",
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white54,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length,
                separatorBuilder: (_, __) => Divider(
                  color: Colors.white.withOpacity(.08),
                  height: 26.h,
                ),
                itemBuilder: (_, index) {
                  final item = transactions[index];

                  return _CoinTransactionTile(
                    item: item,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _CoinTransactionTile extends StatelessWidget {
  const _CoinTransactionTile({
    required this.item,
  });

  final CoinTransactionModel item;

  @override
  Widget build(BuildContext context) {
    final bool recharge =
        item.category.toLowerCase() == "recharge";

    return Row(
      children: [
        Container(
          width: 38.w,
          height: 38.w,
          decoration: const BoxDecoration(
            color: Color(0xff2A2A2A),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Image.asset(
              recharge
                  ? "assets/images/request.png"
                  : "assets/images/social/challenge/gift.webp",
              width: 20.w,
              height: 20.w,
            ),
          ),
        ),

        SizedBox(width: 16.w),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                recharge ? "Recharge" : "LIVE gift",
                style:
                AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),

              SizedBox(height: 4.h),

              Text(
                DateFormat("dd MMMM, yyyy")
                    .format(item.createdAt),
                style:
                AppTypography.bodyMedium.copyWith(
                  color: Colors.white54,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
        ),

        Text(
          item.isCredit
              ? "+${item.coins}"
              : "-${item.coins}",
          style:
          AppTypography.bodyMedium.copyWith(
            color: item.isCredit
                ? const Color(0xff3BB54A)
                : const Color(0xffFF5A52),
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}