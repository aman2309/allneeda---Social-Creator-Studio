import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/providers/change_dob_id_flow_provider.dart';
import 'package:mr_amani_customer_app/features/id_verification/presentation/providers/id_verification_provider.dart';

/// Step 2/3: Preview captured ID (front or back) - Figma 1835-55560, 1835-55610.
/// Shows captured image with Retake and Use this photo buttons.
enum IdPreviewMode { front, back }

class SocialChangeDobIdPreviewPage extends StatefulWidget {
  const SocialChangeDobIdPreviewPage({
    super.key,
    required this.mode,
    required this.imagePath,
  });

  final IdPreviewMode mode;
  final String imagePath;

  @override
  State<SocialChangeDobIdPreviewPage> createState() =>
      _SocialChangeDobIdPreviewPageState();
}

class _SocialChangeDobIdPreviewPageState
    extends State<SocialChangeDobIdPreviewPage> {
  void _onUsePhoto(String effectivePath, bool isFront) {
    final idFlow = context.read<ChangeDobIdFlowProvider>();
    final idProvider = context.read<IdVerificationProvider>();

    if (isFront) {
      idFlow.setIdFrontPath(effectivePath);
      idProvider.setFrontImage(effectivePath);
      context.push(AppRoutes.socialChangeDobIdBackCapture);
      return;
    }

    idFlow.setIdBackPath(effectivePath);
    idProvider.setBackImage(effectivePath);
    idProvider.setName(idFlow.selectedIdType?.label ?? '');
    context.push(AppRoutes.socialChangeDobIdSelfie);
  }

  @override
  Widget build(BuildContext context) {
    // Fallback to provider if extra was not passed
    final effectivePath = widget.imagePath.isNotEmpty
        ? widget.imagePath
        : (widget.mode == IdPreviewMode.front
                  ? context.watch<ChangeDobIdFlowProvider>().idFrontPath
                  : context.watch<ChangeDobIdFlowProvider>().idBackPath) ??
              '';

    if (effectivePath.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.pop();
      });
      return const Scaffold(backgroundColor: Color(0xFF111111));
    }

    final isFront = widget.mode == IdPreviewMode.front;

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
                    'Click a photo of your ID card',
                    style: AppTypography.h5.copyWith(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Center(
              child: Column(
                children: [
                  Text(
                    'Step 2/3',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Verify if your name and date of birth are clearly\nvisible.',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.file(
                      File(effectivePath),
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: 226.h,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
              child: Row(
                children: [
                  Expanded(child: _RetakeButton(onTap: () => context.pop())),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: _UsePhotoButton(
                      onTap: () => _onUsePhoto(effectivePath, isFront),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RetakeButton extends StatelessWidget {
  const _RetakeButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.dashboardPink, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          'RETAKE',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _UsePhotoButton extends StatelessWidget {
  const _UsePhotoButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.dashboardPink, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          'USE THIS PHOTO',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
