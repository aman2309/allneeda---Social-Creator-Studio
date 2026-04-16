import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Change Password flow - success confirmation screen
class ChangePasswordSuccessPage extends StatefulWidget {
  const ChangePasswordSuccessPage({super.key});

  @override
  State<ChangePasswordSuccessPage> createState() =>
      _ChangePasswordSuccessPageState();
}

class _ChangePasswordSuccessPageState
    extends State<ChangePasswordSuccessPage> {
  Timer? _redirectTimer;
  static const _redirectDelay = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _redirectTimer = Timer(_redirectDelay, _navigateToMain);
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    super.dispose();
  }

  void _navigateToMain() {
    if (!mounted) return;
    context.go(AppRoutes.mainNavigation);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              SizedBox(height: 40.h),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/password/password_reset_success.png',
                      width: 220.w,
                      height: 220.w,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 32.h),
                    Text(
                      localizations.passwordResetSuccessTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.h3.copyWith(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    SizedBox(
                      width: 0.78.sw,
                      child: Text(
                        localizations.passwordResetSuccessSubtitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF888888),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


