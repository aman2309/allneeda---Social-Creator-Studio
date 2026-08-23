import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Reason data model
class DeactivationReason {
  const DeactivationReason({required this.id, required this.text});

  final String id;
  final String text;
}

/// Time frame data model
class DeactivationTimeFrame {
  const DeactivationTimeFrame({required this.id, required this.text});

  final String id;
  final String text;
}

/// Second page for deactivating user account - reason and feedback
class SocialDeactivateAccountReasonPage extends StatefulWidget {
  const SocialDeactivateAccountReasonPage({
    super.key,
    required this.phoneNumber,
  });

  final String phoneNumber;

  @override
  State<SocialDeactivateAccountReasonPage> createState() =>
      _SocialDeactivateAccountReasonPageState();
}

class _SocialDeactivateAccountReasonPageState
    extends State<SocialDeactivateAccountReasonPage> {
  final TextEditingController _feedbackController = TextEditingController();
  DeactivationReason? _selectedReason;
  DeactivationTimeFrame? _selectedTimeFrame;

  static final List<DeactivationReason> reasons = [
    const DeactivationReason(
      id: 'changing_device',
      text: 'I am changing my device',
    ),
    const DeactivationReason(
      id: 'changing_phone',
      text: 'I am changing my phone number',
    ),
    const DeactivationReason(
      id: 'temporary',
      text: 'I am deactivating my account temporarily',
    ),
    const DeactivationReason(
      id: 'missing_features',
      text: 'Missing some features',
    ),
    const DeactivationReason(
      id: 'not_working',
      text: 'This app is not working',
    ),
    const DeactivationReason(id: 'other', text: 'Other reason'),
  ];

  // static final List<DeactivationTimeFrame> timeFrames = [
  //   const DeactivationTimeFrame(id: '1_day', text: '1 day'),
  //   const DeactivationTimeFrame(id: '1_week', text: '1 week'),
  //   const DeactivationTimeFrame(id: '1_month', text: '1 month'),
  //   const DeactivationTimeFrame(id: '3_months', text: '3 months'),
  //   const DeactivationTimeFrame(id: '6_months', text: '6 months'),
  //   const DeactivationTimeFrame(id: 'permanent', text: 'Permanent'),
  // ];
  static final List<DeactivationTimeFrame> timeFrames = [
    const DeactivationTimeFrame(id: '1 day', text: '1 day'),
    const DeactivationTimeFrame(id: '3 days', text: '3 days'),
    const DeactivationTimeFrame(id: '1 week', text: '1 week'),
    const DeactivationTimeFrame(id: '1 month', text: '1 month'),
    const DeactivationTimeFrame(id: '6 months', text: '6 months'),
    const DeactivationTimeFrame(id: 'Manual', text: 'Permanent'),
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 32.h),
            _ShieldIcon(),
            SizedBox(height: 8.h),
            _DescriptionText(),
            SizedBox(height: 32.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  children: [
                    _ReasonDropdown(
                      selectedReason: _selectedReason,
                      reasons: reasons,
                      onChanged: (reason) {
                        setState(() {
                          _selectedReason = reason;
                        });
                      },
                    ),
                    SizedBox(height: 10.h),
                    _TimeFrameDropdown(
                      selectedTimeFrame: _selectedTimeFrame,
                      timeFrames: timeFrames,
                      onChanged: (timeFrame) {
                        setState(() {
                          _selectedTimeFrame = timeFrame;
                        });
                      },
                    ),
                    SizedBox(height: 10.h),
                    _FeedbackInput(controller: _feedbackController),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
            _DeactivateButton(
              phoneNumber: widget.phoneNumber,
              selectedReason: _selectedReason,
              selectedTimeFrame: _selectedTimeFrame,
              feedbackController: _feedbackController,
            ),
            SizedBox(height: 20.h),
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
                color: const Color(0xFF2A2A2A),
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
            'Deactivate my account',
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

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/icons/social/deactivate_shield.webp',
        width: 70.w,
        height: 70.w,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Text(
        'We hate to see you leave! Tell us why you are\ndeactivating your account:',
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white.withValues(alpha: 0.5),
          height: 1.4,
        ),
      ),
    );
  }
}

