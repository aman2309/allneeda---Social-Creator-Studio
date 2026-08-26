import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/widgets/wallet_action_button.dart';
import 'package:mr_amani_customer_app/features/wallet/widgets/wallet_card.dart';
import 'package:mr_amani_customer_app/features/wallet/widgets/wallet_coin_card.dart';
import 'package:mr_amani_customer_app/features/wallet/widgets/wallet_transaction_tile.dart';
import 'package:provider/provider.dart';

import '../controller/wallet_controller.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletController>().loadWallet();
    });
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (_, controller, __) {
        return Scaffold(
          backgroundColor: const Color(0xff000000),

          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: controller.loadWallet,

              child: controller.isLoading && controller.wallet == null
                  ? _buildWalletShimmer()
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),

                      padding: EdgeInsets.only(
                        left: 12.w,
                        right: 12.w,
                        top: 10.h,
                        bottom: 40.h,
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),

                          SizedBox(height: 12.h),

                          WalletCard(
                            wallet: controller.wallet,
                            hideBalance: controller.hideBalance,
                            onEyeTap: controller.toggleBalance,
                          ),

                          SizedBox(height: 12.h),

                          WalletCoinCard(
                            coins: controller.wallet?.coins ?? 0,
                            onTap: () {
                              context.push(
                                AppRoutes.walletCoins,
                                extra: controller.wallet?.coins ?? 0,
                              );
                            },
                          ),

                          SizedBox(height: 12.h),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: WalletActionButton(
                                  image: "assets/images/add_money.png",
                                  title: "Add money",
                                  subtitle: "Top up your wallet.",
                                  onTap: () {
                                    context.push(AppRoutes.addMoney);
                                  },
                                ),
                              ),

                              SizedBox(width: 8.w),

                              Expanded(
                                child: WalletActionButton(
                                  image: "assets/images/withdraw.png",
                                  title: "Withdraw",
                                  subtitle: "Transfer to bank",
                                  onTap: () {
                                    context.push(AppRoutes.withdraw);
                                  },
                                ),
                              ),

                              SizedBox(width: 8.w),

                              Expanded(
                                child: WalletActionButton(
                                  image: "assets/images/transactions.png",
                                  title: "Transactions",
                                  subtitle: "View history",
                                  onTap: () {
                                    context.push(AppRoutes.walletTransactions);
                                  },
                                ),
                              ),
                            ],
                          ),

                          // SizedBox(height: 24.h),
                          //
                          // WalletRequestCard(
                          //   count: 2,
                          //   onTap: () {},
                          // ),
                          SizedBox(height: 12.h),

                          Row(
                            children: [
                              Text(
                                "Recent transactions",
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              const Spacer(),

                              GestureDetector(
                                onTap: () {
                                  context.push(AppRoutes.walletTransactions);
                                },

                                child: Text(
                                  "See all",
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: const Color(0xffFF2F77),
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 12.h),

                          if (controller.walletTransactions.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),

                              child: Center(
                                child: Text(
                                  "No transactions found",
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: Colors.white54,
                                    fontSize: 15.sp,
                                  ),
                                ),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),

                              itemCount: controller.walletTransactions.length,

                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 2.h),

                              itemBuilder: (_, index) {
                                final item =
                                    controller.walletTransactions[index];

                                return WalletTransactionTile(
                                  icon: _transactionIcon(item.category),

                                  title: item.description,

                                  date: _formatDate(item.createdAt),

                                  amount: item.formattedAmount,

                                  isCredit: item.isCredit,

                                  showDivider:
                                      index !=
                                      controller.walletTransactions.length - 1,

                                  onTap: () {},
                                );
                              },
                            ),
                          SizedBox(height: 30.h),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 54.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => context.pop(),

              child: Icon(Icons.arrow_back, color: Colors.white, size: 26.w),
            ),
          ),

          Text(
            "Wallet",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                context.push(AppRoutes.settings);
              },

              child: Container(
                width: 38.w,
                height: 38.w,

                decoration: BoxDecoration(
                  color: const Color(0xff1B1B1B),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white12),
                ),

                child: Icon(
                  Icons.settings_outlined,
                  color: Colors.white,
                  size: 20.w,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _transactionIcon(String category) {
    switch (category) {
      case "add_money":
        return "assets/images/add.png";

      case "withdraw":
        return "assets/images/withdraw.png";

      case "send_money":
        return "assets/images/send_money.png";

      case "request":
        return "assets/images/request.png";

      default:
        return "assets/images/request.png";
    }
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, "0")} "
        "${_month(date.month)}, "
        "${date.year}";
  }

  String _month(int month) {
    const months = [
      "",
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];

    return months[month];
  }

  Widget _buildWalletShimmer() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            left: 12.w,
            right: 12.w,
            top: 10.h,
            bottom: 40.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildShimmerHeader(),

              SizedBox(height: 12.h),

              _buildShimmerBox(
                width: double.infinity,
                height: 190.h,
                radius: 24.r,
              ),

              SizedBox(height: 12.h),

              Center(
                child: _buildShimmerBox(
                  width: 210.w,
                  height: 54.h,
                  radius: 30.r,
                ),
              ),

              SizedBox(height: 12.h),

              Row(
                children: [
                  Expanded(
                    child: _buildShimmerBox(height: 96.h, radius: 18.r),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildShimmerBox(height: 96.h, radius: 18.r),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildShimmerBox(height: 96.h, radius: 18.r),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              Row(
                children: [
                  _buildShimmerBox(width: 145.w, height: 20.h, radius: 6.r),
                  const Spacer(),
                  _buildShimmerBox(width: 48.w, height: 18.h, radius: 6.r),
                ],
              ),

              SizedBox(height: 12.h),

              _buildShimmerTransaction(),
              SizedBox(height: 2.h),
              _buildShimmerTransaction(),
              SizedBox(height: 2.h),
              _buildShimmerTransaction(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmerHeader() {
    return SizedBox(
      height: 54.h,
      child: Row(
        children: [
          _buildShimmerCircle(30.w),

          const Spacer(),

          _buildShimmerBox(width: 75.w, height: 22.h, radius: 6.r),

          const Spacer(),

          _buildShimmerCircle(38.w),
        ],
      ),
    );
  }

  Widget _buildShimmerTransaction() {
    return Container(
      width: double.infinity,
      height: 88.h,
      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 12.h),
      child: Row(
        children: [
          _buildShimmerCircle(54.w),

          SizedBox(width: 14.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildShimmerBox(width: 175.w, height: 15.h, radius: 5.r),
                SizedBox(height: 10.h),
                _buildShimmerBox(width: 100.w, height: 11.h, radius: 5.r),
              ],
            ),
          ),

          SizedBox(width: 10.w),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildShimmerBox(width: 72.w, height: 15.h, radius: 5.r),
              SizedBox(height: 10.h),
              _buildShimmerBox(width: 12.w, height: 12.w, radius: 4.r),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerCircle(double size) {
    return _buildShimmerBox(width: size, height: size, radius: size / 2);
  }

  Widget _buildShimmerBox({
    double? width,
    required double height,
    required double radius,
  }) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            final double value = _shimmerController.value;

            final double slide = -1.5 + (value * 3.0);

            return LinearGradient(
              begin: Alignment(slide, 0),
              end: Alignment(slide + 1.5, 0),
              colors: const [
                Color(0xff111111),
                Color(0xff2D2D2D),
                Color(0xff111111),
              ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: const Color(0xff151515),
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );
      },
    );
  }
}
