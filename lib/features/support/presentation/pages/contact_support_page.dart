import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';

class ContactSupportPage extends StatelessWidget {
  const ContactSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with back button and title
            Padding(
              padding: EdgeInsets.only(top: 10.h, left: 18.w, right: 18.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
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
                  SizedBox(width: 20.w),
                  Center(
                    child: Text(
                      localizations.helpSupportContact,
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 40.w), // Balance the back button width
                ],
              ),
            ),
            SizedBox(height: 20.h),
            // Contact cards
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  children: [
                    // Phone call card
                    _ContactCard(
                      title: localizations.contactSupportCallTitle,
                      icon: Icons.phone,
                      contactInfo: localizations.contactSupportCallNumber,
                      description: localizations.contactSupportCallSubtitle,
                      onTap: () async {
                        final uri = Uri.parse(
                          'tel:${localizations.contactSupportCallNumber}',
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                    ),
                    SizedBox(height: 20.h),
                    // Email card
                    _ContactCard(
                      title: localizations.contactSupportEmailTitle,
                      icon: Icons.email_outlined,
                      contactInfo: localizations.contactSupportEmailAddress,
                      description: localizations.contactSupportEmailSubtitle,
                      onTap: () async {
                        final uri = Uri.parse(
                          'mailto:${localizations.contactSupportEmailAddress}',
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                    ),
                    SizedBox(height: 20.h),
                    // Chat card
                    _ContactCard(
                      title: localizations.contactSupportChatTitle,
                      icon: Icons.chat_bubble_outline,
                      contactInfo: localizations.contactSupportChatNumber,
                      description: localizations.contactSupportChatSubtitle,
                      onTap: () async {
                        final uri = Uri.parse(
                          'tel:${localizations.contactSupportChatNumber}',
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                    ),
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

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.title,
    required this.icon,
    required this.contactInfo,
    required this.description,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final String contactInfo;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 356.w,
        height: 100.h,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 4.r,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Title at the top
            Positioned(
              top: 11.h,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Divider line (dotted)
            Positioned(
              bottom: 56.h,
              left: 0,
              right: 0,
              child: Center(
                child: CustomPaint(
                  size: Size(350.w, 1.h),
                  painter: _DottedLinePainter(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
            // Content below divider
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              top: 44.h,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Row(
                  children: [
                    // Icon on the left
                    Container(
                      width: 20.w,
                      height: 20.h,
                      alignment: Alignment.center,
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: icon == Icons.phone ? 20.w : 15.w,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Contact info and description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            contactInfo,
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            description,
                            style: GoogleFonts.poppins(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Arrow icon on the right
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white.withValues(alpha: 0.5),
                      size: 12.w,
                    ),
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

class _DottedLinePainter extends CustomPainter {
  _DottedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const dashWidth = 3.0;
    const dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
