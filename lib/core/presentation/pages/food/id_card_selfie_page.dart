import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/features/id_verification/presentation/providers/id_verification_provider.dart';

class IdCardSelfiePage extends StatefulWidget {
  const IdCardSelfiePage({super.key});

  @override
  State<IdCardSelfiePage> createState() => _IdCardSelfiePageState();
}

class _IdCardSelfiePageState extends State<IdCardSelfiePage> {
  final ImagePicker _picker = ImagePicker();
  String? _selfiePath;

  Future<void> _captureSelfie() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );

      if (photo != null) {
        setState(() {
          _selfiePath = photo.path;
        });

        // Store selfie in provider
        final provider = context.read<IdVerificationProvider>();
        provider.setSelfie(photo.path);

        // Show loading and submit verification
        if (mounted) {
          _showLoadingDialog(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture selfie: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showLoadingDialog(BuildContext context) async {
    // Show loading dialog
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (dialogContext) => const _ProfileLoadingDialog(),
    );

    // Submit verification
    final provider = context.read<IdVerificationProvider>();

    // For now, use empty string for name if not set
    // In a real implementation, you might want to collect this from user
    if (provider.name == null) {
      provider.setName(''); // The API accepts empty string for name
    }

    final success = await provider.submitVerification();

    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop(); // Close dialog

      if (success) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ID verification submitted successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Wait a bit before navigating
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          context.go(AppRoutes.mainNavigation);
        }
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Failed to submit ID verification',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 17.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 20.w,
                              color: const Color(0xFF303030),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          'Capture a selfie',
                          style: AppTypography.h3.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF303030),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 35.h),
                    Center(
                      child: Text(
                        'Step 3/3',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF303030),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Container(
                        width: 272.w,
                        height: 272.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.brandRed,
                            width: 6.w,
                          ),
                          color: Colors.white,
                        ),
                        child: ClipOval(
                          child: _selfiePath != null
                              ? Image.file(
                                  File(_selfiePath!),
                                  fit: BoxFit.cover,
                                  width: 272.w,
                                  height: 272.w,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.white,
                                      child: Center(
                                        child: Icon(
                                          Icons.person,
                                          size: 120.w,
                                          color: const Color(0xFFD9D9D9),
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : Container(
                                  color: Colors.grey[200],
                                  child: Center(
                                    child: Icon(
                                      Icons.person,
                                      size: 120.w,
                                      color: const Color(0xFFD9D9D9),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Ensure your face is inside the circle and clearly',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF303030),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'visible',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF303030),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40.h),
                    Center(
                      child: GestureDetector(
                        onTap: _captureSelfie,
                        child: Container(
                          width: 80.w,
                          height: 80.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.brandRed,
                            border: Border.all(color: Colors.white, width: 2.w),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.camera_alt,
                              size: 40.w,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
            BottomNavBar(
              currentIndex: -1,
              onTap: (index) {
                context.go('${AppRoutes.mainNavigation}?index=$index');
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading dialog for profile creation
class _ProfileLoadingDialog extends StatelessWidget {
  const _ProfileLoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Loading GIF
          Image.asset(
            'assets/gif/loading.gif',
            width: 250.w,
            height: 250.w,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
