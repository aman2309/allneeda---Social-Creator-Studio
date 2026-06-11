import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';

class ScheduleMeetingPage extends StatefulWidget {
  const ScheduleMeetingPage({super.key});

  @override
  State<ScheduleMeetingPage> createState() => _ScheduleMeetingPageState();
}

class _ScheduleMeetingPageState extends State<ScheduleMeetingPage> {
  final TextEditingController _meetingDateController = TextEditingController();
  final TextEditingController _meetingTimeController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _meetingDateController.dispose();
    _meetingTimeController.dispose();
    _contactNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _selectMeetingDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      setState(() {
        _meetingDateController.text = DateFormat(
          'MMM dd, yyyy',
        ).format(pickedDate);
      });
    }
  }

  Future<void> _selectMeetingTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        _meetingTimeController.text = pickedTime.format(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 50.h),
                    _buildFormFields(),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
            _buildContinueButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(28.w, 12.h, 28.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            behavior: HitTestBehavior.opaque,
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 20.w,
              color: AppColors.lightBlack,
            ),
          ),
          Expanded(
            child: Text(
              'Schedule Meeting',
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.lightBlack,
              ),
            ),
          ),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMeetingDateField(),
        SizedBox(height: 10.h),
        _buildMeetingTimeField(),
        SizedBox(height: 10.h),
        _buildContactNameField(),
        SizedBox(height: 10.h),
        _buildPhoneNumberField(),
        SizedBox(height: 10.h),
        _buildMeetingDurationField(),
      ],
    );
  }

  Widget _buildMeetingDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 9.563.h),
          child: Text(
            'Meeting Date',
            style: GoogleFonts.poppins(
              fontSize: 13.388.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        GestureDetector(
          onTap: _selectMeetingDate,
          child: Container(
            height: 52.595.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.563.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.738.r),
              border: Border.all(
                color: const Color(0xFFE2E2E2),
                width: 0.956.w,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _meetingDateController.text.isEmpty
                        ? 'Select Meeting Date'
                        : _meetingDateController.text,
                    style: GoogleFonts.poppins(
                      fontSize: 11.475.sp,
                      fontWeight: FontWeight.w500,
                      color: _meetingDateController.text.isEmpty
                          ? const Color(0xFF9C9C9C)
                          : Colors.black,
                    ),
                  ),
                ),
                SizedBox(
                  width: 19.w,
                  height: 19.h,
                  child: SvgPicture.asset(
                    'assets/icons/shopping/schedule_meeting_date_icon.svg',
                    width: 19.w,
                    height: 19.h,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMeetingTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 9.563.h),
          child: Text(
            'Meeting Time',
            style: GoogleFonts.poppins(
              fontSize: 13.388.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        GestureDetector(
          onTap: _selectMeetingTime,
          child: Container(
            height: 52.595.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.563.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.738.r),
              border: Border.all(
                color: const Color(0xFFE2E2E2),
                width: 0.956.w,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _meetingTimeController.text.isEmpty
                        ? 'Select Meeting Time'
                        : _meetingTimeController.text,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: _meetingTimeController.text.isEmpty
                          ? const Color(0xFF9C9C9C)
                          : Colors.black,
                    ),
                  ),
                ),
                SizedBox(
                  width: 19.w,
                  height: 19.h,
                  child: SvgPicture.asset(
                    'assets/icons/shopping/schedule_meeting_time_icon.svg',
                    width: 19.w,
                    height: 19.h,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 9.563.h),
          child: Text(
            'Contact Person Name',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        AppTextField(
          hintText: 'Enter Contact Person Name',
          controller: _contactNameController,
          height: 52.595.h,
          borderRadius: BorderRadius.circular(5.738.r),
          borderColor: const Color(0xFFE2E2E2),
        ),
      ],
    );
  }

  Widget _buildPhoneNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 9.563.h),
          child: Text(
            'Phone Number',
            style: GoogleFonts.poppins(
              fontSize: 13.388.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        AppTextField(
          hintText: 'Enter Phone Number',
          controller: _phoneController,
          height: 52.595.h,
          borderRadius: BorderRadius.circular(5.738.r),
          borderColor: const Color(0xFFE2E2E2),
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }

  Widget _buildMeetingDurationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 9.563.h),
          child: Text(
            'Meeting Duration',
            style: GoogleFonts.poppins(
              fontSize: 13.388.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        Container(
          height: 52.595.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.563.h),
          decoration: BoxDecoration(
            color: const Color(0xFFE4E4E4),
            borderRadius: BorderRadius.circular(5.738.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.956.w),
          ),
          child: Row(
            children: [
              Text(
                '15 Min',
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF9C9C9C),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: SizedBox(
        width: 345.w,
        height: 55.h,
        child: ElevatedButton(
          onPressed: () {
            context.push(AppRoutes.foodTruckWhatHappensNext);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandRed,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            padding: EdgeInsets.zero,
            elevation: 0,
          ),
          child: Text(
            'Continue',
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
