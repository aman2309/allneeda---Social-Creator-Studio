import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/widgets/auth/social_login_button.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/social_login/auth_controller.dart';

/// Auth welcome page with sign up and login options
class AuthWelcomePage extends StatefulWidget {
  const AuthWelcomePage({super.key});

  @override
  State<AuthWelcomePage> createState() => _AuthWelcomePageState();
}

class _AuthWelcomePageState extends State<AuthWelcomePage> {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Background ellipse
            Positioned(
              left: 1.sw / 2 - 290.5.w,
              top: -48.h,
              child: Container(
                width: 581.w,
                height: 199.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.0,
                    colors: [
                      Colors.white,
                      Colors.white.withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),
            // Main content
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    // Title
                    Text(
                      localizations.authWelcomeTitle,
                      style: AppTypography.h2.copyWith(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightBlack,
                        height: 1.25,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    // Subtitle
                    Text(
                      localizations.authWelcomeSubtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20.h),
                    // Illustration
                    SizedBox(
                      width: 300.w,
                      height: 275.h,
                      child: Image.asset(
                        'assets/images/auth_welcome_shopping_illustration.webp',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Center(
                              child: Icon(Icons.image, size: 100.w),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 40.h),
                    // Sign up button
                    SizedBox(
                      width: 328.w,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed: () {
                          context.push(AppRoutes.register);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            side: BorderSide(
                              color: AppColors.brandRed,

                              width: 1.w,
                            ),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          localizations.authSignUp.toUpperCase(),
                          style: AppTypography.button.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 21 / 14,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 19.h),
                    // Log in button
                    SizedBox(
                      width: 328.w,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed: () {
                          context.push(AppRoutes.login);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.49),
                          foregroundColor: AppColors.lightBlack,
                          side: BorderSide(
                            color: AppColors.lightBlack,
                            width: 1.w,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          localizations.authLogIn.toUpperCase(),
                          style: AppTypography.button.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 21 / 14,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                    // Divider with "or"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Divider line 1
                        Container(
                          width: 72.w,
                          height: 1.h,
                          color: const Color(0xFFE3E3E3),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: Text(
                            localizations.authOrDivider,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.normal,
                              color: const Color(0xFF4B4B4B),
                            ),
                          ),
                        ),
                        // Divider line 2
                        Container(
                          width: 72.w,
                          height: 1.h,
                          color: const Color(0xFFE3E3E3),
                        ),
                      ],
                    ),
                    SizedBox(height: 21.h),
                    // Social login buttons
                    SizedBox(
                      width: 341.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SocialLoginButton(
                            iconPath: 'assets/icons/google_icon.svg',
                            // onPressed: () {
                            //   // TODO: Handle Google login
                            // },
                            onPressed: () {
                              context.read<AuthController>().googleLogin(
                                context,
                              );
                            },
                          ),
                          SocialLoginButton(
                            iconPath: 'assets/icons/facebook_icon.svg',
                            // onPressed: () {
                            //   // TODO: Handle Facebook login
                            // },
                            onPressed: () {
                              context.read<AuthController>().facebookLogin(
                                context,
                              );
                            },
                          ),
                          // SocialLoginButton(
                          //   iconPath: 'assets/icons/apple_icon.svg',
                          //   onPressed: () {
                          //     // TODO: Handle Apple login
                          //   },
                          // ),
                          if (Platform.isIOS)
                            SocialLoginButton(
                              iconPath: 'assets/icons/apple_icon.svg',
                              onPressed: () {},
                              // onPressed: controller.appleLogin,
                            ),

                          SocialLoginButton(
                            iconPath: 'assets/icons/twitter_icon.svg',
                            // onPressed: () {
                            //   // TODO: Handle Twitter/X login
                            // },
                            onPressed: () {
                              context.read<AuthController>().twitterLogin(
                                context,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 56.h),
                    // Terms and conditions text
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: AppTypography.caption.copyWith(
                            fontSize: 10.sp,
                            color: AppColors.lightBlack,
                            height: 1.25,
                            fontWeight: FontWeight.normal,
                          ),
                          children: [
                            TextSpan(text: '${localizations.authTermsText} '),
                            TextSpan(
                              text: localizations.authTermsLink,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.backgroundDark,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.backgroundDark,
                                decorationThickness: 2.w,
                                fontSize: 10.sp,
                                fontFamily: GoogleFonts.poppins().fontFamily,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  context.push(AppRoutes.termsConditions);
                                  // TODO: Navigate to terms page
                                },
                            ),
                            TextSpan(text: ' ${localizations.authTermsAnd} '),
                            TextSpan(
                              text: localizations.authPrivacyLink,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.backgroundDark,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.backgroundDark,

                                fontFamily: GoogleFonts.poppins().fontFamily,
                                decorationThickness: 2.w,
                                fontSize: 10.sp,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  // context.push(AppRoutes.privacyPolicy);
                                  context.push(AppRoutes.servicePrivacyPolicy);
                                  // TODO: Navigate to privacy policy page
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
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
