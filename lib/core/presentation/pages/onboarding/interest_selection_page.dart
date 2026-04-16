// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
// import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
// import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
// import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';
//
// /// Interest selection page - shown after splash/onboarding sliders, before signup/login.
// /// Asks user interests (sport, music, video, etc.) - UI only, backend API to be added later.
// // class InterestSelectionPage extends StatefulWidget {
// //   const InterestSelectionPage({super.key});
// //
// //   @override
// //   State<InterestSelectionPage> createState() => _InterestSelectionPageState();
// // }
// //
// // class _InterestSelectionPageState extends State<InterestSelectionPage> {
// //   final Set<String> _selectedInterests = {};
// //
// //   static const List<_InterestItem> _interests = [
// //     _InterestItem(id: 'sport', label: 'Sport', icon: Icons.sports_soccer),
// //     _InterestItem(id: 'music', label: 'Music', icon: Icons.music_note),
// //     _InterestItem(id: 'video', label: 'Video', icon: Icons.videocam),
// //     _InterestItem(id: 'gaming', label: 'Gaming', icon: Icons.sports_esports),
// //     _InterestItem(id: 'travel', label: 'Travel', icon: Icons.flight),
// //     _InterestItem(id: 'food', label: 'Food', icon: Icons.restaurant),
// //     _InterestItem(id: 'fashion', label: 'Fashion', icon: Icons.checkroom),
// //     _InterestItem(id: 'tech', label: 'Tech', icon: Icons.devices),
// //   ];
// //
// //   void _toggleInterest(String id) {
// //     setState(() {
// //       if (_selectedInterests.contains(id)) {
// //         _selectedInterests.remove(id);
// //       } else {
// //         _selectedInterests.add(id);
// //       }
// //     });
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.white,
// //       body: SafeArea(
// //         child: Padding(
// //           padding: EdgeInsets.symmetric(horizontal: 24.w),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.stretch,
// //             children: [
// //               SizedBox(height: 40.h),
// //               Text(
// //                 "What are you interested in?",
// //                 style: AppTypography.h4.copyWith(
// //                   fontSize: 24.sp,
// //                   fontWeight: FontWeight.w600,
// //                   color: AppColors.lightBlack,
// //                 ),
// //                 textAlign: TextAlign.center,
// //               ),
// //               SizedBox(height: 8.h),
// //               Text(
// //                 "Select your interests to personalize your experience",
// //                 style: AppTypography.bodyMedium.copyWith(
// //                   fontSize: 14.sp,
// //                   color: const Color(0xFF7F7D7D),
// //                 ),
// //                 textAlign: TextAlign.center,
// //               ),
// //               SizedBox(height: 32.h),
// //               Expanded(
// //                 child: Wrap(
// //                   spacing: 12.w,
// //                   runSpacing: 12.h,
// //                   alignment: WrapAlignment.center,
// //                   children: _interests.map((item) {
// //                     final isSelected = _selectedInterests.contains(item.id);
// //                     return GestureDetector(
// //                       onTap: () => _toggleInterest(item.id),
// //                       child: AnimatedContainer(
// //                         duration: const Duration(milliseconds: 200),
// //                         padding: EdgeInsets.symmetric(
// //                           horizontal: 20.w,
// //                           vertical: 14.h,
// //                         ),
// //                         decoration: BoxDecoration(
// //                           color: isSelected
// //                               ? AppColors.brandRed.withOpacity(0.15)
// //                               : const Color(0xFFF5F5F5),
// //                           borderRadius: BorderRadius.circular(24.r),
// //                           border: Border.all(
// //                             color: isSelected
// //                                 ? AppColors.brandRed
// //                                 : const Color(0xFFE3E3E3),
// //                             width: isSelected ? 2 : 1,
// //                           ),
// //                         ),
// //                         child: Row(
// //                           mainAxisSize: MainAxisSize.min,
// //                           children: [
// //                             Icon(
// //                               item.icon,
// //                               size: 22.w,
// //                               color: isSelected
// //                                   ? AppColors.brandRed
// //                                   : Colors.grey[600],
// //                             ),
// //                             SizedBox(width: 8.w),
// //                             Text(
// //                               item.label,
// //                               style: AppTypography.bodyMedium.copyWith(
// //                                 fontSize: 14.sp,
// //                                 fontWeight: FontWeight.w500,
// //                                 color: isSelected
// //                                     ? AppColors.brandRed
// //                                     : AppColors.lightBlack,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     );
// //                   }).toList(),
// //                 ),
// //               ),
// //               SizedBox(height: 24.h),
// //               SizedBox(
// //                 width: double.infinity,
// //                 height: 52.h,
// //                 child: ElevatedButton(
// //                   onPressed: () async {
// //                     print('Tapeed here>>>>');
// //                     await OnboardingInterestStorage.saveInterests(
// //                       _selectedInterests.toList(),
// //                     );
// //                     // if (mounted) context.go(AppRoutes.permissionsRequest);
// //                     if (mounted) context.go(AppRoutes.auth);
// //                   },
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: AppColors.brandRed,
// //                     foregroundColor: Colors.white,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12.r),
// //                     ),
// //                     elevation: 0,
// //                   ),
// //                   child: Text(
// //                     'Continue',
// //                     style: GoogleFonts.poppins(
// //                       fontSize: 16.sp,
// //                       fontWeight: FontWeight.w600,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               SizedBox(height: 24.h),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // class _InterestItem {
// //   const _InterestItem({
// //     required this.id,
// //     required this.label,
// //     required this.icon,
// //   });
// //
// //   final String id;
// //   final String label;
// //   final IconData icon;
// // }
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
// import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
// import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';
//
// class InterestSelectionPage extends StatefulWidget {
//   const InterestSelectionPage({super.key});
//
//   @override
//   State<InterestSelectionPage> createState() =>
//       _InterestSelectionPageState();
// }
//
// class _InterestSelectionPageState extends State<InterestSelectionPage>
//     with TickerProviderStateMixin {
//   final Set<String> _selectedInterests = {};
//
//   static const List<_InterestItem> _interests = [
//     _InterestItem(id: 'sport', label: 'Sport', icon: Icons.sports_soccer),
//     _InterestItem(id: 'music', label: 'Music', icon: Icons.music_note),
//     _InterestItem(id: 'video', label: 'Video', icon: Icons.videocam),
//     _InterestItem(id: 'gaming', label: 'Gaming', icon: Icons.sports_esports),
//     _InterestItem(id: 'travel', label: 'Travel', icon: Icons.flight),
//     _InterestItem(id: 'food', label: 'Food', icon: Icons.restaurant),
//     _InterestItem(id: 'fashion', label: 'Fashion', icon: Icons.checkroom),
//     _InterestItem(id: 'tech', label: 'Tech', icon: Icons.devices),
//   ];
//
//   void _toggleInterest(String id) {
//     setState(() {
//       if (_selectedInterests.contains(id)) {
//         _selectedInterests.remove(id);
//       } else {
//         _selectedInterests.add(id);
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Color(0xFFFDFDFD),
//               Color(0xFFF7F8FA),
//               Color(0xFFEDEFF3),
//             ],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               SizedBox(height: 20.h),
//
//               /// TITLE
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 24.w),
//                 child: Column(
//                   children: [
//                     Text(
//                       "Choose Your Interests",
//                       textAlign: TextAlign.center,
//                       style: GoogleFonts.poppins(
//                         fontSize: 26.sp,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black,
//                       ),
//                     ),
//                     SizedBox(height: 8.h),
//                     Text(
//                       "Select topics you love to personalize your experience",
//                       textAlign: TextAlign.center,
//                       style: GoogleFonts.poppins(
//                         fontSize: 14.sp,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               SizedBox(height: 30.h),
//
//               /// GRID
//               Expanded(
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 16.w),
//                   child: GridView.builder(
//                     physics: const BouncingScrollPhysics(),
//                     itemCount: _interests.length,
//                     gridDelegate:
//                     SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 2,
//                       mainAxisSpacing: 14.h,
//                       crossAxisSpacing: 14.w,
//                       childAspectRatio: 2.6,
//                     ),
//                     itemBuilder: (context, index) {
//                       final item = _interests[index];
//                       final isSelected =
//                       _selectedInterests.contains(item.id);
//
//                       return GestureDetector(
//                         onTap: () => _toggleInterest(item.id),
//                         child: AnimatedContainer(
//                           duration: const Duration(milliseconds: 250),
//                           curve: Curves.easeInOut,
//                           padding: EdgeInsets.symmetric(horizontal: 14.w),
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20.r),
//                             gradient: isSelected
//                                 ? const LinearGradient(
//                               colors: [
//                                 Color(0xFFFF5F6D),
//                                 Color(0xFFFF2E63),
//                               ],
//                             )
//                                 : null,
//                             color: isSelected
//                                 ? null
//                                 : Colors.white.withOpacity(0.8),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: isSelected
//                                     ? Colors.red.withOpacity(0.25)
//                                     : Colors.black12,
//                                 blurRadius: isSelected ? 18 : 8,
//                                 offset: const Offset(0, 4),
//                               ),
//                             ],
//                             border: Border.all(
//                               color: isSelected
//                                   ? Colors.transparent
//                                   : Colors.grey.shade200,
//                             ),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 item.icon,
//                                 size: 22.w,
//                                 color: isSelected
//                                     ? Colors.white
//                                     : Colors.grey[700],
//                               ),
//                               SizedBox(width: 10.w),
//                               Expanded(
//                                 child: Text(
//                                   item.label,
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 14.sp,
//                                     fontWeight: FontWeight.w600,
//                                     color: isSelected
//                                         ? Colors.white
//                                         : Colors.black,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//
//               /// CONTINUE BUTTON
//               Padding(
//                 padding: EdgeInsets.all(20.w),
//                 child: SizedBox(
//                   width: double.infinity,
//                   height: 56.h,
//                   child: ElevatedButton(
//                     onPressed: _selectedInterests.isEmpty
//                         ? null
//                         : () async {
//                       await OnboardingInterestStorage.saveInterests(
//                         _selectedInterests.toList(),
//                       );
//                       if (mounted) context.go(AppRoutes.auth);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.brandRed,
//                       disabledBackgroundColor: Colors.grey.shade300,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16.r),
//                       ),
//                       elevation: 8,
//                     ),
//                     child: Text(
//                       "Continue",
//                       style: GoogleFonts.poppins(
//                         fontSize: 16.sp,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _InterestItem {
//   const _InterestItem({
//     required this.id,
//     required this.label,
//     required this.icon,
//   });
//
//   final String id;
//   final String label;
//   final IconData icon;
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';

