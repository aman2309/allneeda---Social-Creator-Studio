import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

/// Custom text field widget with consistent app styling
///
/// This is the standard input field widget for the app.
/// Use this widget for all text input fields across the app to maintain consistency.
///
/// Example usage:
/// ```dart
/// AppTextField(
///   label: 'First Name',
///   hintText: 'Enter your first name',
///   controller: _firstNameController,
///   prefixIcon: Icons.person_outline,
/// )
/// ```
// class AppTextField extends StatelessWidget {
//   const AppTextField({
//     super.key,
//     this.label,
//     this.hintText,
//     this.controller,
//     this.obscureText = false,
//     this.keyboardType,
//     this.validator,
//     this.onChanged,
//     this.prefixIcon,
//     this.suffixIcon,
//     this.prefix,
//     this.enabled = true,
//     this.maxLines = 1,
//     this.readOnly = false,
//     this.onTap,
//     this.borderColor,
//     this.focusedBorderColor,
//     this.fillColor,
//     this.height,
//     this.textColor,
//     this.focusNode,
//     this.borderRadius,
//     this.showBorder = true,
//   });
//
//   /// Label text displayed above the input field
//   final String? label;
//
//   /// Hint text displayed inside the input field when empty
//   final String? hintText;
//
//   /// Controller for the text field
//   final TextEditingController? controller;
//
//   /// Whether to obscure the text (for passwords)
//   final bool obscureText;
//
//   /// Keyboard type for the input
//   final TextInputType? keyboardType;
//
//   /// Validator function for form validation
//   final String? Function(String?)? validator;
//
//   /// Callback when the text changes
//   final void Function(String)? onChanged;
//
//   /// Icon to display at the start of the input field
//   final IconData? prefixIcon;
//
//   /// Widget to display at the end of the input field
//   final Widget? suffixIcon;
//
//   /// Custom prefix widget (overrides prefixIcon if provided)
//   final Widget? prefix;
//
//   /// Whether the input field is enabled
//   final bool enabled;
//
//   /// Maximum number of lines
//   final int maxLines;
//
//   /// Whether the input field is read-only
//   final bool readOnly;
//
//   /// Callback when the input field is tapped
//   final VoidCallback? onTap;
//
//   /// Border color (defaults to #D9D9D9)
//   final Color? borderColor;
//
//   /// Focused border color (defaults to #D9D9D9)
//   final Color? focusedBorderColor;
//
//   /// Fill color (defaults to white)
//   final Color? fillColor;
//
//   /// Height of the input field container (optional)
//   final double? height;
//
//   /// Color of the entered text (defaults to black when enabled)
//   final Color? textColor;
//
//   /// Focus node for controlling focus programmatically.
//   final FocusNode? focusNode;
//
//   /// Border radius (defaults to 10.r)
//   final BorderRadius? borderRadius;
//
//   /// Whether to show the border (defaults to true)
//   final bool showBorder;
//
//   @override
//   Widget build(BuildContext context) {
//     final effectiveFillColor = fillColor ?? Colors.white;
//
//     final borderClr = borderColor ?? const Color(0xFFD9D9D9);
//     final focusedClr = focusedBorderColor ?? AppColors.brandRed;
//     final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(10.r);
//     final InputBorder noBorder = InputBorder.none;
//     final OutlineInputBorder baseBorder = OutlineInputBorder(
//       borderRadius: effectiveBorderRadius,
//       borderSide: BorderSide(
//         color: enabled ? borderClr : borderClr.withOpacity(0.5),
//         width: 1.w,
//       ),
//     );
//
//     final Widget inputField = Material(
//       color: Colors.transparent,
//       child: SizedBox(
//         height: height ?? 48.h,
//         child: TextField(
//           controller: controller,
//           obscureText: obscureText,
//           keyboardType: keyboardType,
//           onChanged: onChanged,
//           enabled: enabled,
//           maxLines: maxLines,
//           readOnly: readOnly,
//           onTap: onTap,
//           focusNode: focusNode,
//           decoration: InputDecoration(
//             fillColor: effectiveFillColor,
//             filled: true,
//             hintText: hintText,
//             hintStyle: GoogleFonts.poppins(
//               fontSize: 13.457.sp,
//               fontWeight: FontWeight.w400,
//               color: Colors.grey[600],
//             ),
//             prefixIcon:
//                 prefix ??
//                 (prefixIcon != null
//                     ? Icon(prefixIcon, size: 18.w, color: Colors.grey[600])
//                     : null),
//             suffixIcon: suffixIcon,
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 12.w,
//               vertical: 14.h,
//             ),
//             border: showBorder ? baseBorder : noBorder,
//             enabledBorder: showBorder ? baseBorder : noBorder,
//             disabledBorder: showBorder ? baseBorder : noBorder,
//             errorBorder: showBorder ? baseBorder : noBorder,
//             focusedBorder: showBorder
//                 ? OutlineInputBorder(
//                     borderRadius: effectiveBorderRadius,
//                     borderSide: BorderSide(color: focusedClr, width: 1.2.w),
//                   )
//                 : noBorder,
//             focusedErrorBorder: showBorder
//                 ? OutlineInputBorder(
//                     borderRadius: effectiveBorderRadius,
//                     borderSide: BorderSide(color: focusedClr, width: 1.2.w),
//                   )
//                 : noBorder,
//           ),
//           style: GoogleFonts.poppins(
//             fontSize: 13.457.sp,
//             fontWeight: FontWeight.w400,
//             color: enabled ? (textColor ?? Colors.black) : Colors.grey[600],
//           ),
//         ),
//       ),
//     );
//
//     // If label is provided, wrap in Column with label
//     if (label != null) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label!,
//             style: GoogleFonts.poppins(
//               fontSize: 12.sp,
//               fontWeight: FontWeight.w400,
//               color: const Color(0xFF686868),
//             ),
//           ),
//           SizedBox(height: 8.h),
//           inputField,
//         ],
//       );
//     }
//
//     return inputField;
//   }
// }
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.enabled = true,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.borderColor,
    this.focusedBorderColor,
    this.fillColor,
    this.height,
    this.textColor,
    this.focusNode,
    this.borderRadius,
    this.showBorder = true,

    // ✅ NEW (SAFE ADDITION)
    this.errorText,
    this.maxLength,
  });

  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final Widget? prefix;
  final bool enabled;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? fillColor;
  final double? height;
  final Color? textColor;
  final FocusNode? focusNode;
  final BorderRadius? borderRadius;
  final bool showBorder;

  // ✅ NEW
  final String? errorText;

  /// When set, enforces length and hides the default Material counter (use a custom counter in the parent if needed).
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final effectiveFillColor = fillColor ?? Colors.white;

    final borderClr = borderColor ?? const Color(0xFFD9D9D9);
    // final focusedClr = focusedBorderColor ?? AppColors.brandRed;
    final focusedClr = focusedBorderColor ?? borderClr;
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(10.r);

    final bool hasError = errorText != null && errorText!.isNotEmpty;

    final OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: effectiveBorderRadius,
      borderSide: BorderSide(
        color: hasError
            ? Colors.red
            : (enabled ? borderClr : borderClr.withOpacity(0.5)),
        width: 1.w,
      ),
    );

    final OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: effectiveBorderRadius,
      borderSide: BorderSide(
        color: hasError ? Colors.red : focusedClr,
        width: 1.2.w,
      ),
    );

    final Widget inputField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height ?? 48.h,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            enabled: enabled,
            maxLines: maxLines,
            maxLength: maxLength,
            readOnly: readOnly,
            onTap: onTap,
            focusNode: focusNode,
            decoration: InputDecoration(
              fillColor: effectiveFillColor,
              filled: true,
              hintText: hintText,
              errorText: null, // ❌ disable default
              counterText: maxLength != null ? '' : null,

              hintStyle: GoogleFonts.poppins(
                fontSize: 13.457.sp,
                fontWeight: FontWeight.w400,
                color: Colors.grey[600],
              ),
              prefixIcon:
              prefix ??
                  (prefixIcon != null
                      ? Icon(prefixIcon, size: 18.w, color: Colors.grey[600])
                      : null),
              suffixIcon: suffixIcon,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 14.h,
              ),
              // border: showBorder ? baseBorder : InputBorder.none,
              // enabledBorder:  InputBorder.none,
              // focusedBorder:  InputBorder.none,
              border: showBorder ? baseBorder : InputBorder.none,
              enabledBorder: showBorder ? baseBorder : InputBorder.none,
              focusedBorder: showBorder ? baseBorder : InputBorder.none,
              disabledBorder: showBorder ? baseBorder : InputBorder.none,
            ),
            style: GoogleFonts.poppins(
              fontSize: 13.457.sp,
              fontWeight: FontWeight.w400,
              color: enabled ? (textColor ?? Colors.black) : Colors.grey[600],
            ),
          ),
        ),

        // ✅ CUSTOM ERROR (GLOBAL)
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: 6.h, left: 4.w),
            child: Text(
              errorText!,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: Colors.red,
              ),
            ),
          ),
      ],
    );

    if (label != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label!,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF686868),
            ),
          ),
          SizedBox(height: 8.h),
          inputField,
        ],
      );
    }

    return inputField;
  }
}