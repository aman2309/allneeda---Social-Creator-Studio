import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Shield image + centered gradient-link description text, shared by the
/// email address and security notifications pages.
class ShieldDescriptionBlock extends StatelessWidget {
  const ShieldDescriptionBlock({
    super.key,
    required this.imageAsset,
    required this.description,
    this.linkText = 'Learn more',
    this.onLinkTap,
  });

  final String imageAsset;
  final String description;
  final String linkText;
  final VoidCallback? onLinkTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Image.asset(
            imageAsset,
            width: 70.w,
            height: 70.w,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.5.w),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTypography.bodySmall.copyWith(
                fontSize: 13.sp,
                color: Colors.white.withValues(alpha: 0.5),
                height: 1.4,
              ),
              children: [
                TextSpan(text: '$description '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: GestureDetector(
                    onTap: onLinkTap,
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      ).createShader(bounds),
                      child: Text(
                        linkText,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
