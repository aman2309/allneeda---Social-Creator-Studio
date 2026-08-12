import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

import '../models/payment_method_model.dart';

class PaymentMethodCard extends StatelessWidget {
  const PaymentMethodCard({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
    this.showRadio = true,
  });

  final PaymentMethodModel method;
  final bool selected;
  final bool showRadio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 82.h,
            padding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 14.h,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFF250B16)
                  : const Color(0xFF171717),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: selected
                    ? const Color(0xFFB33BC2)
                    : const Color(0xFF2D2D2D),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                _icon(),

                SizedBox(width: 16.w),

                Expanded(
                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.label,
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      SizedBox(height: 6.h),

                      Text(
                        method.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMedium.copyWith(
                          color: const Color(0xFFA0A0A0),
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),

                if (showRadio) _radio(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _radio() {
    if (!selected) {
      return Container(
        width: 20.w,
        height: 20.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF707070),
            width: 1.4,
          ),
        ),
      );
    }

    return Container(
      width: 28.w,
      height: 28.w,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5CC2FF),
            Color(0xFFC73BFF),
            Color(0xFFFF2F77),
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: 12.w,
          height: 12.w,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _icon() {
    return Container(
      width: 60.w,
      height: 60.w,
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFF3A222B)
            : Colors.black,
        borderRadius: BorderRadius.circular(18.r),
      ),
      alignment: Alignment.center,
      child: Image.asset(
        _image(),
        width: 30.w,
        height: 30.w,
        fit: BoxFit.contain,
      ),
    );
  }

  String _image() {
    switch (method.key) {
      case "bank_card":
        return "assets/images/bank_card.png";

      case "paypal":
        return "assets/images/paypal.png";

      case "bank_transfer":
        return "assets/images/bank_transfer.png";

      case "apple_pay":
        return "assets/images/apple_pay.png";

      case "google_pay":
        return "assets/images/google_pay.png";

      default:
        return "assets/images/bank_card.png";
    }
  }
}