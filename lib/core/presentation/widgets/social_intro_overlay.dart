// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// /// TikTok-style intro overlay for first-time users post-auth.
// /// Guides through essential parts: Home, Create, Profile.
// class SocialIntroOverlay extends StatefulWidget {
//   const SocialIntroOverlay({
//     super.key,
//     required this.child,
//     required this.onIntroComplete,
//   });
//
//   final Widget child;
//   final VoidCallback onIntroComplete;
//
//   static Future<bool> shouldShow() async {
//     final prefs = await SharedPreferences.getInstance();
//     return !(prefs.getBool(AppConstants.socialIntroShownKey) ?? false);
//   }
//
//   static Future<void> markShown() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(AppConstants.socialIntroShownKey, true);
//   }
//
//   @override
//   State<SocialIntroOverlay> createState() => _SocialIntroOverlayState();
// }
//
// class _SocialIntroOverlayState extends State<SocialIntroOverlay> {
//   int _step = 0;
//   static const _steps = [
//     _IntroStep(
//       label: 'Home',
//       sublabel: 'Discover reels from creators you follow',
//       icon: Icons.home_rounded,
//     ),
//     _IntroStep(
//       label: 'Create',
//       sublabel: 'Record videos, photos, and go live',
//       icon: Icons.add_circle_outline_rounded,
//     ),
//     _IntroStep(
//       label: 'Profile',
//       sublabel: 'View your posts and settings',
//       icon: Icons.person_rounded,
//     ),
//   ];
//
//   void _next() {
//     if (_step < _steps.length - 1) {
//       setState(() => _step++);
//     } else {
//       SocialIntroOverlay.markShown();
//       widget.onIntroComplete();
//     }
//   }
//
//   void _skip() {
//     SocialIntroOverlay.markShown();
//     widget.onIntroComplete();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         widget.child,
//         if (_step < _steps.length)
//           _IntroOverlayContent(
//             step: _steps[_step],
//             onNext: _next,
//             onSkip: _skip,
//             isLastStep: _step == _steps.length - 1,
//             currentStepIndex: _step,
//           ),
//       ],
//     );
//   }
// }
//
// class _IntroStep {
//   const _IntroStep({
//     required this.label,
//     required this.sublabel,
//     required this.icon,
//   });
//   final String label;
//   final String sublabel;
//   final IconData icon;
// }
//
// class _IntroOverlayContent extends StatelessWidget {
//   const _IntroOverlayContent({
//     required this.step,
//     required this.onNext,
//     required this.onSkip,
//     required this.isLastStep,
//     required this.currentStepIndex,
//   });
//
//   final _IntroStep step;
//   final VoidCallback onNext;
//   final VoidCallback onSkip;
//   final bool isLastStep;
//   final int currentStepIndex;
//
//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Colors.transparent,
//       child: GestureDetector(
//         onTap: onNext,
//         child: Container(
//           color: Colors.black.withOpacity(0.85),
//           child: SafeArea(
//             child: Column(
//               children: [
//                 Align(
//                   alignment: Alignment.topRight,
//                   child: Padding(
//                     padding: EdgeInsets.all(16.w),
//                     child: TextButton(
//                       onPressed: onSkip,
//                       child: Text(
//                         'Skip',
//                         style: GoogleFonts.inter(
//                           fontSize: 16.sp,
//                           fontWeight: FontWeight.w500,
//                           color: Colors.white70,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const Spacer(),
//                 Container(
//                   width: 80.w,
//                   height: 80.w,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFFF467E).withOpacity(0.3),
//                     shape: BoxShape.circle,
//                     border: Border.all(
//                       color: const Color(0xFFFF467E),
//                       width: 2,
//                     ),
//                   ),
//                   child: Icon(
//                     step.icon,
//                     size: 40.w,
//                     color: Colors.white,
//                   ),
//                 ),
//                 SizedBox(height: 32.h),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 32.w),
//                   child: Column(
//                     children: [
//                       Text(
//                         step.label,
//                         style: GoogleFonts.inter(
//                           fontSize: 24.sp,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.white,
//                         ),
//                       ),
//                       SizedBox(height: 12.h),
//                       Text(
//                         step.sublabel,
//                         textAlign: TextAlign.center,
//                         style: GoogleFonts.inter(
//                           fontSize: 15.sp,
//                           fontWeight: FontWeight.w400,
//                           color: Colors.white70,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const Spacer(),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
//                   child: Column(
//                     children: [
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           onPressed: onNext,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xFFFF467E),
//                             foregroundColor: Colors.white,
//                             padding: EdgeInsets.symmetric(vertical: 14.h),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(14.r),
//                             ),
//                           ),
//                           child: Text(
//                             isLastStep ? 'Get Started' : 'Next',
//                             style: GoogleFonts.inter(
//                               fontSize: 16.sp,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ),
//                       if (!isLastStep)
//                         Padding(
//                           padding: EdgeInsets.only(top: 12.h),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: List.generate(
//                               3,
//                               (i) => Container(
//                                 margin: EdgeInsets.symmetric(horizontal: 4.w),
//                                 width: 8.w,
//                                 height: 8.w,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: i == currentStepIndex
//                                       ? const Color(0xFFFF467E)
//                                       : Colors.white24,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';