// class InterestSelectionPage extends StatefulWidget {
//   const InterestSelectionPage({super.key});
//
//   @override
//   State<InterestSelectionPage> createState() =>
//       _InterestSelectionPageState();
// }
//
// class _InterestSelectionPageState extends State<InterestSelectionPage> {
//   final Set<int> _selectedIds = {};
//   List<dynamic> _interests = [];
//   bool _loading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _getInterests();
//   }
//
//   /// API CALL
//   Future<void> _getInterests() async {
//     try {
//       final response = await http.get(
//         Uri.parse(
//             "https://flyweistechnologies.com/api/api/v2/Interest/getAll"),
//       );
//
//       final data = jsonDecode(response.body);
//
//       if (data['success'] == true) {
//         setState(() {
//           _interests = data['data'];
//           _loading = false;
//         });
//       } else {
//         _loading = false;
//       }
//     } catch (e) {
//       _loading = false;
//     }
//   }
//
//   void _toggle(int id) {
//     setState(() {
//       if (_selectedIds.contains(id)) {
//         _selectedIds.remove(id);
//       } else {
//         _selectedIds.add(id);
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 20.w),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               /// TOP BAR (SKIP RIGHT)
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   GestureDetector(
//                     onTap: () {
//                       context.go(AppRoutes.auth);
//                     },
//                     child: Text(
//                       "Skip",
//                       style: GoogleFonts.poppins(
//                         fontSize: 14.sp,
//                         color: Colors.grey,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//
//               SizedBox(height: 20.h),
//
//               /// TITLE
//               Text(
//                 "Choose what you like",
//                 textAlign: TextAlign.center,
//                 style: GoogleFonts.poppins(
//                   fontSize: 22.sp,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.black,
//                 ),
//               ),
//
//               SizedBox(height: 8.h),
//
//               Text(
//                 "Your feed will be personalized based on what you like.",
//                 textAlign: TextAlign.center,
//                 style: GoogleFonts.poppins(
//                   fontSize: 13.sp,
//                   color: Colors.grey,
//                 ),
//               ),
//
//               SizedBox(height: 24.h),
//
//               /// LIST
//               Expanded(
//                 child: _loading
//                     ? const Center(child: CircularProgressIndicator())
//                     : SingleChildScrollView(
//                   child: Wrap(
//                     spacing: 12.w,
//                     runSpacing: 12.h,
//                     children: _interests.map((item) {
//                       final id = item['interest_id'];
//                       final name = item['name'];
//
//                       final isSelected =
//                       _selectedIds.contains(id);
//
//                       return GestureDetector(
//                         onTap: () => _toggle(id),
//                         child: Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 16.w,
//                             vertical: 12.h,
//                           ),
//                           decoration: BoxDecoration(
//                             color: isSelected
//                                 ? Colors.white
//                                 : Colors.white,
//                             borderRadius:
//                             BorderRadius.circular(30.r),
//                             border: Border.all(
//                               color: isSelected
//                                   ? Colors.black
//                                   : Colors.grey.shade300,
//                               width: isSelected ? 2 : 1,
//                             ),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Text(
//                                 name,
//                                 style: GoogleFonts.poppins(
//                                   fontSize: 14.sp,
//                                   fontWeight: FontWeight.w500,
//                                   color: Colors.black,
//                                 ),
//                               ),
//                               SizedBox(width: 8.w),
//                               Icon(
//                                 isSelected
//                                     ? Icons.check
//                                     : Icons.add,
//                                 size: 18.w,
//                                 color: Colors.black,
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ),
//
//               /// CONTINUE BUTTON (ONLY WHEN SELECTED)
//               if (_selectedIds.isNotEmpty)
//                 Padding(
//                   padding: EdgeInsets.only(bottom: 20.h, top: 10.h),
//                   child: SizedBox(
//                     width: double.infinity,
//                     height: 52.h,
//                     child: ElevatedButton(
//                       onPressed: () async {
//                         await OnboardingInterestStorage.saveInterests(
//                           _selectedIds.map((e) => e.toString()).toList(),
//                         );
//
//                         if (mounted) context.go(AppRoutes.auth);
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFFFF2E63),
//                         shape: RoundedRectangleBorder(
//                           borderRadius:
//                           BorderRadius.circular(30.r),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: Text(
//                         "Next (${_selectedIds.length})",
//                         style: GoogleFonts.poppins(
//                           fontSize: 15.sp,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//
//               SizedBox(height: 10.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';

