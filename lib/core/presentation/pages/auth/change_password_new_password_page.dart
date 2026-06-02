import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

/// Change Password flow - create new password page
class ChangePasswordNewPasswordPage extends StatefulWidget {
  const ChangePasswordNewPasswordPage({super.key});

  @override
  State<ChangePasswordNewPasswordPage> createState() =>
      _ChangePasswordNewPasswordPageState();
}

class _ChangePasswordNewPasswordPageState
    extends State<ChangePasswordNewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _newPasswordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _newPasswordController.text == _confirmPasswordController.text;
  }

  void _savePassword() {
    if (_formKey.currentState!.validate()) {
      if (_newPasswordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Passwords do not match'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // TODO: Implement password reset API call
      context.go(AppRoutes.changePasswordSuccess);
    }
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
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
                        ],
                      ),
                      SizedBox(height: 24.h),
                      Text(
                        'Set New Password',
                        style: AppTypography.h3.copyWith(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      SizedBox(height: 28.h),
                      Container(
                        width: 354.w,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 26.h,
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
                                children: const [
                                  TextSpan(
                                    text: '* ',
                                    style: TextStyle(
                                      color: Color(0xFFE80202),
                                      fontSize: 15,
                                    ),
                                  ),
                                  TextSpan(text: 'Set New Password'),
                                ],
                              ),
                            ),
                            SizedBox(height: 12.h),
                            AppTextField(
                              controller: _newPasswordController,
                              hintText: localizations.newPasswordPlaceholder,
                              obscureText: !_isNewPasswordVisible,
                              keyboardType: TextInputType.visiblePassword,
                              borderColor: const Color(0xFFE2E2E2),
                              fillColor: Colors.white,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isNewPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  size: 18.w,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isNewPasswordVisible =
                                        !_isNewPasswordVisible;
                                  });
                                },
                              ),
                              onChanged: (value) => setState(() {}),
                              validator: _validatePassword,
                            ),
                            SizedBox(height: 24.h),
                            RichText(
                              text: TextSpan(
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.lightBlack,
                                ),
                                children: const [
                                  TextSpan(
                                    text: '* ',
                                    style: TextStyle(
                                      color: Color(0xFFE80202),
                                      fontSize: 15,
                                    ),
                                  ),
                                  TextSpan(text: 'Confirm New Password'),
                                ],
                              ),
                            ),
                            SizedBox(height: 12.h),
                            AppTextField(
                              controller: _confirmPasswordController,
                              hintText:
                                  localizations.newPasswordConfirmPlaceholder,
                              obscureText: !_isConfirmPasswordVisible,
                              keyboardType: TextInputType.visiblePassword,
                              borderColor: const Color(0xFFE2E2E2),
                              fillColor: Colors.white,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isConfirmPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  size: 18.w,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isConfirmPasswordVisible =
                                        !_isConfirmPasswordVisible;
                                  });
                                },
                              ),
                              onChanged: (value) => setState(() {}),
                              validator: _validateConfirmPassword,
                            ),
                            SizedBox(height: 32.h),
                            SizedBox(
                              width: double.infinity,
                              height: 54.h,
                              child: ElevatedButton(
                                onPressed: _isFormValid ? _savePassword : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandRed,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: AppColors.brandRed
                                      .withOpacity(0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18.r),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  localizations.newPasswordSaveButton,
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
                    ],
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

