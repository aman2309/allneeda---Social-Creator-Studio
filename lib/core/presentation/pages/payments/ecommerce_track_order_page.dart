import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class EcommerceTrackOrderPage extends StatefulWidget {
  const EcommerceTrackOrderPage({super.key});

  @override
  State<EcommerceTrackOrderPage> createState() =>
      _EcommerceTrackOrderPageState();
}

class _EcommerceTrackOrderPageState extends State<EcommerceTrackOrderPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/payments/ecommerce_track_order_background.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: Colors.white);
                },
              ),
            ),
            // Pickup Location Marker
            Positioned(
              bottom: 319.h,
              left: 1.sw / 2 - 33.5.w,
              child: Transform.rotate(
                angle: 0.74, // 42.479 degrees
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 5.64.w,
                    vertical: 5.64.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF818181),
                    borderRadius: BorderRadius.circular(4.5.r),
                  ),
                  child: Text(
                    'NITL 2nd Stage',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 7.5.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFF3F3F3),
                    ),
                  ),
                ),
              ),
            ),
            // Pickup Location Icon
            Positioned(
              bottom: 379.h,
              left: 1.sw / 2 - 36.5.w,
              child: Container(
                width: 73.w,
                height: 73.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.near_me,
                  size: 32.w,
                  color: AppColors.brandRed,
                ),
              ),
            ),
            // Pickup Location Label
            Positioned(
              bottom: 363.h,
              left: 1.sw / 2 - 50.w,
              child: Text(
                'Pickup Location',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ),
            // Header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 45.w,
                        height: 45.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.brandRed,
                            width: 1.w,
                          ),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.brandRed,
                          size: 18.w,
                        ),
                      ),
                    ),
                    SizedBox(width: 17.w),
                    Expanded(
                      child: Text(
                        'Track Order',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.mainNavigation),
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white),
                        width: 28.w,
                        height: 28.w,
                        child: Icon(
                          Icons.home_rounded,
                          color: AppColors.brandRed,
                          size: 28.w,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom Sheet
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Main Card
                  Container(
                    width: 1.sw,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3A7799).withOpacity(0.15),
                          blurRadius: 40.r,
                          offset: Offset(0, -2.h),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Drag Handle
                        Container(
                          margin: EdgeInsets.only(top: 6.h),
                          width: 71.5.w,
                          height: 7.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD8E3ED),
                            borderRadius: BorderRadius.circular(80.r),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(29.6.w, 36.h, 29.6.w, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Restaurant Info
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Restaurant Image
                                  Container(
                                    width: 68.w,
                                    height: 68.w,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: Image.asset(
                                        'assets/images/payments/siyaratan_cafe_1.png',
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return Container(
                                                color: Colors.grey[300],
                                                child: Icon(
                                                  Icons.restaurant,
                                                  size: 32.w,
                                                ),
                                              );
                                            },
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 15.w),
                                  // Restaurant Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Siyaratan Cafe',
                                          style: AppTypography.bodyMedium
                                              .copyWith(
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF181C2E),
                                              ),
                                        ),
                                        Text(
                                          'Orderd at 24 July, 10:00pm',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                fontSize: 13.sp,
                                                color: const Color(0xFFA0A5BA),
                                              ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          '1 x Burger',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                fontSize: 11..sp,
                                                color: const Color(0xFF646982),
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          '2 x Pizza',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                fontSize: 11.sp,
                                                color: const Color(0xFF646982),
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              // Order Ready Time
                              Center(
                                child: Column(
                                  children: [
                                    Text(
                                      'ORDER WILL BE READY IN',
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 13.sp,
                                        color: const Color(0xFFA0A5BA),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      '15 min',
                                      style: AppTypography.h2.copyWith(
                                        fontSize: 30.sp,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF181C2E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 24.h),
                              // Timeline
                              _OrderTimeline(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Contact Card
                  Container(
                    width: 1.sw,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE8E8E8)),
                    ),
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 32.h),
                    child: Row(
                      children: [
                        // Profile Image
                        Container(
                          width: 45.w,
                          height: 45.w,
                          decoration: BoxDecoration(shape: BoxShape.circle),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22.5.r),
                            child: Image.asset(
                              'assets/images/payments/vignesh_jain_profile.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: Icon(Icons.person, size: 24.w),
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        // Manager Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vignesh Jain',
                                style: AppTypography.h3.copyWith(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF181C2E),
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'General Manager',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 14.sp,
                                  color: const Color(0xFFA0A5BA),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Call Button
                        GestureDetector(
                          onTap: () {
                            context.push(
                              '${AppRoutes.call}?contactName=Vignesh Jain&phoneNumber=+1 1234567890',
                            );
                          },
                          child: Container(
                            width: 46.w,
                            height: 46.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.brandRed,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.brandRed.withOpacity(0.3),
                                  blurRadius: 12.r,
                                  offset: Offset(0, 4.h),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.call,
                              color: Colors.white,
                              size: 20.w,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        // Chat Button
                        GestureDetector(
                          onTap: () {
                            context.push(
                              '${AppRoutes.messageDetail}?contactName=Vignesh Jain&contactAvatar=assets/images/payments/vignesh_jain_profile.png&isOnline=true',
                            );
                          },
                          child: Container(
                            width: 46.w,
                            height: 46.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: AppColors.brandRed,
                                width: 1.w,
                              ),
                            ),
                            child: Icon(
                              Icons.chat_bubble_outline,
                              color: AppColors.brandRed,
                              size: 20.w,
                            ),
                          ),
                        ),
                      ],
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

class _OrderTimeline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step 1: Order Received (Completed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 19.w,
              height: 19.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.brandRed,
              ),
              child: Icon(Icons.check, color: Colors.white, size: 7.w),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Your order has been received',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.brandRed,
                ),
              ),
            ),
          ],
        ),
        // Connector Line 1
        Padding(
          padding: EdgeInsets.only(left: 10.w, top: 6.h, bottom: 6.h),
          child: Container(width: 2.w, height: 40.h, color: AppColors.brandRed),
        ),
        // Step 2: Preparing (In Progress)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.brandRed,
              ),
              child: Center(
                child: SizedBox(
                  width: 11.5.w,
                  height: 11.5.w,
                  child: ThemedLoader(
                    useLightColor: true,
                    strokeWidth: 2.w,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'The restaurant is preparing your food',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFA0A5BA),
                ),
              ),
            ),
          ],
        ),
        // Connector Line 2
        Padding(
          padding: EdgeInsets.only(left: 10.w, top: 6.h, bottom: 6.h),
          child: Container(
            width: 2.w,
            height: 40.h,
            color: const Color(0xFFA0A5BA),
          ),
        ),
        // Step 3: Packed (Pending)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFFA0A5BA), width: 1.w),
              ),
              child: Icon(
                Icons.check,
                color: const Color(0xFFA0A5BA),
                size: 7.w,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Your order has been Packed',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFA0A5BA),
                ),
              ),
            ),
          ],
        ),
        // Connector Line 3
        Padding(
          padding: EdgeInsets.only(left: 10.w, top: 0.h, bottom: 0.h),
          child: Container(
            width: 2.w,
            height: 40.h,
            color: const Color(0xFFA0A5BA),
          ),
        ),
        // Step 4: Ready for Pickup (Pending)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFFA0A5BA), width: 1.w),
              ),
              child: Icon(
                Icons.check,
                color: const Color(0xFFA0A5BA),
                size: 7.w,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Order Ready for Pickup',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFA0A5BA),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
      ],
    );
  }
}
