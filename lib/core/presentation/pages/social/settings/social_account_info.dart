import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../navigation/app_routes.dart';
import '../../../../themes/app_typography.dart';

class SocialAccountInfoPage extends StatelessWidget {
  final bool isDeleteAccount;

  const SocialAccountInfoPage({
    super.key,
    this.isDeleteAccount = false,
  });

  @override
  Widget build(BuildContext context) {
    final String title =
    isDeleteAccount ? 'Delete account' : 'Deactivate account';

    final String heading = isDeleteAccount
        ? 'Deleting Your Account'
        : 'Deactivating Your Account';

    final String buttonText =
    isDeleteAccount ? 'Delete account' : 'Deactivate account';

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Column(
            children: [
              SizedBox(height: 8.h),

              /// HEADER
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1F1F1F),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18.w,
                      ),
                    ),
                  ),

                  SizedBox(width: 18.w),

                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 30.h),

              /// TOP IMAGE
              Center(
                child: Image.asset(
                  isDeleteAccount
                      ? 'assets/icons/social/delete_account_top.png'
                      : 'assets/icons/social/deactivate_top.png',
                  width: 90.w,
                  height: 90.w,
                  fit: BoxFit.contain,
                ),
              ),

              SizedBox(height: 16.h),

              /// TITLE
              Text(
                heading,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 8.h),

              /// SUBTITLE
              Text(
                'Please review the following before you proceed:',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white.withOpacity(0.42),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),

              SizedBox(height: 24.h),

              Expanded(
                child: Column(
                  children: [
                    _buildItem(
                      icon: 'assets/icons/social/delete_account.png',
                      title: isDeleteAccount
                          ? 'Account Will Be Permanently Deleted'
                          : 'Account Will Be Deleted',
                      subtitle: isDeleteAccount
                          ? 'Your account, posts and messages will be permanently removed'
                          : 'You won’t able to access your profile, messages, or content',
                    ),

                    _divider(),

                    _buildItem(
                      icon: 'assets/icons/social/clock_delete.png',
                      title: isDeleteAccount
                          ? 'Permanent Action'
                          : 'ParentalIy Deleted',
                      subtitle: isDeleteAccount
                          ? 'This action cannot be undone once completed.'
                          : 'Lorem Ipsum is simply dummy text.',
                    ),

                    _divider(),

                    _buildItem(
                      icon: 'assets/icons/social/followers_delete.png',
                      title: 'Losing Followers & Connections',
                      subtitle: 'Lorem Ipsum is simply dummy text.',
                    ),

                    _divider(),

                    _buildItem(
                      icon: 'assets/icons/social/cloud_delete.png',
                      title: 'Data Will Be Deleted',
                      subtitle: 'Lorem Ipsum is simply dummy text.',
                    ),

                    _divider(),

                    _buildItem(
                      icon: 'assets/icons/social/bell_delete.png',
                      title: 'No Notifications',
                      subtitle: 'Lorem Ipsum is simply dummy text.',
                    ),

                    _divider(),

                    _buildItem(
                      icon: 'assets/icons/social/help_delete.png',
                      title: 'Need Help?',
                      subtitle: 'Lorem Ipsum is simply dummy text.',
                    ),
                  ],
                ),
              ),

              /// BUTTON
              GestureDetector(
                onTap: () {
                  if (isDeleteAccount) {
                    context.push(AppRoutes.socialDeleteAccount);
                  } else {
                    context.push(AppRoutes.socialDeactivateAccount);
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 58.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFFFF2E74),
                        Color(0xFFFF9756),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      buttonText,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 18.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      width: double.infinity,
      height: 1.h,
      color: Colors.white.withOpacity(0.12),
    );
  }

  Widget _buildItem({
    required String icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          icon,
          width: 34.w,
          height: 34.w,
          fit: BoxFit.contain,
        ),

        SizedBox(width: 14.w),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 4.h),

              Text(
                subtitle,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white.withOpacity(0.42),
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}