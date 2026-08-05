import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/presentation/models/gift_card_recharge_model.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/domain/usecases/create_stripe_payment_intent.dart';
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
    _fetchOptions();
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
     print("Please select a recharge option");
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final balance = profileProvider.userProfile?.virtualCoin ?? 0;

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
                  ? const Center(child: ThemedLoader())
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
                                color: Colors.white.withOpacity(0.1),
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
  }
}
