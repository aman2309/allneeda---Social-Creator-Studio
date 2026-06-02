// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../../di/injection_container.dart';
// import '../../../../navigation/app_routes.dart';
// import '../../../../themes/app_typography.dart';
// import '../../../../utils/app_snackbar.dart';
// import '../../../../widgets/bottom_sheets/country_selection_bottom_sheet.dart';
// import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
// import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
//
// /// Page for deactivating user account
// class SocialDeactivateAccountPage extends StatefulWidget {
//   const SocialDeactivateAccountPage({super.key});
//
//
//   @override
//   State<SocialDeactivateAccountPage> createState() =>
//       _SocialDeactivateAccountPageState();
// }
//
// class _SocialDeactivateAccountPageState
//     extends State<SocialDeactivateAccountPage> {
//   final TextEditingController _phoneController = TextEditingController();
//   String _selectedCountryCode = '+1';
//   String _selectedCountry = 'United States';
//   String _selectedFlagAsset = 'assets/icons/flag_us.svg';
//
//   bool _showInput = false;
//   @override
//   void dispose() {
//     _phoneController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _showCountrySelector() async {
//     final country = await CountrySelectionBottomSheet.show(
//       context,
//       selectedCountryCode: _selectedCountryCode,
//     );
//
//     if (country != null && mounted) {
//       setState(() {
//         _selectedCountryCode = country.code;
//         _selectedCountry = country.name;
//         _selectedFlagAsset = country.flagAsset;
//       });
//     }
//   }
//
//   // @override
//   // Widget build(BuildContext context) {
//   //   return Scaffold(
//   //     backgroundColor: const Color(0xFF111111),
//   //     body: SafeArea(
//   //       bottom: false,
//   //       child: Column(
//   //         children: [
//   //           _HeaderSection(),
//   //           SizedBox(height: 32.h),
//   //           _ShieldIcon(),
//   //           SizedBox(height: 8.h),
//   //           _DescriptionText(),
//   //           SizedBox(height: 32.h),
//   //           Expanded(
//   //             child: SingleChildScrollView(
//   //               padding: EdgeInsets.symmetric(horizontal: 18.w),
//   //               child: Column(
//   //                 children: [
//   //                   _PhoneInputSection(
//   //                     phoneController: _phoneController,
//   //                     selectedCountryCode: _selectedCountryCode,
//   //                     selectedCountry: _selectedCountry,
//   //                     flagAsset: _selectedFlagAsset,
//   //                     onCountryTap: _showCountrySelector,
//   //                   ),
//   //                   SizedBox(height: 20.h),
//   //                 ],
//   //               ),
//   //             ),
//   //           ),
//   //           _DeactivateButton(
//   //             phoneController: _phoneController,
//   //             countryCode: _selectedCountryCode,
//   //           ),
//   //           SizedBox(height: 20.h),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//
//   // @override
//   // Widget build(BuildContext context) {
//   //   return Scaffold(
//   //     backgroundColor: const Color(0xFF111111),
//   //     body: SafeArea(
//   //       bottom: false,
//   //       child: Column(
//   //         children: [
//   //           _HeaderSection(),
//   //           SizedBox(height: 32.h),
//   //           _ShieldIcon(),
//   //           SizedBox(height: 8.h),
//   //           _DescriptionText(),
//   //           SizedBox(height: 24.h),
//   //
//   //           /// 🔥 STEP 1: INFO STATE
//   //           if (!_showInput) ...[
//   //             Padding(
//   //               padding: EdgeInsets.symmetric(horizontal: 20.w),
//   //               child: Text(
//   //                 "• Your profile will be hidden\n"
//   //                     "• You can reactivate anytime\n"
//   //                     "• Your data will remain safe",
//   //                 style: AppTypography.bodyMedium.copyWith(
//   //                   color: Colors.white.withOpacity(0.6),
//   //                   fontSize: 13.sp,
//   //                 ),
//   //               ),
//   //             ),
//   //             SizedBox(height: 24.h),
//   //
//   //             /// 🔥 CONTINUE BUTTON
//   //             Padding(
//   //               padding: EdgeInsets.symmetric(horizontal: 18.w),
//   //               child: GestureDetector(
//   //                 onTap: () {
//   //                   setState(() {
//   //                     _showInput = true;
//   //                   });
//   //                 },
//   //                 child: Container(
//   //                   height: 50.h,
//   //                   width: double.infinity,
//   //                   decoration: BoxDecoration(
//   //                     gradient: const LinearGradient(
//   //                       colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
//   //                     ),
//   //                     borderRadius: BorderRadius.circular(12.r),
//   //                   ),
//   //                   child: Center(
//   //                     child: Text(
//   //                       "Continue",
//   //                       style: AppTypography.bodyMedium.copyWith(
//   //                         color: Colors.white,
//   //                         fontSize: 16.sp,
//   //                         fontWeight: FontWeight.w600,
//   //                       ),
//   //                     ),
//   //                   ),
//   //                 ),
//   //               ),
//   //             ),
//   //
//   //             SizedBox(height: 20.h),
//   //           ]
//   //
//   //           /// 🔥 STEP 2: INPUT STATE
//   //           else ...[
//   //             Expanded(
//   //               child: SingleChildScrollView(
//   //                 padding: EdgeInsets.symmetric(horizontal: 18.w),
//   //                 child: Column(
//   //                   children: [
//   //                     _PhoneInputSection(
//   //                       phoneController: _phoneController,
//   //                       selectedCountryCode: _selectedCountryCode,
//   //                       selectedCountry: _selectedCountry,
//   //                       flagAsset: _selectedFlagAsset,
//   //                       onCountryTap: _showCountrySelector,
//   //                     ),
//   //                     SizedBox(height: 20.h),
//   //                   ],
//   //                 ),
//   //               ),
//   //             ),
//   //
//   //             /// 🔥 ORIGINAL BUTTON (UNCHANGED)
//   //             _DeactivateButton(
//   //               phoneController: _phoneController,
//   //               countryCode: _selectedCountryCode,
//   //             ),
//   //
//   //             SizedBox(height: 20.h),
//   //           ],
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF111111),
//       body: SafeArea(
//         bottom: false,
//         child: Column(
//           children: [
//             _HeaderSection(),
//
//             SizedBox(height: 28.h),
//
//             /// 🔥 ICON
//             _ShieldIcon(),
//
//             SizedBox(height: 16.h),
//
//             /// 🔥 DESCRIPTION CENTERED
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.w),
//               child: _DescriptionText(),
//             ),
//
//             SizedBox(height: 20.h),
//
//             /// 🔥 STEP 1: INFO STATE (PREMIUM)
//             if (!_showInput) ...[
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 20.w),
//                 child: Column(
//                   children: [
//                     _infoItem("Your profile will be hidden"),
//                     SizedBox(height: 8.h),
//                     _infoItem("You can reactivate anytime"),
//                     SizedBox(height: 8.h),
//                     _infoItem("Your data will remain safe"),
//
//                   ],
//                 ),
//               ),
//
//               // SizedBox(height: 278.h),
//               const Spacer(),
//
//               /// 🔥 PREMIUM BUTTON
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 18.w),
//                 child: GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       _showInput = true;
//                     });
//                   },
//                   child: Container(
//                     height: 54.h,
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
//                       ),
//                       borderRadius: BorderRadius.circular(16.r),
//                       boxShadow: [
//                         BoxShadow(
//                           color: const Color(0xFFFF467E).withOpacity(0.4),
//                           blurRadius: 12,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Center(
//                       child: Text(
//                         "Continue",
//                         style: AppTypography.bodyMedium.copyWith(
//                           color: Colors.white,
//                           fontSize: 16.sp,
//                           fontWeight: FontWeight.w600,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//
//               SizedBox(height: 20.h),
//             ]
//
//             /// 🔥 STEP 2: INPUT STATE
//             else ...[
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.symmetric(horizontal: 18.w),
//                   child: Column(
//                     children: [
//                       _PhoneInputSection(
//                         phoneController: _phoneController,
//                         selectedCountryCode: _selectedCountryCode,
//                         selectedCountry: _selectedCountry,
//                         flagAsset: _selectedFlagAsset,
//                         onCountryTap: _showCountrySelector,
//                       ),
//                       SizedBox(height: 20.h),
//                     ],
//                   ),
//                 ),
//               ),
//
//               _DeactivateButton(
//                 phoneController: _phoneController,
//                 countryCode: _selectedCountryCode,
//               ),
//
//               SizedBox(height: 20.h),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//   Widget _infoItem(String text) {
//     return Row(
//       children: [
//         Container(
//           width: 6.w,
//           height: 6.w,
//           decoration: const BoxDecoration(
//             color: Color(0xFFFF6A88),
//             shape: BoxShape.circle,
//           ),
//         ),
//         SizedBox(width: 10.w),
//         Expanded(
//           child: Text(
//             text,
//             style: AppTypography.bodyMedium.copyWith(
//               color: Colors.white.withOpacity(0.7),
//               fontSize: 13.sp,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _HeaderSection extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () => context.pop(),
//             child: Container(
//               width: 40.w,
//               height: 40.w,
//               decoration: BoxDecoration(
//                 color: const Color(0xFF2A2A2A),
//                 borderRadius: BorderRadius.circular(1000.r),
//               ),
//               child: Icon(
//                 Icons.arrow_back_ios_new_rounded,
//                 color: Colors.white,
//                 size: 20.w,
//               ),
//             ),
//           ),
//           SizedBox(width: 20.w),
//           Text(
//             'Deactivate my account',
//             textAlign: TextAlign.center,
//             style: AppTypography.h3.copyWith(
//               fontSize: 18.sp,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _ShieldIcon extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Image.asset(
//         'assets/icons/social/deactivate_shield.png',
//         width: 70.w,
//         height: 70.w,
//         fit: BoxFit.contain,
//       ),
//     );
//   }
// }
//
// class _DescriptionText extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 20.w),
//       child: Text.rich(
//         TextSpan(
//           style: AppTypography.bodyMedium.copyWith(
//             fontSize: 13.sp,
//             fontWeight: FontWeight.w600,
//             color: Colors.white.withOpacity(0.5),
//             height: 1.4,
//           ),
//           children: [
//             // const TextSpan(
//             //   text:
//             //       "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. ",
//             // ),
//             const TextSpan(
//               text:
//               "Deactivating your account will temporarily disable your profile, posts, and activity. "
//                   "You can reactivate anytime by logging back in. "
//                   "Your data will remain सुरक्षित. ",
//             ),
//             WidgetSpan(
//               child: ShaderMask(
//                 shaderCallback: (bounds) => const LinearGradient(
//                   colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
//                 ).createShader(bounds),
//                 child: Text(
//                   'Learn more',
//                   style: AppTypography.bodyMedium.copyWith(
//                     fontSize: 13.sp,
//                     fontWeight: FontWeight.w900,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         textAlign: TextAlign.center,
//       ),
//     );
//   }
// }
//
// class _PhoneInputSection extends StatelessWidget {
//   const _PhoneInputSection({
//     required this.phoneController,
//     required this.selectedCountryCode,
//     required this.selectedCountry,
//     required this.flagAsset,
//     required this.onCountryTap,
//   });
//
//   final TextEditingController phoneController;
//   final String selectedCountryCode;
//   final String selectedCountry;
//   final String flagAsset;
//   final VoidCallback onCountryTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF353536),
//         borderRadius: BorderRadius.circular(16.r),
//       ),
//       child: Column(
//         children: [
//           _CountrySelector(
//             country: selectedCountry,
//             countryCode: selectedCountryCode,
//             flagAsset: flagAsset,
//             onTap: onCountryTap,
//           ),
//           Container(
//             height: 1.h,
//             margin: EdgeInsets.symmetric(horizontal: 12.75.w),
//             decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
//           ),
//           _PhoneNumberInput(
//             controller: phoneController,
//             countryCode: selectedCountryCode,
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _CountrySelector extends StatelessWidget {
//   const _CountrySelector({
//     required this.country,
//     required this.countryCode,
//     required this.flagAsset,
//     required this.onTap,
//   });
//
//   final String country;
//   final String countryCode;
//   final String flagAsset;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 12.75.w, vertical: 13.h),
//         child: Row(
//           children: [
//             SvgPicture.asset(
//               flagAsset,
//               width: 25.w,
//               height: 25.w,
//               fit: BoxFit.cover,
//               errorBuilder: (context, error, stackTrace) {
//                 return Container(
//                   width: 34.w,
//                   height: 34.w,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[300],
//                     borderRadius: BorderRadius.circular(17.r),
//                   ),
//                 );
//               },
//             ),
//             SizedBox(width: 10.w),
//             ShaderMask(
//               shaderCallback: (bounds) => const LinearGradient(
//                 colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
//               ).createShader(bounds),
//               child: Text(
//                 country,
//                 style: AppTypography.bodyMedium.copyWith(
//                   fontSize: 14.sp,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//             const Spacer(),
//             Icon(
//               Icons.arrow_forward_ios_rounded,
//               size: 18.w,
//               color: Colors.white,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _PhoneNumberInput extends StatelessWidget {
//   const _PhoneNumberInput({
//     required this.controller,
//     required this.countryCode,
//   });
//
//   final TextEditingController controller;
//   final String countryCode;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12.75.w, vertical: 13.h),
//       child: Row(
//         children: [
//           Text(
//             countryCode,
//             style: AppTypography.bodyMedium.copyWith(
//               fontSize: 14.sp,
//               fontWeight: FontWeight.w500,
//               color: Colors.white,
//             ),
//           ),
//           SizedBox(width: 2.5.w),
//           Container(
//             width: 1.w,
//             height: 20.h,
//             color: Colors.white.withOpacity(0.1),
//           ),
//           SizedBox(width: 8.w),
//           Expanded(
//             child: TextField(
//               controller: controller,
//               keyboardType: TextInputType.phone,
//               style: AppTypography.bodyMedium.copyWith(
//                 fontSize: 12.sp,
//                 fontWeight: FontWeight.w500,
//                 color: Colors.white.withOpacity(0.5),
//               ),
//               decoration: InputDecoration(
//                 hintText: 'phone number',
//                 hintStyle: AppTypography.bodyMedium.copyWith(
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white.withOpacity(0.5),
//                 ),
//                 border: InputBorder.none,
//                 errorBorder: InputBorder.none,
//                 focusedBorder: InputBorder.none,
//                 enabledBorder: InputBorder.none,
//                 disabledBorder: InputBorder.none,
//                 contentPadding: EdgeInsets.zero,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _DeactivateButton extends StatefulWidget {
//   const _DeactivateButton({
//     required this.phoneController,
//     required this.countryCode,
//   });
//
//   final TextEditingController phoneController;
//   final String countryCode;
//
//   @override
//   State<_DeactivateButton> createState() => _DeactivateButtonState();
// }
//
// class _DeactivateButtonState extends State<_DeactivateButton> {
//   bool _isLoading = false;
//
//   // String _formatPhoneNoForApi() {
//   //   final digitsOnly = widget.countryCode.replaceAll(RegExp(r'[^\d]'), '') +
//   //       widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
//   //   return digitsOnly;
//   // }
//
//   String _formatPhoneNoForApi() {
//     return widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
//   }
//
//   Future<void> _onDeactivatePressed(BuildContext context) async {
//     final phoneDigits = widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
//     if (phoneDigits.isEmpty) {
//       AppSnackbar.showError('Please enter your phone number');
//       return;
//     }
//
//     if (_isLoading) return;
//     setState(() => _isLoading = true);
//
//     try {
//       final phoneNo = _formatPhoneNoForApi();
//       final authDataSource = sl<AuthRemoteDataSource>();
//       // final response = await authDataSource.sendOtpForDeactivate(phoneNo);
//
//       final response = await authDataSource.sendOtpForDeactivate(
//         phoneNo,
//         widget.countryCode,
//       );
//       if (context.mounted) {
//         // final phoneNumber = '${widget.countryCode} ${widget.phoneController.text}';
//         final phoneNumber = widget.phoneController.text;
//         context.push(
//           AppRoutes.socialDeactivateAccountOtp,
//           // extra: <String, dynamic>{
//           //   'phoneNumber': phoneNumber,
//           //   'debugOtp': response.otp,
//           // },
//           extra: <String, dynamic>{
//             'phoneNumber': phoneNumber,
//             'countryCode': widget.countryCode,
//             'debugOtp': response.otp,
//           },
//         );
//       }
//     } catch (e) {
//       if (context.mounted) {
//         AppSnackbar.showError(e.toString().replaceFirst('Exception: ', ''));
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 18.w),
//       child: Container(
//         width: double.infinity,
//         height: 51.h,
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//           ),
//           borderRadius: BorderRadius.circular(10.r),
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             onTap: _isLoading ? null : () => _onDeactivatePressed(context),
//             borderRadius: BorderRadius.circular(10.r),
//             child: Center(
//               child: _isLoading
//                   ? SizedBox(
//                       width: 24.w,
//                       height: 24.w,
//                       child: const ThemedLoader(
//                         useLightColor: true,
//                         strokeWidth: 2,
//                       ),
//                     )
//                   : Text(
//                 'Deactivate account',
//                 style: AppTypography.bodyMedium.copyWith(
//                   fontSize: 16.sp,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../di/injection_container.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../themes/app_typography.dart';
import '../../../../utils/app_snackbar.dart';
import '../../../../widgets/bottom_sheets/country_selection_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';

