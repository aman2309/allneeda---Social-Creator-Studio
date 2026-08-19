import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/presentation/models/gift_card_recharge_model.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Recharge virtual coins screen - Figma node 852-47309
class VirtualCoinRechargePage extends StatefulWidget {
  const VirtualCoinRechargePage({super.key});

  @override
  State<VirtualCoinRechargePage> createState() =>
      _VirtualCoinRechargePageState();
}

class _VirtualCoinRechargePageState extends State<VirtualCoinRechargePage> {
  List<GiftCardRechargeModel> _options = [];
  bool _isLoading = true;
  GiftCardRechargeModel? _selected;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final controller = context.read<WalletController>();

      await controller.loadAvailableCoins();

      await _fetchOptions();
    });
  }

  Future<void> _fetchOptions() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.getAllGiftCardsRechargeCoin,
      );
      if (response.statusCode == 200 &&
          response.data != null &&
          (response.data['success'] == true)) {
        final List<dynamic> data = response.data['data'] ?? [];
        final options = data
            .map(
              (e) => GiftCardRechargeModel.fromJson(e as Map<String, dynamic>),
            )
            .where((o) => o.status)
            .toList();
        if (mounted) {
          setState(() {
            _options = options;
            _selected = options.isNotEmpty ? options.first : null;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load recharge options: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleRecharge() async {
    final selected = _selected;

    if (selected == null) {
      debugPrint("No package selected");
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final walletController = context.read<WalletController>();

      final success = await walletController.rechargeCoins(
        selected.giftCardRechargeCoinId ?? 0,
      );

      debugPrint("Recharge Success : $success");

      if (!mounted) return;

      setState(() => _isProcessing = false);

      if (!success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Recharge failed")));
        return;
      }

      await _showRechargeSuccess();

      if (!mounted) return;

      context.pop(true);
    } catch (e) {
      if (!mounted) return;

      setState(() => _isProcessing = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _showRechargeSuccess() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          backgroundColor: const Color(0xff1C1C1E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: Color(0xff22C55E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 42),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Coins recharged successfully",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (_, controller, __) {
        final balance = controller.availableCoins;

        return Scaffold(
          backgroundColor: const Color(0xFF111111),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header - Back + Recharge title + Balance
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 25.w,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recharge',
                              style: GoogleFonts.roboto(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4.h),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Image.asset(
                            "assets/images/coin.png",
                            width: 18.w,
                            height: 18.w,
                            fit: BoxFit.contain,
                          ),

                          SizedBox(width: 5.w),
                          Text(
                            '$balance',
                            style: GoogleFonts.roboto(
                              fontSize: 16.sp,
                              color: const Color(0xFFCDCDCD),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                // Recharge options grid
                Expanded(
                  child: _isLoading
                      ? const _RechargeOptionsShimmer()
                      : Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  childAspectRatio: 1.4,
                                  crossAxisSpacing: 10.w,
                                  mainAxisSpacing: 10.h,
                                ),
                            itemCount: _options.length,
                            itemBuilder: (context, index) {
                              final opt = _options[index];
                              final isSelected = _selected?.id == opt.id;
                              return GestureDetector(
                                onTap: () {
                                  setState(() => _selected = opt);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10.r),
                                    border: isSelected
                                        ? Border.all(
                                            color: Colors.green,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            "assets/images/coin.png",
                                            width: 16.w,
                                            height: 16.w,
                                            fit: BoxFit.contain,
                                          ),
                                          SizedBox(width: 6.w),
                                          Text(
                                            '${opt.coin}',
                                            style: GoogleFonts.inter(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        '\$ ${opt.price.toStringAsFixed(2)}',
                                        style: GoogleFonts.roboto(
                                          fontSize: 14.sp,
                                          color: const Color(0xFFCDCDCD),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 34.h),
                  child: GestureDetector(
                    onTap: _isProcessing ? null : _handleRecharge,
                    child: Container(
                      width: double.infinity,
                      height: 40.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF51A2FF), // blue
                            Color(0xFFAD46FF), // purple
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                      child: Center(
                        child: _isProcessing
                            ? SizedBox(
                                width: 24.w,
                                height: 24.w,
                                child: const ThemedLoader(
                                  useLightColor: true,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Recharge',
                                style: GoogleFonts.roboto(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RechargeOptionsShimmer extends StatefulWidget {
  const _RechargeOptionsShimmer();

  @override
  State<_RechargeOptionsShimmer> createState() =>
      _RechargeOptionsShimmerState();
}

class _RechargeOptionsShimmerState extends State<_RechargeOptionsShimmer>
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
      padding: EdgeInsets.symmetric(horizontal: 16.w),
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
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 6,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.4,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
              ),
              itemBuilder: (_, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xff292929),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 16.w,
                            height: 16.w,
                            decoration: const BoxDecoration(
                              color: Color(0xff3A3A3A),
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            width: 42.w,
                            height: 16.h,
                            decoration: BoxDecoration(
                              color: const Color(0xff3A3A3A),
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        width: 55.w,
                        height: 13.h,
                        decoration: BoxDecoration(
                          color: const Color(0xff3A3A3A),
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
