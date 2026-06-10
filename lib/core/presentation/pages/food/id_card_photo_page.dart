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

class IdCardPhotoPage extends StatefulWidget {
  final String? side; // 'front' or 'back'

  const IdCardPhotoPage({super.key, this.side});

  @override
  State<IdCardPhotoPage> createState() => _IdCardPhotoPageState();
}

class _IdCardPhotoPageState extends State<IdCardPhotoPage> {
  final ImagePicker _picker = ImagePicker();
  String? _capturedImagePath;

  Future<void> _capturePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _capturedImagePath = photo.path;
        });

        // Navigate to review page with the captured image
        if (mounted) {
          final side = widget.side ?? 'front';
          context.push(
            '${AppRoutes.idCardReview}?imagePath=${Uri.encodeComponent(photo.path)}&side=${Uri.encodeComponent(side)}',
          );
        }
      }
    } catch (e) {
      // Show error message if camera fails
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture photo: ${e.toString()}'),
            backgroundColor: Colors.red,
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
                          'Click a photo of your ID card',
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
                            'Ensure your ID card is placed inside the box',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF303030),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'and avoid using flash to click picture',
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
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: const Color(0xFFD9D9D9),
                            width: 1.w,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: Text(
                                widget.side == 'back' ? 'Back' : 'Front',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF303030),
                                  letterSpacing: -0.28,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),
                    Center(
                      child: GestureDetector(
                        onTap: _capturePhoto,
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
