import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Date of birth selection bottom sheet for signup.
/// Pops with selected DateTime when user taps Continue.
class SignupDobBottomSheet extends StatefulWidget {
  const SignupDobBottomSheet({
    super.key,
    this.initialDate,
  });

  final DateTime? initialDate;

  @override
  State<SignupDobBottomSheet> createState() => _SignupDobBottomSheetState();
}

class _SignupDobBottomSheetState extends State<SignupDobBottomSheet> {
  late DateTime _selectedDob;
  bool _isUnderAge = false;

  // @override
  // void initState() {
  //   super.initState();
  //   _selectedDob = widget.initialDate ??
  //       DateTime.now().subtract(const Duration(days: 365 * 18));
  // }
  @override
  void initState() {
    super.initState();

    // _selectedDob = widget.initialDate ??
    //     DateTime.now().subtract(const Duration(days: 365 * 18));
    _selectedDob = widget.initialDate ??
        DateTime(
          DateTime.now().year - 18,
          DateTime.now().month,
          DateTime.now().day,
        );

    // ✅ Show below 18 instantly for preselected date
    _isUnderAge = _calculateAge(_selectedDob) < 18;
  }

  int _calculateAge(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  void _onContinue() {
    if (_isUnderAge) return;
    Navigator.of(context).pop(_selectedDob);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        // color: Color(0xFF111111),
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 12.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "What's your date of birth?",
                    style: AppTypography.h5.copyWith(
                      fontSize: 18.sp,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "Make sure that you enter your real date of birth.",
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      color: Colors.black.withOpacity(0.8),
                      height: 1.23,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    DateFormat('d MMMM, yyyy').format(_selectedDob),
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
            SizedBox(
              height: 200.h,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Brightness.dark,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 18.sp,
                      color: Colors.black,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _selectedDob,
                  minimumDate: DateTime(1900),
                  maximumDate: DateTime.now(),
                  onDateTimeChanged: (date) => setState(() {
                    _selectedDob = date;
                    _isUnderAge = _calculateAge(date) < 18;
                  }),
                ),
              ),
            ),
            if (_isUnderAge)
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
                child: Text(
                  'You must be at least 18 years old to sign up',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    color: AppColors.brandRed,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
              child: GestureDetector(
                onTap: _onContinue,
                child: Opacity(
                  opacity: _isUnderAge ? 0.4 : 1.0,
                  child: Container(
                    width: double.infinity,
                    height: 48.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          // AppColors.dashboardPink,
                          // AppColors.dashboardOrange,
                          AppColors.brandRed,
                          AppColors.brandRed
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Continue',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.96,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