class SocialIntroOverlay extends StatefulWidget {
  const SocialIntroOverlay({
    super.key,
    required this.child,
    required this.onIntroComplete,
  });

  final Widget child;
  final VoidCallback onIntroComplete;

  static Future<bool> shouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(AppConstants.socialIntroShownKey) ?? false);
  }

  static Future<void> markShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.socialIntroShownKey, true);
  }

  @override
  State<SocialIntroOverlay> createState() => _SocialIntroOverlayState();
}

class _SocialIntroOverlayState extends State<SocialIntroOverlay>
    with TickerProviderStateMixin {
  int _step = 0;

  late AnimationController _animController;

  final List<_StepData> steps = [
    _StepData("Home", "Explore reels & posts", Alignment.bottomLeft),
    _StepData("Create", "Upload reels & posts", Alignment.bottomCenter),
    _StepData("Profile", "View your profile", Alignment.bottomRight),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();
  }

  void _next() {
    if (_step < steps.length - 1) {
      setState(() {
        _step++;
        _animController.forward(from: 0);
      });
    } else {
      SocialIntroOverlay.markShown();
      widget.onIntroComplete();
    }
  }

  void _prev() {
    if (_step > 0) {
      setState(() {
        _step--;
        _animController.forward(from: 0);
      });
    }
  }

  void _skip() {
    SocialIntroOverlay.markShown();
    widget.onIntroComplete();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        widget.child,

        /// 🔥 BLUR BACKGROUND (MODERN)
        // BackdropFilter(
        //   filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        //   child: Container(
        //       color: isDark
        //           ? Colors.black.withOpacity(0.5)
        //           : Colors.white.withOpacity(0.5),
        //       // color: Colors.black.withOpacity(0.5)
        //   ),
        // ),
        /// ✅ CLEAN BACKGROUND (NO BLUR)
        Container(
          color: Colors.black.withOpacity(0.4), // light dim only
        ),
        /// 🔥 COACHMARK
        _AnimatedCoachMark(
          controller: _animController,
          data: steps[_step],
          onNext: _next,
          onPrev: _prev,
          onSkip: _skip,
          isFirst: _step == 0,
          isLast: _step == steps.length - 1,
        ),
      ],
    );
  }
}

class _StepData {
  final String title;
  final String desc;
  final Alignment alignment;

  _StepData(this.title, this.desc, this.alignment);
}

class _AnimatedCoachMark extends StatelessWidget {
  final AnimationController controller;
  final _StepData data;
  final VoidCallback onNext;
  final VoidCallback onPrev;
  final VoidCallback onSkip;
  final bool isFirst;
  final bool isLast;

  const _AnimatedCoachMark({
    required this.controller,
    required this.data,
    required this.onNext,
    required this.onPrev,
    required this.onSkip,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutBack,
    );

    return Align(
      alignment: data.alignment,
      child: FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: animation,
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// 🔥 BOUNCE ARROW
                _BouncingArrow(),

                /// 💬 MODERN CARD
                Container(
                  // width: 200.w,
                  width: 170.w,
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        data.title,
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        data.desc,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 18.h),

                      /// 🔥 BUTTONS
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: isFirst ? onSkip : onPrev,
                            child: Text(isFirst ? "Skip" : "Prev"),
                          ),
                          ElevatedButton(

                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF467E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            onPressed: onNext,
                            child: Text(isLast ? "Done" : "Next"),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BouncingArrow extends StatefulWidget {
  @override
  State<_BouncingArrow> createState() => _BouncingArrowState();
}

class _BouncingArrowState extends State<_BouncingArrow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        return Transform.translate(
          offset: Offset(0, -6 * _controller.value),
          child: child,
        );
      },
      child: const Icon(
        Icons.arrow_drop_down,
        color: Colors.white,
        size: 40,
      ),
    );
  }
}