import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_typography.dart';

/// Time frame data model
class DeactivationTimeFrame {
  const DeactivationTimeFrame({required this.id, required this.text});

  final String id;
  final String text;
}

/// Bottom sheet for deactivation time frame selection
class TimeFrameSelectionBottomSheet extends StatelessWidget {
  const TimeFrameSelectionBottomSheet({super.key, this.selectedTimeFrameId});

  final String? selectedTimeFrameId;

  static Future<DeactivationTimeFrame?> show(
    BuildContext context, {
    String? selectedTimeFrameId,
  }) {
    return showModalBottomSheet<DeactivationTimeFrame>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => TimeFrameSelectionBottomSheet(
        selectedTimeFrameId: selectedTimeFrameId,
      ),
    );
  }

  /// Values must match the `timeFrame` enum accepted by the
  /// deactivateVerify API exactly (sent verbatim as the request field).
  static final List<DeactivationTimeFrame> timeFrames = [
    const DeactivationTimeFrame(id: '1 day', text: '1 day'),
    const DeactivationTimeFrame(id: '3 days', text: '3 days'),
    const DeactivationTimeFrame(id: '1 week', text: '1 week'),
    const DeactivationTimeFrame(id: '1 month', text: '1 month'),
    const DeactivationTimeFrame(id: '6 months', text: '6 months'),
    const DeactivationTimeFrame(id: 'Manual', text: "I'll reactivate myself"),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 14.h),
            _HeaderSection(onClose: () => Navigator.of(context).pop()),
            SizedBox(height: 15.h),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 595.h),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                itemCount: timeFrames.length,
                itemBuilder: (context, index) {
                  final timeFrame = timeFrames[index];
                  final isSelected = timeFrame.id == selectedTimeFrameId;
                  return _TimeFrameItem(
                    timeFrame: timeFrame,
                    isSelected: isSelected,
                    onTap: () => Navigator.of(context).pop(timeFrame),
                  );
                },
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              'Select time frame',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 30.w,
              height: 30.w,
              decoration: const BoxDecoration(
                color: Color(0xFF38383A),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 14.w, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeFrameItem extends StatelessWidget {
  const _TimeFrameItem({
    required this.timeFrame,
    required this.isSelected,
    required this.onTap,
  });

  final DeactivationTimeFrame timeFrame;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Expanded(
              child: isSelected
                  ? ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          AppColors.dashboardPink,
                          AppColors.dashboardOrange,
                        ],
                      ).createShader(bounds),
                      child: Text(
                        timeFrame.text,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    )
                  : Text(
                      timeFrame.text,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
