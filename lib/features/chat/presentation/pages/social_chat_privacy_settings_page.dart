import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Privacy settings page for social chat
class SocialChatPrivacySettingsPage extends StatelessWidget {
  const SocialChatPrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 20.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: _PrivacySettingsList(),
              ),
            ),
          ],
        ),
      ),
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
                color: const Color(0xFF111111),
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
            'Privacy',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _PrivacySettingsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _PrivacySettingsItem(
            label: 'Last seen & online',
            value: 'Nobody',
            onTap: () {
              context.push(AppRoutes.socialChatLastSeenOnlineSettings);
            },
          ),
          _Divider(),
          _PrivacySettingsItem(
            label: 'Profile photo',
            value: 'Nobody',
            onTap: () {
              context.push(AppRoutes.socialProfilePhotoPrivacy);
            },
          ),
          _Divider(),
          _PrivacySettingsItem(
            label: 'Groups',
            value: 'Everyone',
            onTap: () {
              context.push(AppRoutes.socialChatGroupPrivacySettings);
            },
          ),
          _Divider(),
          _PrivacySettingsItem(
            label: 'Blocked contacts',
            onTap: () {
              context.push(AppRoutes.socialChatBlockedContacts);
            },
          ),
          _Divider(),
          _PrivacySettingsItem(
            label: 'App lock',
            onTap: () {
              context.push(AppRoutes.socialAppLockSettings);
            },
          ),
          _Divider(),
          _PrivacySettingsItem(
            label: 'Chat lock',
            onTap: () {
              context.push(AppRoutes.socialChatLock);
            },
          ),
        ],
      ),
    );
  }
}

class _PrivacySettingsItem extends StatelessWidget {
  const _PrivacySettingsItem({
    required this.label,
    this.value,
    required this.onTap,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.64.w, vertical: 13.h),
        child: Row(
          children: [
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
            if (value != null) ...[
              Text(
                value!,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
              SizedBox(width: 8.w),
            ],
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

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.h,
      margin: EdgeInsets.symmetric(horizontal: 12.64.w),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
    );
  }
}