class _ReasonDropdown extends StatelessWidget {
  const _ReasonDropdown({
    required this.selectedReason,
    required this.reasons,
    required this.onChanged,
  });

  final DeactivationReason? selectedReason;
  final List<DeactivationReason> reasons;
  final ValueChanged<DeactivationReason?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 59.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.5.w),
      child: DropdownButton<DeactivationReason>(
        value: selectedReason,
        isExpanded: true,
        underline: const SizedBox(),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 18.w,
          color: Colors.white,
        ),
        dropdownColor: const Color(0xFF353536),
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
          height: 1.4,
        ),
        hint: Text(
          'Select a reason',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.4,
          ),
        ),
        items: reasons.map((reason) {
          return DropdownMenuItem<DeactivationReason>(
            value: reason,
            child: Text(reason.text),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _TimeFrameDropdown extends StatelessWidget {
  const _TimeFrameDropdown({
    required this.selectedTimeFrame,
    required this.timeFrames,
    required this.onChanged,
  });

  final DeactivationTimeFrame? selectedTimeFrame;
  final List<DeactivationTimeFrame> timeFrames;
  final ValueChanged<DeactivationTimeFrame?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 59.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.5.w),
      child: DropdownButton<DeactivationTimeFrame>(
        value: selectedTimeFrame,
        isExpanded: true,
        underline: const SizedBox(),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 18.w,
          color: Colors.white,
        ),
        dropdownColor: const Color(0xFF353536),
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
          height: 1.4,
        ),
        hint: Text(
          'Select time frame',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.4,
          ),
        ),
        items: timeFrames.map((timeFrame) {
          return DropdownMenuItem<DeactivationTimeFrame>(
            value: timeFrame,
            child: Text(timeFrame.text),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _FeedbackInput extends StatelessWidget {
  const _FeedbackInput({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.fromLTRB(15.75.w, 13.5.h, 15.75.w, 13.5.h),
      child: TextField(
        controller: controller,
        maxLines: null,
        minLines: 3,
        keyboardType: TextInputType.multiline,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white.withValues(alpha: 0.5),
          height: 1.4,
        ),
        decoration: InputDecoration(
          hintText: 'How can we improve? (optional)',
          hintStyle: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.5),
            height: 1.4,
          ),
          border: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

/// Data passed from Reason page to Confirm page
class DeactivateConfirmExtra {
  const DeactivateConfirmExtra({
    required this.phoneNumber,
    required this.reason,
    required this.timeFrame,
    required this.howCanWeImprove,
  });
  final String phoneNumber;
  final String reason;
  final String timeFrame;
  final String howCanWeImprove;
}

class _DeactivateButton extends StatelessWidget {
  const _DeactivateButton({
    required this.phoneNumber,
    required this.selectedReason,
    required this.selectedTimeFrame,
    required this.feedbackController,
  });

  final String phoneNumber;
  final DeactivationReason? selectedReason;
  final DeactivationTimeFrame? selectedTimeFrame;
  final TextEditingController feedbackController;

  Future<void> _onDeactivatePressed(BuildContext context) async {
    // Navigate to confirmation page with deactivation data
    if (context.mounted) {
      context.push(
        AppRoutes.socialDeactivateAccountConfirm,
        extra: DeactivateConfirmExtra(
          phoneNumber: phoneNumber,
          reason: selectedReason?.text ?? '',
          timeFrame: selectedTimeFrame?.id ?? '',
          howCanWeImprove: feedbackController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        width: double.infinity,
        height: 51.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onDeactivatePressed(context),
            borderRadius: BorderRadius.circular(10.r),
            child: Center(
              child: Text(
                'Deactivate account',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
