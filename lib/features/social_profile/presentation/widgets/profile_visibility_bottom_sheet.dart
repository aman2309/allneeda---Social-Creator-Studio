import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Visibility option for profile field privacy
enum ProfileFieldVisibility { everyone, friends, onlyYou }

/// Convert to API policy string: Everyone, Friends, Only Me
String profileVisibilityToPolicy(ProfileFieldVisibility v) {
  switch (v) {
    case ProfileFieldVisibility.everyone:
      return 'Everyone';
    case ProfileFieldVisibility.friends:
      return 'Friends';
    case ProfileFieldVisibility.onlyYou:
      return 'Only Me';
  }
}

/// Parse API policy string to ProfileFieldVisibility
ProfileFieldVisibility policyToProfileVisibility(String? policy) {
  switch (policy) {
    case 'Everyone':
      return ProfileFieldVisibility.everyone;
    case 'Friends':
      return ProfileFieldVisibility.friends;
    case 'Only Me':
      return ProfileFieldVisibility.onlyYou;
    default:
      return ProfileFieldVisibility.everyone;
  }
}

/// Bottom sheet for setting who can view a specific profile field.
/// Matches Figma: https://www.figma.com/design/lvmX90hsofTniIFNR8sBfg/Social-Media-With-Changes?node-id=1408-54319
class ProfileVisibilityBottomSheet extends StatelessWidget {
  const ProfileVisibilityBottomSheet({
    super.key,
    required this.fieldLabel,
    this.initialVisibility = ProfileFieldVisibility.everyone,
    this.onVisibilityChanged,
  });

  final String fieldLabel;
  final ProfileFieldVisibility initialVisibility;
  final ValueChanged<ProfileFieldVisibility>? onVisibilityChanged;

  static Future<ProfileFieldVisibility?> show(
    BuildContext context, {
    required String fieldLabel,
    ProfileFieldVisibility initialVisibility = ProfileFieldVisibility.everyone,
  }) {
    return showModalBottomSheet<ProfileFieldVisibility>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ProfileVisibilityBottomSheet(
        fieldLabel: fieldLabel,
        initialVisibility: initialVisibility,
        onVisibilityChanged: (v) => Navigator.of(ctx).pop(v),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 6.5.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF9B9B9B),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 24.h),
            Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'Privacy settings',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
                Positioned(
                  right: 16.w,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.close, size: 20.w, color: Colors.white),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select who can see your post',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _VisibilityOption(
                      icon: Icons.public,
                      label: 'Everyone',
                      subtitle: null,
                      isSelected:
                          initialVisibility == ProfileFieldVisibility.everyone,
                      onTap: () => _select(ProfileFieldVisibility.everyone),
                    ),
                    SizedBox(height: 14.h),
                    _VisibilityOption(
                      icon: Icons.group,
                      label: 'Friends',
                      subtitle: 'Followers you follow back',
                      isSelected:
                          initialVisibility == ProfileFieldVisibility.friends,
                      onTap: () => _select(ProfileFieldVisibility.friends),
                    ),
                    SizedBox(height: 14.h),
                    _VisibilityOption(
                      icon: Icons.lock,
                      label: 'Only you',
                      subtitle: null,
                      isSelected:
                          initialVisibility == ProfileFieldVisibility.onlyYou,
                      onTap: () => _select(ProfileFieldVisibility.onlyYou),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  void _select(ProfileFieldVisibility visibility) {
    onVisibilityChanged?.call(visibility);
  }
}

class _VisibilityOption extends StatelessWidget {
  const _VisibilityOption({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppColors.dashboardPink.withValues(alpha: 0.18),
                    AppColors.dashboardOrange.withValues(alpha: 0.18),
                  ],
                )
              : null,
          border: isSelected
              ? Border.all(color: AppColors.dashboardPink, width: 1.w)
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20.w, color: Colors.white),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle!,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        color: Colors.white.withValues(alpha: 0.7),
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _RadioIndicator(selected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18.w,
      height: 18.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? null : Colors.transparent,
        border: Border.all(
          color: selected
              ? AppColors.dashboardPink
              : Colors.white.withValues(alpha: 0.5),
          width: 2.w,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.dashboardPink,
                ),
              ),
            )
          : null,
    );
  }
}
