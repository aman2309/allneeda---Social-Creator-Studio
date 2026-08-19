import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/models/wallet_transaction_model.dart';
import 'package:mr_amani_customer_app/features/wallet/widgets/wallet_transaction_tile.dart';
import 'package:provider/provider.dart';

import '../controller/wallet_controller.dart';

class WalletTransactionsPage extends StatefulWidget {
  const WalletTransactionsPage({super.key});

  @override
  State<WalletTransactionsPage> createState() => _WalletTransactionsPageState();
}

class _WalletTransactionsPageState extends State<WalletTransactionsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletController>().loadWalletTransactions(
        refresh: true,
        type: null,
      );
    });
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) {
        return;
      }

      final controller = context.read<WalletController>();

      // Don't paginate while loading.
      if (controller.isTransactionLoading ||
          controller.isTransactionPaginationLoading) {
        return;
      }

      // No more data.
      if (!controller.transactionHasNextPage) {
        return;
      }

      final position = _scrollController.position;

      // Load next page near bottom.
      if (position.pixels >= position.maxScrollExtent - 150) {
        controller.loadWalletTransactions();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
              onRefresh: controller.refreshWalletTransactions,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    SizedBox(height: 12.h),

                    _header(),

                    SizedBox(height: 8.h),

                    _tabs(controller),

                    SizedBox(height: 28.h),

                    _buildTransactionList(controller),

                    SizedBox(height: 24.h),

                    if (controller.isTransactionPaginationLoading)
                      const _TransactionPaginationShimmer(),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header() {
    return SizedBox(
      height: 42.h,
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
            "Transactions",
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

  Widget _tabs(WalletController controller) {
    return Container(
      height: 52.h,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xff222222), width: 1)),
      ),
      child: Row(
        children: [
          _tab(
            title: "All",
            selected: controller.selectedTransactionType == null,
            onTap: () async {
              if (controller.selectedTransactionType == null) {
                return;
              }

              if (_scrollController.hasClients) {
                await _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                );
              }

              await controller.changeTransactionTab(null);
            },
          ),
          _tab(
            title: "Money In",
            selected: controller.selectedTransactionType == "credit",
            onTap: () async {
              if (controller.selectedTransactionType == "credit") {
                return;
              }

              if (_scrollController.hasClients) {
                await _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                );
              }

              await controller.changeTransactionTab("credit");
            },
          ),
          _tab(
            title: "Money Out",
            selected: controller.selectedTransactionType == "debit",
            onTap: () async {
              if (controller.selectedTransactionType == "debit") {
                return;
              }

              if (_scrollController.hasClients) {
                await _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                );
              }

              await controller.changeTransactionTab("debit");
            },
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.white : const Color(0xff8E8E93),
                  ),
                  child: Text(title),
                ),
              ),
            ),

            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: selected ? 160.w : 0,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xffFF2F77),
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(WalletController controller) {
    if (controller.isTransactionLoading &&
        controller.walletTransactions.isEmpty) {
      return const _WalletTransactionsShimmer();
    }

    if (controller.walletTransactions.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 80.h),
        child: Column(
          children: [
            Image.asset("assets/images/empty_transaction.png", width: 140.w),

            SizedBox(height: 20.h),

            Text(
              "No transactions found",
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white60,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),

      itemCount: controller.walletTransactions.length,

      separatorBuilder: (_, __) => SizedBox(height: 2.h),

      itemBuilder: (_, index) {
        final item = controller.walletTransactions[index];

        return WalletTransactionTile(
          icon: _icon(item.category),

          title: _title(item),

          date: _date(item.createdAt),

          amount: item.formattedAmount,

          isCredit: item.isCredit,

          showDivider: index != controller.walletTransactions.length - 1,

          onTap: () {
            // Transaction Details
          },
        );
      },
    );
  }

  String _icon(String category) {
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
        return "assets/images/send_money.png";
    }
  }

  String _title(WalletTransactionModel item) {
    switch (item.category) {
      case "add_money":
        return "Added Money";

      case "withdraw":
        return "Withdraw";

      case "send_money":
        return "Send Money";

      case "request":
        return "Request";

      default:
        return item.description;
    }
  }

  String _date(DateTime date) {
    return DateFormat("dd MMMM, yyyy").format(date);
  }
}

class _WalletTransactionsShimmer extends StatefulWidget {
  const _WalletTransactionsShimmer();

  @override
  State<_WalletTransactionsShimmer> createState() =>
      _WalletTransactionsShimmerState();
}

class _WalletTransactionsShimmerState extends State<_WalletTransactionsShimmer>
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
              7,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: Container(
                  height: 104.h,
                  decoration: const BoxDecoration(color: Color(0xff181818)),
                  child: Row(
                    children: [
                      Container(
                        width: 66.w,
                        height: 66.w,
                        decoration: BoxDecoration(
                          color: const Color(0xff292929),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                      ),

                      SizedBox(width: 18.w),

                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 150.w,
                              height: 17.h,
                              decoration: BoxDecoration(
                                color: const Color(0xff2A2A2A),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            ),

                            SizedBox(height: 10.h),

                            Container(
                              width: 115.w,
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

                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: 75.w,
                            height: 17.h,
                            decoration: BoxDecoration(
                              color: const Color(0xff2A2A2A),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),

                          SizedBox(height: 12.h),

                          Container(
                            width: 18.w,
                            height: 18.w,
                            decoration: BoxDecoration(
                              color: const Color(0xff2A2A2A),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ],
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

class _TransactionPaginationShimmer extends StatefulWidget {
  const _TransactionPaginationShimmer();

  @override
  State<_TransactionPaginationShimmer> createState() =>
      _TransactionPaginationShimmerState();
}

class _TransactionPaginationShimmerState
    extends State<_TransactionPaginationShimmer>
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
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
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
            child: Container(
              width: 80.w,
              height: 18.h,
              decoration: BoxDecoration(
                color: const Color(0xff292929),
                borderRadius: BorderRadius.circular(6.r),
              ),
            ),
          );
        },
      ),
    );
  }
}
