import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Social login button widget
class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    super.key,
    required this.iconPath,
    required this.onPressed,
  });

  final String iconPath;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 72.w,
        height: 48.h,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE3E3E3), width: 1.w),
          borderRadius: BorderRadius.circular(25.r),
        ),
        child: Center(child: _buildIcon(iconPath)),
      ),
    );
  }

  Widget _buildIcon(String iconPath) {
    // Check if it's SVG or PNG/JPG
    if (iconPath.endsWith('.svg')) {
      // Load SVG file
      return SvgPicture.asset(
        iconPath,
        width: 28.w,
        height: 28.h,
        fit: BoxFit.contain,
        placeholderBuilder: (context) => _getFallbackIcon(iconPath),
      );
    } else {
      // Load PNG/JPG file
      return Image.asset(
        iconPath,
        width: 28.w,
        height: 28.h,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _getFallbackIcon(iconPath);
        },
      );
    }
  }

  Widget _getFallbackIcon(String iconPath) {
    final iconName = iconPath.split('/').last.split('.').first;
    IconData iconData;
    Color iconColor;
    switch (iconName) {
      case 'google_icon':
        iconData = Icons.g_mobiledata;
        iconColor = const Color(0xFF4285F4); // Google blue
        break;
      case 'facebook_icon':
        iconData = Icons.facebook;
        iconColor = const Color(0xFF1877F2); // Facebook blue
        break;
      case 'apple_icon':
        iconData = Icons.apple;
        iconColor = Colors.black87;
        break;
      case 'twitter_icon':
        iconData = Icons.alternate_email;
        iconColor = Colors.black87;
        break;
      default:
        iconData = Icons.account_circle;
        iconColor = Colors.grey[600]!;
    }
    return Icon(iconData, size: 28.w, color: iconColor);
  }
}