/// Page for deactivating user account
class SocialDeactivateAccountPage extends StatefulWidget {
  const SocialDeactivateAccountPage({super.key});


  @override
  State<SocialDeactivateAccountPage> createState() =>
      _SocialDeactivateAccountPageState();
}

class _SocialDeactivateAccountPageState
    extends State<SocialDeactivateAccountPage> {
  final TextEditingController _phoneController = TextEditingController();
  String _selectedCountryCode = '+1';
  String _selectedCountry = 'United States';
  String _selectedFlagAsset = 'assets/icons/flag_us.svg';

  bool _showInput = false;
  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _showCountrySelector() async {
    final country = await CountrySelectionBottomSheet.show(
      context,
      selectedCountryCode: _selectedCountryCode,
    );

    if (country != null && mounted) {
      setState(() {
        _selectedCountryCode = country.code;
        _selectedCountry = country.name;
        _selectedFlagAsset = country.flagAsset;
      });
    }
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: const Color(0xFF111111),
  //     body: SafeArea(
  //       bottom: false,
  //       child: Column(
  //         children: [
  //           _HeaderSection(),
  //           SizedBox(height: 32.h),
  //           _ShieldIcon(),
  //           SizedBox(height: 8.h),
  //           _DescriptionText(),
  //           SizedBox(height: 32.h),
  //           Expanded(
  //             child: SingleChildScrollView(
  //               padding: EdgeInsets.symmetric(horizontal: 18.w),
  //               child: Column(
  //                 children: [
  //                   _PhoneInputSection(
  //                     phoneController: _phoneController,
  //                     selectedCountryCode: _selectedCountryCode,
  //                     selectedCountry: _selectedCountry,
  //                     flagAsset: _selectedFlagAsset,
  //                     onCountryTap: _showCountrySelector,
  //                   ),
  //                   SizedBox(height: 20.h),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           _DeactivateButton(
  //             phoneController: _phoneController,
  //             countryCode: _selectedCountryCode,
  //           ),
  //           SizedBox(height: 20.h),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: const Color(0xFF111111),
  //     body: SafeArea(
  //       bottom: false,
  //       child: Column(
  //         children: [
  //           _HeaderSection(),
  //           SizedBox(height: 32.h),
  //           _ShieldIcon(),
  //           SizedBox(height: 8.h),
  //           _DescriptionText(),
  //           SizedBox(height: 24.h),
  //
  //           /// 🔥 STEP 1: INFO STATE
  //           if (!_showInput) ...[
  //             Padding(
  //               padding: EdgeInsets.symmetric(horizontal: 20.w),
  //               child: Text(
  //                 "• Your profile will be hidden\n"
  //                     "• You can reactivate anytime\n"
  //                     "• Your data will remain safe",
  //                 style: AppTypography.bodyMedium.copyWith(
  //                   color: Colors.white.withOpacity(0.6),
  //                   fontSize: 13.sp,
  //                 ),
  //               ),
  //             ),
  //             SizedBox(height: 24.h),
  //
  //             /// 🔥 CONTINUE BUTTON
  //             Padding(
  //               padding: EdgeInsets.symmetric(horizontal: 18.w),
  //               child: GestureDetector(
  //                 onTap: () {
  //                   setState(() {
  //                     _showInput = true;
  //                   });
  //                 },
  //                 child: Container(
  //                   height: 50.h,
  //                   width: double.infinity,
  //                   decoration: BoxDecoration(
  //                     gradient: const LinearGradient(
  //                       colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
  //                     ),
  //                     borderRadius: BorderRadius.circular(12.r),
  //                   ),
  //                   child: Center(
  //                     child: Text(
  //                       "Continue",
  //                       style: AppTypography.bodyMedium.copyWith(
  //                         color: Colors.white,
  //                         fontSize: 16.sp,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //
  //             SizedBox(height: 20.h),
  //           ]
  //
  //           /// 🔥 STEP 2: INPUT STATE
  //           else ...[
  //             Expanded(
  //               child: SingleChildScrollView(
  //                 padding: EdgeInsets.symmetric(horizontal: 18.w),
  //                 child: Column(
  //                   children: [
  //                     _PhoneInputSection(
  //                       phoneController: _phoneController,
  //                       selectedCountryCode: _selectedCountryCode,
  //                       selectedCountry: _selectedCountry,
  //                       flagAsset: _selectedFlagAsset,
  //                       onCountryTap: _showCountrySelector,
  //                     ),
  //                     SizedBox(height: 20.h),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //
  //             /// 🔥 ORIGINAL BUTTON (UNCHANGED)
  //             _DeactivateButton(
  //               phoneController: _phoneController,
  //               countryCode: _selectedCountryCode,
  //             ),
  //
  //             SizedBox(height: 20.h),
  //           ],
  //         ],
  //       ),
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),

            SizedBox(height: 28.h),

            /// 🔥 ICON
            _ShieldIcon(),

            SizedBox(height: 16.h),

            /// 🔥 DESCRIPTION CENTERED
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: _DescriptionText(),
            ),

            SizedBox(height: 20.h),

            // /// 🔥 STEP 1: INFO STATE (PREMIUM)
            // if (!_showInput) ...[
            //   Padding(
            //     padding: EdgeInsets.symmetric(horizontal: 20.w),
            //     child: Column(
            //       children: [
            //         _infoItem("Your profile will be hidden"),
            //         SizedBox(height: 8.h),
            //         _infoItem("You can reactivate anytime"),
            //         SizedBox(height: 8.h),
            //         _infoItem("Your data will remain safe"),
            //
            //       ],
            //     ),
            //   ),
            //
            //   // SizedBox(height: 278.h),
            //   const Spacer(),
            //
            //   /// 🔥 PREMIUM BUTTON
            //   Padding(
            //     padding: EdgeInsets.symmetric(horizontal: 18.w),
            //     child: GestureDetector(
            //       onTap: () {
            //         setState(() {
            //           _showInput = true;
            //         });
            //       },
            //       child: Container(
            //         height: 54.h,
            //         width: double.infinity,
            //         decoration: BoxDecoration(
            //           gradient: const LinearGradient(
            //             colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            //           ),
            //           borderRadius: BorderRadius.circular(16.r),
            //           boxShadow: [
            //             BoxShadow(
            //               color: const Color(0xFFFF467E).withOpacity(0.4),
            //               blurRadius: 12,
            //               offset: const Offset(0, 4),
            //             ),
            //           ],
            //         ),
            //         child: Center(
            //           child: Text(
            //             "Continue",
            //             style: AppTypography.bodyMedium.copyWith(
            //               color: Colors.white,
            //               fontSize: 16.sp,
            //               fontWeight: FontWeight.w600,
            //               letterSpacing: 0.5,
            //             ),
            //           ),
            //         ),
            //       ),
            //     ),
            //   ),
            //
            //   SizedBox(height: 20.h),
            // ]
            //
            // /// 🔥 STEP 2: INPUT STATE
            // else ...[
            //   Expanded(
            //     child: SingleChildScrollView(
            //       padding: EdgeInsets.symmetric(horizontal: 18.w),
            //       child: Column(
            //         children: [
            //           _PhoneInputSection(
            //             phoneController: _phoneController,
            //             selectedCountryCode: _selectedCountryCode,
            //             selectedCountry: _selectedCountry,
            //             flagAsset: _selectedFlagAsset,
            //             onCountryTap: _showCountrySelector,
            //           ),
            //           SizedBox(height: 20.h),
            //         ],
            //       ),
            //     ),
            //   ),
            //
            //   _DeactivateButton(
            //     phoneController: _phoneController,
            //     countryCode: _selectedCountryCode,
            //   ),
            //
            //   SizedBox(height: 20.h),
            // ],
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  children: [
                    _PhoneInputSection(
                      phoneController: _phoneController,
                      selectedCountryCode: _selectedCountryCode,
                      selectedCountry: _selectedCountry,
                      flagAsset: _selectedFlagAsset,
                      onCountryTap: _showCountrySelector,
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),

            _DeactivateButton(
              phoneController: _phoneController,
              countryCode: _selectedCountryCode,
            ),

            SizedBox(height: 20.h),

          ],
        ),
      ),
    );
  }
  Widget _infoItem(String text) {
    return Row(
      children: [
        Container(
          width: 6.w,
          height: 6.w,
          decoration: const BoxDecoration(
            color: Color(0xFFFF6A88),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Deactivate my account',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/icons/social/deactivate_shield.png',
        width: 70.w,
        height: 70.w,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Text.rich(
        TextSpan(
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.5),
            height: 1.4,
          ),
          children: [
            // const TextSpan(
            //   text:
            //       "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. ",
            // ),
            const TextSpan(
              text:
              "Deactivating your account will temporarily disable your profile, posts, and activity. "
                  "You can reactivate anytime by logging back in. "
                  "Your data will remain सुरक्षित. ",
            ),
            WidgetSpan(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                ).createShader(bounds),
                child: Text(
                  'Learn more',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _PhoneInputSection extends StatelessWidget {
  const _PhoneInputSection({
    required this.phoneController,
    required this.selectedCountryCode,
    required this.selectedCountry,
    required this.flagAsset,
    required this.onCountryTap,
  });

  final TextEditingController phoneController;
  final String selectedCountryCode;
  final String selectedCountry;
  final String flagAsset;
  final VoidCallback onCountryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _CountrySelector(
            country: selectedCountry,
            countryCode: selectedCountryCode,
            flagAsset: flagAsset,
            onTap: onCountryTap,
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 12.75.w),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
          ),
          _PhoneNumberInput(
            controller: phoneController,
            countryCode: selectedCountryCode,
          ),
        ],
      ),
    );
  }
}

class _CountrySelector extends StatelessWidget {
  const _CountrySelector({
    required this.country,
    required this.countryCode,
    required this.flagAsset,
    required this.onTap,
  });

  final String country;
  final String countryCode;
  final String flagAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.75.w, vertical: 13.h),
        child: Row(
          children: [
            SvgPicture.asset(
              flagAsset,
              width: 25.w,
              height: 25.w,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(17.r),
                  ),
                );
              },
            ),
            SizedBox(width: 10.w),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
              ).createShader(bounds),
              child: Text(
                country,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18.w,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneNumberInput extends StatelessWidget {
  const _PhoneNumberInput({
    required this.controller,
    required this.countryCode,
  });

  final TextEditingController controller;
  final String countryCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.75.w, vertical: 13.h),
      child: Row(
        children: [
          Text(
            countryCode,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 2.5.w),
          Container(
            width: 1.w,
            height: 20.h,
            color: Colors.white.withOpacity(0.1),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.5),
              ),
              decoration: InputDecoration(
                hintText: 'phone number',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.5),
                ),
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeactivateButton extends StatefulWidget {
  const _DeactivateButton({
    required this.phoneController,
    required this.countryCode,
  });

  final TextEditingController phoneController;
  final String countryCode;

  @override
  State<_DeactivateButton> createState() => _DeactivateButtonState();
}

class _DeactivateButtonState extends State<_DeactivateButton> {
  bool _isLoading = false;

  // String _formatPhoneNoForApi() {
  //   final digitsOnly = widget.countryCode.replaceAll(RegExp(r'[^\d]'), '') +
  //       widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
  //   return digitsOnly;
  // }

  String _formatPhoneNoForApi() {
    return widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
  }

  // Future<void> _onDeactivatePressed(BuildContext context) async {
  //   final phoneDigits = widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
  //   if (phoneDigits.isEmpty) {
  //     AppSnackbar.showError('Please enter your phone number');
  //     return;
  //   }
  //
  //   if (_isLoading) return;
  //   setState(() => _isLoading = true);
  //
  //   try {
  //     final phoneNo = _formatPhoneNoForApi();
  //     final authDataSource = sl<AuthRemoteDataSource>();
  //     // final response = await authDataSource.sendOtpForDeactivate(phoneNo);
  //
  //     final response = await authDataSource.sendOtpForDeactivate(
  //       phoneNo,
  //       widget.countryCode,
  //     );
  //     if (context.mounted) {
  //       // final phoneNumber = '${widget.countryCode} ${widget.phoneController.text}';
  //       final phoneNumber = widget.phoneController.text;
  //       context.push(
  //         AppRoutes.socialDeactivateAccountOtp,
  //         // extra: <String, dynamic>{
  //         //   'phoneNumber': phoneNumber,
  //         //   'debugOtp': response.otp,
  //         // },
  //         extra: <String, dynamic>{
  //           'phoneNumber': phoneNumber,
  //           'countryCode': widget.countryCode,
  //           'debugOtp': response.otp,
  //         },
  //       );
  //     }
  //   } catch (e) {
  //     if (context.mounted) {
  //       AppSnackbar.showError(e.toString().replaceFirst('Exception: ', ''));
  //     }
  //   } finally {
  //     if (mounted) {
  //       setState(() => _isLoading = false);
  //     }
  //   }
  // }

  Future<void> _onDeactivatePressed(BuildContext context) async {
    final phoneDigits =
    widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');

    if (phoneDigits.isEmpty) {
      AppSnackbar.showError('Please enter your phone number');
      return;
    }

    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final phoneNo = _formatPhoneNoForApi();

      final authDataSource = sl<AuthRemoteDataSource>();

      final response = await authDataSource.sendOtpForDeactivate(
        phoneNo,
        widget.countryCode,
      );

      if (context.mounted) {
        final phoneNumber = widget.phoneController.text;

        /// ❌ REMOVE THIS
        // context.push(AppRoutes.socialDeactivateAccountOtp)

        /// ✅ OPEN BOTTOM SHEET
        await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black.withOpacity(0.7),
          builder: (_) {
            return SocialDeactivateOtpBottomSheet(
              phoneNumber: phoneNumber,
              countryCode: widget.countryCode,
              debugOtp: response.otp,
            );
          },
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        width: double.infinity,
        height: 51.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLoading ? null : () => _onDeactivatePressed(context),
            borderRadius: BorderRadius.circular(10.r),
            child: Center(
              child: _isLoading
                  ? SizedBox(
                width: 24.w,
                height: 24.w,
                child: const ThemedLoader(
                  useLightColor: true,
                  strokeWidth: 2,
                ),
              )
                  : Text(
                'Deactivate account',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

}

class SocialDeactivateOtpBottomSheet extends StatefulWidget {
  final String phoneNumber;
  final String countryCode;
  final String? debugOtp;

  const SocialDeactivateOtpBottomSheet({
    super.key,
    required this.phoneNumber,
    required this.countryCode,
    this.debugOtp,
  });

  @override
  State<SocialDeactivateOtpBottomSheet> createState() =>
      _SocialDeactivateOtpBottomSheetState();
}

class _SocialDeactivateOtpBottomSheetState
    extends State<SocialDeactivateOtpBottomSheet> {

  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _focusNodes =
  List.generate(4, (_) => FocusNode());

  bool _isVerifying = false;

  int _seconds = 30;

  Timer? _timer;

  String? _currentDebugOtp;

  @override
  void initState() {
    super.initState();

    _currentDebugOtp = widget.debugOtp;

    _startTimer();

    _fillOtp(_currentDebugOtp);
  }

  @override
  void dispose() {
    _timer?.cancel();

    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final node in _focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  void _fillOtp(String? otp) {
    if (otp == null || otp.length < 4) return;

    for (int i = 0; i < 4; i++) {
      _controllers[i].text = otp[i];
    }

    setState(() {});
  }

  void _startTimer() {
    _seconds = 30;

    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (_seconds == 0) {
          timer.cancel();
        } else {
          if (mounted) {
            setState(() {
              _seconds--;
            });
          }
        }
      },
    );
  }

  String get _otp =>
      _controllers.map((e) => e.text).join();

  String _formatPhoneNoForApi() {
    return widget.phoneNumber.replaceAll(
      RegExp(r'[^\d]'),
      '',
    );
  }

  Future<void> _verifyOtp() async {
    if (_otp.length != 4 || _isVerifying) return;

    setState(() => _isVerifying = true);

    try {
      final authDataSource = sl<AuthRemoteDataSource>();

      await authDataSource.verifyOTPForDeactivate(
        _formatPhoneNoForApi(),
        widget.countryCode,
        _otp,
      );

      if (mounted) {
        Navigator.pop(context);

        AppSnackbar.showSuccess(
          'OTP verified successfully',
        );

        context.push(
          AppRoutes.socialDeactivateAccountReason,
          extra: widget.phoneNumber,
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  Future<void> _resendOtp() async {
    if (_seconds != 0) return;

    try {
      final authDataSource = sl<AuthRemoteDataSource>();

      final response =
      await authDataSource.sendOtpForDeactivate(
        _formatPhoneNoForApi(),
        widget.countryCode,
      );

      _currentDebugOtp = response.otp;

      for (final controller in _controllers) {
        controller.clear();
      }

      _fillOtp(_currentDebugOtp);

      _startTimer();

      if (mounted) {
        AppSnackbar.showSuccess(
          'OTP sent again',
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    }
  }

  void _onChanged(String value, int index) {

    if (value.isNotEmpty) {
      if (index < 3) {
        _focusNodes[index + 1].requestFocus();
      }
    }

    if (_otp.length == 4) {
      _verifyOtp();
    }

    setState(() {});
  }

  // Widget _otpBox(int index) {
  //   return Container(
  //     width: 56.w,
  //     height: 56.h,
  //     decoration: BoxDecoration(
  //       color: const Color(0xFF2A2A2D),
  //       borderRadius: BorderRadius.circular(14.r),
  //       border: Border.all(
  //         color: _controllers[index].text.isNotEmpty
  //             ? const Color(0xFFFF4F7B)
  //             : Colors.transparent,
  //         width: 1.5.w,
  //       ),
  //     ),
  //     child: TextField(
  //       controller: _controllers[index],
  //       focusNode: _focusNodes[index],
  //       keyboardType: TextInputType.number,
  //       maxLength: 1,
  //       textAlign: TextAlign.center,
  //       style: AppTypography.bodyMedium.copyWith(
  //         color: Colors.white,
  //         fontSize: 22.sp,
  //         fontWeight: FontWeight.w700,
  //       ),
  //       // decoration: const InputDecoration(
  //       //   border: InputBorder.none,
  //       //   counterText: '',
  //       // ),
  //       decoration: InputDecoration(
  //         border: InputBorder.none,
  //         enabledBorder: InputBorder.none,
  //         focusedBorder: InputBorder.none,
  //         disabledBorder: InputBorder.none,
  //         errorBorder: InputBorder.none,
  //         focusedErrorBorder: InputBorder.none,
  //         // counterText: '',
  //         // isCollapsed: true,
  //       ),
  //       // cursorColor: const Color(0xFFFF4F7B),
  //       // selectionControls: null,
  //       onChanged: (value) =>
  //           _onChanged(value, index),
  //     ),
  //   );
  // }
  Widget _otpBox(int index) {
    final bool isFilled =
        _controllers[index].text.isNotEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 54.w,
      height: 54.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(10.r),

        /// ✅ FIGMA GRADIENT BORDER
        border: Border.all(
          width: 1.w,
          color: Colors.transparent,
        ),

        gradient: isFilled
            ? const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF3270),
            Color(0xFFFF9557),
          ],
        )
            : null,
      ),

      /// ✅ INNER DARK BOX
      child: Container(
        margin: EdgeInsets.all(1.w),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(8.r),
        ),

        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          maxLength: 1,
          textAlign: TextAlign.center,
          cursorColor: const Color(0xFFFF4F7B),
          enableInteractiveSelection: false,

          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),

          decoration: const InputDecoration(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            counterText: '',
            contentPadding: EdgeInsets.zero,
          ),

          onChanged: (value) =>
              _onChanged(value, index),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          16.w,
          18.h,
          16.w,
          20.h,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1B1D),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// HEADER
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [

                SizedBox(width: 38.w),

                Text(
                  'Verify your number',
                  style:
                  AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                GestureDetector(
                  onTap: () =>
                      Navigator.pop(context),
                  child: Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color:
                      const Color(0xFF3A3A3F),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 22.w,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 18.h),

            /// PHONE BOX
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 18.w,
                vertical: 18.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF29292D),
                borderRadius:
                BorderRadius.circular(18.r),
              ),
              child: Column(
                children: [
                  Text(
                    'Enter the 6-digit code we sent to',
                    style:
                    AppTypography.bodyMedium.copyWith(
                      color:
                      Colors.white.withOpacity(0.5),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  SizedBox(height: 6.h),

                  Text(
                    widget.phoneNumber,
                    style:
                    AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            // SizedBox(height: 14.h),

            /// DEBUG OTP
            // if (_currentDebugOtp != null)
            //   Container(
            //     width: double.infinity,
            //     padding: EdgeInsets.symmetric(
            //       horizontal: 14.w,
            //       vertical: 12.h,
            //     ),
            //     decoration: BoxDecoration(
            //       color: Colors.orange
            //           .withOpacity(0.15),
            //       borderRadius:
            //       BorderRadius.circular(14.r),
            //       border: Border.all(
            //         color: Colors.orange,
            //       ),
            //     ),
            //     child: Center(
            //       child: Text(
            //         'Debug OTP : $_currentDebugOtp',
            //         style:
            //         AppTypography.bodyMedium.copyWith(
            //           color: Colors.orange,
            //           fontSize: 15.sp,
            //           fontWeight: FontWeight.w700,
            //         ),
            //       ),
            //     ),
            //   ),

            SizedBox(height: 24.h),

            /// OTP BOXES
            Row(
              mainAxisAlignment:
              MainAxisAlignment.center,
              children: [

                _otpBox(0),

                SizedBox(width: 10.w),

                _otpBox(1),

                SizedBox(width: 12.w),

                Text(
                  '-',
                  style:
                  AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(width: 12.w),

                _otpBox(2),

                SizedBox(width: 10.w),

                _otpBox(3),
              ],
            ),

            SizedBox(height: 16.h),

            // GestureDetector(
            //   onTap: _resendOtp,
            //   child: Text(
            //     _seconds == 0
            //         ? 'Send a new code'
            //         : 'Send a new code ($_seconds)',
            //     style:
            //     AppTypography.bodyMedium.copyWith(
            //       color: const Color(0xFFFF4F7B),
            //       fontSize: 18.sp,
            //       fontWeight: FontWeight.w600,
            //     ),
            //   ),
            // ),
            GestureDetector(
              onTap: _resendOtp,
              child: ShaderMask(
                shaderCallback: (bounds) {
                  return const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFFF3270),
                      Color(0xFFFF9557),
                    ],
                  ).createShader(bounds);
                },
                child: Text(
                  _seconds == 0
                      ? 'Send a new code'
                      : 'Send a new code ($_seconds)',

                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            SizedBox(height: 30.h),

            GestureDetector(
              onTap: _otp.length == 4
                  ? _verifyOtp
                  : null,
              child: Container(
                width: double.infinity,
                height: 58.h,
                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(16.r),
                  gradient: LinearGradient(
                    colors: _otp.length == 4
                        ? const [
                      Color(0xFFFF2E74),
                      Color(0xFFFF9756),
                    ]
                        : [
                      const Color(0xFFFF2E74)
                          .withOpacity(0.5),
                      const Color(0xFFFF9756)
                          .withOpacity(0.5),
                    ],
                  ),
                ),
                child: Center(
                  child: _isVerifying
                      ? SizedBox(
                    width: 22.w,
                    height: 22.w,
                    child: const ThemedLoader(
                      useLightColor: true,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    'Verify',
                    style:
                    AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}