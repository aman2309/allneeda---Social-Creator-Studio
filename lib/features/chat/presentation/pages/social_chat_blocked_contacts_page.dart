import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'social_contact_info_page.dart';

class SocialChatBlockedContactsPage extends StatelessWidget {
  const SocialChatBlockedContactsPage({super.key});

  void _showUnblockBottomSheet(BuildContext context, String contactName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _UnblockBottomSheet(contactName: contactName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blockedContacts = _mockBlockedContacts;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _HeaderSection(),
            SizedBox(height: 12.h),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemCount: blockedContacts.length,
                separatorBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(left: 80.w),
                  child: Container(
                    height: 1.h,
                    color: const Color(0xFFCF2027).withOpacity(0.6),
                  ),
                ),
                itemBuilder: (context, index) {
                  final contact = blockedContacts[index];
                  return _BlockedContactItem(
                    avatarAsset: contact.avatarAsset,
                    name: contact.name,
                    subtitle: contact.subtitle,
                    onUnblock: () {
                      _showUnblockBottomSheet(context, contact.name);
                    },
                    onProfileTap: () {
                      context.push(
                        AppRoutes.socialContactInfo,
                        extra: SocialContactInfoArgs(
                          contactName: contact.name,
                          avatarAsset: contact.avatarAsset,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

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
            'Blocked contacts',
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

class _BlockedContactItem extends StatelessWidget {
  const _BlockedContactItem({
    required this.avatarAsset,
    required this.name,
    required this.subtitle,
    required this.onUnblock,
    required this.onProfileTap,
  });

  final String avatarAsset;
  final String name;
  final String subtitle;
  final VoidCallback onUnblock;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: onProfileTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100.r),
              child: Image.asset(
                avatarAsset,
                width: 60.w,
                height: 60.w,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: GestureDetector(
              onTap: onProfileTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.sp,
                      color: const Color(0xFF6A6C6B),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            width: 100.w,
            height: 40.h,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFCF2027),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: onUnblock,
              child: Text(
                'Unblock',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockedContact {
  const _BlockedContact({
    required this.avatarAsset,
    required this.name,
    required this.subtitle,
  });

  final String avatarAsset;
  final String name;
  final String subtitle;
}

class _UnblockBottomSheet extends StatelessWidget {
  const _UnblockBottomSheet({required this.contactName});

  final String contactName;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(23.r),
          topRight: Radius.circular(23.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 19.w,
            right: 19.w,
            top: 35.h,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title
                  Expanded(
                    child: Text(
                      'Unblock "$contactName" ?',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 32.3.w,
                      height: 32.3.w,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/contact_cross.svg',
                          width: 17.w,
                          height: 17.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 34.h),
              // First paragraph
              Text(
                'The last 5 messages from this group will be forwarded to moneychat. no one in this group will be notified',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.5),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 37.h),
              // Second paragraph
              Text(
                'If you report and exit , your chat with this group will be deleted from this device only.',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.5),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 48.h),
              // Action button row
              Row(
                children: [
                  // Unblock button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      // Handle unblock action
                    },
                    child: Text(
                      'Unblock',
                      style: GoogleFonts.inter(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.brandRed,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Warning icon
                  SvgPicture.asset(
                    'assets/icons/social/contact_warning.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.brandRed,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _mockBlockedContacts = [
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_abhishek_raj.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_customer_care.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_steak_house.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_edit_avatar.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_abhishek_raj.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_customer_care.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_steak_house.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
  _BlockedContact(
    avatarAsset: 'assets/images/profile/profile_edit_avatar.png',
    name: 'John Smith',
    subtitle: "Heyy Man, It's been a while",
  ),
];
