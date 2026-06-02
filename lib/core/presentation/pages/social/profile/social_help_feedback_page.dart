import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../navigation/app_routes.dart';
import '../../../../themes/app_colors.dart';

/// Help and feedback screen for social profile - matches Figma design exactly.
/// Flow: FAQs section + Send feedback, Chat with us, Contact us buttons.
class SocialHelpFeedbackPage extends StatefulWidget {
  const SocialHelpFeedbackPage({super.key});

  @override
  State<SocialHelpFeedbackPage> createState() => _SocialHelpFeedbackPageState();
}

class _SocialHelpFeedbackPageState extends State<SocialHelpFeedbackPage> {
  final List<int> _expandedFaqIndices = [];

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'Q: Lorem ipsum dolor sit amet, consectetur adipiscing?',
      'a': 'A: Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
    },
    {
      'q': 'Q: Lorem ipsum dolor sit amet, consectetur adipiscing?',
      'a': 'A: Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
    },
    {
      'q': 'Q: Lorem ipsum dolor sit amet, consectetur adipiscing?',
      'a': 'A: Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
    },
    {
      'q': 'Q: Lorem ipsum dolor sit amet, consectetur adipiscing?',
      'a': 'A: Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
    },
  ];

  void _toggleFaq(int index) {
    setState(() {
      if (_expandedFaqIndices.contains(index)) {
        _expandedFaqIndices.remove(index);
      } else {
        _expandedFaqIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(title: 'Help and feedback'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),
                    Text(
                      'FAQs',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.475,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ...List.generate(_faqs.length, (i) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: _FaqItem(
                          question: _faqs[i]['q']!,
                          answer: _faqs[i]['a']!,
                          isExpanded: _expandedFaqIndices.contains(i),
                          onTap: () => _toggleFaq(i),
                        ),
                      );
                    }),
                    SizedBox(height: 24.h),
                    _GradientButton(
                      label: 'Send feedback',
                      onTap: () => context.push(AppRoutes.socialFeedback),
                    ),
                    SizedBox(height: 29.h),
                    _GradientButton(
                      label: 'Chat with us',
                      onTap: () => context.push(AppRoutes.chatSupport),
                    ),
                    SizedBox(height: 29.h),
                    _GradientButton(
                      label: 'Contact us',
                      onTap: () => context.push(AppRoutes.socialContactUs),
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

class _FaqItem extends StatelessWidget {
  const _FaqItem({
    required this.question,
    required this.answer,
    required this.isExpanded,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 354.w,
        padding: EdgeInsets.symmetric(horizontal: 13.5.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    question,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 22.918 / 13,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(
                  isExpanded ? Icons.remove : Icons.add,
                  color: Colors.white,
                  size: 14.w,
                ),
              ],
            ),
            if (isExpanded) ...[
              SizedBox(height: 8.h),
              Text(
                answer,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 51.h,
        width: 354.w,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
