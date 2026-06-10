import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../navigation/app_routes.dart';

/// Contact us screen for social help flow - matches Figma design.
/// Shows Phone call, Email, and Chat contact options.
class SocialContactUsPage extends StatelessWidget {
  const SocialContactUsPage({super.key});

  static const String _phoneNumber = '+1 9456415214';
  static const String _email = 'support@name.in';
  static const String _chatNumber = '+1 9551541562';

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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
            _Header(title: 'Contact us'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  children: [
                    SizedBox(height: 16.h),
                    _ContactCard(
                      title: 'Phone call',
                      value: _phoneNumber,
                      subtitle: 'Call us 24 x 7, we will answer you!',
                      icon: Icons.phone_outlined,
                      onTap: () => _launchUrl('tel:$_phoneNumber'),
                    ),
                    SizedBox(height: 20.h),
                    _ContactCard(
                      title: 'Email',
                      value: _email,
                      subtitle: 'Get solutions beamed to your inbox',
                      icon: Icons.email_outlined,
                      onTap: () => _launchUrl('mailto:$_email'),
                    ),
                    SizedBox(height: 20.h),
                    _ContactCard(
                      title: 'Chat',
                      value: _chatNumber,
                      subtitle: 'Get solutions beamed to your inbox',
                      icon: Icons.chat_bubble_outline_rounded,
                      onTap: () => context.push(AppRoutes.chatSupport),
                    ),
                    SizedBox(height: 24.h),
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

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18.w,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 356.w,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 4,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 15.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              height: 1,
              color: Colors.white.withOpacity(0.3),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 20.w),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 12.w,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
