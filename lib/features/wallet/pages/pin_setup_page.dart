import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class PinSetupOnboardPage extends StatelessWidget {
  const PinSetupOnboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                ),
                child: Column(
                  children: [
                    SizedBox(height: 35.h),

                    // PIN icon
                    Image.asset(
                      "assets/images/key.png",
                      width: 60.w,
                      height: 60.w,
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: 24.h),

                    Text(
                      "Setup your PIN",
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Text(
                      "This PIN will be used for transferring money among each other.",
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white54,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: 18.h),

                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed: () {
                          context.push(
                            AppRoutes.createPinEnterPhoneEmail,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          const Color(0xffFF246B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          "Create PIN",
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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
                    size: 24.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            "PIN setup",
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
}