class InterestSelectionPage extends StatefulWidget {
  const InterestSelectionPage({super.key});

  @override
  State<InterestSelectionPage> createState() =>
      _InterestSelectionPageState();
}

class _InterestSelectionPageState extends State<InterestSelectionPage> {
  final Set<int> _selectedIds = {};
  List<dynamic> _interests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getInterests();
  }

  Future<void> _getInterests() async {
    try {
      final response = await http.get(
        Uri.parse(
            "https://flyweistechnologies.com/api/api/v2/Interest/getAll"),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          _interests = data['data'];
          _loading = false;
        });
      } else {
        _loading = false;
      }
    } catch (e) {
      _loading = false;
    }
  }

  void _toggle(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),

            /// TITLE
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  Text(
                    "Choose what you like",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "Your feed will be personalized based on what you like.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,fontWeight: FontWeight.w400
                      // color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            /// LIST
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12.w,
                    runSpacing: 12.h,
                    children: _interests.map((item) {
                      final id = item['interest_id'];
                      final name = item['name'];
                      final isSelected =
                      _selectedIds.contains(id);

                      return GestureDetector(
                        onTap: () => _toggle(id),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(30.r),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.black
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Icon(
                                isSelected
                                    ? Icons.check
                                    : Icons.add,
                                size: 18.w,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

            /// ✅ BOTTOM BUTTONS (EXACT LIKE IMAGE)
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
              child: Row(
                children: [
                  /// SKIP (LEFT)
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        context.go(AppRoutes.auth);
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Skip",
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 12.w),

                  /// NEXT (RIGHT)
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectedIds.isEmpty
                          ? null
                          : () async {
                        await OnboardingInterestStorage
                            .saveInterests(
                          _selectedIds
                              .map((e) => e.toString())
                              .toList(),
                        );

                        if (mounted) {
                          context.go(AppRoutes.auth);
                        }
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: _selectedIds.isEmpty
                              ? Colors.grey.shade300
                              : const Color(0xFFFF2E63),
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _selectedIds.isEmpty
                              ? "Next"
                              : "Next (${_selectedIds.length})",
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: _selectedIds.isEmpty
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}