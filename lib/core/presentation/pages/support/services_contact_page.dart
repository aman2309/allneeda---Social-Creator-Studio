import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../features/privacy_policy/presentation/providers/help_provider.dart';
import '../../../di/injection_container.dart' as di;
import '../../../navigation/app_routes.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/app_typography.dart';
import '../../../widgets/bottom_nav_bar.dart';
import '../../../widgets/error/error_widget.dart';
import '../../../widgets/loaders/loading_indicator.dart';
import '../../../widgets/services_app_bar.dart';

class ServicesContactPage extends StatefulWidget {
  const ServicesContactPage({super.key});

  @override
  State<ServicesContactPage> createState() => _ServicesContactPageState();
}

class _ServicesContactPageState extends State<ServicesContactPage> {
  bool _hasLoaded = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => di.sl<HelpProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<HelpProvider>(
            builder: (context, provider, _) {
              // Load contact us on first build
              if (!_hasLoaded) {
                _hasLoaded = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.loadContactUs();
                });
              }

              return Column(
                children: [
                  const ServicesAppBar(useSliver: false),
                  _buildHeader(context),
                  SizedBox(height: 20.h),
                  Expanded(child: _buildContent(context, provider)),
                  BottomNavBar(
                    currentIndex: -1,
                    onTap: (index) {
                      context.go('${AppRoutes.mainNavigation}?index=$index');
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(27.w, 12.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18.w,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Contact Support',
            style: AppTypography.h4.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, HelpProvider provider) {
    if (provider.isLoadingContactUs) {
      return const Center(child: LoadingIndicator());
    }

    if (provider.contactUsError != null) {
      return AppErrorWidget(
        failure: provider.contactUsError!,
        onRetry: () => provider.loadContactUs(),
      );
    }

    if (provider.contactUs.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Text(
            'No contact information available',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: AppColors.lightBlack,
            ),
          ),
        ),
      );
    }

    // Get the first contact us entry (assuming there's usually one)
    final contactInfo = provider.contactUs.first;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Center(
        child: Container(
          width: 354.w,
          padding: EdgeInsets.only(top: 6.h),
          child: Column(
            children: [
              // WhatsApp Chat Support
              if (contactInfo.chatWhatsapp.isNotEmpty)
                ...contactInfo.chatWhatsapp.map((whatsapp) {
                  return Column(
                    children: [
                      _buildSupportCard(
                        context: context,
                        iconPath: 'assets/icons/support/chat_solid.svg',
                        title: 'Chat Support',
                        description: whatsapp.lineText,
                        contactInfo:
                            '${whatsapp.emoji} ${whatsapp.mobileNo ?? ''}',
                        onTap: () => _openWhatsApp(whatsapp.mobileNo ?? ''),
                      ),
                      SizedBox(height: 15.h),
                    ],
                  );
                }),
              // Phone Call
              if (contactInfo.phoneCall.isNotEmpty)
                ...contactInfo.phoneCall.map((phone) {
                  return Column(
                    children: [
                      _buildSupportCard(
                        context: context,
                        iconPath: 'assets/icons/support/call_icon.svg',
                        title: 'Call Us',
                        description: phone.lineText,
                        contactInfo: '${phone.emoji} ${phone.mobileNo ?? ''}',
                        onTap: () => _openPhone(phone.mobileNo ?? ''),
                      ),
                      SizedBox(height: 15.h),
                    ],
                  );
                }),
              // Email Support
              if (contactInfo.email.isNotEmpty)
                ...contactInfo.email.map((email) {
                  return Column(
                    children: [
                      _buildSupportCard(
                        context: context,
                        iconPath: 'assets/icons/support/email_icon.svg',
                        title: 'Email Support',
                        description: email.lineText,
                        contactInfo: '${email.emoji} ${email.mail ?? ''}',
                        onTap: () => _openEmail(email.mail ?? ''),
                      ),
                      if (email != contactInfo.email.last)
                        SizedBox(height: 15.h),
                    ],
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPhone(String phoneNumber) async {
    // Clean phone number (remove spaces, dashes, etc.)
    final cleanedPhone = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final uri = Uri.parse('tel:$cleanedPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openWhatsApp(String phoneNumber) async {
    // Clean phone number (remove spaces, dashes, + sign, etc.)
    final cleanedPhone = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    // Try WhatsApp URL first, fallback to tel if WhatsApp not available
    final whatsappUri = Uri.parse('https://wa.me/$cleanedPhone');
    final telUri = Uri.parse('tel:$cleanedPhone');

    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(telUri)) {
      // Fallback to phone call if WhatsApp not available
      await launchUrl(telUri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildSupportCard({
    required BuildContext context,
    required String iconPath,
    required String title,
    required String description,
    required String contactInfo,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 349.w,
        height: 105.h,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.brandRed, width: 1.w),
          borderRadius: BorderRadius.circular(12.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SvgPicture.asset(iconPath, width: 18.w, height: 18.h),
                SizedBox(width: 13.w),
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              description,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF9A9696),
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              contactInfo,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6A6A6A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
