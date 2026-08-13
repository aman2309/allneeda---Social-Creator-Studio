import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/forgot_password_change_password.dart';

/// Forgot password - set new password page (matches login OTP layout)
class ChangePasswordNewPasswordPage extends StatefulWidget {
  const ChangePasswordNewPasswordPage({super.key, this.email = ''});

  final String email;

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
  bool _isSaving = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _newPasswordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _newPasswordController.text == _confirmPasswordController.text &&
        _newPasswordController.text.length >= 8;
  }

  Future<void> _savePassword() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    final email = widget.email;
    if (email.isEmpty) {
      AppSnackbar.showError(
        'Session expired. Please restart the reset process.',
        context: context,
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final forgotPasswordChangePassword = sl<ForgotPasswordChangePassword>();
      final result = await forgotPasswordChangePassword(
        ForgotPasswordChangePasswordParams(
          email: email,
          newPassword: _newPasswordController.text,
        ),
      );

      if (!mounted) return;

      result.fold(
        (failure) {
          AppSnackbar.showError(
            failure.message ?? 'Failed to reset password. Please try again.',
            context: context,
          );
        },
        (_) {
          context.go(AppRoutes.changePasswordSuccess);
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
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
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16.h,
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 39.w),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 40.h),
                  Container(
                    width: 143.w,
                    height: 140.928.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(84.r),
                    ),
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(84.r),
                        child: Image.asset(
                          'assets/images/logo_ellipse.webp',
                          width: 143.w,
                          height: 140.928.h,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'Set New Password',
                    style: GoogleFonts.poppins(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                  SizedBox(height: 53.h),
                  Text(
                    'Create a strong password for your account',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF202020),
                    ),
                  ),
                  SizedBox(height: 38.h),
                  AppTextField(
                    controller: _newPasswordController,
                    hintText: localizations.newPasswordPlaceholder,
                    obscureText: !_isNewPasswordVisible,
                    keyboardType: TextInputType.visiblePassword,
                    height: 46.h,
                    fillColor: const Color(0xFFE7E7E7),
                    borderColor: Colors.grey,
                    borderRadius: BorderRadius.circular(6.r),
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
                          _isNewPasswordVisible = !_isNewPasswordVisible;
                        });
                      },
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: _validatePassword,
                  ),
                  SizedBox(height: 16.h),
                  AppTextField(
                    controller: _confirmPasswordController,
                    hintText: localizations.newPasswordConfirmPlaceholder,
                    obscureText: !_isConfirmPasswordVisible,
                    keyboardType: TextInputType.visiblePassword,
                    height: 46.h,
                    fillColor: const Color(0xFFE7E7E7),
                    borderColor: Colors.grey,
                    borderRadius: BorderRadius.circular(6.r),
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
                    onChanged: (_) => setState(() {}),
                    validator: _validateConfirmPassword,
                  ),
                  SizedBox(height: 52.h),
                  SizedBox(
                    width: 330.w,
                    height: 50.h,
                    child: IgnorePointer(
                      ignoring: _isSaving,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: _isSaving ? 0.85 : 1,
                        child: ElevatedButton(
                          onPressed: _isFormValid
                              ? () async {
                                  if (_isSaving) return;
                                  FocusScope.of(context).unfocus();
                                  await _savePassword();
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandRed,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.brandRed
                                .withValues(alpha: 0.3),
                            disabledForegroundColor: Colors.white.withValues(
                              alpha: 0.5,
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            splashFactory: NoSplash.splashFactory,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: _isSaving
                                ? SizedBox(
                                    key: const ValueKey('loader'),
                                    width: 20.w,
                                    height: 20.h,
                                    child: ThemedLoader(
                                      useLightColor: true,
                                      strokeWidth: 2.w,
                                    ),
                                  )
                                : Text(
                                    localizations.newPasswordSaveButton,
                                    key: const ValueKey('text'),
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
