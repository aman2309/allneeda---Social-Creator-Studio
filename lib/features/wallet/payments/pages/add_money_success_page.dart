import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/confirm_add_money_response.dart';

class AddMoneySuccessPage extends StatelessWidget {
   AddMoneySuccessPage({
     super.key,
     required this.response,
   });

   final ConfirmAddMoneyResponse response;

   @override
  Widget build(BuildContext context) {

    controllerContext = context;

    final transaction = response.transaction;


    return Scaffold(
      backgroundColor: Colors.black,

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 24.w,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              _successIcon(),

              SizedBox(height: 20.h),

              Text(
                "Money added successfully",
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 28.h),

              Text(
                "\$${transaction.amount.toStringAsFixed(2)}",
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 8.h),

              Text(
                "has been added to your wallet.",
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white54,
                  fontSize: 16.sp,
                ),
              ),

              SizedBox(height: 42.h),

              _detailCard(),
              SizedBox(height: 30.h),

              _doneButton(context),

            ],
          ),
        ),
      ),
    );
  }

  Widget _successIcon() {
    return Container(
      width: 100.w,
      height: 100.w,
      decoration: const BoxDecoration(
        color: Color(0xff47D764),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 62.w,
          height: 62.w,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check,
            color: Color(0xff16A34A),
            size: 42,
          ),
        ),
      ),
    );
  }

  Widget _detailCard() {

    final transaction = response.transaction;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 22.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: const Color(0xff2B2B2B),
        ),
      ),
      child: Column(
        children: [

          _detailRow(
            "Payment method:",
            _paymentMethod(transaction.method),
          ),

          SizedBox(height: 18.h),

          Divider(
            color: Colors.white10,
            height: 1,
          ),

          SizedBox(height: 18.h),

          _detailRow(
            "Date & time:",
            DateFormat(
              "MMM d, yyyy 'at' h:mm a",
            ).format(
              transaction.createdAt.toLocal(),
            ),
          ),

          SizedBox(height: 18.h),

          Divider(
            color: Colors.white10,
            height: 1,
          ),

          SizedBox(height: 18.h),

          Row(
            children: [

              Expanded(
                child: Text(
                  "Transaction ID:",
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white70,
                    fontSize: 15.sp,
                  ),
                ),
              ),

              Text(
                transaction.walletTransactionId.toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15.sp,
                ),
              ),

              SizedBox(width: 12.w),

              GestureDetector(
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: transaction.walletTransactionId
                          .toString(),
                    ),
                  );

                  ScaffoldMessenger.of(controllerContext!)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Copied",
                      ),
                    ),
                  );
                },
                child: Icon(
                  Icons.copy_rounded,
                  color: Colors.white,
                  size: 20.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  BuildContext? controllerContext;

  Widget _detailRow(
      String title,
      String value,
      ) {
    return Row(
      children: [

        Expanded(
          child: Text(
            title,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white70,
              fontSize: 15.sp,
            ),
          ),
        ),

        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 15.sp,
          ),
        ),
      ],
    );
  }

  String _paymentMethod(String method) {
    switch (method) {
      case "bank_card":
        return "Bank Card";

      case "paypal":
        return "PayPal";

      case "bank_transfer":
        return "Bank Transfer";

      case "apple_pay":
        return "Apple Pay";

      case "google_pay":
        return "Google Pay";

      default:
        return method;
    }
  }
  Widget _doneButton(
      BuildContext context,
      ) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: () async {

          if (context.canPop()) {
            context.pop();
          } else {
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
          }

        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xffF9246B),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
        child: Text(
          "Done",
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

