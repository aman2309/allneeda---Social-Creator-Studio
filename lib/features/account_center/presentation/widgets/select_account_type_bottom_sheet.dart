import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/utils/app_snackbar.dart';

/// "Select your account type" sheet. Only Personal is wired up for now —
/// Business page and Partner account creation aren't built server-side yet.
class SelectAccountTypeBottomSheet extends StatelessWidget {
  const SelectAccountTypeBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34.r)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 14.h),
          Container(
            width: 78.w,
            height: 5.h,
            decoration: BoxDecoration(
              color: const Color(0xFF242424),
              borderRadius: BorderRadius.circular(100.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 24.h, 16.w, 22.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Select your account type',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: Colors.white, size: 26.w),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.white.withValues(alpha: 0.13),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 32.h),
            child: Column(
              children: [
                _AccountTypeRow(
                  label: 'Personal account',
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(AppRoutes.accountCenterCreatePersonal);
                  },
                ),
                SizedBox(height: 14.h),
                _AccountTypeRow(
                  label: 'Business page',
                  enabled: false,
                  onTap: () => AppSnackbar.showInfo(
                    'Business pages are coming soon',
                    context: context,
                  ),
                ),
                SizedBox(height: 14.h),
                _AccountTypeRow(
                  label: 'Partner account',
                  enabled: false,
                  onTap: () => AppSnackbar.showInfo(
                    'Partner account creation is coming soon',
                    context: context,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountTypeRow extends StatelessWidget {
  const _AccountTypeRow({
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        height: 58.h,
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  color: enabled
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.45),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward,
              color: enabled
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.3),
              size: 22.w,
            ),
          ],
        ),
      ),
    );
  }
}
