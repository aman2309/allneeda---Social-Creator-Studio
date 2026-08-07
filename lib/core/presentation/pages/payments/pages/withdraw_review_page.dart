import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:provider/provider.dart';

import 'package:slide_to_act/slide_to_act.dart';

class WithdrawReviewPage extends StatefulWidget {
  const WithdrawReviewPage({super.key});

  @override
  State<WithdrawReviewPage> createState() => _WithdrawReviewPageState();
}

class _WithdrawReviewPageState extends State<WithdrawReviewPage> {

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (_, controller, __) {

        final transaction =
            controller.confirmWithdrawResponse!.transaction;

        final account =
            controller.confirmWithdrawResponse!
                .receivingAccount;

        final wallet =
            controller.confirmWithdrawResponse!
                .wallet;

        return Scaffold(
          backgroundColor: Colors.black,

          body: SafeArea(
            child: Column(
              children: [

                _buildHeader(),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        SizedBox(height: 24.h),

                        _buildAmountCard(
                          transaction.amount,
                        ),

                        SizedBox(height: 24.h),

                        _buildBalanceCard(
                          wallet.balance,
                        ),

                        SizedBox(height: 24.h),

                        _buildAccountCard(
                          account,
                        ),

                        SizedBox(height: 30.h),
                      ],
                    ),
                  ),
                ),

                _buildSlideButton(
                  controller,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 60.h,
      padding: EdgeInsets.symmetric(
        horizontal: 20.w,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xff1E1E1E),
          ),
        ),
      ),
      child: Row(
        children: [

          GestureDetector(
            onTap: () {
              context.pop();
            },
            child: Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 22.w,
            ),
          ),

          Expanded(
            child: Center(
              child: Text(
                "Review & Send",
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          SizedBox(width: 22.w),
        ],
      ),
    );
  }

  Widget _buildAmountCard(
      double amount,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: 26.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: const Color(0xff2A2A2A),
        ),
      ),
      child: Column(
        children: [

          Text(
            "Withdraw Amount",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white60,
              fontSize: 15.sp,
            ),
          ),

          SizedBox(height: 14.h),

          Text(
            "\$${amount.toStringAsFixed(2)}",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 38.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(
      double balance,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: const Color(0xff2A2A2A),
        ),
      ),
      child: Row(
        children: [

          Container(
            width: 54.w,
            height: 54.w,
            decoration: BoxDecoration(
              color: const Color(0xff2B1633),
              borderRadius:
              BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: const Color(0xffFF1D73),
              size: 28.w,
            ),
          ),

          SizedBox(width: 16.w),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  "Available Balance",
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white60,
                    fontSize: 14.sp,
                  ),
                ),

                SizedBox(height: 6.h),

                Text(
                  "\$${balance.toStringAsFixed(2)}",
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildAccountCard(
      dynamic account,
      ) {
    IconData icon = Icons.credit_card;

    switch (account.method) {
      case "bank_transfer":
        icon = Icons.account_balance;
        break;

      case "bank_card":
        icon = Icons.credit_card;
        break;

      case "paypal":
        icon = Icons.paypal;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          "Receiving Account",
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18.sp,
          ),
        ),

        SizedBox(height: 14.h),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            color: const Color(0xff171717),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: const Color(0xff2A2A2A),
            ),
          ),
          child: Row(
            children: [

              Container(
                width: 62.w,
                height: 62.w,
                decoration: BoxDecoration(
                  color: const Color(0xff2B1633),
                  borderRadius:
                  BorderRadius.circular(16.r),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xffFF1D73),
                  size: 28.w,
                ),
              ),

              SizedBox(width: 16.w),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      account.label,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 17.sp,
                      ),
                    ),

                    SizedBox(height: 6.h),

                    Text(
                      account.maskedNumber,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white60,
                        fontSize: 15.sp,
                      ),
                    ),

                    if (account.brand != null)
                      Padding(
                        padding: EdgeInsets.only(
                          top: 4.h,
                        ),
                        child: Text(
                          account.brand!,
                          style: AppTypography.bodyMedium.copyWith(
                            color: const Color(0xffFF1D73),
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildSlideButton(
      WalletController controller,
      ) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20.w,
          10.h,
          20.w,
          20.h,
        ),
        decoration: const BoxDecoration(
          color: Colors.black,
        ),
        child: SizedBox(
          height: 52.h,
          child: SlideAction(
            borderRadius: 18.r,
            elevation: 0,
            outerColor: const Color(0xffFF1D73),
            innerColor: Colors.white,
            sliderButtonIcon: const Icon(
              Icons.arrow_forward,
              color: Color(0xffFF1D73),
            ),
            text: "Slide to Send",
            textStyle: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
            submittedIcon: const Icon(
              Icons.check,
              color: Color(0xffFF1D73),
            ),
            onSubmit: () async {

              /// Refresh wallet
              await controller.loadWallet();

              if (!mounted) return;

              context.go(
                AppRoutes.withdrawSuccess,
              );

              return;
            },
          ),
        ),
      ),
    );
  }
}
