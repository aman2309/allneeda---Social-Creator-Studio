import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/widgets/amount_chip.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/widgets/payment_method_card.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/widgets/payment_section_title.dart';
import 'package:provider/provider.dart';

import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/domain/usecases/create_stripe_payment_intent.dart';

class AddMoneyPage extends StatefulWidget {
  const AddMoneyPage({super.key});

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<WalletController>();

      controller.loadPaymentMethods();

      controller.selectQuickAmount(50);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (_, controller, __) {
        return Scaffold(
          backgroundColor: Colors.black,

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12.h),

                  _header(),

                  SizedBox(height: 15.h),

                  _amountSection(controller),

                  SizedBox(height: 15.h),

                  _enterAmount(controller),

                  SizedBox(height: 15.h),

                  _paymentMethods(controller),

                  SizedBox(height: 15.h),

                  _nextButton(controller),

                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header() {
    return SizedBox(
      height: 36.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 24.w),
            ),
          ),

          Text(
            "Add money",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountSection(WalletController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PaymentSectionTitle(title: "Select amount"),

        SizedBox(height: 18.h),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,

          child: Row(
            children: controller.quickAmounts
                .map(
                  (e) => Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: AmountChip(
                      amount: e,
                      selected: controller.selectedAmount == e,
                      onTap: () {
                        controller.selectQuickAmount(e);
                      },
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _enterAmount(WalletController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PaymentSectionTitle(title: "Enter amount"),

        SizedBox(height: 14.h),

        Container(
          height: 60.h,
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 22.w),
          decoration: BoxDecoration(
            color: const Color(0xFF171717),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFF2A2A2A), width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "\$",
                style: AppTypography.bodyMedium.copyWith(
                  color: const Color(0xFFB5B5B5),
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),

              SizedBox(width: 14.w),

              Container(width: 1, height: 28.h, color: const Color(0xFF4A4A4A)),

              SizedBox(width: 16.w),

              Expanded(
                child: TextField(
                  controller: controller.amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: controller.onAmountChanged,
                  cursorColor: Colors.white,
                  textAlignVertical: TextAlignVertical.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: "0.00",
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: const Color(0xFF6F6F6F),
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paymentMethods(WalletController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaymentSectionTitle(
          title: "Select method",
          action: "Manage",
          onTap: () {
            context.push(AppRoutes.paymentMethodPage);
          },
        ),

        SizedBox(height: 12.h),

        if (controller.isPaymentMethodLoading)
          const _PaymentMethodsShimmer()
        else if (controller.paymentMethods.isEmpty)
          Container(
            height: 90.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xff171717),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Text(
              "No payment methods found",
              style: AppTypography.bodyMedium.copyWith(color: Colors.white54),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.paymentMethods.length,
            itemBuilder: (_, index) {
              final item = controller.paymentMethods[index];

              return PaymentMethodCard(
                method: item,
                selected: controller.selectedPaymentMethod?.key == item.key,
                onTap: () {
                  controller.selectPaymentMethod(item);
                },
              );
            },
          ),
      ],
    );
  }

  Widget _nextButton(WalletController controller) {
    return Container(
      width: double.infinity,
      height: 52.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: controller.canContinue
            ? const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xff299FF1),
                  Color(0xffB33BC2),
                  Color(0xffF9246B),
                ],
              )
            : null,
        color: controller.canContinue ? null : const Color(0xff2A2A2A),
        boxShadow: controller.canContinue
            ? [
                BoxShadow(
                  color: const Color(0xffF9246B).withValues(alpha: .22),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),

          onTap: controller.canContinue
              ? () async {
                  final profileProvider = Provider.of<ProfileProvider>(
                    context,
                    listen: false,
                  );

                  final userEmail =
                      profileProvider.userProfile?.email ??
                      'customer@example.com';

                  final createPaymentIntent = di
                      .sl<CreateStripePaymentIntent>();

                  final createResult = await createPaymentIntent(
                    CreateStripePaymentIntentParams(
                      amount: controller.selectedAmount,
                      currency: 'USD',
                      customerEmail: userEmail,
                    ),
                  );

                  if (!mounted) return;

                  createResult.fold(
                    (failure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            failure.message ??
                                'Failed to create payment intent',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                    (paymentIntentResponse) async {
                      try {
                        await Stripe.instance.initPaymentSheet(
                          paymentSheetParameters: SetupPaymentSheetParameters(
                            paymentIntentClientSecret:
                                paymentIntentResponse.data.clientSecret,
                            merchantDisplayName: 'Mr. Amani',
                            style: ThemeMode.system,
                          ),
                        );

                        await Stripe.instance.presentPaymentSheet();
                      } on StripeException catch (e) {
                        if (e.error.code != FailureCode.Canceled && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                e.error.message ?? "Payment failed",
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                        return;
                      } catch (_) {
                        return;
                      }

                      if (!mounted) return;

                      /// PAYMENT SUCCESS
                      final initiateSuccess = await controller
                          .initiateAddMoney();

                      if (!mounted) return;

                      if (!initiateSuccess) return;

                      /// CONFIRM API
                      final confirmSuccess = await controller.confirmAddMoney();

                      if (!mounted) return;

                      if (!confirmSuccess) return;

                      /// Refresh profile (optional)
                      profileProvider.invalidateProfileCache();
                      await profileProvider.fetchUserProfileFromAPI(
                        forceRefresh: true,
                      );

                      if (!mounted) return;

                      /// Success Screen
                      context.push(
                        AppRoutes.addMoneySuccess,
                        extra: controller.confirmResponse,
                      );
                    },
                  );
                }
              : null,
          child: Center(
            child: controller.isInitiateAddMoneyLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Next",
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                        ),
                      ),

                      SizedBox(width: 10.w),

                      Icon(
                        Icons.arrow_forward_rounded,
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
}

class _PaymentMethodsShimmer extends StatefulWidget {
  const _PaymentMethodsShimmer();

  @override
  State<_PaymentMethodsShimmer> createState() => _PaymentMethodsShimmerState();
}

class _PaymentMethodsShimmerState extends State<_PaymentMethodsShimmer>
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final value = (_controller.value * 3) - 1;

            return LinearGradient(
              begin: Alignment(value - 1, 0),
              end: Alignment(value, 0),
              colors: const [
                Color(0xff202020),
                Color(0xff3A3A3A),
                Color(0xff202020),
              ],
            ).createShader(bounds);
          },
          child: Column(
            children: List.generate(
              4,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: Container(
                  height: 100.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xff202020),
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: const Color(0xff2F2F2F)),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 16.h,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 74.w,
                        height: 68.w,
                        decoration: BoxDecoration(
                          color: const Color(0xff292929),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                      ),

                      SizedBox(width: 20.w),

                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 120.w,
                              height: 16.h,
                              decoration: BoxDecoration(
                                color: const Color(0xff292929),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            ),

                            SizedBox(height: 10.h),

                            Container(
                              width: 170.w,
                              height: 13.h,
                              decoration: BoxDecoration(
                                color: const Color(0xff292929),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: 12.w),

                      Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xff292929),
                          border: Border.all(
                            color: const Color(0xff555555),
                            width: 1.5,
                          ),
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
    );
  }
}
