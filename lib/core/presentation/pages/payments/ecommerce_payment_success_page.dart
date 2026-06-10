import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class EcommercePaymentSuccessPage extends StatefulWidget {
  const EcommercePaymentSuccessPage({
    super.key,
    this.isProduct = false,
    this.isGrocery = false,
  });

  final bool isProduct;
  final bool isGrocery;

  @override
  State<EcommercePaymentSuccessPage> createState() =>
      _EcommercePaymentSuccessPageState();
}

class _EcommercePaymentSuccessPageState
    extends State<EcommercePaymentSuccessPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Auto-navigate after 5 seconds
    _timer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        if (widget.isProduct) {
          context.pushReplacement(AppRoutes.orderDetail);
        } else if (widget.isGrocery) {
          context.pushReplacement(AppRoutes.trackOrder);
        } else {
          context.pushReplacement(AppRoutes.ecommerceTrackOrder);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Background with image
            Positioned.fill(
              child: Container(
                color: Colors.white,
                child: Opacity(
                  opacity: 0.45,
                  child: Image.asset(
                    'assets/images/payments/ecommerce_payment_success_background.png',
                    fit: BoxFit.cover,
                    width: 1.sw,
                    height: 1.sh,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: Colors.white);
                    },
                  ),
                ),
              ),
            ),
            // Content
            Column(
              children: [
                if (!widget.isProduct && !widget.isGrocery)
                  SizedBox(height: 22.h),
                if (widget.isProduct || widget.isGrocery) const Spacer(),
                // Illustration - Show product checkmark if isProduct, grocery illustration if isGrocery, otherwise show regular illustration
                Center(
                  child: widget.isProduct
                      ? SizedBox(
                          width: 200.w,
                          height: 200.h,
                          child: Image.asset(
                            'assets/images/payments/product_payment_success_checkmark.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 200.w,
                                height: 200.h,
                                color: Colors.transparent,
                              );
                            },
                          ),
                        )
                      : widget.isGrocery
                      ? SizedBox(
                          width: 250.w,
                          height: 278.h,
                          child: Image.asset(
                            'assets/images/payments/product_payment_success_illustration.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 250.w,
                                height: 278.h,
                                color: Colors.transparent,
                              );
                            },
                          ),
                        )
                      : SizedBox(
                          width: 381.w,
                          height: 393.h,
                          child: Image.asset(
                            'assets/images/payments/ecommerce_payment_success_illustration.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 381.w,
                                height: 393.h,
                                color: Colors.transparent,
                              );
                            },
                          ),
                        ),
                ),
                if (widget.isProduct || widget.isGrocery) const Spacer(),
                SizedBox(
                  height: widget.isProduct || widget.isGrocery ? 40.h : 40.h,
                ),
                // Congratulations Text
                Text(
                  'Congratulations!',
                  style: AppTypography.h3.copyWith(
                    fontSize: 30.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF303030),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                // Success message
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text(
                    'Your payment was successful. Enjoy our service!',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black.withOpacity(0.6),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Spacer(),
                // Continue Shopping Button
                // Padding(
                //   padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 34.h),
                //   child: GestureDetector(
                //     onTap: () {
                //       // Navigate back to home or dashboard
                //       context.go(AppRoutes.mainNavigation);
                //     },
                //     child: Container(
                //       width: 350.w,
                //       height: 55.h,
                //       decoration: BoxDecoration(
                //         color: AppColors.brandRed,
                //         borderRadius: BorderRadius.circular(12.r),
                //       ),
                //       child: Center(
                //         child: Text(
                //           'CONTINUE SHOPPING',
                //           style: AppTypography.h2.copyWith(
                //             fontSize: 14.sp,
                //             fontWeight: FontWeight.bold,
                //             color: Colors.white,
                //           ),
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
