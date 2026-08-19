import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/widgets/coin_breakdown_card.dart';
import 'package:provider/provider.dart';

import '../controller/wallet_controller.dart';

class CoinPage extends StatefulWidget {
  const CoinPage({super.key, required this.coins});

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
      await controller.loadCoinTransactions(refresh: true);
    });
    scrollController = ScrollController();

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 150) {
        context.read<WalletController>().loadCoinTransactions();
        context.read<WalletController>().loadAvailableCoins();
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

                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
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
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white60,
                        fontSize: 16.sp,
                      ),
                    ),

                    SizedBox(height: 8.h),

                    Text(
                      controller.availableCoins.toString(),
                      style: AppTypography.bodyMedium.copyWith(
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
                        icon: Icon(Icons.add, color: Colors.white, size: 24.w),
                        label: Text(
                          "Recharge coin",
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xffFF1D73)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 28.h),

                    CoinBreakdownCard(
                      transactions: controller.coinTransactions,
                      isLoading: controller.isCoinLoading,
                    ),

                    if (controller.isPaginationLoading)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: _buildTransactionShimmer(),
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
              child: Icon(Icons.arrow_back, color: Colors.white, size: 26.w),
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

  Widget _buildTransactionShimmer() {
    return Column(
      children: List.generate(
        2,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Row(
            children: [
              _shimmerBox(width: 42.w, height: 42.w, borderRadius: 22.r),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(width: 90.w, height: 14.h, borderRadius: 6.r),
                    SizedBox(height: 7.h),
                    _shimmerBox(width: 120.w, height: 11.h, borderRadius: 6.r),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              _shimmerBox(width: 45.w, height: 15.h, borderRadius: 6.r),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    required double borderRadius,
  }) {
    return _ShimmerAnimation(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xff292929),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class _ShimmerAnimation extends StatefulWidget {
  const _ShimmerAnimation({required this.child});

  final Widget child;

  @override
  State<_ShimmerAnimation> createState() => _ShimmerAnimationState();
}

class _ShimmerAnimationState extends State<_ShimmerAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animation = Tween<double>(
      begin: -1,
      end: 2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value, 0),
              colors: const [
                Color(0xff292929),
                Color(0xff414141),
                Color(0xff292929),
              ],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}
