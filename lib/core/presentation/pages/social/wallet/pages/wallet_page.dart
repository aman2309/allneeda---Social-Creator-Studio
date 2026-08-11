import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_action_button.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_card.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_coin_card.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_request_card.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_transaction_tile.dart';
import 'package:provider/provider.dart';

import '../../../../../themes/app_typography.dart';

import '../controller/wallet_controller.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletController>().loadWallet();
    });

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

              child: controller.isLoading &&
                  controller.wallet == null
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: EdgeInsets.only(
                  left: 12.w,
                  right: 12.w,
                  top: 10.h,
                  bottom: 40.h,
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    _buildHeader(),

                    SizedBox(height: 28.h),

                    WalletCard(
                      wallet: controller.wallet,
                      hideBalance:
                      controller.hideBalance,
                      onEyeTap:
                      controller.toggleBalance,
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
                              context.push(
                                AppRoutes.walletTransactions,
                              );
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
                          style:
                          AppTypography.bodyMedium
                              .copyWith(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight:
                            FontWeight.w700,
                          ),
                        ),

                        const Spacer(),

                        GestureDetector(
                          onTap: () {
                            context.push(
                              AppRoutes.walletTransactions,
                            );
                          },

                          child: Text(
                            "See all",
                            style:
                            AppTypography
                                .bodyMedium
                                .copyWith(
                              color: const Color(
                                  0xffFF2F77),
                              fontSize: 15.sp,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12.h),

                    if (controller.walletTransactions.isEmpty)

                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 40.h,
                        ),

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

                        separatorBuilder: (_, __) => SizedBox(
                          height: 2.h,
                        ),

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
                                controller.walletTransactions.length -
                                    1,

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

              child: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 26.w,
              ),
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
                context.push(
                  AppRoutes.settings,
                );
              },

              child: Container(
                width: 38.w,
                height: 38.w,

                decoration: BoxDecoration(
                  color: const Color(0xff1B1B1B),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white12,
                  ),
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
      "December"
    ];

    return months[month];
  }
}