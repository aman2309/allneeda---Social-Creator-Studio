// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:get/get_instance/src/extension_instance.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mr_amani_customer_app/core/di/injection_container.dart';
// import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
// import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
// import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
// import 'package:mr_amani_customer_app/core/utils/phone_formatter.dart';
// import 'package:mr_amani_customer_app/core/utils/validators.dart';
// import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';
// import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
// import 'package:mr_amani_customer_app/features/auth/domain/usecases/check_user_login.dart';
// import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
// import 'package:mr_amani_customer_app/social_login/social_auth_service.dart';
//
// import '../../../../social_login/auth_controller.dart';
//
// /// Login page with email/password fields and social login options
// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});
//
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _phoneController = TextEditingController();
//   String _selectedCountryCode = '+1';
//   bool _isLoading = false;
//
//   // final _socialAuth = SocialAuthService();
//
//   String? _phoneError;
//
//   @override
//   void dispose() {
//     _phoneController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _handleLogin() async {
//     // if (_isLoading) return;
//
//     final phoneNumber = _phoneController.text
//         .replaceAll(' ', '')
//         .replaceAll('-', '')
//         .replaceAll('(', '')
//         .replaceAll(')', '');
//     //
//     // final phoneError = Validators.validatePhone(phoneNumber);
//     // if (phoneError != null) {
//     //   AppSnackbar.showError(phoneError, context: context);
//     //   return;
//     // }
//     final error = Validators.validatePhone(phoneNumber);
//
//     if (error != null) {
//       setState(() {
//         _phoneError = error;
//       });
//       return;
//     }
//     // ✅ ADD HERE (IMPORTANT)
//     setState(() {
//       _phoneError = null; // clear error
//     });
//
//     // setState(() {
//     //     _isLoading = true;
//     //   });
//
//       try {
//         // Call userLogin API (handles both user check and OTP sending)
//         final checkUserLogin = sl<CheckUserLogin>();
//
//         // final userLoginResult = await checkUserLogin(
//         //   Params(phoneNo: phoneNumber),
//         // );
//
//         final userLoginResult = await checkUserLogin(
//           Params(
//             phoneNo: phoneNumber,
//             countryCode: _selectedCountryCode,
//           ),
//         );
//
//         userLoginResult.fold(
//           (failure) {
//             // Error is already handled by error interceptor and shown via snackbar
//             debugPrint('User login failed: ${failure.message}');
//           },
//           (response) async {
//             // Show success message if available
//             if (mounted && response.message != null) {
//               AppSnackbar.showSuccess(response.message!);
//             }
//
//             // Send OTP via Twilio SMS if OTP is available
//             if (response.otp != null && response.otp!.isNotEmpty) {
//               try {
//                 final twilioPhoneNumber =
//                     PhoneFormatter.formatForTwilio(_selectedCountryCode, phoneNumber);
//                 final smsBody = 'Your OTP code is: ${response.otp}';
//                 final authRemoteDataSource = sl<AuthRemoteDataSource>();
//                 await authRemoteDataSource.sendTwilioSMS(twilioPhoneNumber, smsBody);
//                 debugPrint('Twilio SMS sent successfully to $twilioPhoneNumber');
//               } catch (e) {
//                 // Log error but don't block the flow
//                 debugPrint('Failed to send Twilio SMS: $e');
//               }
//             }
//
//             // Navigate to OTP verification page with phone number and OTP
//             if (mounted) {
//               // final formattedPhoneNumber = '$_selectedCountryCode $phoneNumber';
//               // debugPrint('Login response OTP: ${response.otp}');
//               // final otpParam = response.otp != null
//               //     ? '&otp=${Uri.encodeComponent(response.otp!)}'
//               //     : '';
//               // final route =
//               //     '${AppRoutes.otpVerification}?phoneNumber=${Uri.encodeComponent(formattedPhoneNumber)}$otpParam';
//               // debugPrint('Navigating to OTP page with route: $route');
//               // context.push(route);
//
//
//               debugPrint('Login response OTP: ${response.otp}');
//
//               final otpParam = response.otp != null
//                   ? '&otp=${Uri.encodeComponent(response.otp!)}'
//                   : '';
//
//               final route =
//                   '${AppRoutes.otpVerification}'
//                   '?phoneNumber=${Uri.encodeComponent(phoneNumber)}'
//                   '&countryCode=${Uri.encodeComponent(_selectedCountryCode)}'
//                   '$otpParam';
//
//               debugPrint(
//                 'Navigating to OTP page with: '
//                     '$_selectedCountryCode $phoneNumber',
//               );
//
//               context.push(route);
//             }
//           },
//         );
//       } catch (e) {
//         // Error is already handled by error interceptor and shown via snackbar
//         debugPrint('Error in login flow: $e');
//       } finally {
//         // if (mounted) {
//         //   setState(() {
//         //     _isLoading = false;
//         //   });
//         // }
//       }
//   }
//
//   final controller = Get.put(AuthController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 39.w),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   SizedBox(height: 17.h),
//                   // Logo
//                   SizedBox(
//                     width: 143.w,
//                     height: 140.928.h,
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(100.r),
//                       child: Image.asset(
//                         'assets/images/logo_ellipse.png',
//                         width: 143.w,
//                         height: 140.928.h,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 21.h),
//                   // "Login or Sign up" divider
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Container(width: 72.w, height: 1.h, color: Colors.black),
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 10.w),
//                         child: Text(
//                           'Login or Sign up',
//                           style: GoogleFonts.poppins(
//                             fontSize: 15.sp,
//                             fontWeight: FontWeight.normal,
//                             color: Colors.black,
//                           ),
//                         ),
//                       ),
//                       Container(width: 72.w, height: 1.h, color: Colors.black),
//                     ],
//                   ),
//                   SizedBox(height: 46.h),
//                   // Phone Number label container (red background)
//                   Center(
//                     child: Container(
//                       width: 305.w,
//                       height: 47.464.h,
//                       decoration: BoxDecoration(
//                         color: AppColors.brandRed,
//                         borderRadius: BorderRadius.circular(9.104.r),
//                       ),
//                       child: Center(
//                         child: Text(
//                           'Phone Number',
//                           style: GoogleFonts.poppins(
//                             fontSize: 13.sp,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                             height: 15.821 / 13,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 40.h),
//                   // Phone number field (without label)
//                   // Center(
//                   //   child: SizedBox(
//                   //     child: AppPhoneField(
//                   //       label: null,
//                   //       hintText: 'Enter Phone number',
//                   //       controller: _phoneController,
//                   //       initialCountryCode: _selectedCountryCode,
//                   //       onCountryCodeChanged: (code) {
//                   //         setState(() {
//                   //           _selectedCountryCode = code;
//                   //         });
//                   //       },
//                   //       onChanged: (value) => setState(() {}),
//                   //       height: 46.137.h,
//                   //       useLightTheme: true,
//                   //     ),
//                   //   ),
//                   // ),
//                   Center(
//                     child: SizedBox(
//                       child:AppPhoneField(
//                         label: null,
//                         hintText: 'Enter Phone number',
//                         controller: _phoneController,
//                         initialCountryCode: _selectedCountryCode,
//                         onCountryCodeChanged: (code) {
//                           setState(() {
//                             _selectedCountryCode = code;
//                           });
//                         },
//
//                         // ✅ UPDATED (LIVE VALIDATION)
//                         onChanged: (value) {
//                           final phone = value
//                               .replaceAll(' ', '')
//                               .replaceAll('-', '')
//                               .replaceAll('(', '')
//                               .replaceAll(')', '');
//
//                           setState(() {
//                             _phoneError = Validators.validatePhone(phone);
//                           });
//                         },
//
//                         height: 46.137.h,
//                         useLightTheme: true,
//
//                         // ✅ IMPORTANT (ERROR SHOW)
//                         errorText: _phoneError,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 15.h),
//                   // Continue button
//
//                   // Center(
//                   //   child: Opacity(
//                   //     opacity: !_isLoading ? 1.0 : 0.7,
//                   //     child: SizedBox(
//                   //       width: 333.w,
//                   //       height: 50.h,
//                   //       child: ElevatedButton(
//                   //         onPressed: !_isLoading ? _handleLogin : null,
//                   //         style: ElevatedButton.styleFrom(
//                   //           backgroundColor: AppColors.brandRed,
//                   //           foregroundColor: Colors.white,
//                   //           disabledBackgroundColor: AppColors.brandRed,
//                   //           disabledForegroundColor: Colors.white,
//                   //           shape: RoundedRectangleBorder(
//                   //             borderRadius: BorderRadius.circular(12.r),
//                   //           ),
//                   //           elevation: 0,
//                   //         ),
//                   //         child: _isLoading
//                   //             ? SizedBox(
//                   //                 width: 20.w,
//                   //                 height: 20.h,
//                   //                 child: ThemedLoader(useLightColor: true, strokeWidth: 2.w),
//                   //               )
//                   //             : Text(
//                   //                 'Continue',
//                   //                 style: GoogleFonts.poppins(
//                   //                   fontSize: 14.sp,
//                   //                   fontWeight: FontWeight.w600,
//                   //                   color: Colors.white,
//                   //                 ),
//                   //               ),
//                   //       ),
//                   //     ),
//                   //   ),
//                   // ),
//                   // Continue button
//                   Center(
//                     child: IgnorePointer(
//                       ignoring: _isLoading,
//                       child: AnimatedOpacity(
//                         duration: const Duration(milliseconds: 180),
//                         opacity: _isLoading ? 0.85 : 1,
//                         child: SizedBox(
//                           width: 333.w,
//                           height: 50.h,
//                           child: ElevatedButton(
//                             onPressed: () async {
//                               if (_isLoading) return;
//
//                               FocusScope.of(context).unfocus();
//
//                               setState(() {
//                                 _isLoading = true;
//                               });
//
//                               try {
//                                 await _handleLogin();
//                               } finally {
//                                 if (mounted) {
//                                   setState(() {
//                                     _isLoading = false;
//                                   });
//                                 }
//                               }
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppColors.brandRed,
//                               foregroundColor: Colors.white,
//                               disabledBackgroundColor: AppColors.brandRed,
//                               disabledForegroundColor: Colors.white,
//                               elevation: 0,
//                               shadowColor: Colors.transparent,
//                               splashFactory: NoSplash.splashFactory,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12.r),
//                               ),
//                             ),
//                             child: AnimatedSwitcher(
//                               duration: const Duration(milliseconds: 220),
//                               child: _isLoading
//                                   ? SizedBox(
//                                 key: const ValueKey('loader'),
//                                 width: 20.w,
//                                 height: 20.h,
//                                 child: ThemedLoader(
//                                   useLightColor: true,
//                                   strokeWidth: 2.w,
//                                 ),
//                               )
//                                   : Text(
//                                 'Continue',
//                                 key: const ValueKey('text'),
//                                 style: GoogleFonts.poppins(
//                                   fontSize: 14.sp,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 27.h),
//                   // "or" divider
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Container(width: 72.w, height: 1.h, color: Colors.black),
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 10.w),
//                         child: Text(
//                           'or',
//                           style: GoogleFonts.poppins(
//                             fontSize: 15.sp,
//                             fontWeight: FontWeight.normal,
//                             color: const Color(0xFF4B4B4B),
//                           ),
//                         ),
//                       ),
//                       Container(width: 72.w, height: 1.h, color: Colors.black),
//                     ],
//                   ),
//                   SizedBox(height: 54.h),
//                   // Social login buttons
//                   // SizedBox(
//                   //   width: 341.w,
//                   //   child: Row(
//                   //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   //     children: [
//                   //       _SocialLoginButton(
//                   //         iconPath: 'assets/icons/google_icon.svg',
//                   //         onPressed: () {
//                   //           // TODO: Handle Google login
//                   //         },
//                   //         // onPressed: () async {
//                   //         //   try {
//                   //         //     final user = await _socialAuth.signInWithGoogle();
//                   //         //     if (user != null) {
//                   //         //       AppSnackbar.showSuccess("Google Login Success");
//                   //         //     }
//                   //         //   } catch (e) {
//                   //         //     AppSnackbar.showError("Google Login Failed");
//                   //         //   }
//                   //         // },
//                   //       ),
//                   //       _SocialLoginButton(
//                   //         iconPath: 'assets/icons/facebook_icon.svg',
//                   //         onPressed: () {
//                   //           // TODO: Handle Facebook login
//                   //         },
//                   //         // onPressed: () async {
//                   //         //   try {
//                   //         //     final user = await _socialAuth.signInWithFacebook();
//                   //         //     if (user != null) {
//                   //         //       AppSnackbar.showSuccess("Facebook Login Success");
//                   //         //     }
//                   //         //   } catch (e) {
//                   //         //     AppSnackbar.showError("Facebook Login Failed");
//                   //         //   }
//                   //         // },
//                   //       ),
//                   //       _SocialLoginButton(
//                   //         iconPath: 'assets/icons/apple_icon.svg',
//                   //         onPressed: () {
//                   //           // TODO: Handle Apple login
//                   //         },
//                   //         // onPressed: () async {
//                   //         //   try {
//                   //         //     final user = await _socialAuth.signInWithApple();
//                   //         //     if (user != null) {
//                   //         //       AppSnackbar.showSuccess("Apple Login Success");
//                   //         //     }
//                   //         //   } catch (e) {
//                   //         //     AppSnackbar.showError("Apple Login Failed");
//                   //         //   }
//                   //         // },
//                   //       ),
//                   //       _SocialLoginButton(
//                   //         iconPath: 'assets/icons/twitter_icon.svg',
//                   //         onPressed: () {
//                   //           // TODO: Handle Twitter/X login
//                   //         },
//                   //         // onPressed: () async {
//                   //         //   try {
//                   //         //     final user = await _socialAuth.signInWithTwitter();
//                   //         //     if (user != null) {
//                   //         //       AppSnackbar.showSuccess("Twitter Login Success");
//                   //         //     }
//                   //         //   } catch (e) {
//                   //         //     AppSnackbar.showError("Twitter Login Failed");
//                   //         //   }
//                   //         // },
//                   //       ),
//                   //     ],
//                   //   ),
//                   // ),
//                   SizedBox(
//                     width: 341.w,
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//
//                         /// GOOGLE
//                         _SocialLoginButton(
//                           iconPath: 'assets/icons/google_icon.svg',
//                           // onPressed: controller.googleLogin,
//                           onPressed: () {
//                             controller.googleLogin(context);
//                           },
//                         ),
//
//                         /// FACEBOOK
//                         // _SocialLoginButton(
//                         //   iconPath: 'assets/icons/facebook_icon.svg',
//                         //   onPressed: controller.facebookLogin,
//                         //
//                         // ),
//                         _SocialLoginButton(
//                           iconPath: 'assets/icons/facebook_icon.svg',
//                           onPressed: () {
//                             controller.facebookLogin(context);
//                           },
//                         ),
//
//                         /// APPLE (ONLY iOS)
//                         if (Platform.isIOS)
//                           _SocialLoginButton(
//                             iconPath: 'assets/icons/apple_icon.svg',
//                             onPressed: () {
//                             },
//                             // onPressed: controller.appleLogin,
//                           ),
//
//                         /// TWITTER
//                         _SocialLoginButton(
//                           iconPath: 'assets/icons/twitter_icon.svg',
//                           // onPressed: controller.twitterLogin,
//                           onPressed: () {
//                             controller.twitterLogin(context);
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: 20.h),
//                   // Sign up link
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         'Don\'t have an account? ',
//                         style: GoogleFonts.poppins(
//                           fontSize: 14.667.sp,
//                           fontWeight: FontWeight.normal,
//                           color: const Color(0xFF717171),
//                         ),
//                       ),
//                       TextButton(
//                         onPressed: () {
//                           context.push(AppRoutes.register);
//                         },
//                         style: TextButton.styleFrom(
//                           padding: EdgeInsets.zero,
//                           minimumSize: Size.zero,
//                           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                         ),
//                         child: Text(
//                           'Sign Up',
//                           style: GoogleFonts.poppins(
//                             fontSize: 16.sp,
//                             fontWeight: FontWeight.w600,
//                             color: const Color(0xFF303030),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 20.h),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /// Social login button widget for the login page
// class _SocialLoginButton extends StatelessWidget {
//   final String iconPath;
//   final VoidCallback onPressed;
//
//   const _SocialLoginButton({required this.iconPath, required this.onPressed});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         width: 72.w,
//         height: 48.h,
//         decoration: BoxDecoration(
//           border: Border.all(color: const Color(0xFFE3E3E3), width: 1.w),
//           borderRadius: BorderRadius.circular(25.r),
//         ),
//         child: Center(
//           child: SvgPicture.asset(
//             iconPath,
//             width: 28.w,
//             height: 28.h,
//             fit: BoxFit.contain,
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/phone_formatter.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/check_user_login.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/social_login/social_auth_service.dart';

