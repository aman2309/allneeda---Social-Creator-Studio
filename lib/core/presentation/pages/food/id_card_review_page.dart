import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/features/id_verification/presentation/providers/id_verification_provider.dart';

class IdCardReviewPage extends StatefulWidget {
  final String? imagePath;
  final String? side; // 'front' or 'back'

  const IdCardReviewPage({super.key, this.imagePath, this.side});

  @override
  State<IdCardReviewPage> createState() => _IdCardReviewPageState();
}

class _IdCardReviewPageState extends State<IdCardReviewPage> {
  late String? _imagePath;
  late String? _side;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.imagePath;
    _side = widget.side ?? 'front';
  }

  bool _isValidImagePath(String? path) {
    if (path == null || path.isEmpty) return false;
    // Check if it's an asset path or a file path
    return path.startsWith('assets/') || File(path).existsSync();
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
                    Center(
                      child: Text(
                        'Review your ID card photo',
                        style: AppTypography.h3.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF303030),
                        ),
                      ),
                    ),
                    SizedBox(height: 35.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Step 2/3',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF303030),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Verify if your name and date of birth are clearly',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF303030),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'visible.',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF303030),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Container(
                        width: 357.317.w,
                        height: 226.5.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.r),
                          child: _imagePath != null && _isValidImagePath(_imagePath)
                              ? (_imagePath!.startsWith('assets/')
                                  ? Image.asset(
                                      _imagePath!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Center(
                                            child: Icon(Icons.error),
                                          ),
                                        );
                                      },
                                    )
                                  : Image.file(
                                      File(_imagePath!),
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Center(
                                            child: Icon(Icons.error),
                                          ),
                                        );
                                      },
                                    ))
                              : Container(
                                  color: Colors.grey[300],
                                  child: const Center(
                                    child: Icon(
                                      Icons.image,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: 150.h),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 55.h,
                            child: OutlinedButton(
                              onPressed: () {
                                // Go back to camera page (which is already in the stack)
                                context.pop();
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: AppColors.brandRed,
                                  width: 2.w,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                backgroundColor: Colors.white,
                              ),
                              child: Text(
                                'RETAKE',
                                style: AppTypography.button.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandRed,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 20.w),
                        Expanded(
                          child: SizedBox(
                            height: 55.h,
                            child: ElevatedButton(
                              onPressed: () {
                                // Store the image in provider
                                final provider = context.read<IdVerificationProvider>();
                                if (_imagePath != null) {
                                  if (_side == 'front') {
                                    provider.setFrontImage(_imagePath!);
                                    // After front review, go to back camera
                                    context.push(
                                      '${AppRoutes.idCardPhoto}?side=back',
                                    );
                                  } else {
                                    provider.setBackImage(_imagePath!);
                                    // After back review, go to selfie
                                    context.push(AppRoutes.idCardSelfie);
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.brandRed,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                'USE THIS PHOTO',
                                style: AppTypography.button.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
