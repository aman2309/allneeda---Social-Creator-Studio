import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_typography.dart';

/// Reason data model
class DeactivationReason {
  const DeactivationReason({required this.id, required this.text});

  final String id;
  final String text;
}

/// Bottom sheet for deactivation reason selection
class ReasonSelectionBottomSheet extends StatelessWidget {
  const ReasonSelectionBottomSheet({super.key, this.selectedReasonId});

  final String? selectedReasonId;

  static Future<DeactivationReason?> show(
    BuildContext context, {
    String? selectedReasonId,
  }) {
    return showModalBottomSheet<DeactivationReason>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) =>
          ReasonSelectionBottomSheet(selectedReasonId: selectedReasonId),
    );
  }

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
                itemCount: reasons.length,
                itemBuilder: (context, index) {
                  final reason = reasons[index];
                  final isSelected = reason.id == selectedReasonId;
                  return _ReasonItem(
                    reason: reason,
                    isSelected: isSelected,
                    onTap: () => Navigator.of(context).pop(reason),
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
              'Select a reason',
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

class _ReasonItem extends StatelessWidget {
  const _ReasonItem({
    required this.reason,
    required this.isSelected,
    required this.onTap,
  });

  final DeactivationReason reason;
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
                        reason.text,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    )
                  : Text(
                      reason.text,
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
