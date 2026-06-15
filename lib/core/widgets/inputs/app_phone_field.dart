import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bottom_sheets/country_selection_bottom_sheet.dart';

/// Phone number input field with country code selection
///
/// This is the standard phone input widget for the app.
/// Use this widget for all phone number input fields to maintain consistency.
/// The country code selector opens a bottom sheet when tapped, allowing users
/// to choose from available countries.
///
/// Example usage:
/// ```dart
/// AppPhoneField(
///   label: 'Phone Number',
///   hintText: 'Enter your phone number',
///   controller: _phoneController,
///   initialCountryCode: '+1',
///   onCountryCodeChanged: (code) {
///     print('Selected country code: $code');
///   },
/// )
/// ```
// class AppPhoneField extends StatefulWidget {
//   const AppPhoneField({
//     super.key,
//     this.label,
//     this.hintText,
//     this.controller,
//     this.onChanged,
//     this.onCountryCodeChanged,
//     this.initialCountryCode = '+1',
//     this.enabled = true,
//     this.height,
//     this.useLightTheme = false,
//   });
//
//   /// Label text displayed above the input field
//   final String? label;
//
//   /// Hint text displayed inside the input field when empty
//   final String? hintText;
//
//   /// Controller for the phone number text field
//   final TextEditingController? controller;
//
//   /// Callback when the phone number changes
//   final void Function(String)? onChanged;
//
//   /// Callback when the country code changes
//   final void Function(String)? onCountryCodeChanged;
//
//   /// Initial country code (defaults to +1)
//   final String initialCountryCode;
//
//   /// Whether the input field is enabled
//   final bool enabled;
//
//   /// Height of the input field container (optional)
//   final double? height;
//
//   /// Whether to use light theme for country selection bottom sheet
//   final bool useLightTheme;
//
//   @override
//   State<AppPhoneField> createState() => _AppPhoneFieldState();
// }
//
// class _AppPhoneFieldState extends State<AppPhoneField> {
//   late String _selectedCountryCode;
//   late String _selectedFlagAsset;
//
//   @override
//   void initState() {
//     super.initState();
//     _updateCountryCode(widget.initialCountryCode);
//     _initDefaultFromIp();
//   }
//
//   Future<void> _initDefaultFromIp() async {
//     try {
//       final ipCode = await CountrySelectionBottomSheet.getDefaultCountryCodeFromIp();
//       if (ipCode != null && mounted && ipCode != _selectedCountryCode) {
//         setState(() => _updateCountryCode(ipCode));
//         widget.onCountryCodeChanged?.call(ipCode);
//       }
//     } catch (_) {}
//   }
//
//   @override
//   void didUpdateWidget(AppPhoneField oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.initialCountryCode != widget.initialCountryCode) {
//       setState(() {
//         _updateCountryCode(widget.initialCountryCode);
//       });
//     }
//   }
//
//   void _updateCountryCode(String countryCode) {
//     _selectedCountryCode = countryCode;
//     final country = CountrySelectionBottomSheet.findCountryByCode(countryCode);
//     _selectedFlagAsset = country?.flagAsset ?? 'assets/icons/flag_us.svg';
//   }
//
//   Future<void> _showCountrySelector(BuildContext context) async {
//     final selectedCountry = await CountrySelectionBottomSheet.show(
//       context,
//       selectedCountryCode: _selectedCountryCode,
//       useLightTheme: widget.useLightTheme,
//     );
//
//     if (selectedCountry != null) {
//       setState(() {
//         _selectedCountryCode = selectedCountry.code;
//         _selectedFlagAsset = selectedCountry.flagAsset;
//       });
//       widget.onCountryCodeChanged?.call(selectedCountry.code);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     Widget phoneField = SizedBox(
//       height: widget.height ?? 46.h,
//       child: Row(
//         children: [
//           // Country code selector
//           GestureDetector(
//             onTap: widget.enabled ? () => _showCountrySelector(context) : null,
//             child: Container(
//               width: 75.w,
//               height: widget.height ?? 46.h,
//               decoration: BoxDecoration(
//                 border: Border.all(
//                   color: const Color(0xFFD9D9D9),
//                   width: 0.481.w,
//                 ),
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(9.r),
//               ),
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 4.w),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SvgPicture.asset(
//                       _selectedFlagAsset,
//                       width: 20.w,
//                       height: 14.h,
//                       fit: BoxFit.cover,
//                     ),
//                     SizedBox(width: 5.w),
//                     Icon(
//                       Icons.keyboard_arrow_down_outlined,
//                       size: 16.w,
//                       color: Colors.grey[700],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(width: 10.85.w),
//           // Phone number input
//           Expanded(
//             child: Container(
//               height: widget.height ?? 46.h,
//               decoration: BoxDecoration(color: Colors.white),
//               child: TextField(
//                 controller: widget.controller,
//                 keyboardType: TextInputType.phone,
//                 enabled: widget.enabled,
//                 maxLength: 10,
//                 onChanged: widget.onChanged,
//                 decoration: InputDecoration(
//                   counterText: "",
//                   hintText: widget.hintText ?? 'Enter phone number',
//                   hintStyle: GoogleFonts.poppins(
//                     fontSize: 12.sp,
//                     fontWeight: FontWeight.w400,
//                     color: const Color(0xFFCCCCCC),
//                   ),
//                   prefixIcon: Padding(
//                     padding: EdgeInsets.only(left: 12.w, right: 8.w),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           _selectedCountryCode,
//                           style: GoogleFonts.poppins(
//                             fontSize: 13.457.sp,
//                             fontWeight: FontWeight.w400,
//                             color: const Color(0xFF666666),
//                           ),
//                         ),
//                         SizedBox(width: 8.w),
//                         Container(
//                           width: 1.w,
//                           height: 20.h,
//                           color: const Color(0xFFD9D9D9),
//                         ),
//                       ],
//                     ),
//                   ),
//                   prefixIconConstraints: const BoxConstraints(
//                     minWidth: 0,
//                     minHeight: 0,
//                   ),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: 12.w,
//                     vertical: 12.h,
//                   ),
//                 ),
//                 style: GoogleFonts.poppins(
//                   fontSize: 13.457.sp,
//                   fontWeight: FontWeight.w400,
//                   color: widget.enabled ? Colors.black : Colors.grey[600],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//
//     // If label is provided, wrap in Column with label
//     if (widget.label != null) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             widget.label!,
//             style: GoogleFonts.poppins(
//               fontSize: 12.sp,
//               fontWeight: FontWeight.w400,
//               color: const Color(0xFF424242),
//             ),
//           ),
//           SizedBox(height: 8.h),
//           phoneField,
//         ],
//       );
//     }
//
//     return phoneField;
//   }
// }

class AppPhoneField extends StatefulWidget {
  const AppPhoneField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.onCountryCodeChanged,
    this.initialCountryCode = '+1',
    this.enabled = true,
    this.height,
    this.useLightTheme = false,

    // ✅ NEW (SAFE)
    this.errorText,
  });

  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final void Function(String)? onChanged;
  final void Function(String)? onCountryCodeChanged;
  final String initialCountryCode;
  final bool enabled;
  final double? height;
  final bool useLightTheme;

  // ✅ NEW
  final String? errorText;

  @override
  State<AppPhoneField> createState() => _AppPhoneFieldState();
}

