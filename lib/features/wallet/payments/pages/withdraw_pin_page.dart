import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:provider/provider.dart';

import '../models/withdraw_account_model.dart';


class WithdrawPinArgs {
  final int transactionId;
  final double amount;
  final WithdrawAccountModel account;

  const WithdrawPinArgs({
    required this.transactionId,
    required this.amount,
    required this.account,
  });
}
class WithdrawPinPage extends StatefulWidget {
  final WithdrawPinArgs args;

  const WithdrawPinPage({
    super.key,
    required this.args,
  });

  @override
  State<WithdrawPinPage> createState() =>
      _WithdrawPinPageState();
}

class _WithdrawPinPageState
    extends State<WithdrawPinPage> {

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (_, controller, __) {

        final account = widget.args.account;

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

                        SizedBox(height: 15.h),

                        _buildAmountCard(
                          controller,
                        ),



                        if (account != null)...[
                          SizedBox(height: 15.h),

                          _buildReceivingAccountCard(
                            account,
                          ),
                        ],


                        SizedBox(height: 15.h),

                        _buildPinSection(
                          controller,
                        ),
                      ],
                    ),
                  ),
                ),

                _buildConfirmButton(
                  controller,
                ),

                _buildNumberPad(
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
      height: 54.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xff1A1A1A),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: context.pop,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 32.w,
              height: 32.w,
              child: Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
              ),
            ),
          ),

          SizedBox(width: 14.w),

          Text(
            "Enter PIN",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAmountCard(
      WalletController controller,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 16.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xff2A2A2A),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [

          Text(
            "Withdraw amount",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white54,
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              height: 1,
            ),
          ),

          SizedBox(height: 10.h),

          Text(
            "\$${widget.args.amount.toStringAsFixed(2)}",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceivingAccountCard(
      WithdrawAccountModel account,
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

      default:
        icon = Icons.account_balance_wallet;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          "Receiving account",
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),

        SizedBox(height: 10.h),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 14.h,
          ),
          decoration: BoxDecoration(
            color: const Color(0xff171717),
            borderRadius: BorderRadius.circular(18.r),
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
                  color: const Color(0xff31141F),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xffFF1D73),
                  size: 24.w,
                ),
              ),

              SizedBox(width: 14.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Text(
                      account.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.sp,
                        height: 1,
                      ),
                    ),

                    SizedBox(height: 5.h),

                    Text(
                      account.maskedNumber,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white70,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        height: 1,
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

  Widget _buildPinSection(
      WalletController controller,
      ) {
    final pin = controller.withdrawPin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          "Enter PIN",
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 15.sp,
            height: 1,
          ),
        ),

        SizedBox(height: 10.h),

        Container(
          width: double.infinity,
          height: 56.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xff171717),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xff2A2A2A),
              width: 1,
            ),
          ),
          child: Text(
            "*" * pin.length,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 22.sp,
              letterSpacing: 5.w,
              height: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmButton(
      WalletController controller,
      ) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          0.w,
          0.h,
          0.w,
          0.h,
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50.h,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius:
              BorderRadius.circular(0.r),
              gradient: const LinearGradient(
                colors: [
                  Color(0xff3AA8FF),
                  Color(0xffB63DFF),
                  Color(0xffFF246B),
                ],
              ),
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                Colors.transparent,
                shadowColor:
                Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    16.r,
                  ),
                ),
              ),
              onPressed:
              controller.withdrawPin.length != 4 ||
                  controller.isConfirmWithdrawLoading
                  ? null
                  : () async {

                final success = await controller.confirmWithdraw(
                  transactionId: widget.args.transactionId,
                );

                if (!mounted) return;

                if (!success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Unable to confirm withdrawal. Please check your PIN and try again.",
                      ),
                    ),
                  );

                  return;
                }

                final response = controller.confirmWithdrawResponse;

                if (response == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Withdrawal completed, but review details could not be loaded.",
                      ),
                    ),
                  );

                  return;
                }

                context.push(
                  AppRoutes.withdrawReview,
                  extra: response,
                );
              },
              child:
              controller.isConfirmWithdrawLoading
                  ? const SizedBox(
                width: 22,
                height: 22,
                child:
                CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .center,
                children: [

                  Text(
                    "Confirm PIN",
                    style:
                    AppTypography
                        .bodyMedium
                        .copyWith(
                      color:
                      Colors.white,
                      fontWeight:
                      FontWeight
                          .w700,
                      fontSize: 18.sp,
                    ),
                  ),

                  SizedBox(width: 10.w),

                  Icon(
                    Icons.arrow_forward,
                    color:
                    Colors.white,
                    size: 22.w,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberButton(
      String value,
      WalletController controller,
      ) {
    return GestureDetector(
      onTap: () {
        controller.addWithdrawPin(
          value,
        );
      },
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xff0F0F10),
          borderRadius:
          BorderRadius.circular(14.r),
          border: Border.all(
            color: const Color(0xff222222),
          ),
        ),
        child: Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }


  Widget _backspaceButton(
      WalletController controller,
      ) {
    return GestureDetector(
      onTap: () {
        controller.removeWithdrawPin();
      },
      child: Container(
        height: 72.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xff0F0F10),
          borderRadius:
          BorderRadius.circular(14.r),
          border: Border.all(
            color: const Color(0xff222222),
          ),
        ),
        child: Icon(
          Icons.backspace_outlined,
          color: Colors.white,
          size: 28.w,
        ),
      ),
    );
  }

  Widget _buildNumberPad(
      WalletController controller,
      ) {
    return Container(
      color: Colors.black,
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 8.h,
        bottom: 12.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          _buildNumberRow(
            ["1", "2", "3"],
            controller,
          ),

          SizedBox(height: 8.h),

          _buildNumberRow(
            ["4", "5", "6"],
            controller,
          ),

          SizedBox(height: 8.h),

          _buildNumberRow(
            ["7", "8", "9"],
            controller,
          ),

          SizedBox(height: 8.h),

          Row(
            children: [

              Expanded(
                child: SizedBox(),
              ),

              Expanded(
                child: _numberButton(
                  "0",
                  controller,
                ),
              ),

              SizedBox(width: 8.w),

              Expanded(
                child: _backspaceButton(
                  controller,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberRow(
      List<String> numbers,
      WalletController controller,
      ) {
    return Row(
      children: [

        Expanded(
          child: _numberButton(
            numbers[0],
            controller,
          ),
        ),

        SizedBox(width: 8.w),

        Expanded(
          child: _numberButton(
            numbers[1],
            controller,
          ),
        ),

        SizedBox(width: 8.w),

        Expanded(
          child: _numberButton(
            numbers[2],
            controller,
          ),
        ),
      ],
    );
  }

}