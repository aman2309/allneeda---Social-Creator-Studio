import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/presentation/widgets/auth/otp_input_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';

/// OTP verification page for account deactivation
/// Shows OTP on screen for debugging
class SocialDeactivateAccountOtpPage extends StatefulWidget {
  const SocialDeactivateAccountOtpPage({
    super.key,
    required this.phoneNumber,
    required this.countryCode,
    this.debugOtp,
  });

  final String phoneNumber;
  final String countryCode;
  final String? debugOtp;

  @override
  State<SocialDeactivateAccountOtpPage> createState() =>
      _SocialDeactivateAccountOtpPageState();
}

class _SocialDeactivateAccountOtpPageState
    extends State<SocialDeactivateAccountOtpPage> {
  bool _isVerifying = false;

  String _formatPhoneNoForApi() {
    final digitsOnly = widget.phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return digitsOnly;
  }

  void _onOtpChanged(String otp) {
    if (otp.length == 4) {
      _verifyOtp(otp);
    }
  }

  Future<void> _verifyOtp(String otp) async {
    if (otp.length != 4 || _isVerifying) return;

    setState(() => _isVerifying = true);

    try {
      final phoneNo = _formatPhoneNoForApi();
      final authDataSource = sl<AuthRemoteDataSource>();
      // await authDataSource.verifyOTPForDeactivate(phoneNo, otp);

      await authDataSource.verifyOTPForDeactivate(
        phoneNo,
        widget.countryCode,
        otp,
      );
      if (mounted) {
        AppSnackbar.showSuccess('OTP verified successfully');
        context.push(
          AppRoutes.socialDeactivateAccountReason,
          extra: widget.phoneNumber,
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 32.h),
            _ShieldIcon(),
            SizedBox(height: 8.h),
            _DescriptionText(phoneNumber: widget.phoneNumber),
            SizedBox(height: 24.h),
            // Debug OTP display - always show when available
            if (widget.debugOtp != null && widget.debugOtp!.isNotEmpty) ...[
              _DebugOtpBanner(otp: widget.debugOtp!),
              SizedBox(height: 24.h),
            ],
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  children: [
                    OtpInputWidget(
                      onChanged: _onOtpChanged,
                      length: 4,
                    ),
                    if (_isVerifying) ...[
                      SizedBox(height: 24.h),
                      const ThemedLoader(),
                    ],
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

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Verify OTP',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/icons/social/deactivate_shield.png',
        width: 70.w,
        height: 70.w,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  const _DescriptionText({required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Text(
        'Enter the OTP sent to $phoneNumber',
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white.withOpacity(0.7),
          height: 1.4,
        ),
      ),
    );
  }
}

/// Debug banner - shows OTP on screen for development/testing
class _DebugOtpBanner extends StatelessWidget {
  const _DebugOtpBanner({required this.otp});

  final String otp;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.2),
        border: Border.all(color: Colors.orange, width: 1.5.w),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bug_report, size: 20.w, color: Colors.orange),
          SizedBox(width: 8.w),
          Text(
            'Debug OTP: ',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.orange,
            ),
          ),
          Text(
            otp,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    );
  }
}
