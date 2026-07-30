import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/services/deep_link_service.dart';
import 'package:mr_amani_customer_app/core/utils/app_session.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/phone_formatter.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/auth/domain/entities/verify_otp_response.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/check_user_login.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/login_with_email.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

import '../../../../social_login/auth_controller.dart';

enum _LoginMethod { phone, email }

/// Login page with phone/email fields and social login options
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedCountryCode = '+1';
  _LoginMethod _loginMethod = _LoginMethod.phone;
  bool _isLoading = false;
  bool _isPasswordObscured = true;

  String? _phoneError;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchLoginMethod(_LoginMethod method) {
    if (_loginMethod == method) return;
    setState(() {
      _loginMethod = method;
      _phoneError = null;
      _emailError = null;
      _passwordError = null;
    });
  }

  Future<void> _handlePhoneLogin() async {
    // if (_isLoading) return;

    final phoneNumber = _phoneController.text
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '');
    //
    // final phoneError = Validators.validatePhone(phoneNumber);
    // if (phoneError != null) {
    //   AppSnackbar.showError(phoneError, context: context);
    //   return;
    // }
    final error = Validators.validatePhone(phoneNumber);

    if (error != null) {
      setState(() {
        _phoneError = error;
      });
      return;
    }
    // ✅ ADD HERE (IMPORTANT)
    setState(() {
      _phoneError = null; // clear error
    });

    // setState(() {
    //     _isLoading = true;
    //   });

    try {
      // Call userLogin API (handles both user check and OTP sending)
      final checkUserLogin = sl<CheckUserLogin>();
      final userLoginResult = await checkUserLogin(
        Params(phoneNo: phoneNumber, countryCode: _selectedCountryCode),
      );

      userLoginResult.fold(
        (failure) {
          // Error is already handled by error interceptor and shown via snackbar
          debugPrint('User login failed: ${failure.message}');
        },
        (response) async {
          // Show success message if available
          if (mounted && response.message != null) {
            AppSnackbar.showSuccess(response.message!);
          }

          // Send OTP via Twilio SMS if OTP is available
          if (response.otp != null && response.otp!.isNotEmpty) {
            try {
              final twilioPhoneNumber = PhoneFormatter.formatForTwilio(
                _selectedCountryCode,
                phoneNumber,
              );
              final smsBody = 'Your OTP code is: ${response.otp}';
              final authRemoteDataSource = sl<AuthRemoteDataSource>();
              await authRemoteDataSource.sendTwilioSMS(
                twilioPhoneNumber,
                smsBody,
              );
              debugPrint('Twilio SMS sent successfully to $twilioPhoneNumber');
            } catch (e) {
              // Log error but don't block the flow
              debugPrint('Failed to send Twilio SMS: $e');
            }
          }

          // Navigate to OTP verification page with phone number and OTP
          if (mounted) {
            final formattedPhoneNumber = '$_selectedCountryCode $phoneNumber';
            debugPrint('Login response OTP: ${response.otp}');
            final otpParam = response.otp != null
                ? '&otp=${Uri.encodeComponent(response.otp!)}'
                : '';
            final route =
                '${AppRoutes.otpVerification}?phoneNumber=${Uri.encodeComponent(formattedPhoneNumber)}$otpParam';
            debugPrint('Navigating to OTP page with route: $route');
            context.push(route);
          }
        },
      );
    } catch (e) {
      // Error is already handled by error interceptor and shown via snackbar
      debugPrint('Error in login flow: $e');
    } finally {
      // if (mounted) {
      //   setState(() {
      //     _isLoading = false;
      //   });
      // }
    }
  }

  // Future<void> _handleEmailLogin() async {
  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;
  //
  //   final emailError = Validators.validateRequiredEmail(email);
  //   final passwordError = Validators.validatePassword(password);
  //
  //   if (emailError != null || passwordError != null) {
  //     setState(() {
  //       _emailError = emailError;
  //       _passwordError = passwordError;
  //     });
  //     return;
  //   }
  //
  //   setState(() {
  //     _emailError = null;
  //     _passwordError = null;
  //   });
  //
  //   try {
  //     final loginWithEmail = sl<LoginWithEmail>();
  //     final result = await loginWithEmail(
  //       LoginWithEmailParams(email: email, password: password),
  //     );
  //
  //     VerifyOtpResponse? loginResponse;
  //     result.fold(
  //       (failure) {
  //         debugPrint('Email login failed: ${failure.message}');
  //       },
  //       (response) {
  //         loginResponse = response;
  //       },
  //     );
  //
  //     if (loginResponse == null || !mounted) return;
  //
  //     if (loginResponse!.message != null && loginResponse!.message!.isNotEmpty) {
  //       AppSnackbar.showSuccess(loginResponse!.message!);
  //     }
  //
  //     if (loginResponse!.token != null) {
  //       await TokenStorage.saveAccessToken(loginResponse!.token!);
  //     }
  //     if (loginResponse!.refreshToken != null) {
  //       await TokenStorage.saveRefreshToken(loginResponse!.refreshToken!);
  //     }
  //     if (loginResponse!.userId != null) {
  //       await TokenStorage.saveUserId(loginResponse!.userId!);
  //     }
  //     if (loginResponse!.mongoId != null) {
  //       await TokenStorage.saveMongoUserId(loginResponse!.mongoId!);
  //     }
  //
  //     if (!mounted) return;
  //     AppSession.onLoginSuccess(context);
  //
  //     final pendingPostId = await DeepLinkService.consumePendingPostId();
  //     if (!mounted) return;
  //     if (pendingPostId != null) {
  //       AppRouter.openSharedPost(pendingPostId);
  //     } else {
  //       context.go(AppRoutes.socialNavigation);
  //     }
  //   } catch (e) {
  //     debugPrint('Error in email login flow: $e');
  //   }
  // }

  // Future<void> _handleEmailLogin() async {
  //   final email = _emailController.text.trim();
  //
  //   final emailError = Validators.validateRequiredEmail(email);
  //
  //   if (emailError != null) {
  //     setState(() {
  //       _emailError = emailError;
  //     });
  //     return;
  //   }
  //
  //   setState(() {
  //     _emailError = null;
  //   });
  //
  //   try {
  //     // Same way as phone login
  //     final checkUserEmailLogin = sl<CheckUserEmailLogin>();
  //
  //     final result = await checkUserEmailLogin(
  //       EmailParams(
  //         email: email, // backend should support email
  //       ),
  //     );
  //
  //     result.fold(
  //           (failure) {
  //         debugPrint('Email login failed: ${failure.message}');
  //       },
  //           (response) async {
  //         if (mounted && response.message != null) {
  //           AppSnackbar.showSuccess(response.message!);
  //         }
  //
  //         if (mounted) {
  //           final otpParam = response.otp != null
  //               ? '&otp=${Uri.encodeComponent(response.otp!)}'
  //               : '';
  //
  //           final route =
  //               '${AppRoutes.otpVerification}'
  //               '?email=${Uri.encodeComponent(email)}$otpParam';
  //
  //           debugPrint('Navigating to OTP page with route: $route');
  //
  //           context.push(route);
  //         }
  //       },
  //     );
  //   } catch (e) {
  //     debugPrint('Error in email login flow: $e');
  //   }
  // }
  Future<void> _handleEmailLogin() async {
    debugPrint('===== EMAIL LOGIN START =====');

    final email = _emailController.text.trim();
    debugPrint('Email: $email');

    final emailError = Validators.validateRequiredEmail(email);

    if (emailError != null) {
      debugPrint('Email Validation Error: $emailError');

      setState(() {
        _emailError = emailError;
      });
      return;
    }

    setState(() {
      _emailError = null;
    });

    try {
      debugPrint('Getting CheckUserEmailLogin from DI');

      final checkUserEmailLogin = sl<CheckUserEmailLogin>();

      debugPrint('Calling API...');

      final result = await checkUserEmailLogin(EmailParams(email: email));

      debugPrint('API Response Received');

      result.fold(
        (failure) {
          debugPrint('API FAILURE');
          debugPrint('Failure Message: ${failure.message}');
        },
        (response) async {
          debugPrint('API SUCCESS');
          debugPrint('Message: ${response.message}');
          debugPrint('OTP: ${response.otp}');

          if (mounted && response.message != null) {
            AppSnackbar.showSuccess(response.message!);
          }

          final otpParam = response.otp != null
              ? '&otp=${Uri.encodeComponent(response.otp!)}'
              : '';

          final route =
              '${AppRoutes.otpVerification}'
              '?email=${Uri.encodeComponent(email)}$otpParam';

          debugPrint('Route: $route');

          if (mounted) {
            context.push(route);
          }
        },
      );
    } catch (e, stackTrace) {
      debugPrint('===== EMAIL LOGIN ERROR =====');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
    }
  }

  final controller = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // SizedBox(height: 17.h),
                  // Logo
                  SizedBox(
                    width: 143.w,
                    height: 145.928.h,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100.r),
                      child: Image.asset(
                        'assets/images/logo_ellipse.webp',
                        width: 143.w,
                        height: 150.928.h,
                        // fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // SizedBox(height: 21.h),
                  // "Login or Sign up" divider
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   children: [
                  //     Container(width: 72.w, height: 1.h, color: Colors.black),
                  //     Padding(
                  //       padding: EdgeInsets.symmetric(horizontal: 10.w),
                  //       child: Text(
                  //         localizations.loginOrSignUp,
                  //         style: GoogleFonts.poppins(
                  //           fontSize: 15.sp,
                  //           fontWeight: FontWeight.normal,
                  //           color: Colors.black,
                  //         ),
                  //       ),
                  //     ),
                  //     Container(width: 72.w, height: 1.h, color: Colors.black),
                  //   ],
                  // ),
                  Text(
                    'Welcome back',
                    style: GoogleFonts.poppins(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 8.h),

                  Text(
                    'Login to your account by using phone number or email address that you provided.',
                    textAlign: TextAlign.center,
                    // maxLines: 2,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5.sp,
                      color: Colors.white.withOpacity(.6),
                    ),
                  ),
                  SizedBox(height: 46.h),
                  // Login method selector
                  Center(
                    child: SizedBox(
                      width: 305.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: _LoginMethodTab(
                              label: localizations.loginPhoneNumber,
                              isSelected: _loginMethod == _LoginMethod.phone,
                              onTap: () =>
                                  _switchLoginMethod(_LoginMethod.phone),
                            ),
                          ),
                          SizedBox(width: 20.w),
                          Expanded(
                            child: _LoginMethodTab(
                              label: localizations.loginEmail,
                              isSelected: _loginMethod == _LoginMethod.email,
                              onTap: () =>
                                  _switchLoginMethod(_LoginMethod.email),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                  if (_loginMethod == _LoginMethod.phone) ...[
                    Center(
                      child: SizedBox(
                        child: AppPhoneField(
                          label: null,
                          hintText: localizations.registerEnterPhoneNumber,
                          controller: _phoneController,
                          initialCountryCode: _selectedCountryCode,
                          onCountryCodeChanged: (code) {
                            setState(() {
                              _selectedCountryCode = code;
                            });
                          },
                          onChanged: (value) {
                            final phone = value
                                .replaceAll(' ', '')
                                .replaceAll('-', '')
                                .replaceAll('(', '')
                                .replaceAll(')', '');

                            setState(() {
                              _phoneError = Validators.validatePhone(phone);
                            });
                          },
                          // height: 46.137.h,
                          height: 48.h,
                          useLightTheme: true,
                          errorText: _phoneError,
                        ),
                      ),
                    ),
                  ] else ...[
                    Center(
                      child: SizedBox(
                        width: 333.w,
                        child: AppTextField(
                          hintText: localizations.loginEmailAddress,
                          textColor: Colors.white,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          height: 46.137.h,
                          fillColor: Colors.black,
                          borderColor: const Color(0xFF2B2B2B),
                          borderRadius: BorderRadius.circular(9.104.r),
                          errorText: _emailError,
                          onChanged: (value) {
                            setState(() {
                              _emailError = Validators.validateRequiredEmail(
                                value.trim(),
                              );
                            });
                          },
                        ),
                      ),
                    ),
                    // SizedBox(height: 16.h),
                    // Center(
                    //   child: SizedBox(
                    //     width: 333.w,
                    //     child: AppTextField(
                    //       hintText: localizations.loginPassword,
                    //       controller: _passwordController,
                    //       obscureText: _isPasswordObscured,
                    //       prefixIcon: Icons.lock_outline,
                    //       height: 46.137.h,
                    //       fillColor: Colors.white,
                    //       borderColor: const Color(0xFFE3E3E3),
                    //       borderRadius: BorderRadius.circular(9.104.r),
                    //       errorText: _passwordError,
                    //       suffixIcon: IconButton(
                    //         icon: Icon(
                    //           _isPasswordObscured
                    //               ? Icons.visibility_off_outlined
                    //               : Icons.visibility_outlined,
                    //           size: 20.w,
                    //           color: const Color(0xFF8C8C8C),
                    //         ),
                    //         onPressed: () => setState(
                    //           () => _isPasswordObscured = !_isPasswordObscured,
                    //         ),
                    //       ),
                    //       onChanged: (value) {
                    //         setState(() {
                    //           _passwordError = Validators.validatePassword(value);
                    //         });
                    //       },
                    //     ),
                    //   ),
                    // ),
                    // SizedBox(height: 8.h),
                    // Center(
                    //   child: SizedBox(
                    //     width: 333.w,
                    //     child: Align(
                    //       alignment: Alignment.centerRight,
                    //       child: TextButton(
                    //         onPressed: () {
                    //           context.push(AppRoutes.changePasswordResetMethod);
                    //         },
                    //         style: TextButton.styleFrom(
                    //           padding: EdgeInsets.zero,
                    //           minimumSize: Size.zero,
                    //           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    //         ),
                    //         child: Text(
                    //           localizations.loginForgotPassword,
                    //           style: GoogleFonts.poppins(
                    //             fontSize: 13.sp,
                    //             fontWeight: FontWeight.w500,
                    //             color: AppColors.brandRed,
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                  SizedBox(height: 15.h),
                  // Continue button
                  // Center(
                  //   child: IgnorePointer(
                  //     ignoring: _isLoading,
                  //     child: AnimatedOpacity(
                  //       duration: const Duration(milliseconds: 180),
                  //       opacity: _isLoading ? 0.85 : 1,
                  //       child: SizedBox(
                  //         width: 333.w,
                  //         height: 50.h,
                  //         child: ElevatedButton(
                  //           onPressed: () async {
                  //             if (_isLoading) return;
                  //
                  //             FocusScope.of(context).unfocus();
                  //
                  //             setState(() {
                  //               _isLoading = true;
                  //             });
                  //
                  //             try {
                  //               if (_loginMethod == _LoginMethod.phone) {
                  //                 await _handlePhoneLogin();
                  //               } else {
                  //                 await _handleEmailLogin();
                  //               }
                  //             } finally {
                  //               if (mounted) {
                  //                 setState(() {
                  //                   _isLoading = false;
                  //                 });
                  //               }
                  //             }
                  //           },
                  //           style: ElevatedButton.styleFrom(
                  //             backgroundColor: AppColors.brandRed,
                  //             foregroundColor: Colors.white,
                  //             disabledBackgroundColor: AppColors.brandRed,
                  //             disabledForegroundColor: Colors.white,
                  //             elevation: 0,
                  //             shadowColor: Colors.transparent,
                  //             splashFactory: NoSplash.splashFactory,
                  //             shape: RoundedRectangleBorder(
                  //               borderRadius: BorderRadius.circular(12.r),
                  //             ),
                  //           ),
                  //           child: AnimatedSwitcher(
                  //             duration: const Duration(milliseconds: 220),
                  //             child: _isLoading
                  //                 ? SizedBox(
                  //               key: const ValueKey('loader'),
                  //               width: 20.w,
                  //               height: 20.h,
                  //               child: ThemedLoader(
                  //                 useLightColor: true,
                  //                 strokeWidth: 2.w,
                  //               ),
                  //             )
                  //                 : Text(
                  //               localizations.loginContinue,
                  //               key: const ValueKey('text'),
                  //               style: GoogleFonts.poppins(
                  //                 fontSize: 14.sp,
                  //                 fontWeight: FontWeight.w600,
                  //                 color: Colors.white,
                  //               ),
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Container(
                    width: double.infinity,
                    height: 52.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFF299FF1),
                          Color(0xFFB33BC2),
                          Color(0xFFF9246B),
                        ],
                        stops: [0.0, 0.5, 1.0],
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16.r),
                        onTap: _isLoading
                            ? null
                            : () async {
                                FocusScope.of(context).unfocus();

                                setState(() {
                                  _isLoading = true;
                                });

                                try {
                                  if (_loginMethod == _LoginMethod.phone) {
                                    await _handlePhoneLogin();
                                  } else {
                                    print("tapped Email");
                                    await _handleEmailLogin();
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                  }
                                }
                              },
                        child: Center(
                          child: _isLoading
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: ThemedLoader(
                                    useLightColor: true,
                                    strokeWidth: 2.w,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      localizations.loginContinue,
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 22.sp,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 27.h),
                  // "or" divider
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   children: [
                  //     Container(width: 134.w, height: 1.h, color: Colors.white),
                  //     Padding(
                  //       padding: EdgeInsets.symmetric(horizontal: 10.w),
                  //       child: Text(
                  //         'Or login with',
                  //         style: GoogleFonts.poppins(
                  //           fontSize: 16.sp,
                  //           fontWeight: FontWeight.w300,
                  //           color: const Color(0xFFFFFFFF),
                  //         ),
                  //       ),
                  //     ),
                  //     Container(width: 134.w, height: 1.h, color: Colors.white),
                  //   ],
                  // ),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Text(
                          'Or login with',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 54.h),
                  // Social login buttons
                  SizedBox(
                    width: 341.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        /// GOOGLE
                        _SocialLoginButton(
                          iconPath: 'assets/icons/google_icon.svg',
                          // onPressed: controller.googleLogin,
                          onPressed: () {
                            controller.googleLogin(context);
                          },
                        ),

                        /// FACEBOOK
                        // _SocialLoginButton(
                        //   iconPath: 'assets/icons/facebook_icon.svg',
                        //   onPressed: controller.facebookLogin,
                        //
                        // ),
                        _SocialLoginButton(
                          iconPath: 'assets/icons/facebook_icon.svg',
                          onPressed: () {
                            controller.facebookLogin(context);
                          },
                        ),

                        /// APPLE (ONLY iOS)
                        if (Platform.isIOS)
                          _SocialLoginButton(
                            iconPath: 'assets/icons/apple_icon.svg',
                            onPressed: () {},
                            // onPressed: controller.appleLogin,
                          ),

                        /// TWITTER
                        _SocialLoginButton(
                          iconPath: 'assets/icons/twitter_icon.svg',
                          // onPressed: controller.twitterLogin,
                          onPressed: () {
                            controller.twitterLogin(context);
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  // Sign up link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${localizations.loginDontHaveAccount} ',
                        style: GoogleFonts.poppins(
                          fontSize: 14.667.sp,
                          fontWeight: FontWeight.w300,
                          color: const Color(0xFFAFAFAF),
                        ),
                      ),
                      SizedBox(width: 2),
                      TextButton(
                        onPressed: () {
                          context.push(AppRoutes.register);
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          localizations.loginSignUp,
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                    ],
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

/// Phone / Email tab selector for the login page
// class _LoginMethodTab extends StatelessWidget {
//   const _LoginMethodTab({
//     required this.label,
//     required this.isSelected,
//     required this.onTap,
//   });
//
//   final String label;
//   final bool isSelected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 180),
//         height: 47.464.h,
//         decoration: BoxDecoration(
//           color: isSelected ? AppColors.brandRed : Colors.white,
//           borderRadius: BorderRadius.circular(9.104.r),
//           border: Border.all(
//             color: isSelected ? AppColors.brandRed : const Color(0xFFE3E3E3),
//             width: 1.w,
//           ),
//         ),
//         child: Center(
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: 13.sp,
//               fontWeight: FontWeight.w600,
//               color: isSelected ? Colors.white : AppColors.brandRed,
//               height: 15.821 / 13,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class _LoginMethodTab extends StatelessWidget {
  const _LoginMethodTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  bool get isPhone => label.toLowerCase().contains('phone');

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPhone ? Icons.phone_outlined : Icons.mail_outline_rounded,
              size: 18.sp,
              color: isSelected ? Colors.white : Colors.white.withOpacity(0.45),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.45),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Social login button widget for the login page
class _SocialLoginButton extends StatelessWidget {
  final String iconPath;
  final VoidCallback onPressed;

  const _SocialLoginButton({required this.iconPath, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60.w,
        height: 60.h,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF171717), width: 1.w),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Center(
          child: SvgPicture.asset(
            iconPath,
            width: 28.w,
            height: 28.h,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
