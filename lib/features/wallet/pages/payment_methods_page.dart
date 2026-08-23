import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:provider/provider.dart';

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<WalletController>().loadPaymentMethodSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: Colors.black,

          body: SafeArea(
            child: Column(
              children: [
                // =========================
                // HEADER
                // =========================
                _buildHeader(context),

                // =========================
                // BODY
                // =========================
                Expanded(child: _buildBody(context, controller)),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 70.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 20.w),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  context.pop();
                },
                child: SizedBox(
                  width: 36.w,
                  height: 36.w,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            "Payment methods",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // BODY
  // =========================================================

  Widget _buildBody(BuildContext context, WalletController controller) {
    if (controller.isPaymentMethodSummaryLoading) {
      return const _PaymentMethodsPageShimmer();
    }

    // =========================
    // ERROR
    // =========================

    if (controller.paymentMethodSummaryError != null &&
        controller.paymentMethodSummary.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.paymentMethodSummaryError!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white54,
                  fontSize: 15.sp,
                ),
              ),

              SizedBox(height: 18.h),

              GestureDetector(
                onTap: () {
                  controller.loadPaymentMethodSummary();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffFF1D73),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    "Retry",
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // =========================
    // EMPTY
    // =========================

    if (controller.paymentMethodSummary.isEmpty) {
      return Center(
        child: Text(
          "No payment methods found",
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white54,
            fontSize: 15.sp,
          ),
        ),
      );
    }

    // =========================
    // PAYMENT METHODS
    // =========================

    return RefreshIndicator(
      color: const Color(0xffFF1D73),
      backgroundColor: const Color(0xff171717),

      onRefresh: () async {
        await controller.loadPaymentMethodSummary();
      },

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0.h),

        child: Column(
          children: [
            // =========================
            // BANK TRANSFER
            // =========================
            _buildPaymentMethodCard(
              controller: controller,
              method: "bank_transfer",
              fallbackTitle: "Bank transfer",
              fallbackSubtitle: "0 accounts",
            ),

            SizedBox(height: 8.h),

            // =========================
            // BANK CARD
            // =========================
            _buildPaymentMethodCard(
              controller: controller,
              method: "bank_card",
              fallbackTitle: "Bank card",
              fallbackSubtitle: "0 cards",
            ),

            SizedBox(height: 8.h),

            // =========================
            // PAYPAL
            // =========================
            _buildPaymentMethodCard(
              controller: controller,
              method: "paypal",
              fallbackTitle: "PayPal",
              fallbackSubtitle: "Connect now",
            ),

            SizedBox(height: 8.h),

            // =========================
            // APPLE PAY
            // =========================
            _buildPaymentMethodCard(
              controller: controller,
              method: "apple_pay",
              fallbackTitle: "Apple pay",
              fallbackSubtitle: "Connect now",
            ),

            SizedBox(height: 8.h),

            // =========================
            // GOOGLE PAY
            // =========================
            _buildPaymentMethodCard(
              controller: controller,
              method: "google_pay",
              fallbackTitle: "Google pay",
              fallbackSubtitle: "Connect now",
            ),

            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // PAYMENT METHOD CARD
  // =========================================================

  Widget _buildPaymentMethodCard({
    required WalletController controller,
    required String method,
    required String fallbackTitle,
    required String fallbackSubtitle,
  }) {
    final item = controller.getPaymentMethodSummaryByMethod(method);

    final String title = item?.label ?? fallbackTitle;

    final bool isBankMethod =
        method == "bank_transfer" || method == "bank_card";

    final bool connected = isBankMethod ? false : (item?.connected ?? false);

    String subtitle;

    // =========================
    // BANK TRANSFER / BANK CARD
    // =========================

    if (isBankMethod) {
      final int count = item?.count ?? 0;

      if (method == "bank_transfer") {
        subtitle = "$count ${count == 1 ? "account" : "accounts"}";
      } else {
        subtitle = "$count ${count == 1 ? "card" : "cards"}";
      }
    }
    // =========================
    // CONNECTED METHODS
    // =========================
    else {
      subtitle = connected ? "Connected" : "Connect now";
    }

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: () {
          if (method == 'bank_transfer') {
            context.push(AppRoutes.bankAccounts);
          }

          if (method == 'bank_card') {
            context.push(AppRoutes.bankCards);
          }
          if (method == 'paypal' ||
              method == 'apple_pay' ||
              method == 'google_pay') {
            context.push(
              AppRoutes.paymentConnection,
              extra: {'method': method, 'email': null},
            );
            return;
          }
        },

        borderRadius: BorderRadius.circular(16.r),

        child: Container(
          width: double.infinity,
          height: 92.h,

          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),

          decoration: BoxDecoration(
            color: const Color(0xff171717),

            borderRadius: BorderRadius.circular(16.r),

            border: Border.all(color: const Color(0xff2A2A2A), width: 1),
          ),

          child: Row(
            children: [
              // =========================
              // IMAGE
              // =========================
              _buildMethodIcon(method),

              SizedBox(width: 16.w),

              // =========================
              // TITLE + SUBTITLE
              // =========================
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 6.h),

                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: AppTypography.bodyMedium.copyWith(
                        color: isBankMethod
                            ? Colors.white
                            : connected
                            ? const Color(0xff36C759)
                            : const Color(0xffFF1D73),
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 10.w),

              // =========================
              // ARROW
              // =========================
              Icon(Icons.chevron_right, color: Colors.white, size: 26.w),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // METHOD IMAGE
  // =========================================================

  Widget _buildMethodIcon(String method) {
    return Container(
      width: 60.w,
      height: 60.w,

      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16.r),
      ),

      alignment: Alignment.center,

      child: Image.asset(
        _getMethodImage(method),

        width: 24.w,
        height: 24.w,

        fit: BoxFit.contain,
      ),
    );
  }

  // =========================================================
  // METHOD IMAGE PATH
  // =========================================================

  String _getMethodImage(String method) {
    switch (method) {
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

class _PaymentMethodsPageShimmer extends StatefulWidget {
  const _PaymentMethodsPageShimmer();

  @override
  State<_PaymentMethodsPageShimmer> createState() =>
      _PaymentMethodsPageShimmerState();
}

class _PaymentMethodsPageShimmerState extends State<_PaymentMethodsPageShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final value = (_controller.value * 3) - 1;

          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment(value - 1, 0),
                end: Alignment(value, 0),
                colors: const [
                  Color(0xff202020),
                  Color(0xff414141),
                  Color(0xff202020),
                ],
              ).createShader(bounds);
            },
            child: Column(
              children: List.generate(
                5,
                (index) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Container(
                    width: double.infinity,
                    height: 92.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff202020),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: const Color(0xff2A2A2A),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60.w,
                          height: 60.w,
                          decoration: BoxDecoration(
                            color: const Color(0xff292929),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),

                        SizedBox(width: 16.w),

                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 125.w,
                                height: 16.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xff2A2A2A),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                              ),

                              SizedBox(height: 9.h),

                              Container(
                                width: 95.w,
                                height: 15.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xff2A2A2A),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Container(
                          width: 12.w,
                          height: 20.w,
                          decoration: BoxDecoration(
                            color: const Color(0xff2A2A2A),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
