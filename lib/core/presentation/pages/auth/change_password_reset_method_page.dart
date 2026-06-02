import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/send_otp.dart';

/// Change Password flow - choose verification method page
class ChangePasswordResetMethodPage extends StatefulWidget {
  const ChangePasswordResetMethodPage({super.key});

  @override
  State<ChangePasswordResetMethodPage> createState() =>
      _ChangePasswordResetMethodPageState();
}

class _ChangePasswordResetMethodPageState
    extends State<ChangePasswordResetMethodPage> {
  late final TextEditingController _contactController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _contactController = TextEditingController(text: '+91 9900227827');
  }

  @override
  void dispose() {
    _contactController.dispose();
    super.dispose();
  }

  String _extractPhoneDigits(String formatted) {
    final digits = formatted.replaceAll(RegExp(r'[^\d]'), '');
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  Future<void> _handleGetOtp() async {
    final contact = _contactController.text.trim();
    if (contact.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter your registered contact number.',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.brandRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final phoneDigits = _extractPhoneDigits(contact);
      final sendOTP = sl<SendOTP>();
      final result = await sendOTP(SendOtpParams(phoneNumber: phoneDigits));

      if (!mounted) return;

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                failure.message ?? 'Failed to send OTP',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.white,
                ),
              ),
              backgroundColor: AppColors.brandRed,
            ),
          );
        },
        (_) {
          context.push(
            '${AppRoutes.changePasswordOtp}?phoneNumber=${Uri.encodeComponent(contact)}',
          );
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to send OTP. Please try again.',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.brandRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 44.w,
                      height: 44.w,
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18.w,
                          color: Colors.grey,
                        ),
                        onPressed: () => context.pop(),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Text(
                        'Forgot Password?',
                        style: AppTypography.h3.copyWith(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                    SizedBox(height: 28.h),
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 354.w,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 24.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDEDED),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.lightBlack,
                                ),
                                children: [
                                  TextSpan(
                                    text: '* ',
                                    style: TextStyle(
                                      color: const Color(0xFFE80202),
                                      fontSize: 15.sp,
                                    ),
                                  ),
                                  const TextSpan(
                                    text:
                                        'Enter registered contact number for Recover Password ',
                                  ),
                                  TextSpan(
                                    text: 'OTP',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.lightBlack,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16.h),
                            AppTextField(
                              controller: _contactController,
                              keyboardType: TextInputType.phone,
                              hintText: '+91 9900227827',
                              borderColor: const Color(0xFFDEDEDE),
                              height: 46.h,
                              fillColor: Colors.white,
                            ),
                            SizedBox(height: 50.h),
                            SizedBox(
                              width: double.infinity,
                              height: 54.h,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : () => _handleGetOtp(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandRed,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18.r),
                                  ),
                                  elevation: 0,
                                ),
                                child: _isLoading
                                    ? SizedBox(
                                        width: 24.w,
                                        height: 24.h,
                                        child: const ThemedLoader(
                                          useLightColor: true,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Get OTP',
                                        style: AppTypography.button.copyWith(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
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
            ),
          ],
        ),
      ),
    );
  }
}