import '../../../../social_login/auth_controller.dart';

/// Login page with email/password fields and social login options
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+1';
  bool _isLoading = false;

  // final _socialAuth = SocialAuthService();

  String? _phoneError;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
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

      // final userLoginResult = await checkUserLogin(
      //   Params(phoneNo: phoneNumber),
      // );

      final userLoginResult = await checkUserLogin(
        Params(
          phoneNo: phoneNumber,
          countryCode: _selectedCountryCode,
        ),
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
              final twilioPhoneNumber =
              PhoneFormatter.formatForTwilio(_selectedCountryCode, phoneNumber);
              final smsBody = 'Your OTP code is: ${response.otp}';
              final authRemoteDataSource = sl<AuthRemoteDataSource>();
              await authRemoteDataSource.sendTwilioSMS(twilioPhoneNumber, smsBody);
              debugPrint('Twilio SMS sent successfully to $twilioPhoneNumber');
            } catch (e) {
              // Log error but don't block the flow
              debugPrint('Failed to send Twilio SMS: $e');
            }
          }

          // Navigate to OTP verification page with phone number and OTP
          if (mounted) {
            // final formattedPhoneNumber = '$_selectedCountryCode $phoneNumber';
            // debugPrint('Login response OTP: ${response.otp}');
            // final otpParam = response.otp != null
            //     ? '&otp=${Uri.encodeComponent(response.otp!)}'
            //     : '';
            // final route =
            //     '${AppRoutes.otpVerification}?phoneNumber=${Uri.encodeComponent(formattedPhoneNumber)}$otpParam';
            // debugPrint('Navigating to OTP page with route: $route');
            // context.push(route);


            debugPrint('Login response OTP: ${response.otp}');

            final otpParam = response.otp != null
                ? '&otp=${Uri.encodeComponent(response.otp!)}'
                : '';

            final route =
                '${AppRoutes.otpVerification}'
                '?phoneNumber=${Uri.encodeComponent(phoneNumber)}'
                '&countryCode=${Uri.encodeComponent(_selectedCountryCode)}'
                '$otpParam';

            debugPrint(
              'Navigating to OTP page with: '
                  '$_selectedCountryCode $phoneNumber',
            );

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

  final controller = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 39.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 17.h),
                  // Logo
                  SizedBox(
                    width: 143.w,
                    height: 140.928.h,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100.r),
                      child: Image.asset(
                        'assets/images/logo_ellipse.png',
                        width: 143.w,
                        height: 140.928.h,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: 21.h),
                  // "Login or Sign up" divider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 72.w, height: 1.h, color: Colors.black),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text(
                          'Login or Sign up',
                          style: GoogleFonts.poppins(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.normal,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Container(width: 72.w, height: 1.h, color: Colors.black),
                    ],
                  ),
                  SizedBox(height: 46.h),
                  // Phone Number label container (red background)
                  Center(
                    child: Container(
                      width: 305.w,
                      height: 47.464.h,
                      decoration: BoxDecoration(
                        color: AppColors.brandRed,
                        borderRadius: BorderRadius.circular(9.104.r),
                      ),
                      child: Center(
                        child: Text(
                          'Phone Number',
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 15.821 / 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                  // Phone number field (without label)
                  // Center(
                  //   child: SizedBox(
                  //     child: AppPhoneField(
                  //       label: null,
                  //       hintText: 'Enter Phone number',
                  //       controller: _phoneController,
                  //       initialCountryCode: _selectedCountryCode,
                  //       onCountryCodeChanged: (code) {
                  //         setState(() {
                  //           _selectedCountryCode = code;
                  //         });
                  //       },
                  //       onChanged: (value) => setState(() {}),
                  //       height: 46.137.h,
                  //       useLightTheme: true,
                  //     ),
                  //   ),
                  // ),
                  Center(
                    child: SizedBox(
                      child:AppPhoneField(
                        label: null,
                        hintText: 'Enter Phone number',
                        controller: _phoneController,
                        initialCountryCode: _selectedCountryCode,
                        onCountryCodeChanged: (code) {
                          setState(() {
                            _selectedCountryCode = code;
                          });
                        },

                        // ✅ UPDATED (LIVE VALIDATION)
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

                        height: 46.137.h,
                        useLightTheme: true,

                        // ✅ IMPORTANT (ERROR SHOW)
                        errorText: _phoneError,
                      ),
                    ),
                  ),
                  SizedBox(height: 15.h),
                  // Continue button

                  // Center(
                  //   child: Opacity(
                  //     opacity: !_isLoading ? 1.0 : 0.7,
                  //     child: SizedBox(
                  //       width: 333.w,
                  //       height: 50.h,
                  //       child: ElevatedButton(
                  //         onPressed: !_isLoading ? _handleLogin : null,
                  //         style: ElevatedButton.styleFrom(
                  //           backgroundColor: AppColors.brandRed,
                  //           foregroundColor: Colors.white,
                  //           disabledBackgroundColor: AppColors.brandRed,
                  //           disabledForegroundColor: Colors.white,
                  //           shape: RoundedRectangleBorder(
                  //             borderRadius: BorderRadius.circular(12.r),
                  //           ),
                  //           elevation: 0,
                  //         ),
                  //         child: _isLoading
                  //             ? SizedBox(
                  //                 width: 20.w,
                  //                 height: 20.h,
                  //                 child: ThemedLoader(useLightColor: true, strokeWidth: 2.w),
                  //               )
                  //             : Text(
                  //                 'Continue',
                  //                 style: GoogleFonts.poppins(
                  //                   fontSize: 14.sp,
                  //                   fontWeight: FontWeight.w600,
                  //                   color: Colors.white,
                  //                 ),
                  //               ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  // Continue button
                  Center(
                    child: IgnorePointer(
                      ignoring: _isLoading,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: _isLoading ? 0.85 : 1,
                        child: SizedBox(
                          width: 333.w,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_isLoading) return;

                              FocusScope.of(context).unfocus();

                              setState(() {
                                _isLoading = true;
                              });

                              try {
                                await _handleLogin();
                              } finally {
                                if (mounted) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandRed,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.brandRed,
                              disabledForegroundColor: Colors.white,
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              splashFactory: NoSplash.splashFactory,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: _isLoading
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
                                'Continue',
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
                  ),
                  SizedBox(height: 27.h),
                  // "or" divider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 72.w, height: 1.h, color: Colors.black),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text(
                          'or',
                          style: GoogleFonts.poppins(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.normal,
                            color: const Color(0xFF4B4B4B),
                          ),
                        ),
                      ),
                      Container(width: 72.w, height: 1.h, color: Colors.black),
                    ],
                  ),
                  SizedBox(height: 54.h),
                  // Social login buttons
                  // SizedBox(
                  //   width: 341.w,
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //     children: [
                  //       _SocialLoginButton(
                  //         iconPath: 'assets/icons/google_icon.svg',
                  //         onPressed: () {
                  //           // TODO: Handle Google login
                  //         },
                  //         // onPressed: () async {
                  //         //   try {
                  //         //     final user = await _socialAuth.signInWithGoogle();
                  //         //     if (user != null) {
                  //         //       AppSnackbar.showSuccess("Google Login Success");
                  //         //     }
                  //         //   } catch (e) {
                  //         //     AppSnackbar.showError("Google Login Failed");
                  //         //   }
                  //         // },
                  //       ),
                  //       _SocialLoginButton(
                  //         iconPath: 'assets/icons/facebook_icon.svg',
                  //         onPressed: () {
                  //           // TODO: Handle Facebook login
                  //         },
                  //         // onPressed: () async {
                  //         //   try {
                  //         //     final user = await _socialAuth.signInWithFacebook();
                  //         //     if (user != null) {
                  //         //       AppSnackbar.showSuccess("Facebook Login Success");
                  //         //     }
                  //         //   } catch (e) {
                  //         //     AppSnackbar.showError("Facebook Login Failed");
                  //         //   }
                  //         // },
                  //       ),
                  //       _SocialLoginButton(
                  //         iconPath: 'assets/icons/apple_icon.svg',
                  //         onPressed: () {
                  //           // TODO: Handle Apple login
                  //         },
                  //         // onPressed: () async {
                  //         //   try {
                  //         //     final user = await _socialAuth.signInWithApple();
                  //         //     if (user != null) {
                  //         //       AppSnackbar.showSuccess("Apple Login Success");
                  //         //     }
                  //         //   } catch (e) {
                  //         //     AppSnackbar.showError("Apple Login Failed");
                  //         //   }
                  //         // },
                  //       ),
                  //       _SocialLoginButton(
                  //         iconPath: 'assets/icons/twitter_icon.svg',
                  //         onPressed: () {
                  //           // TODO: Handle Twitter/X login
                  //         },
                  //         // onPressed: () async {
                  //         //   try {
                  //         //     final user = await _socialAuth.signInWithTwitter();
                  //         //     if (user != null) {
                  //         //       AppSnackbar.showSuccess("Twitter Login Success");
                  //         //     }
                  //         //   } catch (e) {
                  //         //     AppSnackbar.showError("Twitter Login Failed");
                  //         //   }
                  //         // },
                  //       ),
                  //     ],
                  //   ),
                  // ),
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
                            onPressed: () {
                            },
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
                        'Don\'t have an account? ',
                        style: GoogleFonts.poppins(
                          fontSize: 14.667.sp,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF717171),
                        ),
                      ),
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
                          'Sign Up',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF303030),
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
        width: 72.w,
        height: 48.h,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE3E3E3), width: 1.w),
          borderRadius: BorderRadius.circular(25.r),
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
