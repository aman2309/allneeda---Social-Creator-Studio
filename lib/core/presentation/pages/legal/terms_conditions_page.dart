import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Terms & Conditions page closely matching the latest Figma design.
class TermsConditionsPage extends StatefulWidget {
  const TermsConditionsPage({super.key});

  @override
  State<TermsConditionsPage> createState() => _TermsConditionsPageState();
}

class _TermsConditionsPageState extends State<TermsConditionsPage> {
  bool _isAgreed = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              Row(
                children: [
                  SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12.r),
                        onTap: () => context.pop(),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 20.w,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Terms & Condition',
                        style: AppTypography.h4.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 40.w),
                ],
              ),
              SizedBox(height: 24.h),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 24.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F4),
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8.r,
                              offset: Offset(0, 4.h),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 85.w,
                              height: 85.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.brandRed.withOpacity(0.85),
                                    AppColors.brandRed,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Logo Here',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            _buildParagraph(
                              'By using AppName, you agree to our terms and conditions. You are responsible for maintaining your account and ensuring all information provided is accurate.',
                            ),
                            SizedBox(height: 16.h),
                            _buildParagraph(
                              'All bookings made through the app are subject to availability, and cancellation or refund policies may vary depending on the host. Payments are processed securely, and service or cleaning fees may apply.',
                            ),
                            SizedBox(height: 16.h),
                            _buildParagraph(
                              'Users must treat hosts, guests, and properties with respect â€” any misuse or violations may result in penalties or account suspension. You must not post false, offensive, or copyrighted content, and reviews must remain honest. We respect your privacy and handle your data in accordance with our privacy policy.',
                            ),
                            SizedBox(height: 16.h),
                            _buildParagraph(
                              'These terms may be updated occasionally, and continued use of the app indicates your acceptance of any changes. For any issues or support, please refer to the Help & Support section within the app.',
                            ),
                          ],
                        ),
                      ),
                      // SizedBox(height: 24.h),
                      // GestureDetector(
                      //   onTap: () => setState(() => _isAgreed = !_isAgreed),
                      //   behavior: HitTestBehavior.opaque,
                      //   child: Container(
                      //     padding: EdgeInsets.symmetric(
                      //       horizontal: 12.w,
                      //       vertical: 14.h,
                      //     ),
                      //     decoration: BoxDecoration(
                      //       color: Colors.white,
                      //       borderRadius: BorderRadius.circular(12.r),
                      //       boxShadow: [
                      //         BoxShadow(
                      //           color: Colors.black.withOpacity(0.08),
                      //           blurRadius: 10.r,
                      //           offset: Offset(0, 4.h),
                      //         ),
                      //       ],
                      //     ),
                      //     child: Row(
                      //       children: [
                      //         _AgreementCheckbox(isChecked: _isAgreed),
                      //         SizedBox(width: 12.w),
                      //         Expanded(
                      //           child: Text(
                      //             'I agree to the Terms & Conditions and Privacy Policy',
                      //             style: AppTypography.bodySmall.copyWith(
                      //               fontSize: 12.sp,
                      //               fontWeight: FontWeight.w600,
                      //               color: Colors.black,
                      //             ),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      SizedBox(height: 32.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Text(
      text,
      style: AppTypography.bodySmall.copyWith(
        fontSize: 12.sp,
        height: 1.6,
        color: Colors.black,
      ),
    );
  }
}

class _AgreementCheckbox extends StatelessWidget {
  const _AgreementCheckbox({required this.isChecked});

  final bool isChecked;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        color: isChecked ? AppColors.brandRed : Colors.white,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: isChecked ? Colors.white : const Color(0xFFC2C2C2),
          width: 1.5.w,
        ),
      ),
      child: isChecked
          ? Icon(
              Icons.check,
              size: 14.w,
              color: Colors.white,
            )
          : null,
    );
  }
}


