import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            _buildHeader(context),
            SizedBox(height: 20.h),
            Expanded(child: _buildContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(27.w, 12.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18.w,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Help & Support',
            style: AppTypography.h4.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(children: [_buildMenuContainer(context)]),
      ),
    );
  }

  Widget _buildMenuContainer(BuildContext context) {
    return Center(
      child: Container(
        width: 354.w,
        height: 267.h,
        padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF303030).withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMenuItem(
              context: context,
              iconPath: 'assets/icons/support/contact_support.svg',
              label: 'Contact Support',
              onTap: () => context.push(AppRoutes.servicesContact),
            ),
            SizedBox(height: 14.h),
            _buildMenuItem(
              context: context,
              iconPath: 'assets/icons/support/report.svg',
              label: 'Report',
              onTap: () => context.push(AppRoutes.reportIssue),
            ),
            SizedBox(height: 14.h),
            _buildMenuItem(
              context: context,
              iconPath: 'assets/icons/support/faq.svg',
              label: 'FAQ\'s',
              onTap: () => context.push(AppRoutes.faq),
            ),
            SizedBox(height: 14.h),
            _buildMenuItem(
              context: context,
              iconPath: 'assets/icons/support/feedback.svg',
              label: 'Feedback',
              onTap: () => context.push(AppRoutes.feedback),
            ),
            SizedBox(height: 14.h),
            _buildMenuItem(
              context: context,
              label: 'About App',
              onTap: () => context.push(AppRoutes.aboutApp),
              useMaterialIcon: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    String? iconPath,
    required String label,
    required VoidCallback onTap,
    bool useMaterialIcon = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 34.421.h,
        width: 316.w,
        child: Row(
          children: [
            Container(
              width: 35.97.w,
              height: 34.421.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: Center(
                child: useMaterialIcon
                    ? Icon(
                        Icons.info_outline,
                        size: 18.w,
                        color: AppColors.brandRed,
                      )
                    : SvgPicture.asset(iconPath!, width: 20.w, height: 20.h),
              ),
            ),
            SizedBox(width: 16.w),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            Spacer(),
            SvgPicture.asset(
              'assets/icons/support/chevron_right.svg',
              width: 20.653.w,
              height: 20.653.h,
            ),
          ],
        ),
      ),
    );
  }
}
