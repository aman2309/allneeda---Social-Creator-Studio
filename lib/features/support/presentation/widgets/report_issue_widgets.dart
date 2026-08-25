import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mr_amani_customer_app/core/constants/app_assets.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class ReportBackButton extends StatelessWidget {
  const ReportBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 40.w,
        height: 40.w,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.arrow_back, size: 22.w, color: Colors.white),
        ),
      ),
    );
  }
}

class ReportInfoCard extends StatelessWidget {
  const ReportInfoCard({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: SvgPicture.asset(
              AppAssets.reportWarning,
              width: 24.w,
              height: 24.h,
              fit: BoxFit.contain,
            ),
          ),

          // Icon(Icons.info, size: 17.w, color: Colors.white),
          SizedBox(width: 12.w),

          Expanded(
            child: Text(
              'Your report is anonymous. We review all reports against our '
              'guidelines and notify you of the outcome.',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w300,
                color: Colors.white,
                height: 1.18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportReasonTile extends StatelessWidget {
  const ReportReasonTile({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.white.withValues(alpha: 0.02),
        child: SizedBox(
          width: double.infinity,
          height: 43.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                ),

                SizedBox(width: 8.w),

                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15.w,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReportDropdown extends StatelessWidget {
  const ReportDropdown({
    super.key,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  static const Color _fieldColor = AppColors.reportFieldBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: _fieldColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 24.w,
            color: Colors.white,
          ),
          dropdownColor: _fieldColor,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          hint: Text(
            hint,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
          items: items
              .map(
                (item) =>
                    DropdownMenuItem<String>(value: item, child: Text(item)),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

