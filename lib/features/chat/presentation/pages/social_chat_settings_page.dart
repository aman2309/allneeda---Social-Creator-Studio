import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';

/// Chat settings page for social messaging
class SocialChatSettingsPage extends StatelessWidget {
  const SocialChatSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 12.h),
            _SearchSection(),
            SizedBox(height: 12.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    _ProfileCard(),
                    SizedBox(height: 20.h),
                    _SettingsList(),
                  ],
                ),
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
            'Settings',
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

class _SearchSection extends StatefulWidget {
  const _SearchSection();

  @override
  State<_SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends State<_SearchSection> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(100.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: AppTextField(
          controller: _searchController,
          hintText: 'Search name or number',
          prefixIcon: Icons.search,
          readOnly: true,
          fillColor: Colors.transparent,
          borderColor: Colors.transparent,
          focusedBorderColor: Colors.transparent,
          textColor: Colors.white,
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.all(19.w),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(100.r),
            child: Image.asset(
              'assets/images/profile/profile_abhishek_raj.webp',
              width: 62.w,
              height: 62.w,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'John Smith',
                  style: AppTypography.h3.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Busy',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: const Color(0xFF969696),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              context.push(AppRoutes.socialChatProfileEdit);
            },
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Icon(Icons.edit_outlined, color: Colors.white, size: 20.w),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _SettingsItem(
            iconAsset: 'assets/icons/social/chat_settings_account.svg',
            label: 'Account',
            onTap: () {
              context.push(AppRoutes.socialAccountSettings);
            },
          ),
          _Divider(),
          _SettingsItem(
            iconAsset: 'assets/icons/social/chat_settings_privacy.svg',
            label: 'Privacy',
            onTap: () {
              // context.push(AppRoutes.socialChatPrivacySettings);
            },
          ),
          _Divider(),
          _SettingsItem(
            iconAsset: 'assets/icons/social/chat_settings_chats.svg',
            label: 'Chats',
            onTap: () {
              // context.push(AppRoutes.socialArchiveChatSettings);
            },
          ),
          _Divider(),
          _SettingsItem(
            iconAsset: 'assets/icons/social/chat_settings_notifications.svg',
            label: 'Notifications',
            onTap: () {
              context.push(AppRoutes.socialChatNotificationSettings);
            },
          ),
          _Divider(),
          _SettingsItem(
            iconAsset: 'assets/icons/social/chat_settings_help.svg',
            label: 'Help and feedback',
            onTap: () {
              context.push(AppRoutes.helpSupport);
            },
          ),
          _Divider(),
          _SettingsItem(
            iconAsset: 'assets/icons/social/chat_settings_invite.svg',
            label: 'Invite a friend',
            onTap: () {
              // context.push(AppRoutes.socialInviteRefer);
            },
          ),
        ],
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

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.h,
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1)),
    );
  }
}
