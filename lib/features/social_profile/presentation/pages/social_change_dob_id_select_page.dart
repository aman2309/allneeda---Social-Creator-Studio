import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/providers/change_dob_id_flow_provider.dart';

/// Step 1/3: Select Govt. ID type - Figma 1831-55469.
/// Options: State-Issued ID, Driver's License, U.S Passport.
class SocialChangeDobIdSelectPage extends StatelessWidget {
  const SocialChangeDobIdSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    'Select the Govt. ID to upload',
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
                      'Step 1/3',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Pick an ID with your latest updated photos',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20.h),
                    _IdSelectionCard(),
                    SizedBox(height: 20.h),
                    Text(
                      'Your privacy is important to us. The details shared are used with completed discretion and stored securely.',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.33,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
              child: _ProceedButton(),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdSelectionCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ChangeDobIdFlowProvider>(
      builder: (context, provider, _) {
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: DobIdType.values.map((type) {
              final isSelected = provider.selectedIdType == type;
              return Column(
                children: [
                  GestureDetector(
                    onTap: () => provider.setSelectedIdType(type),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              type.label,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 16.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            width: 20.w,
                            height: 20.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              color: isSelected
                                  ? AppColors.dashboardPink
                                  : Colors.transparent,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    size: 12.w,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (type != DobIdType.usPassport)
                    Divider(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _ProceedButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ChangeDobIdFlowProvider>(
      builder: (context, provider, _) {
        final canProceed = provider.selectedIdType != null;
        return GestureDetector(
          onTap: canProceed
              ? () => context.push(AppRoutes.socialChangeDobIdFrontCapture)
              : null,
          child: Container(
            width: double.infinity,
            height: 55.h,
            decoration: BoxDecoration(
              gradient: canProceed
                  ? const LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    )
                  : null,
              color: canProceed ? null : Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12.r),
            ),
            alignment: Alignment.center,
            child: Text(
              'PROCEED TO VERIFY',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
        );
      },
    );
  }
}
