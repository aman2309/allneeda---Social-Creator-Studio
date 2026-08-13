
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_pin_controller.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<WalletPinController>().loadPinStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: Consumer<WalletPinController>(
                builder: (context, controller, child) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 18.h,
                    ),
                    child: Column(
                      children: [
                        _buildSettingsCard(
                          image: "assets/images/payment_card.png",
                          title: "Payment methods",
                          subtitle: "Manage your payment methods.",
                          onTap: () {
                            context.push(
                              AppRoutes.paymentMethodPage,
                            );
                          },
                        ),

                        SizedBox(height: 14.h),

                        _buildSettingsCard(
                          image: "assets/images/key.png",
                          title: "PIN",
                          subtitle: controller.isCheckingPinStatus
                              ? "Checking your payment PIN..."
                              : controller.isPinSet
                              ? "Update,Forgot PIN."
                              : "Setup your payment PIN",
                          onTap: controller.isCheckingPinStatus
                              ? () {}
                              : () {
                            if (controller.isPinSet) {
                              // PIN already exists
                              context.push(
                                AppRoutes.updatePin,
                              );
                            } else {
                              // PIN not created yet
                              controller.startSetupFlow();

                              context.push(
                                AppRoutes.pinSetupOnboard,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 70.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 20.w),
              child: GestureDetector(
                onTap: () {
                  context.pop();
                },
                child: SizedBox(
                  width: 36.w,
                  height: 36.w,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 21.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            "Settings",
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard({
    required String image,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: double.infinity,
          height: 74.h,
          padding: EdgeInsets.symmetric(
            horizontal: 20.w,
          ),
          decoration: BoxDecoration(
            color: const Color(0xff171717),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 30.w,
                height: 30.w,
                child: Image.asset(
                  image,
                  width: 24.w,
                  height: 24.w,
                  fit: BoxFit.contain,
                ),
              ),

              SizedBox(width: 12.w),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 4.h),

                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white54,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 12.w),

              Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: 26.w,
              ),
            ],
          ),
        ),
      ),
    );
  }
}