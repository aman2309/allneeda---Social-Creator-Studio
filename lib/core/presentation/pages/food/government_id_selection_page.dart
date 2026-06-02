import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/id_verification/presentation/providers/id_verification_provider.dart';
import 'package:provider/provider.dart';

enum GovernmentIdType { stateIssuedId, driversLicense, usPassport }

extension GovernmentIdTypeExtension on GovernmentIdType {
  String get displayName {
    switch (this) {
      case GovernmentIdType.stateIssuedId:
        return 'State-Issued Identification Card';
      case GovernmentIdType.driversLicense:
        return "Driver's License";
      case GovernmentIdType.usPassport:
        return 'U.S Passport';
    }
  }
}

class GovernmentIdSelectionPage extends StatefulWidget {
  const GovernmentIdSelectionPage({super.key});

  @override
  State<GovernmentIdSelectionPage> createState() =>
      _GovernmentIdSelectionPageState();
}

class _GovernmentIdSelectionPageState extends State<GovernmentIdSelectionPage> {
  GovernmentIdType? _selectedIdType;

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
                          'Select the Govt. ID to upload',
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
                            'Step 1/3',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF303030),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Pick an ID wit your latest updated photos',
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
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14.71.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: const Color(0xFFD9D9D9),
                          width: 1.w,
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildIdOption(
                            'State- Issued Identification Card',
                            GovernmentIdType.stateIssuedId,
                          ),
                          Divider(
                            height: 0,
                            thickness: 1.w,
                            color: const Color(0xFFD9D9D9),
                          ),
                          _buildIdOption(
                            "Driver's License",
                            GovernmentIdType.driversLicense,
                          ),
                          Divider(
                            height: 0,
                            thickness: 1.w,
                            color: const Color(0xFFD9D9D9),
                          ),
                          _buildIdOption(
                            'U.S Passport',
                            GovernmentIdType.usPassport,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Text(
                        'Your privacy is important to us. The details shared are used with completed discretion and stored securely.',
                        textAlign: TextAlign.start,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF303030),
                          letterSpacing: -0.28,
                          height: 1.5,
                        ),
                      ),
                    ),
                    if (_selectedIdType != null) ...[
                      SizedBox(height: 24.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(15.01.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: const Color(0xFFD9D9D9),
                            width: 1.w,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next steps for verification',
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF303030),
                                letterSpacing: -0.28,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 30.w,
                                  height: 30.w,
                                  child: Image.asset(
                                    'assets/images/food/services/government_id_icon.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    'Click a photo of Govt. ID to verify your age',
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF303030),
                                      letterSpacing: -0.28,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 30.w,
                                  height: 30.w,
                                  child: Image.asset(
                                    'assets/images/food/services/selfie_icon.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    'Click a selfie to verify your photo identity',
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF303030),
                                      letterSpacing: -0.28,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 40.h),
                    Center(
                      child: SizedBox(
                        width: 350.w,
                        height: 55.h,
                        child: ElevatedButton(
                          onPressed: _selectedIdType != null
                              ? () {
                                  // Store selected ID type in provider
                                  final provider = context.read<IdVerificationProvider>();
                                  provider.setIdType(_selectedIdType!.displayName);
                                  context.push('${AppRoutes.idCardPhoto}?side=front');
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandRed,
                            disabledBackgroundColor: AppColors.brandRed,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          child: Opacity(
                            opacity: _selectedIdType != null ? 1.0 : 0.5,
                            child: Text(
                              'PROCEED TO VERIFY',
                              style: AppTypography.button.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'Poppins',
                              ),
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

  Widget _buildIdOption(String title, GovernmentIdType idType) {
    final isSelected = _selectedIdType == idType;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedIdType = idType;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF303030),
                letterSpacing: -0.28,
              ),
            ),
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF303030), width: 1.w),
                color: isSelected ? Colors.white : Colors.white,
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
