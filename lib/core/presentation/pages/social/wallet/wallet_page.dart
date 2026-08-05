import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_action_button.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_card.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_coin_card.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_request_card.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/wallet_transaction_tile.dart';
import 'package:provider/provider.dart';

import '../../../../themes/app_typography.dart';

import 'controller/wallet_controller.dart';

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
                  left: 20.w,
                  right: 20.w,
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

                    SizedBox(height: 20.h),

                    WalletCoinCard(
                      coins: controller.wallet?.coins ?? 0,
                      onTap: () {
                        // TODO: Navigate to coins/recharge screen
                      },

                    ),

                    SizedBox(height: 30.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        WalletActionButton(
                          image: "assets/images/add_money.png",
                          title: "Add money",
                          onTap: () {},
                        ),

                        WalletActionButton(
                          image: "assets/images/withdraw.png",
                          title: "Withdraw",
                          onTap: () {},
                        ),

                        WalletActionButton(
                          image: "assets/images/send_money.png",
                          title: "Send money",
                          onTap: () {},
                        ),

                        WalletActionButton(
                          image: "assets/images/request.png",
                          title: "Request",
                          onTap: () {},
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),

                    WalletRequestCard(
                      count: 2,
                      onTap: () {},
                    ),

                    SizedBox(height: 32.h),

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
                          onTap: () {},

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

                    SizedBox(height: 20.h),

                    WalletTransactionTile(
                      icon: 'assets/icons/social/ic_add_money.webp',
                      title: 'Added Money',
                      date: '19 Jun 2026 • 10:30 AM',
                      amount: '+ \$200.00',
                      isCredit: true,
                    ),

                    WalletTransactionTile(
                      icon:
                      'assets/icons/social/ic_send_money.webp',
                      title:
                      'Payment to Flavora food',
                      date: '19 June, 2026',
                      amount: '- \$25.45',
                      isCredit: false,
                    ),

                    WalletTransactionTile(
                      icon:
                      'assets/icons/social/ic_request_money.webp',
                      title:
                      'Received from Arif',
                      date: '19 June, 2026',
                      amount: '+ \$25.00',
                      isCredit: true,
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
              onTap: () {},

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
}