import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/widgets/coin_breakdown_card.dart';
import 'package:provider/provider.dart';

import '../../../../../themes/app_typography.dart';
import '../controller/wallet_controller.dart';

class CoinPage extends StatefulWidget {
  const CoinPage({
    super.key,
    required this.coins,
  });

  final int coins;

  @override
  State<CoinPage> createState() => _CoinPageState();
}

class _CoinPageState extends State<CoinPage> {

  late ScrollController scrollController;


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = context.read<WalletController>();
      await controller.loadWallet();
      await controller.loadAvailableCoins();
      await controller.loadCoinTransactions(
        refresh: true,
      );
    });
    scrollController = ScrollController();

    scrollController.addListener(() {

      if(scrollController.position.pixels >=
          scrollController.position.maxScrollExtent-150){

        context
            .read<WalletController>()
            .loadCoinTransactions();
        context
            .read<WalletController>()
            .loadAvailableCoins();

      }

    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (_, controller, __) {
        return Scaffold(
          backgroundColor: Colors.black,

          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await controller.loadAvailableCoins();
                await controller.refreshCoinTransactions();
              },
              child: SingleChildScrollView(
                controller: scrollController,

                physics:
                const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                ),
                child: Column(
                  children: [
                    SizedBox(height: 10.h),

                    _buildHeader(),


                    Image.asset(
                      "assets/images/coin.png",
                      width: 118.w,
                      height: 118.w,
                    ),


                    Text(
                      "Available coins",
                      style:
                      AppTypography.bodyMedium.copyWith(
                        color: Colors.white60,
                        fontSize: 16.sp,
                      ),
                    ),

                    SizedBox(height: 8.h),

                    Text(
                      controller.availableCoins.toString(),
                      style:
                      AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 30.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 28.h),

                    SizedBox(
                      width: double.infinity,
                      height: 42.h,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          // context.push(AppRoutes.virtualCoinRecharge);

                          // final result =
                          //     await context.push(
                          //   AppRoutes.virtualCoinRecharge,
                          // );
                          //
                          // if(result==true){
                          //
                          //   context
                          //       .read<WalletController>()
                          //       .loadWallet();
                          //
                          //   context
                          //       .read<WalletController>()
                          //       .refreshCoinTransactions();
                          //
                          // }
                          final result = await context.push(
                            AppRoutes.virtualCoinRecharge,
                          );

                          if (result == true) {
                            final controller = context.read<WalletController>();

                            await controller.loadWallet();

                            await controller.refreshCoinTransactions();

                            if (!mounted) return;

                            setState(() {});
                          }
                        },
                        icon: Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 24.w,
                        ),
                        label: Text(
                          "Recharge coin",
                          style: AppTypography.bodyMedium
                              .copyWith(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight:
                            FontWeight.w500,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xffFF1D73),
                          ),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                                12.r),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 28.h),

                    CoinBreakdownCard(
                      transactions: controller.coinTransactions,
                      isLoading: controller.isCoinLoading,
                    ),
                    if(controller.isPaginationLoading)

                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical:20.h,
                        ),

                        child: const Center(
                          child:CircularProgressIndicator(),
                        ),

                      ),

                    SizedBox(height: 24.h),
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
            "Allneeda coins",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}