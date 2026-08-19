import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/pages/withdraw_pin_page.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/widgets/amount_chip.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/widgets/payment_section_title.dart';
import 'package:provider/provider.dart';

import '../models/withdraw_account_model.dart';

class WithdrawPage extends StatefulWidget {
  const WithdrawPage({super.key});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = context.read<WalletController>();

      await controller.loadWallet();

      await controller.loadWithdrawAccounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (_, controller, __) {
        return Scaffold(
          backgroundColor: Colors.black,

          body: SafeArea(
            child: Column(
              children: [
                _header(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 24.h),

                        _amountSection(controller),

                        SizedBox(height: 15.h),

                        _enterAmount(controller),

                        SizedBox(height: 15.h),

                        _buildReceivingAccountSection(controller),

                        SizedBox(height: 40.h),
                      ],
                    ),
                  ),
                ),

                _nextButton(controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: SizedBox(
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
              "Withdraw",
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18.sp,
              ),
            ),
          ],
        ),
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
                      selected: controller.withdrawAmount == e,
                      onTap: () {
                        controller.selectWithdrawQuickAmount(e);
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
                  // onChanged: controller.onAmountChanged,
                  onChanged: controller.onWithdrawAmountChanged,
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

  Widget _buildReceivingAccountSection(WalletController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: PaymentSectionTitle(title: "Choose receiving account"),
            ),

            GestureDetector(
              onTap: () {
                context.push(AppRoutes.paymentMethodPage);
              },
              child: Text(
                "Manage",
                style: AppTypography.bodyMedium.copyWith(
                  color: const Color(0xffFF1D73),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 18.h),

        if (controller.isWithdrawAccountsLoading)
          const _ReceivingAccountsShimmer()
        else if (controller.withdrawAccounts.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 30.h),
            alignment: Alignment.center,
            child: Text(
              "No receiving account found",
              style: AppTypography.bodyMedium.copyWith(color: Colors.white54),
            ),
          )
        else
          ...controller.withdrawAccounts.map(
            (account) => Padding(
              padding: EdgeInsets.only(bottom: 14.h),
              child: _buildAccountCard(account, controller),
            ),
          ),
      ],
    );
  }

  Widget _buildAccountCard(
    WithdrawAccountModel account,
    WalletController controller,
  ) {
    final selected = controller.selectedWithdrawAccount?.id == account.id;

    final isBank = account.method == "bank_transfer";

    return GestureDetector(
      onTap: () {
        controller.selectWithdrawAccount(account);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: const Color(0xff171717),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: selected ? const Color(0xffFF1D73) : const Color(0xff2A2A2A),
            width: 1.3,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 54.w,
              height: 54.w,
              decoration: BoxDecoration(
                color: const Color(0xff262626),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(
                isBank ? Icons.account_balance : Icons.credit_card,
                color: Colors.white,
                size: 26.w,
              ),
            ),

            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.label,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16.sp,
                    ),
                  ),

                  SizedBox(height: 6.h),

                  Text(
                    account.maskedNumber,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white60,
                      fontSize: 14.sp,
                    ),
                  ),

                  if (account.brand != null)
                    Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        account.brand!,
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white38,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? const Color(0xffFF1D73) : Colors.white38,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: const BoxDecoration(
                          color: Color(0xffFF1D73),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _nextButton(WalletController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Container(
        width: double.infinity,
        height: 52.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: controller.canWithdraw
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
          color: controller.canWithdraw ? null : const Color(0xff2A2A2A),
          boxShadow: controller.canWithdraw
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
            onTap: controller.canWithdraw
                ? () async {
                    final transactionId = await controller.initiateWithdraw();

                    if (!mounted) return;

                    if (transactionId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Unable to initiate withdrawal"),
                        ),
                      );

                      return;
                    }

                    final account = controller.selectedWithdrawAccount!;

                    final amount = controller.withdrawAmount;

                    context.push(
                      AppRoutes.withdrawPin,
                      extra: WithdrawPinArgs(
                        transactionId: transactionId,
                        amount: amount,
                        account: account,
                      ),
                    );
                  }
                : null,
            child: Center(
              child: controller.isInitiateWithdrawLoading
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
      ),
    );
  }
}

class _ReceivingAccountsShimmer extends StatefulWidget {
  const _ReceivingAccountsShimmer();

  @override
  State<_ReceivingAccountsShimmer> createState() =>
      _ReceivingAccountsShimmerState();
}

class _ReceivingAccountsShimmerState extends State<_ReceivingAccountsShimmer>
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
              3,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: Container(
                  width: double.infinity,
                  height: 116.h,
                  padding: EdgeInsets.all(18.w),
                  decoration: BoxDecoration(
                    color: const Color(0xff202020),
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: const Color(0xff2F2F2F),
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54.w,
                        height: 54.w,
                        decoration: BoxDecoration(
                          color: const Color(0xff2A2A2A),
                          borderRadius: BorderRadius.circular(14.r),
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
                              width: 155.w,
                              height: 13.h,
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
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xff2A2A2A),
                          border: Border.all(
                            color: const Color(0xff555555),
                            width: 2,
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
