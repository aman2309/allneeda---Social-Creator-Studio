import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/containers/grouped_list_box.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import '../widgets/common/settings_header.dart';

/// Account settings page for social messaging
class SocialAccountSettingsPage extends StatelessWidget {
  const SocialAccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SettingsHeader(title: 'Account', circleBackground: true),
              SizedBox(height: 12.h),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: GroupedListBox(
                    children: [
                      _SettingsItem(
                        iconAsset:
                            'assets/icons/social/chat_account_security.svg',
                        label: 'Security notifications',
                        onTap: () =>
                            context.push(AppRoutes.socialSecurityNotifications),
                      ),
                      _SettingsItem(
                        iconAsset: 'assets/icons/social/chat_account_email.svg',
                        label: 'Email address',
                        onTap: () => context.push(AppRoutes.socialEmailAddress),
                      ),
                      _SettingsItem(
                        iconAsset: 'assets/icons/social/chat_account_phone.svg',
                        label: 'Change phone number',
                        onTap: () =>
                            context.push(AppRoutes.socialChangePhoneNumber),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.64.w, vertical: 13.h),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 18.w),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
            ),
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
