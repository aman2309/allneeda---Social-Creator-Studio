import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';

/// Confirm date of birth screen - matches Figma 1718-60719.
/// Flow: this page -> Choose methods (1728-61222) on Next
class SocialChangeDobPage extends StatefulWidget {
  const SocialChangeDobPage({super.key});

  @override
  State<SocialChangeDobPage> createState() => _SocialChangeDobPageState();
}

class _SocialChangeDobPageState extends State<SocialChangeDobPage> {
  late DateTime _selectedDob;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).userProfile;
    _selectedDob =
        profile?.dob ?? DateTime.now().subtract(const Duration(days: 365 * 18));
  }

  Future<void> _onNext() async {
    if (mounted) {
      // Store selected DOB for API update when user captures verification image
      Provider.of<ProfileProvider>(
        context,
        listen: false,
      ).setPendingDobForVerification(_selectedDob);
      await context.push(AppRoutes.socialChangeDobChooseMethod);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      height: 40.w,
                      width: 40.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(1000.r),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Confirm date of birth',
                    style: AppTypography.h5.copyWith(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "What's your date of birth?",
                      style: AppTypography.h5.copyWith(
                        fontSize: 20.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      "Make sure that you enter your real date of birth. We'll update it in our systems once we've confirmed your date of birth.",
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        color: Colors.white,
                        height: 1.23,
                      ),
                    ),
                    SizedBox(height: 22.h),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDob,
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null)
                          setState(() => _selectedDob = picked);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('d MMMM, yyyy').format(_selectedDob),
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 18.sp,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            height: 1,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    GestureDetector(
                      onTap: _onNext,
                      child: Container(
                        width: double.infinity,
                        height: 52.h,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Next',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.96,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 220.h,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Brightness.dark,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 18.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _selectedDob,
                  minimumDate: DateTime(1900),
                  maximumDate: DateTime.now(),
                  onDateTimeChanged: (date) =>
                      setState(() => _selectedDob = date),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
