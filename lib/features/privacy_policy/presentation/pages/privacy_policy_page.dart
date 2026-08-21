import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';

import '../providers/privacy_policy_provider.dart';

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  bool _hasLoaded = false;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('privacyPolicyTitle') ?? 'Privacy & Policy';
    final readMoreLabel =
        localizations.translate('privacyPolicyReadMore') ?? 'Read more';
    final connectSupportLabel =
        localizations.translate('privacyPolicyConnectSupport') ??
        'Connect to support system';

    return ChangeNotifierProvider(
      create: (_) => di.sl<PrivacyPolicyProvider>(),
      child: Scaffold(
        backgroundColor: const Color(0xFF010101),
        body: Consumer<PrivacyPolicyProvider>(
          builder: (context, provider, _) {
            // Load privacy policies on first build
            if (!_hasLoaded) {
              _hasLoaded = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                provider.loadPrivacyPolicies();
              });
            }

            return Stack(
              children: [
                // Background image with gradient overlay
                _BackgroundWithImage(),
                // Back button
                Positioned(
                  left: 16.w,
                  top: 60.h,
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18.w,
                      ),
                    ),
                  ),
                ),
                // App logo centered at top
                Positioned(
                  left: 0,
                  right: 0,
                  top: 25.h,
                  child: Center(
                    child: Image.asset(
                      'assets/images/privacy_policy_logo.webp',
                      width: 105.w,
                      height: 105.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to gradient container with icon if image fails
                        return Container(
                          width: 105.w,
                          height: 105.w,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.dashboardPink,
                                AppColors.dashboardOrange,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Icon(
                            Icons.favorite,
                            color: Colors.white,
                            size: 50.w,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // Main content card
                Positioned(
                  left: 16.w,
                  top: 146.h,
                  right: 16.w,
                  child: Container(
                    height: 686.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E0E0E),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 32.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title - using Rufina font (serif) to match Figma design
                        Center(
                          child: Text(
                            title,
                            style: GoogleFonts.rufina(
                              fontSize: 36.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 56 / 36, // 56px line height for 36px font
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 28.h),
                        // Scrollable content
                        Expanded(
                          child: _buildContent(
                            provider,
                            readMoreLabel,
                            connectSupportLabel,
                            localizations,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    PrivacyPolicyProvider provider,
    String readMoreLabel,
    String connectSupportLabel,
    AppLocalizations localizations,
  ) {
    if (provider.isLoading) {
      return const Center(child: LoadingIndicator());
    }

    if (provider.error != null) {
      return AppErrorWidget(
        failure: provider.error!,
        onRetry: () => provider.loadPrivacyPolicies(),
      );
    }

    if (provider.privacyPolicies.isEmpty) {
      return Center(
        child: Text(
          localizations.translate('noPrivacyPolicies') ??
              'No privacy policies available',
          style: GoogleFonts.roboto(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Display all privacy policies
          ...provider.privacyPolicies.map((policy) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Policy title with emoji
                if (policy.emoji.isNotEmpty)
                  Row(
                    children: [
                      Text(policy.emoji, style: TextStyle(fontSize: 24.sp)),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          policy.title,
                          style: GoogleFonts.roboto(
                            fontSize: 18.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    policy.title,
                    style: GoogleFonts.roboto(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                SizedBox(height: 12.h),
                // Policy description
                _buildParagraph(policy.description),
                SizedBox(height: 24.h),
              ],
            );
          }),
          SizedBox(height: 20.h), // Spacing before "Read more"
          // Read more link
          GestureDetector(
            onTap: () {
              // TODO: Expand content or navigate to full policy
            },
            child: Text(
              readMoreLabel,
              style: GoogleFonts.roboto(
                fontSize: 18.sp,
                color: AppColors.dashboardPink,
                fontWeight: FontWeight.w500,
                height: 21 / 20, // 21px line height for 20px font
              ),
            ),
          ),
          SizedBox(height: 16.h),
          // Connect to support button
          GestureDetector(
            child: Container(
              height: 48.h,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
                borderRadius: BorderRadius.circular(14.r),
              ),
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Text(
                connectSupportLabel,
                style: GoogleFonts.beVietnamPro(
                  fontSize: 20.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 16 / 20, // 16px line height for 20px font
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        fontSize: 14.sp,
        color: Colors.white,
        fontWeight: FontWeight.w500,
        height: 21 / 14, // 21px line height for 14px font
      ),
    );
  }
}

class _BackgroundWithImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 1.sw,
      height: 1.sh,
      child: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/privacy_policy_background.webp',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to gradient if image fails
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFFFF9557).withValues(alpha: 0.3),
                        const Color(0xFFFF467E).withValues(alpha: 0.2),
                        const Color(0xFF880084).withValues(alpha: 0.3),
                        Colors.black,
                      ],
                      stops: const [0.0, 0.3, 0.6, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),
          // Gradient overlay from 23.337% to 76.047% (matching Figma)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black],
                  stops: const [0.23337, 0.76047], // 23.337% to 76.047%
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