class _AppPhoneFieldState extends State<AppPhoneField> {
  late String _selectedCountryCode;
  late String _selectedFlagAsset;

  @override
  void initState() {
    super.initState();
    _updateCountryCode(widget.initialCountryCode);
    _initDefaultFromIp();
  }

  Future<void> _initDefaultFromIp() async {
    try {
      final ipCode = await CountrySelectionBottomSheet.getDefaultCountryCodeFromIp();
      if (ipCode != null && mounted && ipCode != _selectedCountryCode) {
        setState(() => _updateCountryCode(ipCode));
        widget.onCountryCodeChanged?.call(ipCode);
      }
    } catch (_) {}
  }

  @override
  void didUpdateWidget(AppPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCountryCode != widget.initialCountryCode) {
      setState(() {
        _updateCountryCode(widget.initialCountryCode);
      });
    }
  }

  void _updateCountryCode(String countryCode) {
    _selectedCountryCode = countryCode;
    final country = CountrySelectionBottomSheet.findCountryByCode(countryCode);
    _selectedFlagAsset = country?.flagAsset ?? 'assets/icons/flag_us.svg';
  }

  Future<void> _showCountrySelector(BuildContext context) async {
    final selectedCountry = await CountrySelectionBottomSheet.show(
      context,
      selectedCountryCode: _selectedCountryCode,
      useLightTheme: widget.useLightTheme,
    );

    if (selectedCountry != null) {
      setState(() {
        _selectedCountryCode = selectedCountry.code;
        _selectedFlagAsset = selectedCountry.flagAsset;
      });
      widget.onCountryCodeChanged?.call(selectedCountry.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasError =
        widget.errorText != null && widget.errorText!.isNotEmpty;

    Widget phoneField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: widget.height ?? 46.h,
          child: Row(
            children: [
              // Country selector
              GestureDetector(
                onTap:
                widget.enabled ? () => _showCountrySelector(context) : null,
                child: Container(
                  width: 75.w,
                  height: widget.height ?? 46.h,

                  decoration: BoxDecoration(
                    color: const Color(0xFF0F0F10),
                    border: Border.all(
                      color: hasError
                          ? Colors.red
                          : const Color(0xFF2B2B2B),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      bottomLeft: Radius.circular(16.r),
                    ),
                  ),

                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          _selectedFlagAsset,
                          width: 20.w,
                          height: 14.h,
                          fit: BoxFit.cover,
                        ),
                        SizedBox(width: 5.w),
                        Icon(
                          Icons.keyboard_arrow_down_outlined,
                          size: 16.w,
                          // color: Colors.grey[700],
                          color: Colors.white70,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.85.w),

              // Input
              // Expanded(
              //   child: Container(
              //     height: widget.height ?? 46.h,
              //     decoration: BoxDecoration(
              //       border: Border.all(
              //         color: hasError
              //             ? Colors.red
              //             : const Color(0xFFD9D9D9),
              //         width: 0.5.w,
              //       ),
              //       borderRadius: BorderRadius.circular(9.r),
              //       color: Colors.white,
              //     ),
              //     child: TextField(
              //       controller: widget.controller,
              //       keyboardType: TextInputType.phone,
              //       enabled: widget.enabled,
              //       maxLength: 10,
              //       onChanged: widget.onChanged,
              //       decoration: InputDecoration(
              //
              //         counterText: "",
              //         hintText: widget.hintText ?? 'Enter phone number',
              //         border: InputBorder.none,
              //         contentPadding: EdgeInsets.symmetric(
              //           horizontal: 12.w,
              //           vertical: 12.h,
              //         ),
              //
              //         prefixIcon: Padding(
              //           padding: EdgeInsets.only(left: 12.w, right: 8.w),
              //           child: Row(
              //             mainAxisSize: MainAxisSize.min,
              //             children: [
              //               Text(
              //                 _selectedCountryCode,
              //                 style: GoogleFonts.poppins(
              //                   fontSize: 13.457.sp,
              //                   color: const Color(0xFF666666),
              //                 ),
              //               ),
              //               SizedBox(width: 8.w),
              //               Container(
              //                 width: 1.w,
              //                 height: 20.h,
              //                 color: const Color(0xFFD9D9D9),
              //               ),
              //             ],
              //           ),
              //         ),
              //         prefixIconConstraints:
              //         const BoxConstraints(minWidth: 0, minHeight: 0),
              //       ),
              //     ),
              //   ),
              // ),
              Expanded(
                child: Container(
                  height: widget.height ?? 46.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F0F10),
                    border: Border.all(
                      color: hasError
                          ? Colors.red
                          : const Color(0xFF2B2B2B),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(16.r),
                      bottomRight: Radius.circular(16.r),
                    ),
                  ),
                  child: TextField(
                    controller: widget.controller,
                    keyboardType: TextInputType.phone,
                    enabled: widget.enabled,
                    maxLength: 10,
                    onChanged: widget.onChanged,

                    // ✅ IMPORTANT FIX (TEXT COLOR)
                    style: GoogleFonts.poppins(
                      fontSize: 13.457.sp,
                      fontWeight: FontWeight.w400,
                      // color: widget.enabled ? Colors.black : Colors.grey[600],
                      color: widget.enabled
                          ? Colors.white
                          : Colors.white54,
                    ),

                    decoration: InputDecoration(
                      counterText: "",
                      hintText: widget.hintText ?? 'Enter phone number',

                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13.457.sp,
                        fontWeight: FontWeight.w400,
                        // color: const Color(0xFFCCCCCC),
                        color: const Color(0xFF7A7A7A),
                      ),
                      // ✅ YE ADD KARNA HAI
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,

                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),

                      prefixIcon: Padding(
                        padding: EdgeInsets.only(left: 12.w, right: 8.w),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedCountryCode,
                              style: GoogleFonts.poppins(
                                fontSize: 13.457.sp,
                                fontWeight: FontWeight.w400,
                                // color: const Color(0xFF666666),
                                color: const Color(0xFF666666),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Container(
                              width: 1.w,
                              height: 20.h,
                              color: const Color(0xFFD9D9D9),
                            ),
                          ],
                        ),
                      ),

                      prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ✅ ERROR TEXT (GLOBAL)
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: 6.h, left: 4.w),
            child: Text(
              widget.errorText!,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: Colors.red,
              ),
            ),
          ),
      ],
    );

    if (widget.label != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label!,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: const Color(0xFFFFFFFF),

              // color: const Color(0xFF424242),
            ),
          ),
          SizedBox(height: 8.h),
          phoneField,
        ],
      );
    }

    return phoneField;
  }
}